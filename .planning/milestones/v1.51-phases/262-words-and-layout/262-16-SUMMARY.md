---
phase: 262-words-and-layout
plan: 16
subsystem: testing
tags: [exunit, phoenix-live-view, deterministic-catalog]

# Dependency graph
requires:
  - phase: 262-15
    provides: Canonical lockout policy inputs used by admin status rendering.
provides:
  - Deterministic lockout options in shared user-detail and users-index catalog fixtures.
  - Direct status and repeat-render assertions for populated and empty user sessions.
affects: [phase-263-verification, brand-catalog]

# Actuals (#2632)
actuals:
  tokens: 587
  tasks: 2
  commits: 3
plan_head_before: f0ee2277c31b709479e4490fd7d75816d3de254b
plan_head_after: efaeb681a0cf1e7dd0d8a47d8ab2e817c556c311

# Tech tracking
tech-stack:
  added: []
  patterns: [Pinned canonical lockout options in deterministic admin catalog fixtures]

key-files:
  created: []
  modified:
    - test/support/brand/catalog.ex
    - test/sigra/brand/catalog_test.exs

key-decisions:
  - "Use the canonical threshold and duration with one fixed UTC instant in catalog fixtures."
  - "Supply the same policy options to users-index fixtures because that production renderer also consumes the new assign."

patterns-established:
  - "Catalog fixtures pass explicit lockout options so status rendering never depends on wall-clock defaults."

requirements-completed: [BOPS-01, BOPS-02, BOPS-07]
coverage:
  - id: D1
    description: Both user sessions catalog states render their truthful statuses deterministically.
    requirement: BOPS-07
    verification:
      - kind: unit
        ref: "test/sigra/brand/catalog_test.exs: populated and empty user sessions show their status deterministically"
        status: pass
      - kind: unit
        ref: "HEX_HOME=/private/tmp/sigra-phase262-hex-home MIX_ENV=test mix test test/sigra/brand"
        status: pass
    human_judgment: false

# Metrics
duration: 17min
completed: 2026-11-21
status: complete
---

# Phase 262 Plan 16: Catalog Lockout Fixture Summary

**Restored deterministic catalog rendering by pinning the canonical lockout policy in shared user-detail and users-index fixtures.**

## Performance

- **Duration:** 17 min
- **Started:** 2026-11-21T12:00:00Z (approximate)
- **Completed:** 2026-11-21T12:17:25Z
- **Tasks:** 2
- **Files modified:** 2

## Accomplishments

- Added a fixed UTC lockout instant and the canonical threshold/duration to shared catalog fixture assigns.
- Added direct populated and empty sessions assertions for Active and Unconfirmed status, state markers, non-empty output, and byte determinism.
- Restored the complete brand suite to green: 791 tests, 0 failures.

## Task Commits

1. **Task 1: Restore catalog lockout assigns** - `2b06af3f4` (fix)
2. **Task 2: Assert both sessions states** - `efaeb681a` (test)

**Plan metadata:** State and roadmap recorded in `b39d0c205`.

## Files Created/Modified

- `test/support/brand/catalog.ex` - Pins policy options in detail and users-index fixtures.
- `test/sigra/brand/catalog_test.exs` - Checks both session states and determinism.

## Decisions Made

- The lockout instant is fixed at `2026-05-15T12:00:00Z`; threshold and duration remain the production defaults of 5 attempts and 900 seconds.
- Users-index fixture assigns receive the same options because the full suite exposed that renderer's required root assign as well.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 2 - Missing fixture contract] Added lockout options to the users-index fixture helper.**
- **Found during:** Task 1 focused GREEN verification
- **Issue:** After fixing `detail.lockout_options`, 13 focused tests still failed because `UsersIndexLive` also reads a required `lockout_options` assign from its root fixture assigns.
- **Fix:** Added the same pinned canonical options to `users_index_assigns/3`.
- **Files modified:** `test/support/brand/catalog.ex`
- **Verification:** Focused catalog file passed 68 tests; complete brand suite passed 791 tests.
- **Committed in:** `2b06af3f4`

**Total deviations:** 1 auto-fixed (Rule 2)
**Impact on plan:** Required to restore the complete catalog fixture contract; scope remains limited to the two planned test files.

## Issues Encountered

- The initial RED run failed as expected on missing `:lockout_options` (16 failures after adding the new regression test). The first detail-fixture fix revealed the separate UsersIndex root-assign gap, which was fixed before continuing.
- Existing unrelated organization assertions in the test file were preserved and left unstaged.
- Production lockout/detail/LiveView source and root/example package and lock files remained unchanged.

## User Setup Required

None - no external service configuration required.

## Next Phase Readiness

The Phase 262 catalog regression is closed locally. Refresh Phase 262 verification, then check whether Phase 263 verification evidence is stale against the updated fixture fingerprint.

## Self-Check: PASSED

- Both task commits are present on the active branch.
- The focused catalog file passed (68 tests, 0 failures).
- The full brand suite passed (791 tests, 0 failures).
- Protected production and package paths have no diff.

---
*Phase: 262-words-and-layout*
*Completed: 2026-11-21*
