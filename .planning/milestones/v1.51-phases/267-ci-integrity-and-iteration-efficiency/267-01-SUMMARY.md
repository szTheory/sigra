---
phase: 267-ci-integrity-and-iteration-efficiency
plan: "01"
subsystem: testing
tags: [mix, exunit, github-actions, ci-integrity]
requires: []
provides:
  - Pinned Phoenix archive discovery with explicit local skip and required-CI failure behavior
  - Required archive discovery on the library contributor CI gate
affects: [phase-267-plan-04, upgrade-tests, library-ci]
actuals:
  tokens: 2421
  tasks: 2
  commits: 2
  plan_head_before: eea2832344510d398023a6fb8c1104ae68746143
  plan_head_after: dd1733968633d53f4a064b216e1bf8f56c00e524
tech-stack:
  added: []
  patterns: [pure-test-policy-with-shell-adapter, workflow-owner-contract-test]
key-files:
  created:
    - test/support/phx_new_archive.ex
    - test/sigra/ci/phx_new_archive_test.exs
    - test/sigra/planning/phase_267_ci_integrity_contract_test.exs
  modified:
    - test/test_helper.exs
    - .github/workflows/ci.yml
decisions:
  - "Match the exact phx_new 1.8.8 archive; preserve the command diagnostic on failures."
  - "Skip only upgrade-tag tests for local archive absence, and fail before ExUnit starts when the required CI flag is set."
metrics:
  duration: 6min
  completed: 2026-11-20
status: complete
requirements-completed: []
coverage:
  - id: D1
    description: "Supported archive discovery distinguishes the exact pinned archive, local absence, required absence, and command failure."
    verification:
      - kind: unit
        ref: test/sigra/ci/phx_new_archive_test.exs
        status: pass
    human_judgment: false
  - id: D2
    description: "The library CI owner installs phx_new before the required gate, and existing upgrade behavior assertions remain protected."
    verification:
      - kind: unit
        ref: test/sigra/planning/phase_267_ci_integrity_contract_test.exs
        status: pass
    human_judgment: false
---

# Phase 267 Plan 01: Upgrade Archive Gate Summary

**Upgrade tests now discover the exact Phoenix archive through a supported Mix task and cannot be silently excluded in the required library CI lane.**

## Performance

- **Duration:** 6 min
- **Started:** 2026-11-20T19:51:19Z
- **Completed:** 2026-11-20T19:56:48Z
- **Tasks:** 2
- **Files modified:** 5

## Accomplishments

- Replaced the nonexistent `mix archive.list` probe with `mix archive` and a deterministic policy that matches only `phx_new-1.8.8`.
- Local archive absence prints an explicit reason and excludes only `:upgrade`; required mode raises before `ExUnit.start/0` and includes command diagnostics.
- Set `SIGRA_CI_REQUIRED: "1"` on the library shard's existing contributor gate and added contracts for gate ownership, ordering, and preserved upgrade assertions.

## Task Commits

1. **Task 1: Drive archive discovery through local skip and required failure** - `1fddd61c8` (fix)
2. **Task 2: Fail the sole required library owner when discovery cannot prove the archive** - `dd1733968` (test)

## Files Created/Modified

- `test/support/phx_new_archive.ex` - Supported archive command adapter and pure resolution policy.
- `test/test_helper.exs` - Applies archive policy before ExUnit startup.
- `test/sigra/ci/phx_new_archive_test.exs` - Positive, local-skip, exact-version, and required-failure controls.
- `test/sigra/planning/phase_267_ci_integrity_contract_test.exs` - Pins CI owner/order and upgrade behavior markers.
- `.github/workflows/ci.yml` - Requires archive discovery on the existing library gate.

## Decisions Made

- Exact archive version matching prevents a different `phx_new` version from enabling upgrade tests.
- Local developer convenience remains, while required CI mode fails closed before test selection can omit the upgrade lane.

## Deviations from Plan

None - plan executed as written.

## Verification

- Cheap preflight: `mix help archive` succeeds; `mix help archive.list` fails as expected; `mix archive` lists `phx_new-1.8.8`.
- `MIX_ENV=test mix format --check-formatted` passed for all four changed Elixir files.
- `MIX_ENV=test mix test test/sigra/ci/phx_new_archive_test.exs` passed: 5 tests.
- `MIX_ENV=test mix test test/sigra/planning/phase_267_ci_integrity_contract_test.exs` passed: 4 tests.
- `git diff --check` passed. The full `mix ci` gate is deferred to Plan 04 as requested.

## Issues Encountered

The initial contract run correctly failed because the workflow had not yet set the required flag. Adding the flag to the named library gate made the positive contract pass. The deliberately red archive-policy test run also confirmed the controls fail before implementation.

## Next Phase Readiness

Plan 01 is complete. Plan 04 should run the required full gates and exercise the upgrade-tag tests with required mode enabled.

---
*Phase: 267-ci-integrity-and-iteration-efficiency*
*Completed: 2026-11-20*

## Self-Check: PASSED

- Summary file exists in the planning checkout.
- Both task commits (`1fddd61c8`, `dd1733968`) exist in the source checkout history.
