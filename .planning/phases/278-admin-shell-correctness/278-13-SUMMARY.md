---
phase: 278-admin-shell-correctness
plan: "13"
subsystem: delivery-gates
tags: [ci, playwright, baselines, verification]
status: complete
requires: [278-12]
provides: [green-hosted-delivery-gates, recaptured-design-baselines, verify-only-dispatch]
affects: [279]
tech-stack:
  added: []
  patterns: [executed-evidence-over-assertion, ci-native-baseline-recapture, run-every-guard]
key-files:
  modified: [.github/workflows/ci.yml, .github/ci-skip-manifest.tsv, scripts/ci/snapshot-canary-guard.sh, MAINTAINING.md, test/example/priv/playwright/tests/admin-design.spec.ts-snapshots]
decisions:
  - Recapture the nine stale design baselines in amd64 CI rather than restore older markup; the committed baselines were six months old and at least one had Storybook chrome overlaying the specimen.
  - Split the recapture trigger from the release-ref bypass with a dedicated `verify_only` dispatch input, because `recapture_branch` was doing both jobs and forced every branch verification to pay ~19 runner-minutes of recapture.
  - Make `fast_checks` run every guard with `!cancelled()` instead of aborting at the first failure, so one red guard no longer hides the remaining 46 steps.
  - Have the recapture jobs declare their intended delta in the same commit as the PNGs, with `--require-all` forcing the clear, so a recapture merge stops tripping the drift guard one run later.
metrics:
  completed: 2026-12-28
  duration: approximately 4 days elapsed across pause/resume
actuals:
  tasks: 2
  commits: 18
plan_head_before: 46126349842aeb6fdf5e68860f5da53d6027425c
plan_head_after: 43df51cec6c2e74537cf773f3a39ac8ae255bf8e
---

# Phase 278 Plan 13: Reconcile the Full Delivery Gates Summary

The phase's delivery gates are green on an exact tested head, proven by execution rather than by assertion.

## Before

Hosted run `51872443861` finished red on `339cdbcab`. Five independent failures: two fast-check prohibition tests; nine design-gallery screenshot comparisons on Linux; a generated-admin passkey assertion; and a stalled installer test process that produced no output before the 20-minute job cancellation. The committed design baselines dated from 2026-06-19 to 2026-06-30; the hosted users-list render was 936×168 against a 936×455 baseline, and the `task-card` baseline had the Storybook theme toolbar and a sticky navigation bar overlaying the specimen.

## What changed

1. **Local matrix** (`0e4f8a781`, recorded in `5b145b251`). Root `MIX_ENV=test SIGRA_CI_REQUIRED=1 mix ci` exit 0 in 442.80s against a task-owned PostgreSQL on port 55482: 33 doctests, 3 properties, 3,709 tests, 0 failures, 12 skipped, 33 excluded; traced installer and upgrade lane 43 tests, 0 failures; dependency-off 69 tests, 0 failures. Generated-admin acceptance passed 118.26s with the corrected passkey assertion.

2. **Nine design baselines recaptured in amd64 CI** (PR #399, squash `44c0c6ad4`). All nine new PNGs were independently verified byte-identical to the renders the owner approved, and the `board-notice` canary was reproduced byte-for-byte — no canary file appeared in the PR, so the protected image is genuinely unchanged.

3. **Three CI defects fixed** (quick task `261228-l8j`: `b3e3dd629`, `5c731fefe`, `51abb23f6`, docs `43df51cec`). A `verify_only` dispatch input; `fast_checks` running every guard under `!cancelled()`; recapture declaring its delta in-commit with `--require-all`.

## After

Hosted run `52382400305` — `workflow_dispatch`, head `43df51cec`, **`success`**, 2026-12-28T20:47:25Z → 21:05:09Z. 27 jobs success, 4 skipped (the two recapture jobs and `Review admin canaries` skipped by `verify_only=true`; `Notify on red ci-gate` skipped because the gate was green).

Verified at job level, not by the run aggregate:

- `design_gallery` executed the snapshot comparison (`SIGRA_PNG_COMPARE_SKIP: 0`, `87 passed` on the `@snapshot` grep, `64 passed, 2 skipped` for behavior). The nine previously failing comparisons now pass.
- `fast_checks` ran all 59 steps after `Resolve base ref` in 131s instead of aborting at the first failing guard (the design-lane drift guard, step 15) in 74s.
- `Generated admin Playwright smoke` passed the two header selectors and the Actor-filter case that had failed at run `51667023552`.
- `Admin eval render + probe` reported 195 passed with `stale-render-guard: PASS (171 bundles verified at HEAD 43df51cec)`.
- `Library tests shard`, `Install golden`, `Upgrade smoke`, `Install smoke`, the install matrix, example unit and HTTP smoke, dependency-off, and every browser shard passed.

Two runtimes went **up**, and that is the correct shape: `design_gallery` 386s → 12m28s because the step now proceeds to the 64-test behavior suite after the snapshot comparison passes (the earlier run executed the full 84-baseline comparison, 78 passed and 9 failed, then exited before that suite), and `fast_checks` 74s → 131s because it now reports every guard.

## Verification

`278-VERIFICATION.md` re-derived from `gaps_found` to **`passed`**, 30/30 must-haves, fingerprint `v5:sha256:d5394ebc3b78ec31bbc426fdfad45a5bf328323991fcdf6a3f4a8f0e62c8f05a` over 91 files. The verifier corrected two prior line citations and recorded the baseline delta as 48 PNGs (39 prior + the nine recaptures), with both allowlists comments-only and both canaries unchanged.

## Unresolved items

- The full local suite was not re-executed at the final head in the verification environment (no local Postgres or browser); the exact-head gates were executed by hosted CI instead, and the report says so explicitly rather than counting a hosted green as a local run.
- A `verify_only` dispatch still runs the other non-`pull_request` lanes (`install_matrix`, `upgrade_smoke`, both passkey smokes, `nightly_probe`, `admin_eval_render`). Only the two recapture jobs were in scope.
- A recapture that changes a canary's bytes still shows as a modify after a squash merge. That pre-existing boundary keeps the canary byte-green and was deliberately not worked around.
- `library_tests_shard` remains the long pole at 996s against a 20-minute timeout; lowering it to 8 minutes is carried in seed `SEED-261228-kkw`.
