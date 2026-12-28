---
phase: "266"
plan: "04"
subsystem: auth-docs-and-delivery
tags: [recovery, docs, generated-host, ci]
dependency-graph:
  requires:
    - "266-03: reference-host parity, generated-host recovery probe, and installer golden"
  provides:
    - "Adopter instructions for durable recovery dispatch and safe queue operations"
    - "Exact local, PR, hosted CI, and efficiency evidence for Phase 266"
  affects: [recovery-operations, milestone-audit]
tech-stack:
  added: []
  patterns:
    - "Host setup docs use version-safe Oban supervision, migration, and queue-health guidance"
    - "Generated-host link tests redeem independent credentials before password-reset revocation"
key-files:
  created:
    - .planning/phases/266-queued-recovery-requests-and-delivery/266-DELIVERY.json
    - .planning/phases/266-queued-recovery-requests-and-delivery/266-VALIDATION.md
  modified:
    - guides/flows/password-reset.md
    - guides/flows/login-and-logout.md
    - guides/introduction/getting-started.md
    - lib/sigra/recovery.ex
    - priv/templates/sigra.install/core/auth.ex
    - doc/llms.txt
    - scripts/ci/generated-confirmation-probe.exs
    - scripts/ci/generated-reset-password-probe.exs
    - test/fixtures/brand/copy-inventory/generated.tsv
    - test/fixtures/brand/copy-inventory/raw_auth.tsv
    - test/fixtures/install_golden/tree/lib/sigra_install_golden_tmp/accounts.ex
    - test/sigra/brand/claims_docs_test.exs
    - test/sigra/brand/frozen_surface_test.exs
    - test/sigra/install/generated_capability_gates_test.exs
    - test/sigra/install/generated_confirmation_ci_contract_test.exs
    - test/sigra/install/generator_reset_test.exs
    - test/sigra/install/generator_wiring_test.exs
    - .planning/todos/completed/2026-11-13-lockout-and-rate-limit-enumeration-channels.md
    - .planning/v1.51-MILESTONE-AUDIT.md
    - .planning/ROADMAP.md
    - .planning/STATE.md
decisions:
  - "Describe Oban 2.17-compatible setup with Oban.whereis(Oban); queue health checks must match the installed version's return or exception and only prove a configured producer."
  - "Keep the public recovery contract about durable admission and generic outcomes; make no exact-timing or constant-time claim."
  - "Redeem the generated magic link before password reset, which intentionally revokes all outstanding user credentials."
  - "Do not change CI workflows: the measured browser failure passed its single retry, and no safe coverage-preserving reduction was established."
metrics:
  duration: "81m observed from first scoped commit to final hosted CI success"
  completed: 2026-11-20
actuals:
  tokens: 12034
  tasks: 3
  commits: 6
commits: 6
plan_head_before: 64c2ee005ca1616b2bf229c8a4c2659dee77abd0
plan_head_after: eea2832344510d398023a6fb8c1104ae68746143
status: complete
---

# Phase 266 Plan 04: Durable Recovery Operations and Delivery Evidence Summary

**Generated hosts can configure durable reset and magic-link delivery, operators can diagnose queue availability across the supported Oban floor, and both local and hosted gates pass on one exact source SHA.**

## Performance

- **Duration:** 81 minutes observed from the first scoped commit to final hosted CI success.
- **Started:** 2026-11-20 12:22 EST (first recorded Plan04 source commit).
- **Completed:** 2026-11-20 13:43 EST (required CI retry passed).
- **Tasks:** 3.
- **Source files changed:** 17.

## Accomplishments

- Documented fresh-host durable recovery setup, including Oban `~> 2.17`, the `Oban.Migration.up()` migration, supervision, `:sigra_recovery` queue setup, a host dispatcher option, and version-safe operational checks. The guidance distinguishes a local configured producer from cluster-wide availability and records generic dispatcher failure, retry, expiry, key-rotation, and log-sanitization constraints.
- Corrected recovery callback docs to `checkpoint_once/4`, described the raw token as signed while its hash is stored, linked to the behavior contract, and refreshed the canonical ExDoc index and generated-copy inventories.
- Kept the generated-host install smoke focused on real reset and magic delivery. Its probe now redeems the magic link before resetting the password, preserving the application's intentional revocation of all outstanding credentials while asserting one-time use for both links.
- Repaired the CI contract to track the dedicated generated reset probe after removal of a duplicate synchronous reset test. The test still retains the existing confirmation journey coverage.
- Closed the public recovery enumeration TODO with evidence for durable admission before account lookup, generic known/unknown responses, no pre-worker account side effects, and real delivered URLs. The audit still lists the unrelated outstanding TODOs and deferred notes.
- Recorded exact local and hosted identities, the single transient browser retry, and the measured CI timing comparison. No workflow changes were justified by the evidence.

## Task Commits

1. **Task 1: Document recovery setup, supported results, and retry guarantees** — `1c2dff084` (`docs(266-04)`).
2. **Task 2: Repair generator contracts and raw-copy inventories** — `f182443f5` (`test(266-04)`).
3. **Task 2: Correct generated recovery email routing and callback docs** — `e56fc3923` (`fix(266-04)`).
4. **Task 2: Align install smoke with queued recovery** — `4c094e367` (`test(266-04)`).
5. **Task 2: Drop the unused confirmation-probe import** — `72ecdb951` (`test(266-04)`).
6. **Task 2: Preserve recovery delivery probe coverage** — `eea283234` (`fix(266-04)`).

## Verification

- The focused generated confirmation CI contract passed: 4 tests, 0 failures.
- The corrected generated-host recovery probe passed: 3 tests, 0 failures.
- Formatting, install-smoke shell syntax, whitespace, and public-diff privacy preflight passed.
- Exact-head `HEX_HOME=/private/tmp/sigra-phase262-hex MIX_ENV=test mix ci` passed on `eea283234`: 3,571 main tests, 0 failures, 12 skipped (28 excluded), followed by 69 dependency-off tests with 0 failures.
- Required PR #384 CI run `44793250362` passed on the same SHA. Its first attempt hit a transient Chromium `Network.getResponseBody` error in the unchanged non-admin passkey-options test; the single failed-jobs-only retry passed. The generated-host install-smoke job passed in 2m33s.
- The local gate's 12 skipped tests and 28 exclusions are recorded as unexecuted. Hosted `upgrade_smoke` was skipped for the pull-request event; the upgrade-test discovery TODO remains open.

## CI Efficiency Review

Baseline green run `44747019875` took 459 seconds wall time and 2,420 runner-seconds. Phase 266 reached green 864 seconds after the initial dispatch because it needed one browser retry; the first attempt ran for 437 seconds and the retry path took 283 seconds. Actual runner time was 2,368 seconds on attempt one plus 279 seconds on the retry, totaling 2,647 seconds. The post-retry summary shows 2,397 seconds for the final logical job set because it replaces the failed shard's original 239 seconds with the retry's 269 seconds; that view excludes the original failed attempt and is not total consumption. The retry raised wall and runner time, but the transient failure did not identify a safe coverage-preserving workflow optimization. `act` would not add coverage beyond the local mirror and hosted fresh-host/browser checks, so it was not run.

## Decisions Made

- Documented Oban APIs against the supported minimum version, including the named default instance `Oban.whereis(Oban)` and version-dependent queue health results.
- Preserved separate reset and magic-link single-use coverage while respecting password-reset token revocation.
- Kept the CI workflow, required job matrix, and assertions intact.

## Deviations from Plan

**1. [Rule 1 - Bug] Corrected generated magic-link email route mapping.** The fresh-host compile exposed that the helper must return the generated email function atom paired with the URL. The template now mirrors the example's `:magic_link_email` and `:reset_password_email` mapping, with deterministic function and route assertions.

**2. [Rule 1 - Bug] Reordered generated link redemption.** The initial smoke ordering used the magic link after reset had deliberately revoked it. Reordered the probe; no product behavior or credential revocation was changed.

**3. [Rule 1 - Blocking contract] Updated the confirmation CI test contract.** Removing a duplicate reset test left a stale asserted phrase. The contract now checks that install-smoke runs the dedicated recovery probe and retains the independent confirmation assertions.

## Deferred Issues

- Upgrade-test discovery remains open because the local gate reported 28 excluded tests and hosted `upgrade_smoke` was skipped for pull requests. No upgrade lane is claimed as having run.
- Six other current milestone TODOs and nine historical phase-deferred notes remain visible in the milestone audit.

## Self-Check: PASSED

- Delivery JSON parses and matches the exact local source, open PR head, and successful hosted CI head; merge/release/tag/publication/auto-merge fields are all false.
- The validation report, delivery receipt, summary, milestone audit, and completed recovery TODO all exist.
- All six source commits in the plan are ancestors of exact source HEAD `eea2832344510d398023a6fb8c1104ae68746143`.
- The source tree has no tracked changes; only the existing generated dependency directories remain untracked.
