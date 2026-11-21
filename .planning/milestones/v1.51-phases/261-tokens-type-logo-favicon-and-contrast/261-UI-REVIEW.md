# Phase 261 — UI Review

**Audited:** 2026-11-18  
**Baseline:** Approved `261-UI-SPEC.md`, phase context and plan summaries  
**Screenshots:** Current CLI capture not captured: port 8080 responded, but Playwright failed for desktop (1440×900), mobile (375×812) and tablet (768×1024). Existing generated-host Light/Dark/System screenshots were opened and described in `261-10-SUMMARY.md`; the approved identity contact sheet was inspected.  
**Interaction captures:** off (`workflow.ui_interaction_capture` is false)

---

## Pillar Scores

| Pillar | Score | Key Finding |
|--------|-------|-------------|
| 1. Copywriting | 4/4 | Phase copy is frozen; shell accessible name and SVG titles match the contract. |
| 2. Visuals | 3/4 | Identity and theme screenshots meet the recorded intent; the contact sheet shows the favicon’s very small 16px mark is simple, and current CLI captures could not be reproduced. |
| 3. Color | 3/4 | Tokens, theme parity and most contrast pairs are tested; axe still reports unresolved color-contrast incompletes. |
| 4. Typography | 3/4 | Host defaults and opt-in fonts are probed, but type size, label case and several book roles are deliberately deferred. |
| 5. Spacing | 3/4 | The 4px scale and lockup clearance pass; the table records non-scale 2px/12.49px exceptions as expected. |
| 6. Experience Design | 3/4 | Theme, keyboard focus, loading/font behavior and mobile overflow have coverage; two axe rules remain undecided. |

**Overall: 19/24**

---

## Top 3 Priority Fixes

1. **Resolve the design gallery’s axe incomplete results** — two rule IDs (`color-contrast`, `aria-prohibited-attr`) remain undecided in all three design projects — identify the affected nodes and add explicit coverage or correct the markup where needed.
2. **Repeat visual captures after the responding service on port 8080 is identified** — all three audit CLI captures failed — capture the contract’s desktop, mobile and tablet viewports with a working local UI server so responsive visual findings can be checked directly.
3. **Complete typography alignment in the planned layout/copy phase** — current labels remain uppercase/700/0.04em and dense text remains 14px/1.5 — adopt the book’s sentence-case labels and role values only in the phase that owns copy/layout, with updated screenshots and regression checks.

---

## Detailed Findings

### Pillar 1: Copywriting (4/4)

- **PASS:** Phase 261 explicitly leaves user-facing copy unchanged. `261-UI-SPEC.md` lines 350–365 fixes the accessible-name contract: shell link `aria-label="Sigra admin overview"`, decorative logo `alt=""`, and lowercase SVG `<title>sigra</title>`; `261-11-SUMMARY.md` records owner approval of the lockup and favicon on 2026-11-16.
- **PASS:** The primary CTA, empty state, error state, destructive confirmation and theme labels are frozen. No generic labels or vague error strings were introduced in the two shell implementations: `priv/templates/sigra.install/admin/components/admin_shell.ex` and `test/example/lib/example_web/components/admin_shell.ex`.
- This score covers this phase’s copy changes (accessible naming and asset title), not the broader product copy deferred to Phase 262.

### Pillar 2: Visuals (3/4)

- **PASS with evidence:** `261-CONTACT-SHEET.html` embeds rendered light/dark lockups at 96, 120 and 192 CSS px and favicon samples at 16, 24 and 32px. The lockup reads distinctly at its minimum width. At 16px the favicon resolves to a sparse orange square and stem, with very limited detail; the owner explicitly approved its small-size legibility in the phase 11 handoff.
- **PASS with evidence:** The phase 10 generated-host screenshot review reports complete shell/dashboard rendering in Light, Dark and System Dark with no unstyled regions or topbar overlap. `admin-theme.spec.ts` also checks a 96px minimum lockup and 2T clearance.
- **WARNING:** This review’s current CLI screenshots could not be captured from the service answering on port 8080. The visual assessment therefore relies on saved phase evidence, not a new desktop/mobile/tablet comparison. Preserve the existing contact sheet and generated-host screenshots; recapture when the serving app is known to be the correct target.
- **WARNING:** Tiny favicon artwork has less distinct shape detail than the lockup at its smallest rendering size. The approved design is accepted, but the smallest preview remains a practical legibility boundary.

### Pillar 3: Color (3/4)

- **PASS:** `priv/templates/sigra.install/admin/sigra_admin.css` declares the Paper/Char neutrals, Kiln accents, status/selected/control tokens and focus ring; the four-place theme invariants are tested in `test/sigra/brand/token_parity_test.exs`. The implementation uses tokens rather than scattering new colors through component rules.
- **PASS:** The phase’s contrast suite covers 30 brand pairs plus derived/state pairs and planted bad-color controls. Real-DOM probes in `261-08-SUMMARY.md` report logo-square ratios of 4.69:1 light and 7.50:1 dark; focus rings exceed 6.61:1; control-edge measurements are 4.42:1 light and 4.26:1 dark.
- **WARNING:** The review must not treat the axe scan as fully conclusive: `admin-design.spec.ts` records `color-contrast` as incomplete in the light, mobile and dark gallery projects. The implementation’s own contrast math passes known token pairs, but axe cannot decide all rendered text on translucent/alpha-backed surfaces.
- **PASS:** The dark control edge is 4.26:1 against the panel and 4.82:1 against the sunken header, above the 3:1 non-text control threshold. The light edge is also above 3:1 (4.42:1 against White; 3.67:1 against sunken). These are control boundaries, not text; the WCAG 4.5:1 text threshold does not apply to this pair. A separate token-only test found warn-colored text at 4.30:1 on the sunken ground and 3.95:1 on the selected ground; the contract excludes these combinations because Warn does not render as bare text on either ground.

### Pillar 4: Typography (3/4)

- **PASS:** The CSS tokens use the book’s supported 400/600/700 weights; `--sg-weight-regular` is 400 and `--sg-weight-bold` is 700. The implementation applies host-inherited sans and system mono defaults, while the example opts into self-hosted Instrument Sans and Red Hat Mono in `test/example/priv/static/assets/css/sigra_admin_brand.css`.
- **PASS:** The browser font probe recorded in `261-08-SUMMARY.md` checks computed styles for the shell, controls, code, and loaded opt-in faces. Code uses tabular figures, disables ligatures and requests slashed zero.
- **WARNING:** The spec lists deliberate deviations: labels still use 700 weight, 0.04em tracking and uppercase; dense text remains 14px/1.5; body leading remains 1.5. These are not phase 261 defects because copy/layout is frozen, but the shipped UI does not yet fully match the brand book’s label and dense-text roles. Carry the discrepancies into Phase 262.
- The effective scale still has eight `--sg-text-*` tokens; this phase changes family and weights only. The design contract explicitly exempts those inherited sizes from this phase’s work.

### Pillar 5: Spacing (3/4)

- **PASS:** The ten `--sg-space-*` tokens in `sigra_admin.css` follow the specified 4px base. The new lockup uses a 96×40px reserved box, 16px label gap and topbar sizing that preserves 2T mark clearance; actual browser geometry checks are recorded in `admin-theme.spec.ts`.
- **PASS:** The same summary records no topbar overflow at 375px and 390px, and responsive board overflow checks pass with both example and host font stacks.
- **WARNING:** The design uses intentional values outside the spacing-token scale: 2px selected/focus edges and an approximately 12.49px logo-clearance requirement. They are documented exceptions, not arbitrary layout gaps. Continue to keep them limited to borders/brand geometry rather than spacing between content groups.
- **Evidence limit:** the failed current CLI captures mean this audit could not independently inspect a 768px tablet rendering; breakpoint confidence rests on the existing Playwright coverage and phase screenshots.

### Pillar 6: Experience Design (3/4)

- **PASS:** Theme selection is covered across all six OS-scheme/admin-choice combinations. Focus-visible ring and control-edge behavior, reduced-motion behavior, favicon scope, font loading, lockup geometry, and small-screen overflow all have test coverage in `test/example/priv/playwright/tests/admin-theme.spec.ts` and `admin-design.spec.ts`.
- **PASS:** Font loading uses `font-display: swap` with system fallback stacks. The lockup reserves dimensions before image decode and keeps the enclosing link’s accessible name when the decorative image fails; the corresponding contract and browser checks are listed in the UI spec and plan 11 ledger.
- **WARNING:** The axe run reports `aria-prohibited-attr` incomplete on the gallery in every design project, with no affected node identified. The incomplete result is correctly recorded and not counted as a pass, but the unresolved surface leaves an accessibility blind spot.
- **WARNING:** No new interaction capture was performed for this audit (`workflow.ui_interaction_capture` is off). The audited behavior is code/test-derived from phase 261’s recorded browser runs, not a newly captured interaction state.

---

## Files Audited

- `.planning/phases/261-tokens-type-logo-favicon-and-contrast/261-UI-SPEC.md`
- `.planning/phases/261-tokens-type-logo-favicon-and-contrast/261-CONTEXT.md`
- `.planning/phases/261-tokens-type-logo-favicon-and-contrast/261-01-PLAN.md` through `261-12-PLAN.md`
- `.planning/phases/261-tokens-type-logo-favicon-and-contrast/261-01-SUMMARY.md` through `261-12-SUMMARY.md`
- `.planning/phases/261-tokens-type-logo-favicon-and-contrast/261-CONTACT-SHEET.html`
- `.planning/phases/261-tokens-type-logo-favicon-and-contrast/261-VERIFICATION.md`
- `priv/templates/sigra.install/admin/sigra_admin.css`
- `priv/templates/sigra.install/admin/components/admin_shell.ex`
- `test/example/priv/static/assets/sigra_admin.css`
- `test/example/priv/static/assets/css/app.css`
- `test/example/priv/static/assets/css/sigra_admin_brand.css`
- `test/example/lib/example_web/components/admin_shell.ex`
- `test/example/lib/example_web/components/layouts/root.html.heex`
- `test/example/priv/playwright/tests/admin-design.spec.ts`
- `test/example/priv/playwright/tests/admin-theme.spec.ts`
- `test/example/priv/playwright/tests/admin-generated.spec.ts`
- `test/sigra/brand/css_contrast_test.exs`
- `test/sigra/brand/contrast_pairs_test.exs`
- `test/sigra/brand/token_parity_test.exs`
- `test/sigra/brand/logo_contract_test.exs`
- `test/sigra/brand/css_contract_test.exs`
