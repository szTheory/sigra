---
phase: 266
status: validated
nyquist_compliant: true
wave_0_complete: true
source_sha: eea2832344510d398023a6fb8c1104ae68746143
date: 2026-11-20
---

# Phase 266 Validation

## Source identity

- Source checkout: `/private/tmp/sigra-phase264-reconcile`
- Branch: `codex/phase-264-pr-reconcile`
- PR: [#384](https://github.com/szTheory/sigra/pull/384), open on `main`
- Tested source SHA: `eea2832344510d398023a6fb8c1104ae68746143`
- Hosted run: [44793250362](https://github.com/szTheory/sigra/actions/runs/44793250362), final conclusion `success` on the same SHA
- Local source commits for this plan: `1c2dff084`, `f182443f5`, `e56fc3923`, `4c094e367`, `72ecdb951`, `eea283234`
- The tracked source tree is committed; generated dependency directories remain untracked and were preserved.

## Verification ladder

| Tier | Command or evidence | Result |
|---|---|---|
| Cheap diff and privacy checks | `git diff --check`; `perl scripts/brand/check-public-diff-privacy.pl 4eef99424` | Passed |
| Format and shell syntax | `MIX_ENV=test mix format --check-formatted test/sigra/install/generated_confirmation_ci_contract_test.exs`; `bash -n scripts/ci/install-smoke.sh` | Passed |
| Generated recovery probe | Fresh generated app, `test/generated_reset_password_probe_test.exs` after reordering magic redemption before reset | 3 tests, 0 failures |
| CI probe contract | `test/sigra/install/generated_confirmation_ci_contract_test.exs` | 4 tests, 0 failures |
| Full local gate | `HEX_HOME=/private/tmp/sigra-phase262-hex MIX_ENV=test mix ci` on exact SHA | Exit 0; 33 doctests, 3 properties, 3,571 tests, 0 failures, 12 skipped (28 excluded); follow-up dependency-off suite 69/0 |
| Required hosted gate | PR #384 CI run 44793250362 on exact SHA | Passed after one failed-jobs-only retry |

The first local fresh-host run used the old probe order and failed because a successful password reset deliberately revoked that user's outstanding magic-link token. The product behavior was preserved; the probe now redeems the magic link first, proves its session and one-time use, then resets the password and proves reset-link replay is rejected. The corrected generated recovery probe passed locally, and the hosted `install-smoke` job passed on the exact delivery SHA.

The first hosted attempt failed only in the unchanged non-admin Playwright passkey-options test: Chromium reported `Network.getResponseBody: No resource with given identifier found`. The other 15 tests in that shard passed. The same failed job was rerun once and passed in 269 seconds; all required checks and the `ci-gate` were green afterward. No test was skipped, weakened, or waived.

The local gate reports 12 skipped tests and 28 exclusions; these are retained verbatim rather than described as executed. The hosted `upgrade_smoke` job is skipped on this pull-request event, so the separate upgrade-test discovery TODO remains open. No `act` run was needed: the local `mix ci` mirror plus hosted generated-host and browser jobs supplied the relevant evidence.

## CI efficiency review

The previous green PR #384 run 44747019875 took 459 seconds wall time and 2,420 runner-seconds. Phase 266's first attempt failed after 437 seconds; the failed-jobs-only retry then took 283 seconds to reach the final green result. End-to-end wall time from the original dispatch to final success was 864 seconds, with 2,368 runner-seconds in attempt one and 279 in the retry, for 2,647 actual runner-seconds including the retry. The final structured summary's 2,397 seconds is the final logical-job view: it replaces the original failed shard's 239 seconds with the retry's 269 seconds and does not include the original failed attempt. It is not total executed runner time.

The retry raised wall time and runner use relative to the single-attempt baseline, but the isolated Playwright/CDP failure passed on retry and did not identify a workflow bottleneck that could be removed without coverage risk. No CI workflow, cache, dependency, or concurrency changes were made. This is not evidence for reducing checks.

## Delivery boundary

PR #384 remains open at `eea2832344510d398023a6fb8c1104ae68746143`. No merge, auto-merge, tag, release, publication, or repository-setting change occurred. Recovery request timing is not described as constant-time or equal in wall-clock terms; the verified change is that generated public endpoints durably enqueue before account-specific work and return the same public result for known and unknown addresses.
