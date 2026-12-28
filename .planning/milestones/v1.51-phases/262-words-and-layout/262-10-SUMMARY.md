---
phase: 262-words-and-layout
plan: 10
subsystem: auth
tags: [gettext, phoenix, authentication, copy-contract]
requires:
  - phase: 262-09
    provides: Generated auth surfaces and identity/accessibility evidence for the preceding slice.
provides:
  - Surface-scoped approved Sign in msgid rename table and frozen-msgid ratchet.
  - Localized registration, confirmation, and password-reset copy using the fixed sigra domain.
  - Generated-host Gettext extraction and locale merge guidance.
affects: [generated-auth-copy, gettext-catalogs, phase-262]
actuals:
  tokens: 13611
  tasks: 3
  commits: 3
plan_head_before: ca786bff8454ae0e0bcb3124213ea94bc6f3b9f4
plan_head_after: 0a0e52ec38fcfc62fec43a3e9c7f90fbe1bf0fda
tech-stack:
  added: []
  patterns:
    - Per-template Gettext msgids are frozen except for explicit rename-table rows.
key-files:
  created:
    - .planning/phases/262-words-and-layout/262-MSGID-RENAME-TABLE.md
    - guides/reference/generated-auth-copy.md
  modified:
    - priv/templates/sigra.install/core/registration_live.ex
    - priv/templates/sigra.install/core/registration_html.ex
    - priv/templates/sigra.install/core/confirmation_live.ex
    - priv/templates/sigra.install/core/confirmation_html.ex
    - priv/templates/sigra.install/core/reset_password_live.ex
    - priv/templates/sigra.install/core/reset_password_html.ex
    - test/sigra/install/auth_ui_contract_test.exs
    - test/sigra/brand/frozen_surface_test.exs
    - test/fixtures/brand/frozen-surface.json
    - test/fixtures/brand/copy-inventory/generated.tsv
    - test/fixtures/brand/copy-inventory/raw_auth.tsv
    - .planning/phases/262-words-and-layout/262-10-PLAN.md
key-decisions:
  - "The only generated-auth wording changes are the surface-specific rows recorded in the rename table; the sigra domain and routes remain fixed."
  - "Generated auth wording stays in host-owned templates and Gettext catalogs rather than a runtime copy map."
patterns-established:
  - "A frozen per-template msgid baseline permits removals only when each old and new msgid is listed for the exact source surface."
requirements-completed: [BAUTH-03, BAUTH-06]
coverage:
  - id: D1
    description: Registration, confirmation, and reset pages use the approved sign-in vocabulary with all changed msgids named by source surface.
    requirement: BAUTH-03
    verification:
      - kind: unit
        ref: test/sigra/brand/frozen_surface_test.exs — surface-specific rename ratchet
        status: pass
      - kind: unit
        ref: test/sigra/install/auth_ui_contract_test.exs — auth copy contracts
        status: pass
    human_judgment: false
  - id: D2
    description: Confirmation and reset changes preserve identity-safe responses and pre-auth behavior.
    requirement: BAUTH-03
    verification:
      - kind: integration
        ref: test/example/test/example_web/enumeration_parity_test.exs — 38 parity checks
        status: pass
      - kind: unit
        ref: test/sigra/brand/copy_inventory_test.exs — generated and raw auth inventory
        status: pass
    human_judgment: false
  - id: D3
    description: Generated-host teams have tested Gettext extraction, locale merge, fixed-domain, and catalog ownership instructions.
    requirement: BAUTH-06
    verification:
      - kind: unit
        ref: test/sigra/install/auth_ui_contract_test.exs — generated auth guide contract
        status: pass
    human_judgment: false
duration: 22min
completed: 2026-11-17T06:15:44Z
status: complete
---

# Phase 262 Plan 10: Generated Auth Copy and Gettext Summary

**Generated registration, confirmation, and reset copy now follows the approved sign-in wording under a surface-scoped msgid ratchet, with host-owned Gettext workflow guidance.**

## Performance

- **Duration:** 22 min
- **Started:** 2026-11-17T05:54:05Z
- **Completed:** 2026-11-17T06:15:44Z
- **Tasks:** 3
- **Files modified:** 14

## Accomplishments

- Recorded each approved msgid rename by generated template and visible surface; the frozen-surface test now rejects every unlisted msgid removal.
- Localized registration copy and aligned confirmation/reset messages while preserving the `sigra` domain, routes, helper contracts, and generic identity-safe responses.
- Added host-facing Gettext extraction and locale merge instructions, with a test that pins the commands and catalog ownership boundary.

## Task Commits

1. **Task 1: Record approved login/registration renames and localize eligible raw literals** — `15174797a` (`feat`)
2. **Task 2: Apply the approved copy contract to confirmation and reset pages** — `3a6a1064a` (`feat`)
3. **Task 3: Document Gettext extraction and merge for generated host apps** — `0a0e52ec3` (`docs`)

## Files Created/Modified

- `.planning/phases/262-words-and-layout/262-MSGID-RENAME-TABLE.md` — exact old/new msgids, affected surfaces, and rationale.
- `guides/reference/generated-auth-copy.md` — host-owned extraction, merge, domain, and catalog instructions.
- Generated registration, confirmation, and reset templates — localized visible copy with approved wording.
- `test/sigra/brand/frozen_surface_test.exs` and `test/fixtures/brand/frozen-surface.json` — surface-level msgid ratchet and baseline.
- `test/fixtures/brand/copy-inventory/` — regenerated generated-source and raw-auth inventories.
- `test/sigra/install/auth_ui_contract_test.exs` — localization, wording, identity-safe-copy, and guide assertions.
- `.planning/phases/262-words-and-layout/262-10-PLAN.md` — declared inventory and frozen-baseline outputs in the task scope.

## Verification

- Focused auth, inventory, and frozen-surface suite: **85 tests passed**.
- Confirmation/reset auth and frozen-surface suite after guide addition: **59 tests passed**.
- Example enumeration parity suite with its required `example_app` tag: **38 tests passed**. The initial untagged invocation selected zero tests and was followed by the tagged run.
- `git diff --check` passed for the final task changes.

## Decisions Made

- Repeated confirmation links sharing one old msgid are documented as one source-surface row, while the contract test pins all three LiveView link occurrences.
- Locale catalogs remain owned by the generated host's configured Gettext backend; the `sigra` domain is stable.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 3 - Blocking scope issue] Declared the generated copy inventories and frozen baseline in Plan 10's file scope.**
- **Found during:** Task 1
- **Issue:** Localizing raw literals changes both inventory TSVs and the frozen-msgid baseline, but those artifacts were not listed in the plan task scope.
- **Fix:** Added the affected fixture files to the plan's declared scope and regenerated them through the repository's opt-in test mechanisms.
- **Files modified:** `.planning/phases/262-words-and-layout/262-10-PLAN.md`, `test/fixtures/brand/copy-inventory/generated.tsv`, `test/fixtures/brand/copy-inventory/raw_auth.tsv`, `test/fixtures/brand/frozen-surface.json`
- **Verification:** Inventory, frozen-surface, and auth UI contract suites passed.
- **Committed in:** `15174797a`

## Issues Encountered

- The default ExUnit configuration excludes the example-app parity suite; rerunning it with `--include example_app` executed and passed all 38 checks.
- Raw template formatting cannot be run through `mix format` because these files contain EEx module declarations. The executable contract tests and inventory checks validated their contents; the Elixir test file was formatted normally.

## User Setup Required

None - no external service configuration required.

## Next Phase Readiness

Plan 10 is complete. Confirmation/reset identity parity, generated copy inventories, and approved msgid migrations are verified. The phase executor can proceed to its next planned item.

---
*Phase: 262-words-and-layout*
*Completed: 2026-11-17*

## Self-Check: PASSED

- Summary file exists at the required phase path.
- Task commits `15174797a`, `3a6a1064a`, and `0a0e52ec3` are ancestors of HEAD.
