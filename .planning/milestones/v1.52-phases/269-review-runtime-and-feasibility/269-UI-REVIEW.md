# Phase 269 — UI Review

**Audited:** 2026-11-21
**Baseline:** [269-UI-SPEC.md](./269-UI-SPEC.md) and recorded Phase 269 browser evidence
**Screenshots:** Not captured; ports 3000 and 5173 had no server, and port 8080 served Traefik Proxy. Existing Playwright fidelity assertions were reused.
**Interaction captures:** off

---

## Pillar Scores

| Pillar | Score | Key Finding |
|--------|-------|-------------|
| 1. Copywriting | 2/4 | Some rows receive status labels whose boolean conditions are false. |
| 2. Visuals | 4/4 | The native Storybook shell and production Users composition reflow as specified. |
| 3. Color | 4/4 | Product theme tokens change correctly and stay inside the preview iframe. |
| 4. Typography | 4/4 | The specified product fonts load; no phase-level type overrides were added. |
| 5. Spacing | 4/4 | The production spacing and control tokens remain authoritative. |
| 6. Experience Design | 2/4 | False status pills make the populated Users list unreliable to scan. |

**Overall: 20/24**

No Phase 269 runtime acceptance blocker was found. The status-pill defect is a material inherited product finding already carried to Phase 270; the preview must not be read as proof that status semantics are correct.

---

## Top 3 Priority Fixes

1. **Stop appending false status pills** — admins can be told that a confirmed, secure, unlocked user is unconfirmed, unsecured, or locked — fix the shared `maybe_append/3` condition and verify false predicates are omitted in Phase 270.
2. **Add negative status assertions to the fixture check** — the current browser checks assert expected labels are present but do not reject contradictory extras — assert that a confirmed active user has no `Unconfirmed`, `No MFA`, or `Locked` pill.

No third material UI fix was identified within Phase 269’s approved preview contract.

---

## Detailed Findings

### Pillar 1: Copywriting (2/4)

- **WARNING — inaccurate status copy:** `status_pills/2` passes boolean results into `maybe_append/3`, whose clauses only exclude `nil`; a `false` condition still appends the associated label. A confirmed user can therefore show “Unconfirmed,” and secure/unlocked users can show “No MFA” or “Locked.” See [users_index_live.ex](../../../lib/sigra/admin/live/users_index_live.ex:413) and the `maybe_append/3` clauses at lines 427–428. This is the inherited defect recorded as unproven in `269-EVIDENCE.json` and assigned to Phase 270.
- The preview link uses the contract copy “Open Users in Tasklane” in [users.story.exs](../../../test/example/lib/example_web/storybook/users.story.exs:64), and the production form keeps the “Search” label and action in [users_index_live.ex](../../../lib/sigra/admin/live/users_index_live.ex:132). The primary copy is correct; the false status labels are serious enough to keep this pillar at 2.

### Pillar 2: Visuals (4/4)

- **PASS — production composition retained:** the story wraps the unchanged `UsersIndexLive.render/1` in an iframe and places the plain mounted-route link beside it; it does not duplicate the Users template ([users.story.exs](../../../test/example/lib/example_web/storybook/users.story.exs:51)). Browser assertions verified the native shell stayed free of the product shell/styles and remained unchanged after theme changes (`review.spec.ts:146–166, 253–260`).
- **PASS — responsive hierarchy:** the recorded fidelity run proved desktop table visibility at 1280/1024 px, mobile-card visibility at 1023/390 px, long-value title retention, and no page-level overflow at 390 px (`review.spec.ts:328–357`). The false pills affect row meaning, not new layout or styling. No fresh screenshot was available for pixel-level inspection.

### Pillar 3: Color (4/4)

- **PASS — product palette and isolation:** the browser checks read the expected light `--sg-color-panel: #ffffff`, `--sg-color-brand-strong: #9a3412`, and `--sg-color-ink: #1f1a17`, then the dark equivalents `#221b17`, `#f08a55`, and `#f3eee8` (`review.spec.ts:215–251`). They also confirmed the Storybook shell’s stylesheets and computed colors did not change when the iframe theme changed (`review.spec.ts:253–260`).
- Production CSS keeps subtle/panel surfaces, Kiln accents, semantic status colors, and focus colors in public `--sg-*` tokens ([sigra_admin.css](../../../test/example/priv/static/assets/sigra_admin.css:66)). The preview adds no color override, and the UI-SPEC’s product-only 60/30/10 roles remain owned by the production styles.

### Pillar 4: Typography (4/4)

- **PASS — scoped fonts load:** the preview loads `Instrument Sans` and `Red Hat Mono` through the example-only font stylesheet, scoped to `.sg-admin-shell` ([sigra_admin_brand.css](../../../test/example/priv/static/assets/css/sigra_admin_brand.css:6)). Playwright waited for both faces and asserted they were loaded (`review.spec.ts:191–200`). The phase adds no font-size, weight, or line-height overrides, as required by the UI-SPEC.

### Pillar 5: Spacing (4/4)

- **PASS — production scale retained:** the story calls the production renderer directly ([users.story.exs](../../../test/example/lib/example_web/storybook/users.story.exs:51)); its layout uses existing `sg-stack`, `sg-cluster`, and form/table/card primitives. The shared stylesheet defines the existing `--sg-space-*` scale and 1024 px breakpoint ([sigra_admin.css](../../../test/example/priv/static/assets/sigra_admin.css:24)). Responsive browser checks passed at both sides of the breakpoint and at 390 px without horizontal overflow (`review.spec.ts:328–357`). No phase-level spacing value or override was introduced.

### Pillar 6: Experience Design (2/4)

- **WARNING — status trust gap:** the four-row fixture covers active, unconfirmed, locked, and scheduled-deletion users with fixed synthetic data ([users.story.exs](../../../test/example/lib/example_web/storybook/users.story.exs:80)). The renderer can attach contradictory status pills to those rows due to the false-boolean handling at `users_index_live.ex:413–428`. This degrades the core admin task of scanning user state; it is explicitly open for Phase 270 and is not a claim that Phase 269’s preview styling changed.
- **PASS — preview interactions and accessibility:** the recorded browser run toggled More filters, followed the mounted link into the real Users route, checked theme modes and keyboard focus, and passed the focused axe scan (`review.spec.ts:30–143, 225–327`; `269-EVIDENCE.json`, `checks.isolated_preview`). The synchronous fixture intentionally has no synthetic loading/error flow; the UI-SPEC dismisses those preview states and keeps real route behavior on the mounted product page.

---

## Files Audited

- `.planning/phases/269-review-runtime-and-feasibility/269-UI-SPEC.md`
- `.planning/phases/269-review-runtime-and-feasibility/269-EVIDENCE.json`
- `.planning/phases/269-review-runtime-and-feasibility/269-02-SUMMARY.md`
- `test/example/priv/playwright/storybook/review.spec.ts`
- `test/example/lib/example_web/storybook/review.ex`
- `test/example/lib/example_web/storybook/users.story.exs`
- `test/example/lib/example_web/storybook/status_mark.story.exs`
- `lib/sigra/admin/live/users_index_live.ex`
- `test/example/priv/static/assets/sigra_admin.css`
- `test/example/priv/static/assets/css/sigra_admin_brand.css`
