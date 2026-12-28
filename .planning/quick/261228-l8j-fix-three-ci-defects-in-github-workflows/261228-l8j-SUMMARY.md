---
phase: quick-261228-l8j
plan: 01
subsystem: ci
tags: [ci, github-actions, workflow-dispatch, fast-checks, snapshot-guard, prohibition]
status: complete
requires: []
provides:
  - "verify_only branch-verification workflow_dispatch mode"
  - "fast_checks runs every guard via !cancelled() + p21 ratchet"
  - "recapture commits declare their intended delta; --require-all enforces the clear"
  - "snapshot-canary-guard.sh --root override + 8-case self-test"
affects:
  - .github/workflows/ci.yml
  - .github/ci-skip-manifest.tsv
  - MAINTAINING.md
  - scripts/ci/snapshot-canary-guard.sh
  - scripts/ci/snapshot-canary-guard.test.sh
  - scripts/ci/prohibitions/p21-fast-checks-all-guards-run.test.mjs
  - test/example/priv/playwright/snapshot-allowlist
  - test/example/priv/playwright/snapshot-allowlist-design
tech-stack:
  added: []
  patterns:
    - "GitHub Actions !cancelled() replaces the implicit success() default so one guard failure cannot hide the rest"
    - "declare-then-clear intended-delta allowlist with --require-all"
key-files:
  created:
    - scripts/ci/snapshot-canary-guard.test.sh
    - scripts/ci/prohibitions/p21-fast-checks-all-guards-run.test.mjs
  modified:
    - .github/workflows/ci.yml
    - .github/ci-skip-manifest.tsv
    - MAINTAINING.md
    - scripts/ci/snapshot-canary-guard.sh
    - test/example/priv/playwright/snapshot-allowlist
    - test/example/priv/playwright/snapshot-allowlist-design
decisions:
  - "verify_only is authorized only from refs/heads/* and refuses every other bypass flag; the tag/recapture/Phase244/246 shapes are untouched"
  - "used !cancelled() (not continue-on-error) so the failing guard stays red and ci-gate still sees failure"
  - "canary is excluded unconditionally from the recapture declaration; D-06 remains the single source of truth"
metrics:
  duration: "~7m15s"
  completed: "2026-12-28T20:34:57Z"
  tasks: 3
  commits: 3
plan_head_before: 80af88fca0e3adecb574b93ef876086d4acdf2a2
plan_head_after: 51abb23f6c3914c4fa019c3903518b34d1efc902
---

# Phase quick-261228-l8j Plan 01: Fix three CI workflow defects Summary

## One-liner

Added a `verify_only` branch-verification dispatch that skips both amd64 recapture jobs, made
`fast_checks` run every guard under `!cancelled()` (with a p21 ratchet), and made recapture commits
declare their own intended delta with `--require-all` enforcing the follow-up clear.

## What was built

### Task 1 — verify-only branch dispatch (5c731fefe)
- New `workflow_dispatch` boolean `verify_only`, placed between `recapture_branch` and
  `review_canaries`; the `recapture_branch` description now points at it for a branch dispatch that
  must not recapture.
- `release_ref_guard` maps `VERIFY_ONLY: ${{ inputs.verify_only }}` and authorizes it ONLY after the
  non-dispatch early exit and BEFORE the Phase 246 block: it requires `refs/heads/*` and refuses the
  dispatch outright when combined with `recapture_branch`, either Phase 244/246 evidence flag, or
  either failure probe. The tag, recapture, and Phase 244/246 cases are byte-unchanged.
- Both `admin_design_recapture` and `admin_checkpoint_recapture` gained
  `&& inputs.verify_only != true` (using `!= true`, so they stay true on push/schedule).
- Both tier-A skip-manifest gate cells were updated to match the new predicate exactly; p10's
  gate-column-vs-`if:` comparison stays green.
- `MAINTAINING.md` "PNG compare switch" now documents five dispatch shapes (the fifth is the
  branch-verification dispatch) inside the same paragraph, keeping every needle
  `phase_260_png_park_contract_test.exs` requires.

### Task 2 — fast_checks runs every guard (b3e3dd629)
- Every one of the 58 `fast_checks` steps after `Resolve base ref` now carries
  `if: ${{ !cancelled() }}`; the `Installer milestone audit (INT-01..03)` step composes it as
  `if: ${{ !cancelled() && steps.detect.outputs.run == 'true' }}`. No step was renamed, reordered,
  or given `continue-on-error`; the failing guard stays red and the job still concludes failure.
- New `scripts/ci/prohibitions/p21-fast-checks-all-guards-run.test.mjs` enforces the contract with a
  non-vacuity floor (≥40 tail steps, first three privacy preflights pinned) plus a pure checker and
  synthetic negative/positive controls. Picked up by the existing prohibition glob — no workflow
  wiring of its own.

### Task 3 — recapture declares its own delta (51abb23f6)
- `scripts/ci/snapshot-canary-guard.sh` gains `--root <dir>`; the allowlist default now resolves
  after the arg loop (`${ALLOWLIST:-${ROOT}/...}`). No other behavior changed.
- New `scripts/ci/snapshot-canary-guard.test.sh`: 8 cases against a `mktemp -d` throwaway git repo
  (undeclared delta fails, allowlisted passes, `--require-all` stale fails, canary-in-file fails,
  canary-via-`--allow` fails, modified canary fails, added canary birth tolerated, clean tree
  passes). Wired into `fast_checks` as `Snapshot canary guard self-test` with `!cancelled()`.
- Both recapture commit steps replace the `scoped_recapture`-only append with an unconditional
  declare block that excludes the lane canary and skips already-declared slugs, then commits the
  allowlist with the PNGs. The scoped-mode empty-allowlist check is untouched.
- Both `fast_checks` drift-guard invocations now run with `--require-all`, so an uncleared
  declaration fails the next push.
- Both recapture PR bodies describe the declare-then-clear lifecycle; both allowlist headers and a
  new MAINTAINING.md paragraph document it.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Verify/plan conflict] PR-body wording avoids the literal `--require-all`**
- **Found during:** Task 3 verify
- **Issue:** The plan's Task 3 step (e) asked the recapture PR bodies to mention `--require-all`,
  but the Task 3 `<verify>` asserts exactly two occurrences of `--require-all` in `ci.yml` (the two
  drift-guard invocations). Including the literal flag in the two PR bodies produced 4.
- **Fix:** Reworded the PR bodies to say "runs the drift guard in require-all mode", preserving the
  documented meaning while keeping the grep count at 2. No guard weakened.
- **Files modified:** `.github/workflows/ci.yml`
- **Commit:** 51abb23f6

## Verification

All run from the checkout root:

| Step | Command | Result |
|------|---------|--------|
| actionlint | `actionlint -shellcheck= .github/workflows/ci.yml` | exit 0 |
| prohibition suite | `node --test ... scripts/ci/prohibitions/*.test.mjs` | 101/101 pass (94 at HEAD + 7 new p21) |
| guard self-test | `bash scripts/ci/snapshot-canary-guard.test.sh` | 8/8 pass |
| honest-skip verdict | `bash scripts/ci/honest-skip-verdict.test.sh` | 20/20 pass |
| demotion observer | `bash scripts/ci/ci-demotion-observer.test.sh` | 19/19 pass |
| ExUnit contracts | `mix test phase_267… phase_260… phase_236… generated_confirmation_ci…` | 49 tests, 0 failures (Postgres reachable via `tmp/db.env`) |

Additional checks: `bash -n` on the modified guard and self-test; both recapture `run:` blocks were
extracted and `bash -n`-clean; the phase_260 PNG-compare paragraph regex still yields exactly one
match with every pinned needle present.

## Known Stubs

None.

## Observed follow-ups (out of scope, not fixed)

- **verify_only residual cost:** the other non-`pull_request`-gated lanes (`install_matrix`,
  `upgrade_smoke`, the two passkey smokes, `nightly_probe`, `admin_eval_render`) still run on a
  `verify_only` dispatch. This is deliberate scope per the plan; gating them would widen the change
  and is a candidate follow-up if branch-verification cost matters.
- **Squash-merge canary boundary:** a recapture that changes a canary's bytes still shows as a
  modify after a squash merge (the delete-then-rebirth only looks like an add inside the job). This
  is the pre-existing design boundary that keeps the canary byte-green; it was not worked around.

## Self-Check: PASSED

- Files created exist: `scripts/ci/snapshot-canary-guard.test.sh`,
  `scripts/ci/prohibitions/p21-fast-checks-all-guards-run.test.mjs`.
- Commits exist: b3e3dd629, 5c731fefe, 51abb23f6 (measured `git rev-list --count` = 3 from the
  plan ledger base 80af88fca).
- `.planning/config.json` (owner's pre-existing modification) was never staged or committed.
