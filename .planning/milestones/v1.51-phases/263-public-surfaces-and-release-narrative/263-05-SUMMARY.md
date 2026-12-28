---
phase: 263-public-surfaces-and-release-narrative
plan: "05"
subsystem: docs
tags: [moduledoc, exunit, claims, registry, enumeration]

# Dependency graph
requires:
  - phase: 259
    provides: Example-host enumeration parity evidence and the public-surface registry.
  - phase: 262
    provides: Approved public wording and phase delivery decisions.
provides:
  - Bounded account-discovery wording across the cited Sigra library docstrings.
  - A claim-unit contract that scans the affected published module and function docs.
  - Removal of the prose-only registry blocker and completion of its deferred todo.
affects: [HexDocs, claims-register, public-surface-registry]

# Actuals use chars/4 over the realized task diff, excluding later summary metadata.
actuals:
  tokens: 4793
  tasks: 2
  commits: 2
plan_head_before: 463e1d0c5b73d92605a8bcc54e0940b57768f894
plan_head_after: 3b2adc9cfe51e95b197b5373fd2e36454603ceae

# Tech tracking
tech-stack:
  added: []
  patterns:
    - Extract only public @moduledoc and multiline @doc strings before scanning source documentation.
    - Apply the existing claim-unit scanner and planted controls to public library docstrings.

key-files:
  created: []
  modified:
    - lib/sigra/auth.ex
    - lib/sigra/error.ex
    - lib/sigra/lockout.ex
    - test/sigra/brand/claims_docs_test.exs
    - test/fixtures/brand/public-surfaces.json
    - test/sigra/brand/name_clearance_test.exs
    - .planning/todos/completed/2026-11-13-lib-moduledoc-enumeration-overclaims.md

key-decisions:
  - "Describe only the listed one-request example-host comparison and per-error message mapping; do not imply general account-discovery or timing protection."
  - "Keep ADR 006 as a historical record; teach its path test to resolve this exact pending-todo citation to the completed todo."

requirements-completed: [BPUB-02]

coverage:
  - id: D1
    description: "Affected published library docstrings stay within registered evidence, with runtime definitions and typespecs unchanged."
    requirement: BPUB-02
    verification:
      - kind: unit
        ref: "test/sigra/brand/claims_docs_test.exs — public library docstring claim-unit scan"
        status: pass
      - kind: other
        ref: "Compare lib/sigra/auth.ex, lib/sigra/error.ex and lib/sigra/lockout.ex after removing only @doc/@moduledoc bodies"
        status: pass
    human_judgment: false
  - id: D2
    description: "The prose-only surface entry is removed, the todo is completed, and the registry/claims contracts agree."
    requirement: BPUB-02
    verification:
      - kind: unit
        ref: "test/sigra/brand/name_clearance_test.exs and test/sigra/brand/claims_docs_test.exs"
        status: pass
      - kind: other
        ref: "JSON parity check confirmed only lib-moduledoc-claims was removed; GSD todo complete moved the cited todo"
        status: pass
    human_judgment: false

# Metrics
duration: 10min
completed: 2026-11-17
status: complete
---

# Phase 263 Plan 05: Library Claim Boundaries Summary

**Bounded the published Sigra library claims and removed the completed prose-only registry blocker**

## Performance

- **Duration:** 10 min
- **Started:** 2026-11-17T18:54:17Z
- **Completed:** 2026-11-17T19:04:42Z
- **Tasks:** 2
- **Files modified:** 7

## Accomplishments

- Reworded the affected module and function documentation in `Sigra.Auth`, `Sigra.Error` and `Sigra.Lockout` to describe specific return values and the limited example-host comparison without claiming broad account-discovery or timing protection.
- Extended the claims contract to extract published Elixir docstrings and run the same claim-unit scanner against them, with retired-phrase and planted-claim controls.
- Removed the prose-only `lib-moduledoc-claims` entry from the surface registry and completed its linked todo through the GSD todo command.

## Task Commits

1. **Task 1: Correct library documentation claims without changing runtime code** — `1fbc78b96` (`docs`)
2. **Task 2: Close the moduledoc claim registry row and pending todo** — `3b2adc9cf` (`docs`)

## Files Created/Modified

- `lib/sigra/auth.ex` — scoped the module, registration, magic-link and password-reset documentation.
- `lib/sigra/error.ex` — clarified that messages are selected by error atom and do not establish request parity.
- `lib/sigra/lockout.ex` — documented the different locked-account and missing-user outcomes.
- `test/sigra/brand/claims_docs_test.exs` — added public-doc extraction and claim-unit checks.
- `test/fixtures/brand/public-surfaces.json` — removed the prose-only registry row; other rows stayed byte-for-byte equivalent as parsed JSON objects.
- `test/sigra/brand/name_clearance_test.exs` — asserted the row is closed and resolved ADR 006's historical pending-todo path to the completed file.
- `.planning/todos/completed/2026-11-13-lib-moduledoc-enumeration-overclaims.md` — recorded GSD completion and resolution evidence.

## Decisions Made

- Kept the prose-only row out of the request-surface registry once the published claims were narrowed and covered by a deterministic contract.
- Kept ADR 006 unchanged as a historical decision record; the test resolves only this todo's old pending path to its completed destination.

## Deviations from Plan

### Plan clarifications

1. **Included the cited function-doc passages as well as the three moduledocs.** The linked todo identifies additional published `@doc` overclaims in the same modules, and leaving them would make it inaccurate to remove the registry blocker. Only documentation strings changed; the parent orchestrator confirmed this bounded clarification.
2. **Mapped the historical todo citation in the path assertion.** Completing the todo moves it out of `pending/`; the name-clearance test now resolves that exact ADR 006 citation to `completed/`, leaving ADR 006 unchanged as directed by the orchestrator.

**Impact:** Both clarifications are documentation and contract changes within the same three modules and claim registry. No authentication implementation or public types changed.

## Issues Encountered

- The first focused test run exposed a `Regex.scan/3` argument-order error in the new doc extractor; corrected it before retrying.
- The claim-unit scanner correctly treated the word “indistinguishable” as a claim even in a denial sentence. The wording was changed to state the boundary without that term.
- The final Task 1 claims test passed (59 tests, 0 failures). Task 2's combined name-clearance and claims tests passed (79 tests, 0 failures). Formatting, diff, and source-preservation checks also passed before the focused test runs.

## User Setup Required

None - no external service configuration required.

## Next Phase Readiness

The module-doc claim contract and registry blocker are closed. No runtime changes were made. The remaining Phase 263 plans can continue; STATE.md and ROADMAP.md updates remain with the orchestrator.

---
*Phase: 263-public-surfaces-and-release-narrative*
*Completed: 2026-11-17*

## Self-Check: PASSED

- Task summary path and both task commits are verified in the branch history.
- Runtime/type preservation was checked by stripping only multiline `@doc` and `@moduledoc` bodies and comparing all three library modules to the plan base.
