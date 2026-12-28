// P21 (quick-261228-l8j) — mechanical enforcement.
//
//   MUST NOT let one failing guard in `fast_checks` skip the rest. GitHub Actions applies a
//   default `success()` condition to every step, so before this guard existed a single red step
//   aborted the job and silently skipped the other fifty-seven — one reported failure and a
//   stack of unrun assertions nobody proved. A skipped guard is an assertion that never ran;
//   `ci-gate` counts the job red for the one visible cause and says nothing about the coverage
//   that never executed.
//
// Subject: .github/workflows/ci.yml (read from its real location — this guard is not a
// GSD_SUBJECT-substitutable prohibition, because it is the ratchet for a workflow contract that
// is exercised in place).
//
// What this guard proves: every `fast_checks` step AFTER `Resolve base ref` declares a
// step-level `if:` (8-space indent) whose expression contains `!cancelled()`. `!cancelled()` is
// the documented replacement for `always()` that runs a step after an ordinary failure but NOT
// after a workflow cancellation — which matters here because PR runs supersede each other under
// this workflow's `concurrency` block. The failing step stays red, the job still concludes
// failure, and every later guard still runs and reports. Nothing uses `continue-on-error`, which
// would convert a failed step's conclusion to `success` and hide the failure from `ci-gate`.
//
// NON-VACUITY FLOOR: at least 40 steps must follow `Resolve base ref`, and the first three must
// still be the privacy preflights in their committed order. A parse that silently drops steps
// fails instead of passing over an empty tail. The pure checker below is exercised against
// synthetic job blocks so a guard that only passes on the real file is not mistaken for a guard
// that can fail.
//
// NO WORKFLOW WIRING OF ITS OWN: this file is picked up by the existing
// `node --test --test-reporter=tap scripts/ci/prohibitions/*.test.mjs` glob inside `fast_checks`,
// so adding the ratchet costs one file and nothing else.

import test from 'node:test';
import assert from 'node:assert/strict';
import { readRepoFile, jobBlock, stripYamlComments } from './_lib.mjs';

const REFERENCE = '.github/workflows/ci.yml';
const JOB = 'fast_checks';
const BASE_STEP = 'Resolve base ref';
const MIN_TAIL = 40;
const PRIVACY_PREFLIGHTS = [
  'Tracked privacy guard syntax',
  'Tracked privacy guard self-test',
  'Tracked privacy tree scan',
];

/**
 * Extract the ordered step list from a job block's `steps:` section. Each entry carries its
 * `name` (or a `uses:`-derived label when unnamed) and its raw (comment-stripped) text.
 *
 * Copied verbatim from p20-green-04-evidence-step-parity.test.mjs:64-80 — same parse, same
 * indentation contract, deliberately not abstracted into _lib.mjs so each guard's extractor stays
 * legible beside its own assertions.
 */
function stepList(jobBlockText) {
  const m = jobBlockText.match(/\n {4}steps:\n([\s\S]*)$/);
  if (!m) return [];
  const body = m[1];
  return body
    .split(/(?=^ {6}- )/m)
    .filter((s) => s.trim() !== '')
    .map((block) => {
      const nameMatch = block.match(/^ {6}- name:\s*(.+)$/m);
      const usesMatch = block.match(/^ {6}- uses:\s*(.+)$/m);
      return {
        name: nameMatch ? nameMatch[1].trim() : (usesMatch ? `uses:${usesMatch[1].trim()}` : '(unnamed)'),
        hasCondition: /^ {8}if:/m.test(block),
        text: block,
      };
    });
}

/**
 * Return a description of the first violation in a parsed step list, or null when clean. A pure
 * function over the step list so the real job and the synthetic controls run through IDENTICAL
 * code — the p20/p15 house idiom, which is what makes the assertion falsifiable rather than
 * merely present.
 */
function allGuardsRunIssue(jobBlockText) {
  const steps = stepList(jobBlockText);
  if (steps.length === 0) {
    return 'the parse broke, this is not a pass — zero steps extracted from the job block';
  }
  const baseIndex = steps.findIndex((s) => s.name === BASE_STEP);
  if (baseIndex < 0) {
    return `the parse broke, this is not a pass — \`${BASE_STEP}\` step not found`;
  }
  const tail = steps.slice(baseIndex + 1);
  const missing = tail
    .filter((s) => !/^ {8}if:[^\n]*!cancelled\(\)/m.test(s.text))
    .map((s) => s.name);
  if (missing.length > 0) {
    return `these steps after \`${BASE_STEP}\` do not carry a step-level \`if:\` containing ` +
      `\`!cancelled()\`, so a failure earlier in the job silently skips them: ` +
      `${missing.map((n) => `\`${n}\``).join(', ')}. GitHub's default \`success()\` condition is ` +
      'why this matters; use `if: ${{ !cancelled() }}` (compose with any existing condition) and ' +
      'never `continue-on-error`, which masks the failure from `ci-gate`.';
  }
  return null;
}

const fastChecks = jobBlock(stripYamlComments(readRepoFile(REFERENCE)), JOB);

test('the fast_checks job parses and carries its privacy preflights in order', () => {
  assert.ok(
    fastChecks,
    `job \`${JOB}\` not found in ${REFERENCE} — the parse broke, this is not a pass`,
  );
  const steps = stepList(fastChecks);
  const baseIndex = steps.findIndex((s) => s.name === BASE_STEP);
  assert.ok(Number.isInteger(baseIndex) && baseIndex >= 0, `\`${BASE_STEP}\` not found`);
  assert.deepEqual(
    steps.slice(baseIndex + 1, baseIndex + 1 + PRIVACY_PREFLIGHTS.length).map((s) => s.name),
    PRIVACY_PREFLIGHTS,
    `the three privacy preflights must still immediately follow \`${BASE_STEP}\`; the parse ` +
      'dropped or reordered them, so the tail this guard inspects is not the tail it means to',
  );
});

test('non-vacuity floor: at least the minimum number of steps follow Resolve base ref', () => {
  assert.ok(fastChecks, `job \`${JOB}\` not found — the parse broke, this is not a pass`);
  const steps = stepList(fastChecks);
  const baseIndex = steps.findIndex((s) => s.name === BASE_STEP);
  assert.ok(Number.isInteger(baseIndex) && baseIndex >= 0, `\`${BASE_STEP}\` not found`);
  const tail = steps.length - baseIndex - 1;
  assert.ok(
    tail >= MIN_TAIL,
    `only ${tail} step(s) follow \`${BASE_STEP}\`, below the non-vacuity floor of ${MIN_TAIL}. ` +
      'Either the parse silently dropped steps (this is not a pass) or the job was gutted.',
  );
});

test('every step after Resolve base ref carries !cancelled()', () => {
  const issue = allGuardsRunIssue(fastChecks ?? '');
  assert.equal(issue, null, issue ?? '');
});

test('negative control: a synthetic tail step without the condition is reported by name', () => {
  const synthetic = `
    steps:
      - name: Resolve base ref
        run: echo base
      - name: Guard one
        if: \${{ !cancelled() }}
        run: echo one
      - name: Guard two
        run: echo two
`;
  const issue = allGuardsRunIssue(synthetic);
  assert.notEqual(
    issue,
    null,
    'a step after Resolve base ref without `!cancelled()` must fail the guard — a guard that ' +
      'only passes on the real file is not falsifiable',
  );
  assert.match(issue, /Guard two/, 'the failure must name the offending step, not merely report a count');
});

test('negative control: an if: that omits !cancelled() is still reported', () => {
  const synthetic = `
    steps:
      - name: Resolve base ref
        run: echo base
      - name: Guard one
        if: \${{ success() }}
        run: echo one
`;
  const issue = allGuardsRunIssue(synthetic);
  assert.notEqual(issue, null, 'a step carrying a condition that is not `!cancelled()` must fail');
  assert.match(issue, /Guard one/);
});

test('positive control: a synthetic tail where every step carries it reports nothing', () => {
  const synthetic = `
    steps:
      - name: Resolve base ref
        run: echo base
      - name: Guard one
        if: \${{ !cancelled() }}
        run: echo one
      - name: Guard two
        if: \${{ !cancelled() && steps.detect.outputs.run == 'true' }}
        run: echo two
`;
  assert.equal(allGuardsRunIssue(synthetic), null);
});

test('negative control: an empty parse is reported as a failure, never as a pass', () => {
  const issue = allGuardsRunIssue('    steps:\n');
  assert.notEqual(issue, null);
  assert.match(issue, /the parse broke/);
});
