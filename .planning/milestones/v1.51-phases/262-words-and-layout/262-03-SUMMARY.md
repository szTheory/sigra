---
phase: 262-words-and-layout
plan: "03"
subsystem: testing
tags: [admin-ui, css-contract, playwright, accessibility, catalog]
requires:
  - phase: 262-02
    provides: [approved 4a support copy, support LiveViews, long-content browser backstops]
provides:
  - Contract-level 2 stale-CSS doctor warning
  - Pinned 1.7.1 stylesheet compatibility test
  - Fail-closed 4a gate and committed evidence report
affects: [Phase 262 plans 04-14, support-path verification, generated CSS diagnostics]
actuals:
  tokens: 24701
  tasks: 3
  commits: 4
  plan_head_before: f158e9c46efbc1b59f2befb82c8adcd0bbd692b2
  plan_head_after: 9f5862532878be0e1d9444dbb4dccfc680351eeb
tech-stack:
  added: []
  patterns: [fail-closed shell gate, per-check JSON evidence, pinned CSS fixture, independent Light/Dark normalized diff checks]
key-files:
  created:
    - scripts/ci/phase-262-4a-gate.sh
    - .planning/phases/262-words-and-layout/262-4A-GATE.json
    - test/fixtures/brand/previous-release-sigra_admin.css
  modified:
    - lib/mix/tasks/sigra.doctor.ex
    - priv/templates/sigra.install/admin/sigra_admin.css
    - test/example/priv/static/assets/sigra_admin.css
    - test/sigra/mix/tasks/doctor_task_test.exs
    - test/sigra/install/old_admin_css_compatibility_test.exs
    - test/sigra/brand/vocabulary_docs_test.exs
    - test/sigra/brand/catalog_test.exs
    - guides/reference/admin-glossary.md
key-decisions:
  - "The doctor shell warns on stale, absent, or malformed CSS while preserving the pure doctor result and exit behavior."
  - "Server-rendered catalog HTML is theme-invariant, so separate Light and Dark diffs are paired with theme-state and matching axe evidence."
  - "The prior-release fixture remains pinned; golden reblessing remains owned by Plan 13."
patterns-established:
  - "Later work may proceed only when every named gate check is true in the committed report."
  - "Browser backstops record fixture, exact targeted command, title, and separate result."
requirements-completed: [BOPS-01, BOPS-05, BOPS-06]
coverage:
  - id: D1
    description: "Generated admin CSS diagnostics and previous-release rendering remain compatible."
    requirement: BOPS-06
    verification:
      - kind: unit
        ref: "test/sigra/mix/tasks/doctor_task_test.exs"
        status: pass
      - kind: integration
        ref: "test/sigra/install/old_admin_css_compatibility_test.exs"
        status: pass
    human_judgment: false
  - id: D2
    description: "The 4a support slice is blocked until catalog, copy, contrast, enumeration, compatibility, and browser checks pass."
    requirement: BOPS-01
    verification:
      - kind: automated_ui
        ref: "scripts/ci/phase-262-4a-gate.sh; .planning/phases/262-words-and-layout/262-4A-GATE.json (21/21 checks true)"
        status: pass
    human_judgment: false
  - id: D3
    description: "Locked-state glossary and source anchors match current truthful support copy."
    requirement: BOPS-05
    verification:
      - kind: unit
        ref: "test/sigra/brand/vocabulary_docs_test.exs; test/sigra/brand/catalog_test.exs"
        status: pass
    human_judgment: false
duration: 55m
completed: 2026-11-17
status: complete
commits: 4
plan_head_before: f158e9c46efbc1b59f2befb82c8adcd0bbd692b2
plan_head_after: 9f5862532878be0e1d9444dbb4dccfc680351eeb
---

# Phase 262 Plan 03: Previous-Release CSS Compatibility and the 4a Gate Summary

**Fail-closed 4a evidence covers stale CSS diagnostics, pinned 1.7.1 compatibility, support catalog changes, and Light/Dark browser checks.**

## Performance

- **Duration:** 55 minutes, measured from the first Plan 03 task commit
- **Started:** 2026-11-17T02:00:47Z
- **Completed:** 2026-11-17T02:55:58Z
- **Tasks:** 3
- **Files modified:** 11 task files

## Accomplishments

- Added contract level 2 and a nonfatal mix sigra.doctor warning for missing, malformed, or stale generated CSS without changing the doctor result map or exit verdict.
- Pinned published 1.7.1 CSS and verified status/session markup remains visible, non-overlapping, and keyboard reachable.
- Added a fail-closed gate; its report has all 21 checks true, including both Plan 262-02 browser backstops, two normalized catalog diffs, contrast, enumeration, glossary, CSS compatibility, and Light/Dark axe checks.
- Updated locked-state guide anchors and catalog expectations to the truthful “Locked — review active sessions with Manage sessions.” copy.

## Task Commits

1. **Task 1: Warn when generated admin CSS is stale** — dd45a83dd (feat)
2. **Task 2: Verify support markup with previous-release CSS** — eedc231e3 (test)
3. **Task 3: Enforce the 4a hard gate** — d0b1aa13c (feat)

**Planning document amendment:** 9f5862532 (docs)

## Files Created/Modified

- scripts/ci/phase-262-4a-gate.sh — fail-closed runner and individual evidence.
- .planning/phases/262-words-and-layout/262-4A-GATE.json — 21/21 checks, theme comparisons, and backstops.
- test/fixtures/brand/previous-release-sigra_admin.css — pinned 1.7.1 fixture; provenance and checksum are in the compatibility test.
- lib/mix/tasks/sigra.doctor.ex, priv/templates/sigra.install/admin/sigra_admin.css, and test/example/priv/static/assets/sigra_admin.css — diagnostic and matching contract stamps.
- test/sigra/mix/tasks/doctor_task_test.exs and test/sigra/install/old_admin_css_compatibility_test.exs — warning and compatibility coverage.
- guides/reference/admin-glossary.md, test/sigra/brand/vocabulary_docs_test.exs, and test/sigra/brand/catalog_test.exs — current copy and verified anchors.

## Verification

- Doctor tests and the amended asset-parity locations passed; the template stamp is exactly /* sigra-admin-css: 2 */.
- Prior-release compatibility and component tests passed.
- Catalog, copy-contract, admin-glossary, and vocabulary-doc tests passed: 169 tests, 0 failures.
- End-to-end bash scripts/ci/phase-262-4a-gate.sh passed; the report is 21/21 true, including two backstops and separate Light/Dark catalog comparisons paired with browser theme-state and axe checks.

## Decisions Made

- The normalized catalog is server-rendered and theme-invariant. Separate Light and Dark diff commands require all seven changed library support snapshots, then pair each result with theme-state and matching rendered-page axe checks.
- The example mirror is unchanged and outside Plan 03; its focused LiveView and enumeration tests run separately.
- The gate is the prerequisite for later slices. This executor stopped at Plan 03 as directed.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] Refreshed stale copy anchors**
- **Found during:** Task 3
- **Issue:** Guide, vocabulary, and catalog assertions still cited the removed “unlock below” wording.
- **Fix:** Updated the guide explanation/source lines, vocabulary anchor, and two catalog assertions.
- **Files modified:** guides/reference/admin-glossary.md, test/sigra/brand/vocabulary_docs_test.exs, test/sigra/brand/catalog_test.exs
- **Verification:** Focused 169-test run and full 4a gate passed.
- **Committed in:** d0b1aa13c

**2. [Rule 1 - Bug] Fixed Light/Dark axe command directory isolation**
- **Found during:** Task 3
- **Issue:** The first browser command changed the shell directory before the second cd.
- **Fix:** Ran the two commands in separate subshells and preserved their exact commands in JSON.
- **Files modified:** scripts/ci/phase-262-4a-gate.sh
- **Verification:** Both focused axe checks and the full 4a gate passed.
- **Committed in:** d0b1aa13c

**Total deviations:** 2 auto-fixed issues. Both fixes were needed to produce truthful, repeatable gate evidence.

## Issues Encountered

- Chromium initially hit a macOS sandbox bootstrap permission error. The authorized compatibility and browser runs passed under escalation.
- The full mix ci suite remains deferred to Plan 13 per the execution constraint because it includes a stale golden mismatch and two unchanged Phase 235 sandbox-only tests; no claim is made that it is green.

## User Setup Required

None - no external service configuration required.

## Next Phase Readiness

- The 4a hard gate is green and committed for use as the Plan 04 precondition.
- No Plan 04 or later work started here.
- Golden reblessing remains reserved for Plan 13.

## Self-Check

PASSED — summary file exists; all four task/planning commits are ancestors of HEAD; the 4a report is passed with all 21 checks true and both browser backstops true.

---
*Phase: 262-words-and-layout*
*Completed: 2026-11-17*
