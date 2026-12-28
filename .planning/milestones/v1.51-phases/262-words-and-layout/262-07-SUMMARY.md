---
phase: 262-words-and-layout
plan: 07
subsystem: auth
tags: [gettext, templates, copy-inventory, exunit]
requires:
  - phase: 262-words-and-layout
    provides: 4A gate, existing copy inventory, and 4B admin copy changes from Plans 03–06
provides:
  - Static raw-auth source-token inventory with explicit scope and exclusions
  - Positive controls for raw strings, Gettext msgids, JS literals, HEEx text, and accessibility attributes
  - Tests proving copy exceptions may shrink only when matching source hits are removed
affects: [262-08, 262-09, 262-10, 262-11, 262-12, 262-13]
actuals:
  tokens: 76369
  tasks: 2
  commits: 2
tech-stack:
  added: []
  patterns: [source-token inventory with explicit coverage exceptions, shrink-only copy baseline controls]
key-files:
  created:
    - test/fixtures/brand/copy-inventory/raw_auth.tsv
  modified:
    - test/support/brand/copy_inventory.ex
    - test/sigra/brand/copy_inventory_test.exs
    - test/fixtures/brand/copy-inventory/library.tsv
    - test/sigra/install/auth_ui_contract_test.exs
key-decisions:
  - "Inventory double-quoted tokens across generated core, organization, and passkey .ex/.exs/.js sources; separately record HEEx text and named visible attributes, and list unsupported forms as explicit coverage exceptions."
  - "Keep the inventory test-only; templates and Gettext remain the generated copy sources, with no runtime copy map."
patterns-established:
  - "Inventory headers state exact scanned extensions/forms and explicit exclusions; coverage-exception rows make each current exclusion reviewable."
  - "A matching source-hit and exception removal passes; stale added exceptions and new unlisted hits fail."
requirements-completed: [BAUTH-04]
coverage:
  - id: D1
    description: Generated auth source literals are tracked in a static inventory with explicit scan boundaries and form-level controls.
    requirement: BAUTH-04
    verification:
      - kind: unit
        ref: "HEX_HOME=/private/tmp/sigra-phase262-hex-home MIX_ENV=test mix test test/sigra/brand/copy_inventory_test.exs (27 tests)"
        status: pass
    human_judgment: false
  - id: D2
    description: Existing generated-copy exceptions cannot grow unnoticed and can be removed with their matching source hits.
    requirement: BAUTH-04
    verification:
      - kind: unit
        ref: "HEX_HOME=/private/tmp/sigra-phase262-hex-home MIX_ENV=test mix test test/sigra/brand/copy_inventory_test.exs test/sigra/install/auth_ui_contract_test.exs (38 tests)"
        status: pass
    human_judgment: false
duration: 16min
completed: 2026-11-16
status: complete
plan_head_before: 6b16c47d941b63c8004f74078d17948190fe329d
plan_head_after: ccb5fe2c6ed9aeb50eb42437a0f1d5013cca8908
commits: 2
---

# Phase 262 Plan 07: Raw Generated Auth Copy Inventory Summary

**Generated auth source strings now have a static, explicitly bounded inventory, with tests for raw strings, HEEx/JS forms, and shrink-only exception handling.**

## Performance

- **Duration:** 16 minutes
- **Started:** 2026-11-17T04:22:00Z (approximate dispatch time)
- **Completed:** 2026-11-17T04:38:21Z
- **Tasks:** 2
- **Files modified:** 5

## Accomplishments

- Added `raw_auth.tsv` covering double-quoted source tokens in generated core, organization, and passkey `.ex`, `.exs`, and `.js` files, plus HEEx text nodes and named visible attribute values.
- Listed unsupported forms as explicit `coverage_exception` rows and stated that the inventory is a source-token audit, not a semantic classification of every row as user-facing copy.
- Added planted controls for raw strings outside Gettext, `dgettext` msgids, JS hook strings, HEEx text, and HEEx accessibility attributes; each produces an unlisted row that fails inventory comparison.
- Added baseline checks showing matched exception removals pass, stale exception entries fail, and newly introduced unlisted hits fail.
- Regenerated 13 stale library inventory rows left behind by Plans 04–06, allowing the complete inventory test to compare current source and fixture exactly.

## Task Commits

1. **Task 1: Add the raw generated-auth literal inventory and its exact coverage statement** — `448eb4702` (`feat`)
2. **Task 2: Enforce the shrink-only allowlist with positive and negative inventory controls** — `ccb5fe2c6` (`test`)

## Test Evidence

- Command run: HEX_HOME=/private/tmp/sigra-phase262-hex-home MIX_ENV=test mix test test/sigra/brand/copy_inventory_test.exs — 27 tests, 0 failures.
- Command run: HEX_HOME=/private/tmp/sigra-phase262-hex-home MIX_ENV=test mix test test/sigra/brand/copy_inventory_test.exs test/sigra/install/auth_ui_contract_test.exs — 38 tests, 0 failures.
- `HEX_HOME=/private/tmp/sigra-phase262-hex-home mix format --check-formatted ...` and `git diff --check` passed.
- No application runtime files, runtime copy map, package installation, `mix deps.get`, root `mix ci`, or golden rebless were run.

## Decisions Made

- The inventory records all scanned double-quoted source tokens, including code and comments, so it can catch raw-auth copy changes without overstating semantic coverage.
- Existing excluded forms remain visible as fixture rows until a future scanner extension covers them.
- The Plan 06 branding Dark-mode contrast finding remains open: the Branding sidebar active link and Save profile button measured 2.83:1. Plan 07 changed no UI styling.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 3 - Blocking] Refreshed stale library copy-inventory rows**
- **Found during:** Task 1
- **Issue:** Regenerating the expanded inventory surfaced 13 library-copy rows whose source had changed in Plans 04–06, while `library.tsv` still represented older text; the focused inventory suite could not pass with a stale fixture.
- **Fix:** Regenerated the existing library lane alongside the new raw-auth lane. The changes contain only the current extractor output.
- **Files modified:** `test/fixtures/brand/copy-inventory/library.tsv`
- **Verification:** Focused inventory test passed with 27 tests, 0 failures.
- **Committed in:** `448eb4702`

**Total deviations:** 1 blocking issue resolved. No production scope or runtime behavior changed.

## Issues Encountered

- The first inventory run caught a test assertion that included coverage-exception rows in the source-path check. The assertion was corrected to evaluate source rows only, and the focused suite passed.
- The optional broken-windows append was declined because the existing `.planning/WINDOWS.md` rendered table disagrees with fenced JSON row 12. The ledger was left unchanged; this plan adds no stub or skipped verification.

## User Setup Required

None.

## Next Phase Readiness

Plan 08 can proceed on the pinned clone. The raw-auth inventory will now expose generated template copy changes for review. The Plan 06 Dark-mode contrast issue remains open for its owning UI scope.

## Self-Check: PASSED

- Summary and raw-auth inventory files exist.
- Both task commits are ancestors of the current plan head.
- Protected `.planning/STATE.md`, `.planning/state.json`, and `.planning/research/.cache/` remain unstaged and uncommitted.

---
*Phase: 262-words-and-layout*
*Completed: 2026-11-16*
