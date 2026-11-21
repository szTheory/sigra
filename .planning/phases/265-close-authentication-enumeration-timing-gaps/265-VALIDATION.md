---
phase: 265
status: validated
nyquist_compliant: true
wave_0_complete: true
source_sha: 4eef99424e8fe1ca37f281a346633f98da7c8b20
date: 2026-11-20
---

# Phase 265 Validation

## Source identity

- Source checkout: `/private/tmp/sigra-phase264-reconcile`
- Branch: `codex/phase-264-pr-reconcile`, delivered as a clean descendant of PR #384's prior head `6ab044bab15245d3d9e47eeb8e29976da7752fb9`
- Tested source SHA: `4eef99424e8fe1ca37f281a346633f98da7c8b20`
- Tracked tree: clean; only generated dependency directories were untracked.

## Verification ladder

| Tier | Command or evidence | Result |
|---|---|---|
| Diff preflight | `git diff --check 6ab044bab15245d3d9e47eeb8e29976da7752fb9..HEAD` | Passed |
| Format preflight | `MIX_ENV=test mix format --check-formatted lib/sigra/auth.ex lib/sigra/lockout.ex test/sigra/auth_test.exs test/sigra/architecture_guides_contract_test.exs test/sigra/brand/claims_docs_test.exs` | Passed |
| Registry consistency | `jq` assertions for the result-only password-sign-in and configured limiter rows | Passed |
| Focused contracts | `mix test test/sigra/auth_test.exs test/sigra/architecture_guides_contract_test.exs test/sigra/brand/claims_docs_test.exs` | 151 passed, 0 failures |
| Example parity | `cd test/example && MIX_ENV=test mix test --include example_app test/example_web/enumeration_parity_test.exs` | 39 passed, 0 failures |
| Full local gate | `HEX_HOME=/private/tmp/sigra-phase264-hex MIX_ENV=test mix ci` | Passed on the diagnosed retry: 3,558 main tests and 69 dependency-off tests, 0 failures |
| Required hosted gate | PR #384 CI run 44747019875 | Passed on the exact tested SHA |

The first local full-gate attempt ran in the restricted command sandbox and failed only in two existing Phase 235 tests that invoke macOS `sandbox-exec` to deny network access. The verifier script was inspected; the same command was retried once with the authorized execution access required for that nested sandbox. The retry preserved the script's network denial and passed. No test was skipped or weakened.

The local shell wrapper did not capture aggregate wall time. ExUnit reported 7.2 seconds for the main test stage and 3.1 seconds for the dependency-off guard. Exact hosted wall and runner time are in `265-DELIVERY.json`.

## CI efficiency review

Run 44747019875 completed in 459 seconds from creation to conclusion. Successful jobs used 2,420 aggregate job-seconds (40.3 runner-minutes; this is job time, not a billed-cost estimate). The longest job was `Example Playwright shard (admin_behavior)` at 429 seconds; it was followed by the two-second full-lifecycle smoke and six-second `ci-gate`. The next-longest jobs were design gallery (365 seconds), non-admin smoke (282), generated admin smoke (269), install golden (256), and admin checkpoints (232).

Fast checks took 37 seconds and ran alongside the long jobs. Making them a prerequisite would add their time to every successful critical path; this run does not show an avoidable duplicate lane or a safe coverage-preserving change. All required checks remain intact. No workflow edits or cache/concurrency changes were made. `act` was not needed: `mix ci` is the project's local CI mirror, while the hosted generated-host and browser lanes provide the platform evidence that a local container would not replace.

## Residual boundary

The tests establish the generic password-sign-in result and configured dummy-verifier selection. They do not establish exact response-time equality. Allowed password-reset and magic-link requests still take account-specific persistence and delivery paths; that major TODO remains pending.

## Current-source validation addendum (2026-11-21)

The source checkout has advanced to `62d668a8a07f99edfc05141baf44c99f6366369b`. The later `lib/sigra/lockout.ex` change adds an injectable `:now` option for deterministic expiry checks; it does not change the config-based authentication branch covered above. The current test suite adds direct coverage for an active lockout, the exact expiry boundary, and expiry immediately after the boundary.

| Behavior | Evidence | Result |
|---|---|---|
| Lockout expiry uses the injected instant consistently for lock status and remaining seconds | `test/sigra/lockout_test.exs` — `uses an injected instant and preserves the exact expiry boundary` | Covered |
| Locked and unknown sign-ins still use dummy work and the same public error, including stored-hash and duration variants | `test/sigra/auth_test.exs:1441`, `:1469`, `:1506`, `:1940` | Covered |

Fresh focused command: `MIX_ENV=test mix test test/sigra/lockout_test.exs test/sigra/auth_test.exs:1441 test/sigra/auth_test.exs:1469 test/sigra/auth_test.exs:1506 test/sigra/auth_test.exs:1940` — **24 tests, 0 failures**. This focused refresh does not replace or extend the historical full local gate or hosted CI evidence above.

The project-level regression fallback resolved to `true`, which runs no tests and is not evidence. The actual one-shot local regression suite ran as `gsd_run run-with-timeout 600 -- env HEX_HOME=/private/tmp/sigra-phase264-hex MIX_ENV=test mix test` with the authorized sandbox needed by the existing macOS `sandbox-exec` fixtures: **33 doctests, 3 properties, 3,626 tests, 0 failures, 12 skipped; 484.9 seconds**. An initial attempt without the isolated Hex cache hit a `/Users/jon/.hex` ownership error and sandbox restrictions; that attempt was stopped and not counted.

## Validation Audit 2026-11-21

| Metric | Count |
|---|---|
| Gaps found | 0 |
| Resolved | 0 |
| Escalated | 0 |
