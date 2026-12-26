---
phase: 261-tokens-type-logo-favicon-and-contrast
verified: 2026-11-21T09:25:14.471Z
status: passed
score: 5/5 roadmap truths verified
covered_files:
  - ".planning/phases/261-tokens-type-logo-favicon-and-contrast/261-01-PLAN.md"
  - ".planning/phases/261-tokens-type-logo-favicon-and-contrast/261-01-SUMMARY.md"
  - ".planning/phases/261-tokens-type-logo-favicon-and-contrast/261-02-PLAN.md"
  - ".planning/phases/261-tokens-type-logo-favicon-and-contrast/261-02-SUMMARY.md"
  - ".planning/phases/261-tokens-type-logo-favicon-and-contrast/261-03-PLAN.md"
  - ".planning/phases/261-tokens-type-logo-favicon-and-contrast/261-03-SUMMARY.md"
  - ".planning/phases/261-tokens-type-logo-favicon-and-contrast/261-04-PLAN.md"
  - ".planning/phases/261-tokens-type-logo-favicon-and-contrast/261-04-SUMMARY.md"
  - ".planning/phases/261-tokens-type-logo-favicon-and-contrast/261-05-PLAN.md"
  - ".planning/phases/261-tokens-type-logo-favicon-and-contrast/261-05-SUMMARY.md"
  - ".planning/phases/261-tokens-type-logo-favicon-and-contrast/261-06-PLAN.md"
  - ".planning/phases/261-tokens-type-logo-favicon-and-contrast/261-06-SUMMARY.md"
  - ".planning/phases/261-tokens-type-logo-favicon-and-contrast/261-07-PLAN.md"
  - ".planning/phases/261-tokens-type-logo-favicon-and-contrast/261-07-SUMMARY.md"
  - ".planning/phases/261-tokens-type-logo-favicon-and-contrast/261-08-PLAN.md"
  - ".planning/phases/261-tokens-type-logo-favicon-and-contrast/261-08-SUMMARY.md"
  - ".planning/phases/261-tokens-type-logo-favicon-and-contrast/261-09-PLAN.md"
  - ".planning/phases/261-tokens-type-logo-favicon-and-contrast/261-09-SUMMARY.md"
  - ".planning/phases/261-tokens-type-logo-favicon-and-contrast/261-10-PLAN.md"
  - ".planning/phases/261-tokens-type-logo-favicon-and-contrast/261-10-SUMMARY.md"
  - ".planning/phases/261-tokens-type-logo-favicon-and-contrast/261-11-PLAN.md"
  - ".planning/phases/261-tokens-type-logo-favicon-and-contrast/261-11-SUMMARY.md"
  - ".planning/phases/261-tokens-type-logo-favicon-and-contrast/261-12-PLAN.md"
  - ".planning/phases/261-tokens-type-logo-favicon-and-contrast/261-12-SUMMARY.md"
  - "brand/tokens.json"
  - "guides/reference/admin-token-reference.md"
  - "priv/templates/sigra.install/admin/components/admin_shell.ex"
  - "priv/templates/sigra.install/admin/sigra-logo-primary-dark.svg"
  - "priv/templates/sigra.install/admin/sigra-logo-primary.svg"
  - "priv/templates/sigra.install/admin/sigra_admin.css"
  - "test/example/lib/example_web.ex"
  - "test/example/lib/example_web/components/admin_shell.ex"
  - "test/example/lib/example_web/components/layouts.ex"
  - "test/example/lib/example_web/components/layouts/root.html.heex"
  - "test/example/priv/playwright/helpers/brandContrast.ts"
  - "test/example/priv/playwright/helpers/brandFonts.ts"
  - "test/example/priv/playwright/helpers/brandSource.ts"
  - "test/example/priv/playwright/tests/admin-design.spec.ts"
  - "test/example/priv/playwright/tests/admin-theme.spec.ts"
  - "test/example/priv/static/assets/css/sigra_admin_brand.css"
  - "test/example/priv/static/assets/sigra_admin.css"
  - "test/fixtures/install_golden/tree/priv/static/assets/sigra_admin.css"
  - "test/sigra/brand/contrast_pairs_test.exs"
  - "test/sigra/brand/css_contract_test.exs"
  - "test/sigra/brand/css_contrast_test.exs"
  - "test/sigra/brand/logo_contract_test.exs"
  - "test/sigra/brand/token_migration_test.exs"
  - "test/sigra/brand/token_parity_test.exs"
  - "test/sigra/brand/vendored_assets_test.exs"
  - "test/sigra/install/asset_parity_test.exs"
  - "test/sigra/install/features/admin_test.exs"
  - "test/support/brand/css_contrast.ex"
  - "test/support/brand/css_gap.ex"
covered_digest: "v4:sha256:791a3c5a5d4aa300e48842d5fec50b654310243bbe09e3762c21dd44f810a257"
behavior_unverified: 0
overrides_applied: 0
re_verification:
  previous_status: passed
  previous_score: 5/5
  gaps_closed: []
  gaps_remaining: []
  regressions: []
decision_coverage:
  honored: 0
  total: 0
  not_honored: []
audit_acknowledged:
  milestone: v1.53
  at: 2026-12-21
  status: passed
---

# Phase 261: Tokens, Type, Logo, Favicon and Contrast — Verification Report

**Phase Goal:** Sigra's own surfaces carry the Kiln visual identity (values, type, logo, favicon) in Light and Dark, with every token name unchanged and contrast proven over the implemented CSS and the real DOM.

**Verified source:** commit `e6379ab89c5731b7d39684620203d3aa8b776041` plus the current worktree changes listed below.

**Verified:** 2026-11-21T09:25:14.471Z
**Status:** passed
**Re-verification:** Refreshed a previously passed report after two covered inputs changed; no gap-closure loop.

## Goal Achievement

### Observable Truths

| # | Truth | Status | Evidence |
| --- | --- | --- | --- |
| 1 | New Kiln token values render from one reviewed migration table, with names frozen, four-theme parity, additive tokens, one golden refresh, and frozen auth fallbacks unchanged. | ✓ VERIFIED | `token_migration_test.exs` parses `261-TOKEN-MIGRATION.md`, reads `brand/tokens.json`, checks every CSS-table row, and has missing/duplicate/wrong-value controls. Current template/example/golden CSS have identical SHA-256 `375572…a5cb64`; direct `cmp` succeeded for both links. Current dark blocks contain Kiln Bright `#F08A55` with Char `#17120F` on-brand. The Phase 261 own diff leaves `sigra_auth.css`, `Profile`, `Config`, and `mix.exs` untouched; `sigra_auth.css` is still byte-unchanged from the phase base. |
| 2 | The 30 book contrast pairs and relevant states fail closed over implemented CSS; bad-color controls, axe diagnostics, and real-DOM non-text checks work in Light and Dark. | ✓ VERIFIED | `contrast_pairs_test.exs` resolves the actual template CSS through `CssContrast`, calls `Sigra.Branding.Contrast.contrast_ratio/2`, covers 30 book pairs plus states, and has planted bad, missing, translucent, and unresolved controls. `admin-design.spec.ts` serializes axe incompletes as diagnostics and independently asserts zero violations; it measures focus ring, control edge, and logo square. The original exact-head CI passed its design-gallery/admin behavior jobs; no covered contrast source changed in this refresh. |
| 3 | V2 lockups and favicons retain their frozen filenames, scoped wiring, dimensions, and required visual approval. | ✓ VERIFIED | The template and example shells retain the labelled `Sigra admin overview` link, decorative empty image alts, `96×39` lockups, and frozen filenames. `layouts.ex` scopes ICO-then-SVG favicon links to `/admin`; ICO contains 16px and 32px images and book/example hashes match. The three retired rail/Phoenix files are absent, while Rail Accent uses Tasklane's mark. The previously recorded owner-approved contact-sheet decision remains accepted for logo distinctness and 16–24px favicon legibility. |
| 4 | Font tokens inherit the host by default; the example self-hosts licensed book fonts; installer binaries are absent; source-reading pins and token documentation are wired. | ✓ VERIFIED | The canonical CSS declares `--sg-font-sans: inherit` and the system mono stack, uses them in existing selectors, and has no `@font-face`. The separately linked example stylesheet declares exactly Instrument Sans and Red Hat Mono with local WOFF2 URLs and `font-display: swap`; both WOFF2 files identify as WOFF2. No installer font binary exists. `brandSource.ts` loads the template CSS and `brand/tokens.json` at test time, and the Playwright specs consume those readers. |
| 5 | Frozen-surface, privacy/process, and fresh-host protections remain intact; Light/Dark/System code paths are covered, with no Phase 261 change to protected public/default surfaces. | ✓ VERIFIED | The Phase 261 diff from planning base to close contains no protected `mix.exs`, auth CSS, Profile, or Config path change. The original delivery receipt records cheap preflight, parity, `SIGRA_CI_REQUIRED=1 MIX_ENV=test mix ci` (3,584 tests and 69 follow-up tests, zero failures), and required PR CI `44829535493` as successful on its then-current commit. This refresh confirms the two changed covered inputs are formatting-only layout markup and narrowed seeded-notice assertions; both affected browser tests passed. No Phase 261 token/CSS/asset source changed. |

**Score:** 5/5 roadmap truths verified (0 present-but-behavior-unverified).

### Current Source Scope Boundary

- Post-261 work in later phases is not credited to Phase 261. The only covered inputs changed since the previous verification are `test/example/lib/example_web/components/layouts.ex` (line wrapping only) and `test/example/priv/playwright/tests/admin-theme.spec.ts` (two overview assertions now require the seeded “users need review” notice).
- The later CSS work does not alter Phase 261 token values, assets, font wiring, or frozen names; the template/example/golden stylesheet parity remains unchanged.

## Required Artifacts

`verify.artifacts` found all declared Phase 261 artifacts substantive and present: **25/25 passed**. Manual tracing below resolves the generic key-link tool's textual false negatives for dynamic paths and indirect file reads.

| Artifact group | Exists/substantive/wired | Details |
| --- | --- | --- |
| CSS resolver and tests | ✓ VERIFIED | `CssContrast` reads the absolute installer CSS path, resolves cascade/compositing, and delegates ratios to production `Sigra.Branding.Contrast`. |
| Migration table and canonical CSS | ✓ VERIFIED | The parser compares table → actual declarations; four theme blocks contain required additive status/selection/tab/focus tokens. |
| Template, example, and golden CSS | ✓ VERIFIED | Required current three-way byte parity: all SHA-256 `375572b1…a5cb64`; template→example and template→golden `cmp` both exit 0. |
| Lockups, shells, favicon layout/static paths | ✓ VERIFIED | Retained image paths are rendered from both shell implementations; layout emits scoped icon paths and `static_paths/0` includes `favicon.svg`. |
| Example font opt-in and assets | ✓ VERIFIED | Root layout links brand CSS after app CSS; two local faces and OFL files are present; installer has no font binary. |
| Browser source readers and specs | ✓ VERIFIED | `brandSource.ts`, `brandFonts.ts`, and `brandContrast.ts` feed theme/font/contrast/favicon checks from repository sources. |

## Key Link Verification

| From | To | Via | Status | Details |
| --- | --- | --- | --- | --- |
| Migration table | Installer CSS | `token_migration_test.exs` parser | WIRED | Table coverage and wrong-value controls bind expected table rows to live declarations. |
| Installer CSS | Example + golden CSS | Exact bytes | WIRED | Direct three-way SHA/cmp evidence at final source head. |
| CSS resolver | Production contrast | `CssContrast.ratio/2` → `Contrast.contrast_ratio/2` | WIRED | Source tests assert the resolver's result equals production contrast math. |
| Brand assets | Static page paths | layout + `static_paths/0` | WIRED | Admin-only ICO then SVG paths resolve through the layout; font brand CSS is linked after host CSS. |
| Shell markup | Logo files | frozen `/images/sigra-logo-primary{,-dark}.svg` paths | WIRED | Both template and example components render the paired lockups with fixed geometry. |
| Repository sources | Real DOM checks | source readers → Playwright specs | WIRED | Browser specs use source-derived token/book/asset values; exact-head PR CI includes their active design-gallery and behavior jobs. |

## Data-Flow Trace (Level 4)

| Artifact | Value | Real source | Status |
| --- | --- | --- | --- |
| Token migration proof | CSS declarations | migration table + `brand/tokens.json` | ✓ FLOWING |
| Contrast proof | computed colors/ratios | installed template CSS + production contrast module | ✓ FLOWING |
| Favicon/font proof | bytes and rendered static paths | vendored brand assets + layout/static routing | ✓ FLOWING |
| Browser expectations | theme/font/asset values | current repository CSS and token JSON read at test time | ✓ FLOWING |

## Behavioral Spot-Checks

This refresh reran only the two browser tests that exercise the changed assertions; it did not repeat the full suite.

| Behavior | Evidence | Result | Status |
| --- | --- | --- | --- |
| Original Phase 261 local gate | Recorded `SIGRA_CI_REQUIRED=1 MIX_ENV=test mix ci` at `fd809ff…` | 3,584 tests, 0 failures; follow-up 69 tests, 0 failures | ✓ PASS (baseline evidence) |
| Original Phase 261 PR CI | Required pull-request CI run `44829535493` | completed/success on its then-current commit; design-gallery, admin behavior, install, library, and smoke jobs passed | ✓ PASS (baseline evidence) |
| Changed overview notice assertions | Current-worktree Chromium run of `renders stable topbar controls and overview notice before deferred app JS` and `persists Light, Dark, and System without global DaisyUI theme state` | 2 passed (21.0s) against the seeded local example on port 4011 | ✓ PASS |
| Playwright discovery | Current-worktree `admin-theme.spec.ts --list` | 27 tests listed; no runner/config parse failure | ✓ PASS |
| Cheap source checks | `git diff --check`; `mix format --check-formatted test/example/lib/example_web/components/layouts.ex` | both clean | ✓ PASS |
| Original real-DOM contrast/font/favicon behavior | Recorded focused Chromium/mobile evidence at direct product ancestor `5d5b40c…`; covered files remain unchanged | passed on the recorded baseline; this refresh made no token/CSS/asset changes | ✓ PASS (baseline evidence) |
| Three-way stylesheet propagation | Current byte-parity review and existing source checks | template/example/golden stylesheet copies remain identical | ✓ PASS |

## Requirements Coverage

| Requirement | Status | Evidence |
| --- | --- | --- |
| BTOK-01 | SATISFIED | Migration parser, four-block token assertions, frozen-name/history checks, golden and three-way parity. |
| BTOK-02 | SATISFIED | 30 book pairs/states run against implementation through production contrast logic with planted failures. |
| BTOK-03 | SATISFIED | Active axe violation gate preserves incompletes as diagnostics; active non-text DOM checks cover focus, edge, and logo square. |
| BTOK-04 | SATISFIED | Frozen-path v2 lockups, accessible shell markup, retained geometry, and retired-file removal/repoint evidence. |
| BTOK-05 | SATISFIED | Admin-only favicon scope, book-byte/pixel contracts, and recorded owner approval. |
| BTOK-06 | SATISFIED | Host-default tokens, scoped local licensed fonts, no installer binaries, and source-derived browser probes. |
| BTOK-07 | SATISFIED | Pinned expectations read CSS/token JSON sources; token reference documents canonical names. |
| BTOK-08 | SATISFIED | Additive status/selected/current-tab tokens are table-backed and asserted across theme blocks. |

All Phase 261 plan requirements map to BTOK-01 through BTOK-08; no orphaned requirement was found.

## Test Quality and Anti-Patterns

- No changed Phase 261 artifact contains a blocking `TBD`, `FIXME`, or `XXX` marker, a visible-output stub, or hollow static data flow.
- Requirement-linked ExUnit checks use independent book/table values, numeric thresholds, exact bytes, or planted negative controls. The conditional skipped Playwright tests are parked PNG comparisons and are not used as proof for a BTOK requirement.
- Axe incomplete diagnostics are deliberately not interpreted as success; the independent zero-violations assertion remains active.

## Decision Coverage

`261-CONTEXT.md` has no eligible trackable decision entries for the advisory decision-coverage gate (0/0). The owner-approved logo/favicon decision is already recorded and was applied above; it does not create a fresh human-verification item.

## Human Verification Required

None. The only human judgment for this phase—logo distinctness and 16–24px favicon legibility—was owner-approved in the recorded Phase 261 contact-sheet decision and remains accepted for this refresh.

## Gaps Summary

No gaps found. Current source, required three-way CSS parity, direct wiring inspection, and exact-head local/CI evidence support every Phase 261 roadmap criterion.

---

_Verified: 2026-11-21T09:25:14.471Z_
_Verifier: the agent (gsd-verifier)_
