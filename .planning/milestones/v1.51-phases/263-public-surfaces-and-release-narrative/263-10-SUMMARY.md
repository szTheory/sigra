---
phase: 263-public-surfaces-and-release-narrative
plan: "10"
subsystem: testing
tags: [privacy, diff-guard, policy-header]

# Dependency graph
requires:
  - phase: 263-public-surfaces-and-release-narrative
    provides: Complete-diff privacy guard and public-surface draft boundary.
provides:
  - Path-aware public-diff privacy entries and a single exact policy-header exception.
  - Hermetic controls proving all other scanned sources and existing privacy detectors remain fail-closed.
affects: [v1.51-milestone-closeout, public-diff-privacy]

# Actuals
actuals:
  tokens: 2456
  tasks: 1
  commits: 4

# Tech tracking
tech-stack:
  added: []
  patterns:
    - Carry source kind and repository-relative path with every scanned line so exceptions stay bound to one added line.
    - Compose runtime account and planted non-test-email values dynamically in privacy-test fixtures.

key-files:
  created:
    - scripts/brand/check-public-diff-privacy.test.sh
  modified:
    - scripts/brand/check-public-diff-privacy.pl

key-decisions:
  - "Only an added line at the exact tracked policy fixture path, with the exact normalized header and current runtime account, bypasses the account-name detector."
  - "Commit messages, included files, every other fixture line and every other path keep the original privacy rules."
  - "The CI workflow and tracked-tree guard remain unchanged; this closure adds no new dependencies."

patterns-established:
  - "Test privacy exceptions with real temporary Git diffs plus isolated commit-message and include-file controls."

requirements-completed: [BREL-02]

coverage:
  - id: D1
    description: "The approved tracked-privacy policy header is accepted only at its exact added-diff path and shape, including when Git name matches account case-insensitively; the account token remains rejected in every other scanned source."
    requirement: BREL-02
    verification:
      - kind: integration
        ref: "bash scripts/brand/check-public-diff-privacy.test.sh"
        status: pass
      - kind: other
        ref: "The harness proves the exact header passes when Git name equals account or differs only by case, rejects a second fixture line, another path, a commit-only message, malformed header text, and explicit include content, and checks every sensitive failure value is absent from diagnostics."
        status: pass
    human_judgment: false
  - id: D2
    description: "The Phase 263 whole-diff privacy gate and existing Phase 267 privacy/CI contracts pass without changing the announcement or CI topology."
    requirement: BREL-02
    verification:
      - kind: other
        ref: "perl scripts/brand/check-public-diff-privacy.pl 8ab038970c64a11a0eec3cd688b791ac31695209 --include docs/launch/v1.51/announcement.md"
        status: pass
      - kind: integration
        ref: "Tracked privacy guard self-test, real-tree scan, and MIX_ENV=test mix test test/sigra/planning/phase_267_ci_integrity_contract_test.exs (8 tests)."
        status: pass
    human_judgment: false

duration: "untracked across compact recovery"
completed: 2026-11-21
status: complete
---

# Phase 263 Plan 10: Exact-Path Privacy Exception Summary

**Restored the Phase 263 full-diff privacy check with one exact Phase 267 policy-header exception and regression coverage for every other scanned source.**

## Accomplishments

- Added source kind, repository-relative path, and line text to scanned entries from added diffs, commit messages, and `--include` files.
- Bound the account-name exception to one exact added line at `test/fixtures/ci/tracked-privacy-exceptions.tsv`, with the current runtime account in the exact normalized policy header.
- Added a dependency-free temporary-repository test covering the approved header, neighboring and malformed lines, another file, commit messages, included file content, multi-word Git identity, HOME, brand origin, non-test email, `.test` email, and sanitized diagnostics.
- Closed two review findings: the exact approved header also bypasses a duplicate Git-name detector only when that configured value equals the runtime account, and every negative control now asserts its matched sensitive value is absent from output.
- Closed the follow-up case-sensitivity finding by aligning the duplicate Git-name comparison with the scanner's case-insensitive name matching and adding a dynamic case-variant identity test.
- The exact Phase 263 whole-diff privacy command passed. The existing tracked-tree guard syntax, self-test, real-tree scan, and Phase 267 CI topology contract passed unchanged.

## Task Commits

1. **Task 1 test controls** — `967189544` (`test(263-10): cover privacy exception scope`).
2. **Task 1 checker fix** — `0252477bc` (`fix(263-10): scope privacy exception to exact policy header`).
3. **Review remediation** — `525e9f546` (`fix(263-10): close privacy gate review gaps`).
4. **Case-variant remediation** — `b2af88bdb` (`fix(263-10): align identity case matching`).

## Self-Check: PASSED

- Both declared files exist and only the planned checker/test files changed in the product checkout.
- The plan-level verification sequence passed after both task commits.
- The focused privacy matrix, exact Phase 263 complete-diff command, tracked-tree privacy guard, and Phase 267 CI topology contract passed after the review remediation.
- The source-branch evaluation scope resolves four commits for plan 263-10.

## Files Created/Modified

- `scripts/brand/check-public-diff-privacy.pl` — preserves source provenance and admits only the exact policy header.
- `scripts/brand/check-public-diff-privacy.test.sh` — adds real-diff positive and negative privacy controls.

## Decisions Made

The policy fixture is an evidence-backed, one-line use of the runtime account token. The public-diff checker still rejects the same token everywhere else and keeps all prior name, home, origin, and email rules. No workflow, tracked-tree guard, fixture, public announcement, or dependency changed.

## Issues Encountered

The first post-commit full-diff run caught the deliberate non-test-email control written literally in the new test script. The test now composes that value at runtime, preserving coverage without putting the address in the product diff. The code review later caught a Git identity collision and incomplete output-sanitization assertions; both are fixed and the scoped local checks pass.

## Delivery Boundary

PR #384 remains open and unmerged. No tag, release, package publication, announcement, or repository-setting change occurred. Required hosted CI run [44847737581](https://github.com/szTheory/sigra/actions/runs/44847737581) passed on exact PR head `b2af88bdb962197b8b274399355bc86284068300`. One initial Playwright shard attempt hit a transient Chrome DevTools response-body protocol error; the failed-job-only retry passed, and all required jobs are green on the final head.

The targeted privacy and Phase 267 contract checks passed locally. A broader local `MIX_ENV=test mix test` run was attempted but ended with 14 failures and 6 invalid tests after temporary installer tests could not write the shared `/Users/jon/.hex` cache (`not owner`). This environment issue is not counted as a passing suite; fresh hosted CI on the exact final head is the full required gate.

## Next Phase Readiness

The plan-level checks and required hosted CI pass on the same exact PR head. Refresh Phase 263 verification and rerun the milestone audit.

---
*Phase: 263-public-surfaces-and-release-narrative*
*Completed: 2026-11-21*
