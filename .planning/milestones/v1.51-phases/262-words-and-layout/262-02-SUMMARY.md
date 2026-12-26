---
phase: 262-words-and-layout
plan: "02"
subsystem: admin-support-ui
tags: [phoenix-liveview, UTC, sessions, accessibility, Playwright, CSS-grid]
requires:
  - phase: 262-words-and-layout
    provides: Status mark and support-path conventions from plan 262-01
provides:
  - Shared UTC activity timestamp formatting with explicit zone text
  - Status-aware user detail and session pages with truthful revoke confirmations
  - Reviewed support-copy inventory reflecting the copy changes
  - Overflow-safe narrow-screen key-value layout and deterministic browser coverage
affects: [262-03, admin support pages, installed admin stylesheet]
actuals:
  tokens: 6836.75
  tasks: 3
  commits: 8
commits: 8
plan_head_before: 8cac7509ee26c57614d7dabeffd95e3d84869e68
plan_head_after: 61ce6f970eaac2f4006d0d085de984839a8548b6
tech-stack:
  added: []
  patterns:
    - Convert instants to Etc/UTC at display time and render the zone on the same line.
    - Keep one-column key-value grids shrinkable with a zero-minimum track.
key-files:
  created: []
  modified:
    - .planning/phases/262-words-and-layout/262-02-PLAN.md
    - lib/sigra/admin/components.ex
    - lib/sigra/admin/live/user_show_live.ex
    - lib/sigra/admin/live/user_sessions_live.ex
    - priv/templates/sigra.install/admin/sigra_admin.css
    - test/example/priv/static/assets/sigra_admin.css
    - test/fixtures/brand/copy-inventory/library.tsv
    - test/sigra/admin/components_test.exs
    - test/example/test/example_web/live/admin_user_show_live_test.exs
    - test/example/test/example_web/live/admin_user_sessions_live_test.exs
    - test/example/priv/playwright/tests/admin-modal-interaction.spec.ts
    - test/example/priv/playwright/tests/admin-user-operations.spec.ts
key-decisions:
  - Convert timestamps to UTC at render time; retain the existing unavailable-value fallback.
  - Keep the literal-copy inventory static and reviewed; regenerate it only after the exact source copy changes are confirmed.
  - Revoke copy names the affected person and immediate consequence while preserving the existing event and authorization path.
  - The mobile key-value grid uses a shrinkable single column; mirror the shipped stylesheet into the example app and defer the install golden rebless to plan 262-13.
patterns-established:
  - Display activity timestamps as a UTC clock value followed by the UTC zone on the same line.
  - Assert long-content containment against the rendered row or card bounds, with keyboard navigation coverage at 320 CSS pixels.
requirements-completed: [BOPS-01, BOPS-03, BOPS-04, BOPS-05]
coverage:
  - id: D1
    description: Shared activity timestamps normalize equivalent instants to the same explicit UTC value and keep the missing-time fallback.
    verification:
      - kind: unit
        ref: HEX_HOME=/private/tmp/sigra-phase262-hex-home MIX_ENV=test mix test test/sigra/admin/components_test.exs
        status: pass
    human_judgment: false
  - id: D2
    description: User detail and session surfaces show consistent status and activity timestamps while preserving their existing scope and return paths.
    verification:
      - kind: integration
        ref: Focused example LiveView checks for admin_user_index_live_test.exs, admin_user_show_live_test.exs, and admin_user_sessions_live_test.exs
        status: pass
    human_judgment: false
  - id: D3
    description: Session confirmation dialogs identify the user, immediate effect, Cancel action, and action-specific confirmation label.
    verification:
      - kind: integration
        ref: Focused session LiveView assertions in admin_user_sessions_live_test.exs
        status: pass
      - kind: automated_ui
        ref: Playwright tests/admin-modal-interaction.spec.ts on Chromium
        status: pass
    human_judgment: false
  - id: D4
    description: Long identity, organization, and status content stays within desktop rows and 320-pixel cards, with keyboard access to user detail.
    verification:
      - kind: automated_ui
        ref: Playwright tests/admin-user-operations.spec.ts with grep 4a support long-content overflow or 4a support 320px/200% reflow
        status: pass
      - kind: integration
        ref: Focused stylesheet parity tests for installer-template and example CSS copies
        status: pass
    human_judgment: false
  - id: D5
    description: The committed library copy inventory matches the updated support LiveView wording.
    verification:
      - kind: unit
        ref: HEX_HOME=/private/tmp/sigra-phase262-hex-home MIX_ENV=test mix test test/sigra/brand/copy_inventory_test.exs
        status: pass
      - kind: unit
        ref: HEX_HOME=/private/tmp/sigra-phase262-hex-home SIGRA_BRAND_COPY=regen MIX_ENV=test mix test test/sigra/brand/copy_inventory_test.exs
        status: pass
    human_judgment: false
duration: 61min
completed: 2026-11-17
status: complete
---

# Phase 262 Plan 02: Words and Layout Summary

**User detail and session pages now show consistent UTC activity times, truthful revoke confirmations, and overflow-safe support cards at narrow widths.**

## Performance

- Duration: 61 minutes
- Started: 2026-11-17T00:39:33Z
- Completed: 2026-11-17T01:41:01Z
- Tasks: 3
- Files modified: 12

## Accomplishments

- Added a shared formatter that converts instants to UTC and includes the zone on the same displayed line. Fixed-instant tests cover UTC, positive and negative offsets, and the unchanged unavailable-time fallback.
- Added status marks and explicit UTC timestamps to user detail and session views. Detail/session tests preserve scope, return-path, and existing action behavior.
- Rewrote revoke confirmations to name the person and immediate consequence, and use distinct “Revoke session” and “Revoke all sessions” buttons. Kept the existing server events and authorization checks.
- Added desktop overflow and 320 CSS-pixel reflow browser coverage with long email, organization, and deletion-status values. The mobile case also verifies keyboard activation through to user detail.
- Regenerated the support-copy inventory. Its reviewed diff contains exactly 7 new rows and 6 retired rows, all for the two support LiveViews.

## Task Commits

1. Task 1 RED: 7ea1f5edf — failing fixed-instant timestamp assertions.
2. Task 1 GREEN: da57a57e5 — shared UTC timestamp formatting.
3. Task 2: 83ab1791b — consistent status and timestamps on support pages.
4. CSS scope amendment: 3c8dd363a — added both stylesheet mirrors for the responsive acceptance check.
5. Task 3: d8c928261 — truthful support copy, accessible confirmation assertions, and narrow-grid containment.
6. Initial summary: 37e6491f2.
7. Copy-inventory scope amendment: c45d23022 — added the reviewed library TSV to Task 3.
8. Inventory: 61ce6f970 — recorded the 7 additions and 6 retirements.

The updated summary is committed separately after this file is written.

## Files Created or Modified

- lib/sigra/admin/components.ex and test/sigra/admin/components_test.exs — deterministic UTC activity formatting and fallback coverage.
- lib/sigra/admin/live/user_show_live.ex and lib/sigra/admin/live/user_sessions_live.ex — support status, empty-state, confirmation, and error copy.
- test/example/test/example_web/live/admin_user_show_live_test.exs and test/example/test/example_web/live/admin_user_sessions_live_test.exs — detail and revoke-flow assertions.
- test/example/priv/playwright/tests/admin-modal-interaction.spec.ts and test/example/priv/playwright/tests/admin-user-operations.spec.ts — accessible dialog, overflow, responsive reflow, and keyboard checks.
- priv/templates/sigra.install/admin/sigra_admin.css and test/example/priv/static/assets/sigra_admin.css — matching shrinkable key-value grid rules.
- test/fixtures/brand/copy-inventory/library.tsv — reviewed extraction of the updated support copy.
- .planning/phases/262-words-and-layout/262-02-PLAN.md — responsive stylesheet and copy-inventory scope amendments.

## Decisions Made

- Convert timestamps at presentation time; do not alter stored values or timezone behavior in the query layer.
- Keep the existing session revoke event and scope checks. Make the confirmation name the user and the immediate sign-out result.
- Preserve the one-column key-value layout and allow its track and container to shrink to the card width.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] Constrained overflowing mobile key-value content**
- Found during: Task 3 responsive browser verification.
- Issue: A long organization summary made the automatic grid track about 435px wide inside a 288px card at 320 CSS pixels.
- Fix: Added a zero-minimum grid track and min-width: 0 to the shared .sg-kv rule, then mirrored the installer stylesheet into the example app.
- Files modified: priv/templates/sigra.install/admin/sigra_admin.css; test/example/priv/static/assets/sigra_admin.css.
- Verification: Both targeted Playwright layout cases and focused template/example stylesheet parity checks passed.
- Committed in: d8c928261.

**2. [Rule 3 - Blocking issue] Kept the long-organization fixture within the slug limit**
- Found during: Task 3 browser fixture setup.
- Issue: The organization form derives its slug from the name and enforces a 63-character maximum.
- Fix: Used a base-36 unique suffix with a 54-character descriptive name, keeping the generated slug within that contract while retaining a long display name.
- Files modified: test/example/priv/playwright/tests/admin-user-operations.spec.ts.
- Verification: The created organization and both responsive browser tests passed.
- Committed in: d8c928261.

**3. [Rule 1 - Bug] Scoped browser assertions to unique support-page elements**
- Found during: Task 3 browser verification.
- Issue: Confirmation text appeared in both the flash and settings panel; long email text appeared as both display name and email, producing strict-mode ambiguity.
- Fix: Scoped the deletion state to its settings test hook, selected the email by its full-value title in list/card rows, and the detail identity by its page heading.
- Files modified: test/example/priv/playwright/tests/admin-user-operations.spec.ts.
- Verification: Modal, desktop overflow, and 320 CSS-pixel reflow cases passed.
- Committed in: d8c928261.

Total deviations: 3 auto-fixed issues (two Rule 1 bugs, one Rule 3 fixture blocker). All were limited to the required 4a support path and its deterministic tests.

## Issues Encountered

- Chromium could not launch under the initial sandbox run because macOS denied its Mach rendezvous IPC. The same focused browser checks passed when rerun through the elevated execution path.
- The existing example build warning for the /dev/mailbox route remains unrelated to this plan.
- The full root CI suite is deferred until plan 262-13, as directed, because that plan owns the intermediate install-golden rebless and the two unchanged Phase 235 sandbox failures remain out of scope here.

## User Setup Required

None. The focused checks ran in the isolated clone without sourcing the missing tmp/db.env file.

## Next Phase Readiness

The 4a support path is ready for plan 262-03's final hard gate. No 4b or 4c implementation was started. The install golden remains unchanged for plan 262-13.

---
Phase: 262-words-and-layout
Completed: 2026-11-17

## Self-Check: PASSED

- Summary file exists and records the measured plan ledger values.
- All eight task, scope, inventory, and initial summary commits are ancestors of HEAD.
- No unexpected file deletions were included in the task commits.
