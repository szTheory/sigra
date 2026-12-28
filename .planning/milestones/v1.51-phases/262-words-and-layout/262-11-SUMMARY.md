---
phase: 262-words-and-layout
plan: 11
subsystem: auth
tags: [gettext, phoenix, heex, copy-inventory]
requires:
  - phase: 262-10
    provides: approved generated-auth vocabulary and rename-table policy
provides:
  - Localized MFA, sudo, passkey, settings, session, and auth-feedback copy in the sigra domain
  - Inventory coverage guard for core auth screen text and flash messages
  - Preserved literal machine response bodies and identity-safe authentication feedback
affects: [generated-auth-copy, gettext-catalogs, phase-262-12]
actuals:
  tokens: 39017
  tasks: 3
  commits: 3
plan_head_before: ca14b842d0d2e1b604a3bc9ad8b5a554a0fbf420
plan_head_after: efd7a80f9b47d56a7b96d98e8c9f6d3cc444ab66
commits: 3
tech-stack:
  added: []
  patterns: ["Generated auth copy uses dgettext(\"sigra\", ...)", "Raw auth screen and flash copy must appear in the generated msgid inventory"]
key-files:
  created: []
  modified:
    - priv/templates/sigra.install/core/error_handler.ex
    - priv/templates/sigra.install/core/mfa_challenge_controller.ex
    - priv/templates/sigra.install/core/mfa_challenge_html.ex
    - priv/templates/sigra.install/core/mfa_settings_live.ex
    - priv/templates/sigra.install/core/session_controller.ex
    - priv/templates/sigra.install/core/settings_live.ex
    - priv/templates/sigra.install/core/sudo_html.ex
    - priv/templates/sigra.install/core/user_auth.ex
    - test/fixtures/brand/copy-inventory/generated.tsv
    - test/fixtures/brand/copy-inventory/raw_auth.tsv
    - test/sigra/brand/copy_inventory_test.exs
    - test/sigra/install/auth_ui_contract_test.exs
    - .planning/phases/262-words-and-layout/262-MSGID-RENAME-TABLE.md
key-decisions:
  - "Keep API/JSON and plain response bodies literal so machine clients receive unchanged responses."
  - "Remove library identity from the account-deletion strategy notice while preserving its meaning, as required by the locked host-auth copy rule."
patterns-established:
  - "Core auth text nodes, accessible labels, confirmation text, and user-facing flashes are covered by sigra msgids."
requirements-completed: [BAUTH-03, BAUTH-06]
coverage:
  - id: D1
    description: "Generated MFA, sudo, passkey, settings, and session feedback uses the sigra Gettext domain."
    requirement: BAUTH-06
    verification:
      - kind: unit
        ref: "test/sigra/install/auth_ui_contract_test.exs and test/sigra/brand/copy_inventory_test.exs"
        status: pass
    human_judgment: false
  - id: D2
    description: "Authentication routes, identity-safe messages, and machine response bodies retain their contracts."
    requirement: BAUTH-03
    verification:
      - kind: unit
        ref: "test/sigra/brand/frozen_surface_test.exs"
        status: pass
      - kind: integration
        ref: "test/example/test/example_web/enumeration_parity_test.exs (test/example Mix project, --include example_app)"
        status: pass
    human_judgment: false
duration: 12min
completed: 2026-11-17
status: complete
---

# Phase 262 Plan 11: Core Generated Auth Copy Summary

**MFA, account settings, sudo, and session feedback now use the `sigra` Gettext domain with machine responses and authentication behavior preserved.**

## Performance

- **Duration:** 12 minutes
- **Started:** 2026-11-17T06:19:52Z
- **Completed:** 2026-11-17T06:32:19Z
- **Tasks:** 3
- **Files modified:** 13

## Accomplishments

- Localized eligible user-facing copy across MFA challenge/settings, sudo, account settings, sessions, and pre-auth feedback.
- Kept JSON errors and the plain-text 429 response unchanged; identity-parity tests passed.
- Added an inventory test requiring core auth screen text, accessible labels, and flashes to be represented by generated msgids.

## Task Commits

1. **Task 1: Localize MFA, sudo, and settings screen literals from the inventory** - `a8136e5d7` (feat)
2. **Task 2: Localize session and MFA controller messages without changing responses** - `e4c00253d` (feat)
3. **Task 3: Prove complete core inventory and frozen auth behavior** - `efd7a80f9` (test)

## Files Created/Modified

- Updated eight generated core auth templates and controllers with `dgettext("sigra", ...)` copy.
- Regenerated `generated.tsv` and `raw_auth.tsv` from the updated source inventory.
- Added auth response and copy-coverage assertions, and recorded the approved account-deletion msgid rename.

## Decisions Made

- Kept API/JSON errors and `send_resp(429, ...)` text unchanged because those are machine-facing response bodies.
- Used the locked neutral account-deletion wording: “After the grace period expires, the selected strategy is applied to your account.”

## Deviations from Plan

### Auto-fixed Issues

**1. Narrow copy rename to satisfy the locked host-auth identity rule**
- **Found during:** Task 1
- **Issue:** The existing deletion-strategy notice included “Sigra,” which the auth UI contract forbids in translated host-owned copy.
- **Fix:** Applied the approved neutral wording and recorded the exact old-to-new msgid row in the rename table; deletion strategy and grace-period behavior are unchanged.
- **Files modified:** `priv/templates/sigra.install/core/settings_live.ex`, `.planning/phases/262-words-and-layout/262-MSGID-RENAME-TABLE.md`
- **Verification:** Auth UI and frozen-surface tests passed.
- **Committed in:** `a8136e5d7`

**2. Run enumeration parity from its owning Mix project**
- **Found during:** Task 2
- **Issue:** The plan’s root-project command cannot compile `ExampleWeb.ConnCase`; the parity test belongs to the separate `test/example` Mix project and is excluded by default there.
- **Fix:** Ran the same test from `test/example` with `--include example_app`.
- **Files modified:** None.
- **Verification:** Enumeration parity test passed (38 tests).

**Total deviations:** 2 documented adjustments.
**Impact on plan:** No auth flow or machine response changed; the separate app test was executed successfully.

## Issues Encountered

- Initial inventory checks were expectedly stale after localization. Regenerated the two source-literal inventories; the inventory and auth UI suites then passed.
- The plan referenced `raw-auth-literals.tsv`; the repository’s actual fixture is `raw_auth.tsv`, which was used.

## User Setup Required

None - no external service configuration required.

## Next Phase Readiness

Phase 262 Plan 11 is complete. Plan 12 can continue; final golden reblessing and `MIX_ENV=test mix ci` remain reserved for Plan 13.

---
*Phase: 262-words-and-layout*
*Completed: 2026-11-17*

## Self-Check: PASSED

- Summary file exists.
- Task commits `a8136e5d7`, `e4c00253d`, and `efd7a80f9` are ancestors of `HEAD`.
