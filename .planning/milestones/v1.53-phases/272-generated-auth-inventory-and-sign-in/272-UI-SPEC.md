---
phase: "272"
slug: "generated-auth-inventory-and-sign-in"
status: approved
shadcn_initialized: false
preset: none
created: "2026-11-22"
reviewed_at: "2026-11-22"
---

# Phase 272 — UI Design Contract

> Visual and interaction contract for the generated sign-in compositions. The auth inventory is a planning artifact and introduces no user-facing surface.

---

## Design System

| Property | Value |
|----------|-------|
| Tool | Manual, project-owned Phoenix/HEEx auth templates and CSS |
| Preset | Not applicable |
| Component library | Local generated helpers plus Phoenix CoreComponents; no installed UI library |
| Icon library | None required by the login compositions |
| Font | Current generated system sans stack: `ui-sans-serif`, system UI, and platform fallbacks; the host may customize generated code |

The sign-in screen uses the host's `Sigra.Branding` profile for its product name, logo, colors, and theme. Keep Light, Dark, and System modes, native `<details>/<summary>` disclosure, and the existing `sigra-auth-*` classes and `--sigra-auth-*` variables. Do not add Sigra's own logo or convert the screen to the admin `sg-*` system. Preserve all public `--sg-*` token names elsewhere in the project.

The phase is proof-first. Existing layout, copy, fonts, color values, and component styling remain the visual source of truth. Change them only when a browser flow reproduces an interaction or accessibility defect.

---

## Component Inventory

Could not enumerate: this is a manually authored Phoenix generator with no installed UI component package or package export map.

The following project-local building blocks are already used by the generated login template; this list is non-exhaustive.

| Component | Import path | Notes |
|-----------|-------------|-------|
| `sigra_auth_page` | `{WebModule}.SigraAuthComponents` from `priv/templates/sigra.install/core/sigra_auth_components.ex` | Owns the host brand frame, theme, flash status, and optional support/privacy/terms links. |
| `sigra_auth_button` | `{WebModule}.SigraAuthComponents` from `priv/templates/sigra.install/core/sigra_auth_components.ex` | Keeps generated auth buttons independent of host CoreComponents button styling. |
| `input` | `{WebModule}.CoreComponents` | Keep visible labels associated with the rendered input and preserve stable IDs. |
| Native disclosure | HTML `<details>/<summary>` in `login_html.ex` | Reveals the alternate sign-in methods without a custom disclosure widget or LiveView state. |

---

## Spacing Scale

Declared values for any new spacing introduced by a reproduced fix (all multiples of 4):

| Token | Value | Usage |
|-------|-------|-------|
| xs | 4px | Icon or inline-control gaps |
| sm | 8px | Compact control spacing |
| md | 16px | Default form and section spacing |
| lg | 24px | Group spacing |
| xl | 32px | Major group separation |
| 2xl | 48px | Large separation |
| 3xl | 64px | Page-level separation |

Exceptions: existing `--sigra-auth-space-3` is 12px; the generated page and panel use responsive `clamp()` padding. Preserve these current values. This phase does not normalize the layout to a new spacing scale.

---

## Typography

| Role | Size | Weight | Line Height |
|------|------|--------|-------------|
| Body | 16px | regular 400 | 1.5 |
| Label / control | 16px | bold 700 | 1.5 |
| Heading | 24.8–32px (`clamp(1.55rem, 3vw, 2rem)`) | bold 700 | 1.12 |
| Display | Not used on sign-in | — | — |

The table defines the two semantic weights and existing size roles for this contract. Keep the current generated auth CSS as the authority for rendered typography; do not normalize host typography or introduce a font or type-scale migration in this phase.

---

## Color

| Role | Value | Usage |
|------|-------|-------|
| Dominant (60%) | `--sigra-auth-bg`; current fallback: light `#f7f4ee`, dark `#171614` | Page background |
| Secondary (30%) | `--sigra-auth-surface`; current fallback: light `#ffffff`, dark `#211f1c` | Auth panel and input surfaces |
| Accent (10%) | `--sigra-auth-accent`; current fallback: light `#c2410c`, dark `#F08A55` | Primary CTA, links, disclosure summary, selected checkbox, and visible focus ring |
| Destructive | `--sigra-auth-risk`; current fallback: light `#b42318`, dark `#f8a39c` | Error status only; no destructive action is present in this phase |

Accent reserved for: the configured primary sign-in action, links, the native disclosure summary, selected checkbox state, and focus indication. `Sigra.Branding` overrides the fallback colors for host applications; preserve that behavior and the current token names. The 60/30/10 split describes the existing surface roles and does not authorize changing the palette or panel proportions.

---

## Copywriting Contract

| Element | Copy |
|---------|------|
| Primary CTA | Passkey-primary enabled: “Continue with a passkey”. Otherwise: “Email me a sign-in link”. |
| Empty state heading | No separate empty-data state. The untouched form shows “Sign in”. |
| Empty state body | No separate empty-state body. The sign-in page shows “New here?” and the “Create an account” link. |
| Error state | Preserve generated passkey status copy: “Passkeys aren't available in this browser.”, “Passkey sign-in was canceled.”, “That passkey request timed out.”, or “We couldn't finish passkey sign-in. Try again or use another way to continue.” Keep the status announced and leave alternate methods available. |
| Destructive confirmation | None; this sign-in phase has no destructive action. |

Keep the existing disclosure label “Other ways to sign in” and the alternate-method labels. Do not broaden this phase into auth copy editing or localization.

---

## UI Considerations

Applicable state considerations resolved: 3 covered, 3 backstop, 1 dismissed. Populated-state review is not applicable because sign-in has no list or media collection.

| Category | Element(s) | Status | Resolution / Reason |
|----------|------------|--------|---------------------|
| empty | Sign-in forms | ✅ covered | A blank form is the expected initial state; the heading and configuration-specific primary action are visible without requiring input. |
| loading | Passkey primary action and status region | 🧪 backstop | Keep the existing polite live region and do not add a spinner or progress overlay. Browser proof should exercise the pending-to-result path while retaining the native disclosure as the separate alternate-method control. |
| error | Passkey attempt and alternate-method disclosure | ✅ covered | Unsupported, canceled, timed-out, and generic failures use the existing status copy; after cancellation or unavailability, the visitor can open and use an alternate method. |
| partial | Email/password forms and configuration-gated methods | ✅ covered | Each visible field keeps its own visible label and stable ID. The passkeys-off and passkey-primary compositions keep their existing form order and host validation behavior. |
| overflow | Host brand frame and sign-in controls | 🧪 backstop | At narrow widths and zoom, long host names, labels, and status messages wrap without clipping or horizontal page overflow; focus remains visible. |
| zero-one-many | None | dismissed | The sign-in surface has a fixed set of configured methods, not a result collection, so collection-count states do not apply. |
| long-text | Host product name, labels, and passkey status | 🧪 backstop | Keep long host-provided content readable and wrapped inside the panel; preserve the existing `overflow-wrap` and control sizing behavior. |

Interaction contract:

- On a fresh passkey-primary page, the passkey action is visible and can be tried before credentials are entered. “Other ways to sign in” exposes the configured email-link, password, and optional work sign-in methods with pointer or keyboard.
- The disclosure is closed initially and uses native keyboard behavior. Revealing and dismissing it must not duplicate IDs; visible labels must remain associated with their controls in both states.
- On a fresh passkeys-off page, keep the existing email-link primary action and the password/optional work sign-in methods inside the same disclosure.
- A canceled or unavailable passkey attempt leaves a usable alternate method. Keep `aria-live="polite"` for passkey status feedback and preserve normal host form-submission feedback.
- Retain the existing passkeys-off keyboard, theme/reflow, and axe coverage. Keep generated-host browser evidence distinct from the example-app passkey reference. Use role/label locators or stable hooks and no fixed sleeps; wait for the actual page/control readiness. Login is controller-rendered, so do not require a LiveView connection gate on this screen.
- Rehearse the first visible action with untouched inputs, then the likely cancellation/unavailable failure sequence, at the supported theme and narrow-width checkpoints. Apply a production UI fix only when one of these approved flows reproduces the defect.

Source basis: `272-CONTEXT.md` and Phase 272 success criteria; `priv/templates/sigra.install/core/login_html.ex`, `sigra_auth_components.ex`, `sigra_auth.css`, and `passkeys/passkey_browser.js`. `test/example/priv/playwright/tests/passkey-login.spec.ts` is an example-app behavioral reference, not generated-host proof. No phase `RESEARCH.md` exists.

---

## Registry Safety

| Registry | Blocks Used | Safety Gate |
|----------|-------------|-------------|
| shadcn official | None | Not applicable; this is not a React/shadcn project. |
| Third-party registries | None | None declared or used. |

---

## Checker Sign-Off

- [x] Dimension 1 Copywriting: PASS
- [x] Dimension 2 Visuals: FLAG — visual hierarchy (non-blocking)
- [x] Dimension 3 Color: PASS
- [x] Dimension 4 Typography: PASS
- [x] Dimension 5 Spacing: PASS
- [x] Dimension 6 Registry Safety: PASS
- [x] Dimension 7 Inventory Provenance: FLAG — component inventory provenance (non-blocking)

**Approval:** approved 2026-11-22
