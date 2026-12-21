---
phase: "273"
slug: "registration-reactivation-and-reset-requests"
status: draft
shadcn_initialized: false
preset: none
created: "2026-11-22"
---

# Phase 273 — UI Design Contract

> Visual and interaction contract for generated-host registration, account reactivation, and password-reset requests. This is a proof-first phase: preserve the current generated auth interface and change it only when an approved browser journey reproduces a defect.

---

## Design System

| Property | Value |
|----------|-------|
| Tool | Manual, project-owned Phoenix/HEEx auth templates and CSS |
| Preset | Not applicable |
| Component library | Local generated helpers plus Phoenix CoreComponents; no installed UI library |
| Icon library | None required by these auth compositions |
| Font | Current generated system sans stack: `ui-sans-serif`, system UI, and platform fallbacks; host applications may customize generated code |

Keep the generated `sigra-auth-*` classes and public `--sigra-auth-*` variables, host-provided `Sigra.Branding` profile, and Light, Dark, and System modes. Generated user pages show the host application's name, logo, and colors; do not add Sigra's logo or brand to end-user auth screens. Keep the existing native form controls, Phoenix validation behavior, and flash/status presentation. Do not migrate these pages to the admin `sg-*` system or change unrelated public `--sg-*` tokens.

Kiln brand provenance: `brand/BRAND.md` v2.0 (2026-11-13) and `brand/tokens.json`. The book calls for plain, specific, calm copy, status words before color, and no Sigra brand on another application's user screens. Its light Kiln/Paper/Soot colors and dark Kiln Bright/Char/Chalk colors remain the brand reference for Sigra-owned surfaces. For generated auth pages, `Sigra.Branding` is the host's source of truth; preserve the current `sigra_auth.css` fallback values and do not replace them with the Kiln token values.

This phase adds browser proof, not a new visual direction. Preserve current layout, copy, typography, color, and interaction styling unless a covered journey reproduces a defect that blocks completion or hides feedback.

---

## Component Inventory

Could not enumerate: this is a manually authored Phoenix/HEEx generator with no installed UI component package or package export map; `components.json` is absent and the generated building blocks are local.

The following project-local building blocks are already used by generated auth templates. This table is non-exhaustive, not a closed allowlist.

| Component | Import path | Notes |
|-----------|-------------|-------|
| `sigra_auth_page` | `{WebModule}.SigraAuthComponents`, `priv/templates/sigra.install/core/sigra_auth_components.ex` | Owns the host-branded page frame, theme behavior, and shared flash/status presentation. |
| `sigra_auth_button` | `{WebModule}.SigraAuthComponents`, `priv/templates/sigra.install/core/sigra_auth_components.ex` | Keeps generated auth button styling independent of host CoreComponents button styles. |
| `input` / `header` | `{WebModule}.CoreComponents` | Existing Phoenix components for labeled fields, validation feedback, and headings. Keep visible labels and field associations. |
| Native links and form controls | Phoenix/HTML in generated registration, reset-request, and reactivation templates | Preserve normal browser keyboard and submission semantics; the optional passkey enrollment control remains a labeled checkbox. |

---

## Spacing Scale

Declared values for any new spacing introduced by a reproduced fix (all multiples of 4):

| Token | Value | Usage |
|-------|-------|-------|
| xs | 4px | Icon or inline-control gaps |
| sm | 8px | Compact element spacing |
| md | 16px | Default form and section spacing |
| lg | 24px | Group spacing |
| xl | 32px | Major group separation |
| 2xl | 48px | Large separation |
| 3xl | 64px | Page-level separation |

Exceptions: current `--sigra-auth-space-3` is 12px; generated page and panel padding also uses responsive `clamp()` values. Preserve these existing values. Do not normalize the layout to a new spacing scale in this phase.

---

## Typography

| Role | Size | Weight | Line Height |
|------|------|--------|-------------|
| Body | 16px | regular 400 | 1.5 |
| Label / control | 16px | bold 700 | 1.5 |
| Heading | 24.8–32px (`clamp(1.55rem, 3vw, 2rem)`) | bold 700 | 1.12 |
| Display | Not used on these screens | — | — |

This carries forward the approved Phase 272 semantic type contract for any targeted fix. The existing generated auth CSS remains the rendered-style authority; do not normalize host typography or introduce a font/type-scale migration here.

---

## Color

| Role | Value | Usage |
|------|-------|-------|
| Dominant (60%) | `--sigra-auth-bg`; current fallback: light `#f7f4ee`, dark `#171614` | Page background |
| Secondary (30%) | `--sigra-auth-surface`; current fallback: light `#ffffff`, dark `#211f1c` | Auth panel and input surfaces |
| Accent (10%) | `--sigra-auth-accent`; current fallback: light `#c2410c`, dark `#F08A55` | Main action, links, selected checkbox, and visible focus ring |
| Destructive | `--sigra-auth-risk`; current fallback: light `#b42318`, dark `#f8a39c` | Error status only; this phase has no destructive action |

Accent reserved for: the primary action on each generated auth screen, navigation links, selected passkey-enrollment checkbox state, and focus indication. Host `Sigra.Branding` values override fallbacks. The 60/30/10 split describes the existing surface roles and does not authorize palette or panel-proportion changes.

---

## Copywriting Contract

Preserve exact current generated copy and generic account-discovery behavior. The following messages are user-visible assertions for this phase; only change copy when a covered flow proves that it fails to explain a necessary correction or next step.

| Element | Copy |
|---------|------|
| Registration primary CTA | “Create an account” |
| Reactivation primary CTA | “Cancel deletion and keep my account” |
| Reset-request primary CTA | “Send reset instructions” |
| Empty state heading | No separate empty-data state. Untouched registration and reset-request forms show their existing screen heading and labeled empty controls. |
| Empty state body | No empty-state panel or empty-results copy; the form and the existing sign-in/navigation links remain available. |
| Registration success / next step | “If an account can be created for this email, check for any confirmation instructions, then sign in.” |
| Registration error | “We couldn't create your account. Check the highlighted fields and try again.” |
| Reactivation status / next step | “Your account is scheduled for deletion on {date}. Finalization will follow the configured deletion strategy.” Keep “If you'd like to keep your account, you can cancel the deletion now.” and the “I understand, sign me out” choice visible. |
| Reactivation success | “Account deletion cancelled. Your account is active again.” |
| Reactivation rejection / error | Impersonation: “You can't change account security settings while impersonating.” Other failure: “Something went wrong while processing your request. Please try again.” |
| Reset-request helper | “Enter your email and we'll send you a reset link.” |
| Reset-request success / next step | “If your email is in our system, you will receive reset instructions shortly.” Known and unknown addresses must receive equivalent user-visible feedback. |
| Reset-request error | “We couldn't send your request right now. Please try again later.” Malformed input must retain a clear field correction path. |
| Destructive confirmation | None. Reactivation keeps the account or signs out; neither action deletes data. Do not add an unneeded confirmation dialog. |

The registration passkey option, when enabled by the host configuration, keeps its existing label “Add a passkey after creating your account” and helper “After confirming your email, you will continue to passkey setup.” The LiveView pending labels remain “Creating account...” and “Sending...”.

---

## UI Considerations

Applicable state considerations resolved: 4 covered, 3 backstop, 0 unresolved; 1 non-applicable.

| Category | Element(s) | Status | Resolution / Reason |
|----------|------------|--------|---------------------|
| empty | Untouched registration and reset-request forms | ✅ covered | The initial state has visible, associated field labels and the existing screen heading; there is no empty collection or separate empty-state panel. |
| loading | LiveView registration and reset-request submissions | 🧪 backstop | After submit, verify the existing disabled/pending labels (“Creating account...” and “Sending...”) remain understandable and prevent duplicate activation while the request is in flight. Controller-only forms use their normal document submission flow. |
| error | Registration validation, malformed reset input, reactivation rejection | ✅ covered | Correct invalid fields or explain retry/next step using the Copywriting Contract; verify feedback is visible and announced through the existing status/alert semantics. |
| populated | Registration acknowledgement, reset acknowledgement, grace-period account | ✅ covered | Verify valid requests show the documented generic next step and the deterministic reactivation fixture shows the scheduled outcome and both available choices. |
| partial | Field errors and optional passkey enrollment | ✅ covered | Keep field-level correction feedback attached to its field; show the enrollment checkbox only when host configuration enables it, with its current label and helper. |
| overflow | Auth panel, actions, status text | 🧪 backstop | At 320 CSS px and at the project's 200% zoom simulation, labels, host branding, dates, and feedback wrap without horizontal page overflow or clipped focus. |
| zero-one-many | None | dismissed | These screens have no result collection or count-dependent UI. |
| long-text | Host product name, scheduled date, and feedback | 🧪 backstop | Verify long host-provided branding and the longest relevant status copy wrap inside the panel and do not displace or hide the available next action. |

### Route and mode boundary

| Journey | Core LiveView install | Controller-only (`--no-live`) install |
|---------|-----------------------|-----------------------------------|
| Registration | Present; cover the host's passkeys-off and passkeys-enabled configuration | Present; cover both emitted passkey configurations |
| Password-reset request | Present; generic request feedback | Present; generic request feedback |
| Reactivation | Present for an authenticated account in the deletion grace period | Not emitted; record this boundary and do not add a controller-mode route |

Token completion pages are Phase 274 scope. Signed-in security settings are Phase 275 scope. This contract covers request/acknowledgement behavior only, not email-client rendering.

### Interaction and accessibility contract

- Rehearse each public journey from the generated sign-in screen as a first-time visitor. Try the visible registration or reset action before entering data; preserve the current route and copy.
- For registration, exercise invalid submission, correction, and a valid request through the confirmation-instructions acknowledgement. Keep form submission and error feedback keyboard reachable.
- For reactivation, use a deterministic grace-period account. Confirm the scheduled outcome is understandable, keyboard-activate both keep-account and sign-out choices, and verify active access plus success feedback after reactivation. Rejected actions must expose the existing next-step/error message.
- For reset requests, exercise malformed and valid addresses, then compare known/unknown address feedback. Use a local deterministic delivery fixture; do not consume a reset token in this phase.
- In every emitted mode and passkey configuration, verify visible labels point to exactly one input, all rendered IDs are unique after meaningful state changes, and errors/success feedback are perceivable without relying on color alone.
- Run targeted axe on each in-scope screen after meaningful interactions, including validation/error, success acknowledgement, and reactivation outcome states. Keep generated-host browser results as the source of proof.
- Use role/label selectors or stable hooks, wait for actual response or LiveView readiness, and do not use fixed sleeps. Retain visible keyboard focus and the current Light, Dark, and System behavior at the narrow-width checkpoints.
- Make a production UI fix only for a defect reproduced by one of these approved journeys; do not add broad restyling, localization, new auth capability, a registry, or broad Storybook coverage. Add a Storybook case only when it makes a covered state easier to review.

Source basis: `273-CONTEXT.md`, Phase 273 success criteria in `ROADMAP.md`, `REQUIREMENTS.md` AUTHUI-06, Phase 272 approved UI contract, and generated templates `registration_live.ex`, `registration_html.ex`, `reactivation_live.ex`, `reset_password_live.ex`, `reset_password_html.ex`, `sigra_auth_components.ex`, and `sigra_auth.css`. No phase `RESEARCH.md` was requested for v1.53; the user explicitly selected requirements-driven scope.

---

## Registry Safety

| Registry | Blocks Used | Safety Gate |
|----------|-------------|-------------|
| shadcn official | None | Not applicable; this is not a React/shadcn project. |
| Third-party registries | None | None declared or used. |

---

## Checker Sign-Off

- [ ] Dimension 1 Copywriting: PASS
- [ ] Dimension 2 Visuals: PASS
- [ ] Dimension 3 Color: PASS
- [ ] Dimension 4 Typography: PASS
- [ ] Dimension 5 Spacing: PASS
- [ ] Dimension 6 Registry Safety: PASS
- [ ] Dimension 7 Inventory Provenance: PASS

**Approval:** pending
