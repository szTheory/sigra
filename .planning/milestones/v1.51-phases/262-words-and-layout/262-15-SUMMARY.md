---
phase: 262-words-and-layout
plan: "15"
subsystem: admin-auth
tags: [lockout, users-admin, fixed-time, authorization-scope]
requires:
  - phase: 262
    provides: scoped user support views and lockout status vocabulary
provides:
  - One canonical lockout predicate and captured request time for user support status
  - Active-lock counts, filters, and status across list, detail, and sessions
affects: [phase-262-verification, phase-263-public-surfaces]
actuals:
  tokens: 8230
  tasks: 3
  commits: 1
  plan_head_before: 84b6ee781c863a51fef3b4796bcb950da616f774
  plan_head_after: ace99fa4f6c0ad116562f0a9b1f67d0be140b127
tech-stack:
  added: []
  patterns:
    - Inject one UTC instant into lockout checks and all operator-facing status consumers.
    - Keep active-lock SQL predicates conjunctive with the existing authorization scope.
key-files:
  created:
    - test/sigra/admin/users_detail_test.exs
  modified:
    - lib/sigra/lockout.ex
    - lib/sigra/admin/components.ex
    - lib/sigra/admin/users/query.ex
    - lib/sigra/admin/users/detail.ex
    - lib/sigra/admin/live/users_index_live.ex
    - lib/sigra/admin/live/user_show_live.ex
    - lib/sigra/admin/live/user_sessions_live.ex
    - test/sigra/lockout_test.exs
    - test/sigra/admin/components_test.exs
    - test/sigra/admin/users_query_test.exs
key-decisions:
  - "Use Sigra.Lockout as the canonical active-lock predicate; keep its exact expiry boundary unchanged and expose a deterministic :now option for tests and page renders."
  - "Capture one instant per LiveView parameter load so row status, pills, filters, counts, detail, and sessions cannot disagree at a boundary."
patterns-established:
  - "Time-aware admin lock filters derive from threshold, duration, failed-attempt count, and locked_at, inside the already-scoped query."
requirements-completed: [BOPS-01, BOPS-02]
coverage:
  - id: D1
    description: "User status uses the canonical lockout policy and preserves deletion precedence."
    requirement: BOPS-02
    verification:
      - kind: unit
        ref: test/sigra/lockout_test.exs#uses an injected instant and preserves the exact expiry boundary
        status: pass
      - kind: unit
        ref: test/sigra/admin/components_test.exs#derives locked status from the canonical lockout window
        status: pass
    human_judgment: false
  - id: D2
    description: "Scoped counts and locked/needs-review filters exclude expired locks."
    requirement: BOPS-01
    verification:
      - kind: integration
        ref: test/sigra/admin/users_query_test.exs#expired lockouts are excluded from active counts and filters without escaping scope
        status: pass
    human_judgment: false
  - id: D3
    description: "User detail loading distinguishes active from expired lockouts at one fixed instant."
    requirement: BOPS-01
    verification:
      - kind: integration
        ref: test/sigra/admin/users_detail_test.exs#detail lock status uses the configured canonical expiry at one instant
        status: pass
    human_judgment: false
duration: unmeasured
completed: 2026-11-21
status: complete
---

# Phase 262 Plan 15: Truthful Active-Lock Status Summary

**Expired lockouts no longer appear active across the operator support views.**

## Performance

- **Duration:** Not measured after the worktree handoff.
- **Tasks:** 3 complete.
- **Files modified:** 11 implementation and test files.

## Accomplishments

- Added a deterministic UTC `:now` option to canonical lockout checks while preserving the authentication expiry boundary.
- Aligned the Users list status, secondary lock pill, summary count, locked filters, and needs-review filter with configured threshold and duration.
- Applied the same captured instant to user detail and sessions, and added fixed-time database-backed coverage across global and organization scopes.

## Task Commits

1. **Tasks 1–3: Align active-lock status across support views** — `ace99fa4f` (`fix(262-15)`).

**Plan metadata:** `84b6ee781` (`docs(262): plan truthful active-lock state closure`).

## Test Evidence

- `mix format --check-formatted` passed for all changed Elixir source and test files.
- `git diff --check` passed.
- `MIX_ENV=test mix compile --warnings-as-errors` passed.
- Focused tests passed: 71 tests, 0 failures across lockout, admin component, user query, and user detail test files.
- The first RED runs failed on the missing deterministic-clock and options seams as expected; the final focused run passed.

## Decisions Made

- Kept `Sigra.Lockout` as the single source of truth rather than creating an admin-only expiry rule.
- Used one captured timestamp per page load to avoid contradictory status, filter, and count results near expiry.

## Deviations from Plan

None. The planned `users_detail_test.exs` did not exist, so it was created to provide the specified fixed-time loader regression.

## Issues Encountered

- The first formatter preflight identified formatting in the new query test; the file was formatted and the preflight then passed.
- The detail regression test path was absent and was added as part of the planned work.

## Self-Check: PASSED

- The plan summary exists at the expected phase path.
- Implementation commit `ace99fa4f` is present in the current branch history.
- All three planned tasks have focused passing test evidence above.

## Next Phase Readiness

The implementation and focused evidence are ready for a fresh Phase 262 verification pass. Phase state must advance only if that verifier passes.
