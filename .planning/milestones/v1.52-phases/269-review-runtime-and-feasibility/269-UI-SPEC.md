---
phase: "269"
slug: "review-runtime-and-feasibility"
status: approved
shadcn_initialized: false
preset: none
created: "2026-11-21"
---

# Phase 269 — UI Design Contract

> Visual and interaction contract for the example-only Storybook runtime proof. The catalog shell stays Phoenix Storybook-native; the specimen stays the production Sigra Users screen.

## Design System

| Property | Value |
|----------|-------|
| Tool | none (Phoenix/HEEx; no React design-system tool) |
| Preset | not applicable |
| Component library | Hand-authored `Sigra.Admin.Components` HEEx; the specimen uses production `UsersIndexLive.render/1` |
| Icon library | Existing Sigra admin icon helpers; do not add an icon dependency |
| Font | Sigra admin: self-hosted Instrument Sans and Red Hat Mono; Tasklane demo: Fraunces and Inter; Storybook shell: its native font stack |

Use the real Users renderer, existing production admin primitive/control, `sg-*` cascade-layer/BEM CSS, Tasklane example assets, and public `--sg-*` token names. Do not duplicate the Users template or apply Sigra selectors/tokens to Phoenix Storybook's outer shell. The existing Users page title and Find users/Search region are the visual anchor; preserve their production composition and the full-width layout needed to exercise its responsive switch.

Font ownership is scoped: `test/example/priv/static/assets/css/sigra_admin_brand.css` defines the self-hosted Instrument Sans and Red Hat Mono faces and sets `--sg-font-sans`/`--sg-font-mono` only under `.sg-admin-shell`. The font files are in `test/example/priv/static/assets/fonts/`; they are example assets, not package or generated-host assets. Tasklane's Fraunces/Inter rules remain owned by `app.css`. Keep both scopes local to their existing shell. Load product CSS in the `root.html.heex` order: `default.css`, `/assets/sigra_admin.css`, `/assets/css/app.css`, then `/assets/css/sigra_admin_brand.css`; load the existing `app.js` hooks in the same preview root so ThemeSwitch works there. An isolated preview may load them inside its own document; it must not leak them onto the Storybook shell.

This is a fidelity proof, not a screen redesign. Phase 269 introduces zero spacing values, font sizes, font weights, or line heights. The Users renderer inherits them from `lib/sigra/admin/live/users_index_live.ex`, the shipped `test/example/priv/static/assets/sigra_admin.css`, and `test/example/priv/static/assets/css/app.css`; do not add a phase-level scale or override those source styles. The existing `--sg-*` tokens, responsive rules, control sizing, and focus ring remain authoritative.

## Spacing Scale

New spacing values: none. Inherit all spacing and control dimensions from the unchanged Users renderer and its existing `--sg-space-*` and `--sg-control-*` tokens.

## Typography

New font sizes, weights, and line heights: none. The full Users preview inherits its typography from the production `sg-*` styles and current Tasklane example stylesheet; this phase adds no font tokens or overrides.

## Color

The 60/30/10 guide applies to the Sigra product specimen only. Keep the installed brand values and their token names; Phoenix Storybook keeps its own shell palette.

| Role | Value | Usage |
|------|-------|-------|
| Dominant (about 60%) | Light `--sg-color-subtle` #F7F3EE; Dark #17120F | Product background and dominant surfaces |
| Secondary (about 30%) | Light `--sg-color-panel` #FFFFFF; Dark #221B17 | Cards, inputs, table and detail surfaces |
| Accent (about 10%) | Light `--sg-color-brand` #C2410C; Dark #F08A55 | Sigra mark square, existing primary action, current selection and selected-row edge only |
| Destructive | Existing semantic risk tokens | Destructive product actions only; none are added to this preview |

Accent reserved for: the existing Sigra logo square, the production primary Search button, selected theme/tab state, and selected-row edge. Text links retain the production readable link colors: Kiln Deep #9A3412 on light and Kiln Bright #F08A55 on dark. Never recolor Storybook chrome with Sigra tokens.

## Copywriting Contract

| Element | Copy |
|---------|------|
| Primary review link | Open Users in Tasklane; place as a plain link beside the full-screen specimen |
| Existing screen primary action | Search |
| Empty state heading | No users yet; filtered empty: No users match this view |
| Empty state body | Users appear here as people register and sign in. Once users exist, you can search, filter, and open any user. Filtered: No users match the active filters. Clear them to widen the result set. |
| Error state | We couldn't load this user data. Refresh the page, then try again. |
| Destructive confirmation | None in the Storybook preview; actions remain on the real mounted product route |

Only add the concise preview/link label where needed. Keep the existing renderer's labels and copy verbatim. The link is a normal link to the real mounted Tasklane Users route and may use the Phoenix Storybook shell's inherited link styles; it must not simulate authentication or product actions.

## Theme, Focus, and Reflow

- Preserve the existing Light, Dark, and System theme behavior. Light and Dark set the production theme attributes; System removes the explicit override and follows `prefers-color-scheme`. Reuse the shipped ThemeSwitch hook in the same document as the `.sg-admin-shell`; do not add a separate theme control or reimplement theme persistence.
- Keep the Storybook shell native. If the package's documented preview isolation is needed, contain product CSS, root theme behavior, and fonts inside that preview document so neither side changes the other's styles.
- Keep keyboard focus visible with the existing `--sg-focus-ring`: the two-layer, 2px theme-specific ring around focusable product controls and links. Do not suppress `:focus-visible` outlines without the production ring. Preserve the product and shell's independent keyboard navigation.
- Preserve the production breakpoint: below 1024px show the Users mobile cards and hide the desktop table; at and above 1024px show the table. At 390px the preview canvas uses the narrow layout; at 1280px it uses the desktop layout. Check the 1023/1024px boundary and page-level horizontal overflow. The Storybook sidebar must not artificially narrow the specimen canvas during these checks.
- Do not scale, crop, or place the screen in a fixed-width mock device. The specimen must reflow using the actual viewport and production CSS.

## UI Considerations

Applicable state considerations resolved: 3 covered, 2 backstop, 3 dismissed.

| Category | Element(s) | Status | Resolution / Reason |
|----------|------------|--------|---------------------|
| empty | Users results | ✅ covered | Retain the production “No users yet” and filtered-empty copy and clear-filters link; no Storybook-specific empty renderer. |
| loading | Users results | ⚠ dismissed | The story uses a synchronous literal fixture, so it has no artificial loading state; mounted route navigation keeps the existing admin loading behavior. |
| error | Users results | ⚠ dismissed | No fixture fetch or write occurs in the preview. Mounted Users keeps its existing error message; Storybook transport errors remain native Storybook errors. |
| populated | Users results | ✅ covered | Render four deterministic Tasklane rows: active with MFA/passkey and Tasklane Demo Org, unconfirmed, locked, and scheduled deletion. Use the production renderer and real status primitive. |
| partial | Users results | ⚠ dismissed | This specimen uses the complete, existing fixture shape; optional absence such as no organization uses the production “No organizations” value. Broader partial-data cases are outside this runtime proof. |
| overflow | User identity and organization text | 🧪 backstop | At narrow widths, keep the production truncation/title behavior and prove no page-level horizontal overflow. |
| zero-one-many | Users rows and organization count | ✅ covered | Four rows exercise the populated list; preserve production zero-row copy and existing singular/plural organization wording. Do not add catalog variants in this phase. |
| long-text | User email and ID | 🧪 backstop | Exercise the existing long Tasklane email and ID at 390px; email/organization truncation retains the existing full-value title, and the ID remains within the card without page overflow. |

The four-row story should use the existing Tasklane persona IDs and reserved `.test` addresses, a fixed clock, and the `Tasklane Demo Org` relationship from the existing pure Users fixture. No random IDs, wall-clock timestamps, real account data, or duplicate Users template. This fixture demonstrates a populated screen only; the link opens the actual mounted app for routing and authorization behavior.

## Verification Contract

- Use deterministic browser checks with role selectors/stable hooks and explicit LiveView readiness; no sleeps. Confirm the real Users renderer, its production `Search` submit control, and the `status_mark` primitive appear with the four-row fixture.
- After the Storybook/LiveView ready signal, run a focused axe check on the specimen and assert accessible names for the Users heading, Search field and submit button, result actions, and “Open Users in Tasklane” link.
- Confirm loaded `sigra_admin.css`, example `sigra_admin_brand.css`, Instrument Sans and Red Hat Mono, and light/dark logo assets; assert computed public `--sg-*` values. Confirm Storybook shell styling remains native and unaffected by preview CSS.
- Verify Light and Dark explicitly, then System under both browser color-scheme preferences. Confirm computed surfaces, mark assets, text/link contrast tokens, and selected-theme state follow the existing product behavior.
- Tab through the Storybook shell, specimen controls, and “Open Users in Tasklane” link. Confirm focus is visibly indicated by the production ring and that activating the link reaches the real mounted route with its existing auth boundary.
- Verify the production desktop table at 1280px, mobile cards at 390px, the 1023/1024px breakpoint edge, and no horizontal page overflow at 390px. Preserve loaded images and realistic text wrapping/truncation.
- Treat HTTP, assets, and connected LiveView enable/disable and loopback/Docker checks as route/runtime evidence owned by phase requirements; this UI contract adds no UI that bypasses those guards.

## Registry Safety

No component registry or third-party blocks are used. Phoenix Storybook is the native example review shell, not a registry source; no registry vetting applies.

## Checker Sign-Off

The independent recheck approved the source-faithful contract. The production “Search” label stays in its existing form context. Browser verification is pending Phase 269 execution.

- [ ] Dimension 1 Copywriting: PASS
- [ ] Dimension 2 Visuals: PASS
- [ ] Dimension 3 Color: PASS
- [ ] Dimension 4 Typography: PASS
- [ ] Dimension 5 Spacing: PASS
- [ ] Dimension 6 Registry Safety: PASS
- [ ] Dimension 7 Inventory Provenance: PASS — no external design-system inventory applies (`Tool: none`)

**Approval:** pending
