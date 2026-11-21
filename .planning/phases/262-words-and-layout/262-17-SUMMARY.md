---
phase: 262-words-and-layout
plan: 17
subsystem: testing
tags: [exunit, phoenix-live-view, lockout, deterministic-catalog]

# Dependency graph
requires:
  - phase: 262-16
    provides: Fixed catalog lockout options and deterministic sessions coverage.
provides:
  - Policy-valid locked personas in user-detail and users-index catalog renders.
  - Regression coverage for the canonical locked status mark in both renders.
affects: [phase-262-verification, brand-catalog]

# Actuals (#2632)
actuals:
  tokens: 924
  tasks: 2
  commits: 4
plan_head_before: 19b13b6939d1609f11c4ced9fca393f63974b255
plan_head_after: 8ade63385bf05f4aa5fb6205d92334f7214972ae

# Tech tracking
tech-stack:
  added: []
  patterns: [Policy-valid locked personas use explicit threshold attempts and an in-window pinned timestamp]

key-files:
  created: []
  modified:
    - test/support/brand/catalog.ex
    - test/sigra/brand/catalog_test.exs

key-decisions:
  - "Keep the shared policy clock fixed and move the locked fixture timestamp inside its 900-second window."
  - "Assert the Locked label inside the canonical data-status mark so nearby warning copy cannot mask a regression."

patterns-established:
  - "Locked catalog personas provide at least the configured failed-login threshold and an unexpired lockout timestamp."

requirements-completed: [BOPS-01, BOPS-02, BOPS-07]
coverage:
  - id: D1
    description: User detail and user list render the canonical Locked mark for policy-valid locked personas.
    requirement: BOPS-02
    verification:
      - kind: unit
        ref: "test/sigra/brand/catalog_test.exs: locked user detail and list render the canonical status mark deterministically"
        status: pass
      - kind: unit
        ref: "HEX_HOME=/private/tmp/sigra-phase262-hex-home MIX_ENV=test mix test test/sigra/brand"
        status: pass
    human_judgment: false

# Metrics
duration: 14min
completed: 2026-11-21
status: complete
---

# Phase 262 Plan 17: Truthful Locked Catalog Personas

**Aligned locked catalog personas with the canonical lockout predicate and asserted the Locked status mark through both public render paths.**

## Performance

- **Duration:** 14 min
- **Started:** 2026-11-21T12:27:00Z (approximate)
- **Completed:** 2026-11-21T12:41:08Z
- **Tasks:** 2
- **Files modified:** 2

## Accomplishments

- Set the locked persona timestamp ten minutes before the pinned lockout instant and supplied five failed attempts to the list and detail fixtures.
- Added a status-mark-specific regression that checks the `Locked` label inside `data-status="locked"` for user detail and user list, with repeat-render determinism.
- Confirmed the focused catalog suite passes (69 tests) and the full brand suite passes (792 tests).

## Task Commits

1. **Task 1: Prove and repair the canonical Locked status path** - `0669dec00` (fix)
2. **Task 1 review refinement: Bind status marks to the locked persona** - `98a4f5d22` (test)
3. **Task 2: Close the full brand regression** - verification-only; no additional file changes.

**Review metadata:** `8ade63385` records the clean final review and reconciled disposition.

## Files Created/Modified

- `test/support/brand/catalog.ex` - Supplies threshold-satisfying attempts and an active fixed-time lockout window to both locked personas.
- `test/sigra/brand/catalog_test.exs` - Verifies the canonical Locked mark for list and detail renders.

## Decisions Made

- Kept `@lockout_now` at `2026-05-15T12:00:00Z` and set the locked timestamp to `2026-05-15T11:50:00Z`.
- Asserted the canonical status mark and label together so unrelated Locked copy cannot satisfy the regression check.

## Deviations from Plan

None - plan executed as written.

## Issues Encountered

- The expected RED run showed the locked detail persona rendered `data-status="active"`; after fixing both policy inputs, the focused and full brand suites passed.
- The first review pass found the list assertion could match another row. The test now isolates the locked persona's desktop row and mobile card; the final code review is clean.
- The pre-existing unstaged organization assertions in the catalog test file were preserved and excluded from the implementation commit.
- Production status/lockout files and package manifests/lockfiles remained unchanged.

## User Setup Required

None - no external service configuration required.

## Next Phase Readiness

Plan 262-17 closes the contradictory locked-status catalog evidence. Refresh Phase 262 review and verification from this source fingerprint before marking the phase complete.

## Self-Check: PASSED

- Task commit `0669dec00` exists on the active branch.
- Test-refinement commit `98a4f5d22` and final review commit `8ade63385` exist on the active branch.
- The focused catalog suite passed (69 tests, 0 failures).
- The full brand suite passed (792 tests, 0 failures).
- Production lockout/status files and package paths have no plan-attributable diff.

---
*Phase: 262-words-and-layout*
*Completed: 2026-11-21*
