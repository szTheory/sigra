---
phase: 262-words-and-layout
plan: 01
subsystem: ui
tags: [admin-ui, phoenix-liveview, status-mark, css, exunit]
requires: []
provides:
  - Text-bearing status marks derived from the existing persisted user fields.
  - Desktop and mobile Users list status rendering with synchronized shipped/example CSS.
  - Unit and catalog coverage for precedence, visible wording, and the catalog-only Suspended specimen.
affects: [admin-users, admin-components, brand-catalog]
actuals:
  tokens: 3331.25
  tasks: 2
  commits: 5
plan_head_before: 42e87fe65ed38a021fca2c76abff6e00fb8213bb
plan_head_after: 682640df52438464bf9f375f180a3abe243b5f38
tech-stack:
  added: []
  patterns:
    - Pure status derivation from existing fields using safe optional-field access.
    - Visible status text paired with geometric marks inside the existing sg-* design system.
key-files:
  created: []
  modified:
    - lib/sigra/admin/components.ex
    - lib/sigra/admin/live/users_index_live.ex
    - priv/templates/sigra.install/admin/sigra_admin.css
    - test/example/priv/static/assets/sigra_admin.css
    - test/example/test/example_web/live/admin_user_index_live_test.exs
    - test/sigra/admin/components_test.exs
    - test/sigra/brand/catalog_test.exs
    - test/fixtures/brand/copy-inventory/library.tsv
key-decisions:
  - Scheduled deletion requires both deleted_at and scheduled_deletion_at; precedence is Deleting, Locked, Unconfirmed, Active.
  - The internal Deleting state renders as “Deletion scheduled”; Suspended is rendered only by an explicit pure catalog specimen.
patterns-established:
  - Runtime user status is derived without new schema fields, queries, routes, or auth behavior.
  - Status words remain visible when CSS classes are removed, and status geometry uses existing spacing tokens.
requirements-completed: [BOPS-01, BOPS-02]
coverage:
  - id: D1
    description: Users results show one text-bearing status mark derived from the persisted status fields.
    requirement: BOPS-02
    verification:
      - kind: integration
        ref: test/example/test/example_web/live/admin_user_index_live_test.exs#status marks reflect the persisted user state in desktop and mobile results
        status: pass
    human_judgment: false
  - id: D2
    description: Status precedence, visible wording, optional schedule-field fallback, and catalog-only Suspended output are covered.
    requirement: BOPS-02
    verification:
      - kind: unit
        ref: test/sigra/admin/components_test.exs#derives one status from persisted fields in the documented precedence
        status: pass
      - kind: unit
        ref: test/sigra/brand/catalog_test.exs#Suspended renders as a pure specimen and stays out of runtime page output
        status: pass
    human_judgment: false
commits: 5
duration: 20min
completed: 2026-11-16
status: complete
---

# Phase 262 Plan 01: Words and Layout Summary

**The Users list now shows one accessible status mark per user, using persisted-field precedence, approved wording, and the existing brand tokens.**

## Performance

- Duration: approximately 20 minutes; exact task start time was not recorded.
- Completed: 2026-11-16.
- Tasks: 2.
- Plan files modified: 8.

## Accomplishments

- Added status_mark/1 and pure precedence derivation for Deleting, Locked, Unconfirmed, and Active.
- Rendered the mark in the shared user-status cluster used by both desktop and mobile result layouts; kept the existing sg-status-pill facts.
- Added tokenized status-mark CSS to the shipped and example stylesheets and verified byte identity.
- Added route, component, and catalog-only specimen coverage. Suspended is not returned by runtime status derivation or present in runtime page output.

## Task Commits

1. Task 1 RED: 2927bae36 — failing Users route test for desktop/mobile status marks.
2. Task 1 GREEN: 5ca63caed — persisted status mark, list integration, and stylesheet parity.
3. Task 2: b167d49e5 — component precedence and catalog-only specimen tests.
4. CI follow-up: 682640df5 — restored source anchors and regenerated the library inventory.

The plan commit ledger now measures five commits from 42e87fe65ed38a021fca2c76abff6e00fb8213bb through 682640df52438464bf9f375f180a3abe243b5f38, including the summary and CI correction commits.

## Files Created/Modified

- lib/sigra/admin/components.ex — status mark component, labels, and safe status derivation.
- lib/sigra/admin/live/users_index_live.ex — status mark in the shared result cluster; pending-deletion pill now requires both persisted timestamps.
- priv/templates/sigra.install/admin/sigra_admin.css and test/example/priv/static/assets/sigra_admin.css — matching rules using existing status and spacing tokens.
- test/example/test/example_web/live/admin_user_index_live_test.exs — real Users route assertions across desktop and mobile result containers.
- test/sigra/admin/components_test.exs — precedence, optional-field fallback, and visible text independent of classes.
- test/sigra/brand/catalog_test.exs — explicit Suspended pure-render specimen and runtime-output exclusion.
- test/fixtures/brand/copy-inventory/library.tsv — five status-label rows from the regenerated library lane.

## TDD Record

- RED, Task 1: The route test “status marks reflect the persisted user state in desktop and mobile results” ran through ExUnit TAP. Six tests were discovered; the target failed at the planned marks assertion with actual output [] and expected Active, Deletion scheduled, Locked, and Unconfirmed marks. The other five tests passed. The classifier returned RED_EVIDENCE_OK. semanticAssessment: valid RED; the named route test executed and failed on the planned missing-status-rendering assertion, without a compile or fixture failure.
- GREEN, Task 1: Implemented the component and shared list integration; the focused route suite then passed.
- Task 2 adds only tests for behavior already implemented and green in Task 1. The tests passed on their first run, so no artificial failing test or extra implementation change was introduced. The Task 1 RED transcript and classifier record were temporary and were removed after validation; this summary retains the target, expected and actual results, and semantic assessment.

## Decisions Made

- A scheduled deletion requires both deleted_at and scheduled_deletion_at, matching the existing lifecycle predicate. Optional schedule fields are read safely; absence does not claim “Deletion scheduled.”
- Visible pending-deletion copy remains exactly “Deletion scheduled.” The status word remains text even if styling is removed.
- Suspended is supported only as an explicit catalog specimen; status derivation does not emit it.

## Deviations from Plan

### Auto-fixed issue

**1. [Rule 3 - CSS conformance] Reused the existing spacing tokens for mark dimensions.**
- Found during: Task 1 verification.
- Issue: CSS conformance rejected raw 20px and 24px dimensions in token-eligible contexts.
- Fix: Replaced those dimensions with --sg-space-5 and --sg-space-6 in both stylesheet copies.
- Files modified: priv/templates/sigra.install/admin/sigra_admin.css; test/example/priv/static/assets/sigra_admin.css.
- Verification: admin CSS conformance passed and cmp confirmed byte identity.
- Committed in: 5ca63caed.

### TDD sequencing

Task 2’s requested behavior already existed after Task 1’s GREEN commit, so its tests were added as a test-only coverage commit. A separate RED cycle would have been unexpected-green rather than a valid failing assertion.

## CI Follow-up

- Phase-wide CI exposed two VocabularyDocs source-anchor failures: Review accounts moved from line 532 to 645 after the component insertion. Moving the component and derivation block to the end of components.ex restored the anchor to line 532 while keeping the module component overview on the same number of lines.
- Regenerated the library inventory with the documented SIGRA_BRAND_COPY=regen test command. The reviewed TSV diff contains exactly five additions: Active, Unconfirmed, Locked, Deletion scheduled, and Suspended.
- The CSS golden fixture mismatch is intentionally deferred to Plan 262-13, which owns the single approved rebless. The golden fixture and both Phase 235 sandbox tests were left untouched.
- Corrective commit: 682640df5.

## Verification

- Example Users LiveView test: 6 tests, 0 failures.
- Vocabulary-docs and copy-inventory tests: 51 tests, 0 failures; regeneration run: 25 tests, 0 failures.
- Component and catalog tests: 103 tests, 0 failures.
- Admin CSS conformance: passed.
- Shipped/example stylesheet cmp: byte-identical.
- git diff --check: passed.

The example test command emitted the existing unrelated warning that ExampleWeb.Router has no /dev/mailbox route; all tests passed.

## User Setup Required

None.

## Next Phase Readiness

Plan 262-01 is complete and ready for its dependent plan. No shared roadmap or state artifacts were changed.

---
*Phase: 262-words-and-layout*
*Completed: 2026-11-16*

## Self-Check: PASSED

- Summary file exists and the five measured ledger commits are ancestors of HEAD.
- Added-line scan found no stub content; the only placeholder match is documentation for the existing empty_state component.
- Focused test and CSS verification results were confirmed before summary creation.
