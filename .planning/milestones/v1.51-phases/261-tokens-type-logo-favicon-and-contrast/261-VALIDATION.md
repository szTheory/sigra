---
phase: "261"
slug: "tokens-type-logo-favicon-and-contrast"
status: validated
nyquist_compliant: true
wave_0_complete: true
created: "2026-11-18"
---

# Phase 261 — Validation Strategy

## Test Infrastructure

| Property | Value |
|---|---|
| Framework | ExUnit, Playwright (TypeScript), shell contract checks |
| Config file | `mix.exs`; `test/example/priv/playwright/playwright.config.ts` |
| Quick run command | `MIX_ENV=test mix test test/sigra/brand test/sigra/install/features/admin_test.exs test/sigra/install/css_undefined_classes_test.exs` |
| Full suite command | `MIX_ENV=test mix ci`; browser sweep: `cd test/example/priv/playwright && npx playwright test` |
| Estimated runtime | Focused ExUnit ~2s; browser sweep historically several minutes |

## Sampling Rate

- After each task, run its focused ExUnit, shell, or Playwright command recorded in its plan.
- After each plan, run the plan's stated focused suite; the final close-out ran `MIX_ENV=test mix ci` and the browser lanes.
- Before phase verification, require the focused suite and relevant browser tests to pass.

## Per-Task Verification Map

All 12 plans have completed summaries. The map links each requirement to its plans and to the tests that exercise it.

| Requirement | Plans | Behavior | Verification |
|---|---|---|---|
| BTOK-01 | 03, 08, 11 | Token values agree with the migration table and the book, token names stay frozen, and installer copies agree | `token_migration_test.exs`, `token_parity_test.exs`, `css_contract_test.exs`, byte comparison, CI golden fixture drift check |
| BTOK-02 | 01, 06, 10 | All 30 book pairs and applicable derived states meet contrast thresholds in the implemented CSS, with a bad-color control | `contrast_test.exs`, `contrast_pairs_test.exs`, `css_contrast_test.exs` |
| BTOK-03 | 08, 10 | Real DOM theme matrix and non-text contrast pass. Axe records incomplete rule IDs separately from passes | `admin-theme.spec.ts`, `admin-design.spec.ts`, 261-08 browser summary |
| BTOK-04 | 05, 09, 11, 12 | V2 lockups retain installer filenames and accessible names, geometry holds, and the demo uses the current mark | `logo_contract_test.exs`, `admin_shell_test.exs`, `admin-theme.spec.ts`, `demo-showcase.spec.ts` |
| BTOK-05 | 02, 09, 10 | Favicon bytes and route ownership match the assets, and the browser checks 16px and 32px output | `vendored_assets_test.exs`, `admin_favicon_test.exs`, `admin-theme.spec.ts`, owner approval below |
| BTOK-06 | 02, 04, 07, 08, 10 | Font tokens are additive, host defaults are inherited, and owned surfaces use verified local assets and licenses | `css_contract_test.exs`, `vendored_assets_test.exs`, `admin-theme.spec.ts`, `demo-showcase.spec.ts` |
| BTOK-07 | 03, 05, 07, 10 | Browser assertions derive expected values from source and token docs match the shipped stylesheet | `token_migration_test.exs`, `admin-token-completeness.sh`, `admin-theme.spec.ts`, `admin-design.spec.ts` |
| BTOK-08 | 03, 04, 10 | Additive status, selected-row and current-tab tokens remain present and meet the resolved state contracts | `token_migration_test.exs`, `css_contract_test.exs`, `css_contrast_test.exs` |

## Current Checks

- `source tmp/db.env && MIX_ENV=test mix test test/sigra/brand test/sigra/install/features/admin_test.exs test/sigra/install/css_undefined_classes_test.exs` passed (807 tests). The example favicon and shell tests also passed (24 tests).
- CSS conformance, token completeness and app stylesheet corruption guards passed. The installer template, example and golden stylesheet copies are byte-identical.
- [PR CI run 44352882050](https://github.com/szTheory/sigra/actions/runs/44352882050) passed on the matching product tree. Its admin behavior, design gallery, demo showcase and generated admin Playwright jobs passed. The library and installer golden jobs also passed.
- Phase 261 plan summaries preserve the earlier browser sweep, the focus and control-edge measurements, the favicon pixel checks and the two axe incomplete rules per design project. Those incomplete results were recorded separately from passes. Current browser evidence comes from PR CI.

## Wave 0 Requirements

Existing test infrastructure covers the phase requirements; no extra test files were needed.

## Manual-Only Verifications

| Behavior | Requirement | Why manual | Evidence |
|---|---|---|---|
| Owner approval of logo/favicon appearance and small-size legibility | BTOK-04/BTOK-05 | Visual distinctness/legibility is an owner judgment | Approval recorded in `261-CONTACT-SHEET.html` and `261-VERIFICATION.md` |

## Validation Sign-Off

- [x] All eight requirements have automated verification mapped above.
- [x] No missing test files were found in the requirements represented by phase summaries.
- [x] Current focused ExUnit and shell checks pass.
- [x] Current required PR browser jobs passed.
- [x] `nyquist_compliant: true`.

**Validation:** refreshed 2026-11-18.

## Validation Audit 2026-11-18

| Metric | Count |
|---|---|
| Gaps found | 0 |
| Resolved | 0 |
| Escalated | 0 |
