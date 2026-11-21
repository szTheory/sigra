---
phase: "262"
slug: "words-and-layout"
status: approved
reviewed_at: "2026-11-16T21:23:04.348Z"
shadcn_initialized: false
preset: none
created: "2026-11-16"
---

# Phase 262 — UI Design Contract

> Visual and interaction contract for the 4a operator support path, 4b remaining admin surfaces, and 4c generated host authentication and email copy. This contract preserves the existing `sg-*` admin system and host-owned `sigra-auth-*` boundary.

---

## Design System

| Property | Value |
|----------|-------|
| Tool | Manual project design system; Phoenix LiveView/HEEx components and CSS |
| Preset | Not applicable |
| Component library | Hand-authored `Sigra.Admin.Components`; no external component library |
| Icon library | None; status marks use the brand's own square glyphs, with visible words |
| Font | Admin inherits host sans by default; optional self-hosted Instrument Sans via `--sg-font-sans`. Code uses system monospace. Generated host auth inherits host typography and branding. |

Admin UI continues to use `sg-*` cascade layers, BEM classes, existing page archetypes and `--sg-*` tokens. Keep Light, Dark, and System theme modes. Auth pages remain host-owned and use `sigra-auth-*`; do not apply Kiln admin styles, `vt-*`, or Sigra identity to host-user screens. Preserve routes, helpers, function names, tier-1 exact strings, persisted fields, and authentication behavior. Add only the BOPS-06 presentation/CSS compatibility behavior.

### Slice and interaction contract

| Slice | Surfaces and visual hierarchy | Interaction and accessibility contract |
|-------|-------------------------------|----------------------------------------|
| **4a — support path (hard gate)** | Users list remains search-first, with its slim User health strip below filters, then result table/cards. Each user has one primary `status_mark`, followed by the existing decision-bearing `sg-status-pill` details where applicable. User detail keeps the identity header and Sessions preview first; session management remains a separate page. Session rows show type, IP, timestamp with timezone on the same line, and a clearly named revoke action. | Preserve scope and return paths. Status meaning is always visible text and does not depend on hue. All controls have visible labels, keyboard access and the established focus ring. Confirmation is an accessible modal dialog with an explicit title, consequence, Cancel, and action-specific confirm label. The 4a normalized-HTML diff in Light and Dark, contrast and axe, enumeration and lexicon checks, old-CSS compatibility, and shrinking copy baseline all pass before any 4b or 4c work starts. |
| **4b — remaining admin** | In order: per-user audit, Overview, audit index, Organizations, branding workbench labeled “Sign-in preview”, then shell. Reuse the matching list/detail/overview archetypes and existing shared components. Apply selected-row 2px edge + sunken surface and one current-tab square only where applicable; these are additive uses of Phase 261 tokens. | Keep Light/Dark/System. Selected/current state is conveyed by existing text/structure as well as color. Empty and notice language follows the admin glossary and copy rubric; replace “No flagged accounts”. Keep navigation hierarchy and scope visible, preserve all route/helper contracts. Each changed screen gets a before/after catalog entry. |
| **4c — generated auth and email** | Use “Sign in” where the rename table allows. Preserve the host's own name, logo, colors, and type on host-user pages and email; Sigra identity is absent except the permitted opt-in plain-text footer. Product name wraps at 320px and 200% zoom without midword clipping. | Preserve all frozen route/helper names, tier-1 exact msgids and authentication behavior. Forms have unique, programmatically associated labels and IDs, including passkey/email controls. Field values remain after errors. Auth-boundary messages stay generic and uniform for known and unknown identities. Email copy leads with the requested action, then states what happens if ignored. Browser and axe coverage includes every touched auth surface. |

The 4a acceptance gate is a sequencing boundary, not a visual preference: 4b and 4c must not begin until it passes. Deliver 4a, 4b, and 4c as separate PRs in that order.

---

## Component Inventory

Enumerated by `rg -c '^  def [a-z_]+\(assigns\) do' lib/sigra/admin/components.ex` — 19 HEEx components — sigra@1.7.2 — 2026-11-16.

Cross-check: `rg -l '^  def [a-z_]+\(assigns\) do' lib/sigra/admin | wc -l` finds 9 source modules containing HEEx component definitions; the primary shared component module has 19 component functions. Inventory is non-exhaustive; use another existing project component when it fits the established patterns.

| Component | Import path | Notes |
|-----------|-------------|-------|
| `empty_state/1` | `Sigra.Admin.Components` | First-use and filtered no-results presentation; pair with accurate explanatory copy and a useful clear-filters action when filters are active. |
| `notice/1`, `notice_link/1` | `Sigra.Admin.Components` | Sentence-shaped status/advisory copy; risk tone only for business harm or destructive outcomes. |
| `scope_ribbon/1` | `Sigra.Admin.Components` | Shows global or organization scope on operator pages. |
| `summary_chip/1`, `task_card/1` | `Sigra.Admin.Components` | Existing overview and metrics archetypes; do not add redundant health counts. |
| `applied_chip/1` | `Sigra.Admin.Components` | Removable filter summary contiguous with the Users filter panel. |
| `skeleton/1` | `Sigra.Admin.Components` | Existing loading placeholder; expose loading with `aria-busy` on the containing region. |
| `audit_row/1`, `audit_table_row/1`, `audit_pagination_nav/1`, `audit_empty_state/1` | `Sigra.Admin.Components` | Reuse for per-user and global audit surfaces. |
| `detail_input/1`, `color_field/1`, `preview_pair/1` | `Sigra.Admin.Components` | Existing branding workbench controls and preview. |
| Other enumerated components | `Sigra.Admin.Components` | `stat_link/1`, `stat/1`, `page_back/1`, `field_help/1`; use according to their existing page archetypes. |

---

## Spacing Scale

Use the existing 4px `--sg-space-*` grid. These values are the contract's base rhythm; retain existing 12px/20px compact component spacing where the established component calls for it. Do not add a second scale or rename tokens.

| Token | Value | Usage |
|-------|-------|-------|
| `--sg-space-1` | 4px | Icon-to-label and inline micro gaps |
| `--sg-space-2` | 8px | Compact control and status-mark gaps |
| `--sg-space-4` | 16px | Standard card/control internal spacing |
| `--sg-space-6` | 24px | Heading-to-content and section separation |
| `--sg-space-8` | 32px | Major layout group gaps |
| `--sg-space-12` | 48px | Page-level top/bottom separation |

Exceptions: preserve existing `--sg-space-3` (12px), `--sg-space-5` (20px), `--sg-space-7` (28px), and `--sg-space-10` (40px) where used by established components. Standard primary controls use the existing 44px `--sg-control-md`; icon-only actions must retain an accessible name and at least a 44px target. No new 64px token is introduced.

---

## Typography

Use existing tokens and host-inherited type. This phase has four declared sizes and two weights; the other existing token values remain available for current dense metadata and controls.

| Role | Size | Weight | Line Height |
|------|------|--------|-------------|
| Body | 16px (`--sg-text-base`) | 400 (`--sg-weight-regular`) | 1.5 (`--sg-leading-normal`) |
| Label / dense table text | 14px (`--sg-text-sm`) | 600 (`--sg-weight-medium`) | 1.3 (`--sg-leading-snug`) |
| Section heading | 23px (`--sg-text-lg`) | 600 (`--sg-weight-medium`) | 1.2 |
| Page heading | 30px (`--sg-text-xl`) | 600 (`--sg-weight-medium`) | 1.1 (`--sg-leading-tight`) |

Weights used in this phase: regular 400 and medium 600 only. Long explanatory copy uses 16px/1.5 and a maximum measure of 68ch. Status words are at least 14px and use their appropriate status token; never encode status through font treatment or color alone.

---

## Color

The percentages describe the broad neutral/brand balance, not a mandate to color every component. Keep admin colors theme-tokenized across Light, Dark, and System.

| Role | Value | Usage |
|------|-------|-------|
| Dominant (60%) | `--sg-color-subtle`: Paper `#F7F3EE` / Char `#17120F` | Admin page canvas and large quiet surfaces. |
| Secondary (30%) | `--sg-color-panel`: White `#FFFFFF` / Char Surface `#221B17`; `--sg-color-panel-alt` for nested/alternating surfaces | Cards, forms, tables, navigation, and secondary layout. |
| Accent (10%) | `--sg-color-brand`: Kiln `#C2410C` / Kiln Bright `#F08A55`; text uses `--sg-color-brand-strong` | Restrained actions and navigational emphasis. |
| Destructive | `--sg-color-risk`: `#B42318` / `#F8A39C` | Destructive controls and clear business-harm/error notices only. |

Accent reserved for: one primary action per screen, text-grade links, active current-tab label and its single 8px square, selected-row 2px rule, and the logo square. Never use Kiln as a status color, decorative bullet, status mark, or generic fill for every interactive element. Use the dedicated `--sg-status-*` tokens for status words and the prescribed mark geometry; keep each status legible without color. Control boundaries use `--sg-color-control-edge`, not the subtle divider token. Preserve focus ring contrast and the existing dark-theme AA choices.

Status mark geometry comes from `brand/BRAND.md`: one square plus its word; 20px mark in list rows and 24px on user detail. Active uses filled/check, Unconfirmed dashed frame/inner square, Locked filled/bar, Deleting outlined/quarter-filled. Runtime precedence uses existing fields: Deleting → Locked → Unconfirmed → Active. “Deleting” is an internal state name only; visible pending-deletion copy is exactly **“Deletion scheduled”** (ADR 005 Decision 6; glossary). Suspended appears only in the catalog, never as a runtime user state.

---

## Copywriting Contract

Admin copy is active, calm, specific, second-person where useful, and no more than about two sentences for notices. Never use `account` as a person noun, promise an absent control, expose implementation errors, or imply a state the model cannot produce. Auth-boundary messages remain generic and uniform across existing/unknown identities.

| Element | Copy |
|---------|------|
| Primary CTA (4a) | “Open user”; the dedicated session surface action is “Manage sessions”. |
| Empty state — Users, no records | Heading: “No users yet”. Body: “Users appear here as people register and sign in. Once users exist, you can search, filter, and open any user.” |
| Empty state — Users, filtered | Heading: “No users match this view”. Body: “No users match the active filters. Clear them to widen the result set.” CTA: “Clear all filters”. |
| Empty state — sessions | Heading: “No active sessions”. Body: “This user has no active sessions in the current scope.” |
| Empty state — audit | “No audit events yet.” Explain what event activity populates this view; do not imply a failure or show a red state. |
| Empty state — overview flagged users | Replace “No flagged accounts” with “No users need review.” Keep the “Review users” action when there are users to review. |
| Error state — operator action | Name the failed operation and the next action near its source, e.g. “Could not revoke this session. Refresh the page and try again. Contact support if this continues.” Preserve entered values. |
| Error state — auth boundary | Keep the established generic identity-safe wording, e.g. “If an account with that email exists, you’ll receive a sign-in link.” Do not reveal whether a user exists. |
| Destructive confirmation — one session | Title: “Revoke this session?” Body names the user and explains they will be signed out of this browser or device immediately and must sign in again. Buttons: “Cancel” and **“Revoke session”**. |
| Destructive confirmation — all sessions | Title: “Revoke all sessions?” Body names the user, says all active sessions across devices end immediately, and notes they must sign in again. Buttons: “Cancel” and **“Revoke all sessions”**. |
| Successful revocation | “Session revoked.” / “All active sessions revoked.” Use visible persistent feedback for security-weight actions. |

The confirmation dialog names the affected user and concrete consequence. Use `role="dialog"`, `aria-modal="true"`, a programmatic title, keyboard-operable Cancel/confirm, visible focus, and return focus to the invoking control after dismissal. Keep the confirm copy distinct from the button label. “Unlock below” must describe the actual available action; do not add an unlock control. No deletion action or Suspended runtime state is added by this phase.

---

## UI Considerations

Applicable state considerations: 22 total; 18 covered explicitly, 4 require backstop evidence, 0 unresolved, and 0 unclassified. Empty/error copy remains in the Copywriting Contract above; these rows define the state behavior and verification.

| Category | Element(s) | Status | Resolution / Reason |
|----------|------------|--------|---------------------|
| empty | 4a operator support | ✅ covered | Users and sessions use the named first-use and filtered empty states in the Copywriting Contract; filtered results offer “Clear all filters”. |
| loading | 4a operator support | ✅ covered | Keep page identity and scope stable, set aria-busy on the loading region, and use the existing skeleton pattern. |
| error | 4a operator support | ✅ covered | Name the failed operation and next action, preserve filters/form values, and expose a retry path. |
| populated | 4a operator support | ✅ covered | Keep the Users page search-first; detail shows identity and a bounded session preview; sessions retain type, IP, zoned timestamp, and revoke action. |
| partial | 4a operator support | ✅ covered | Keep available identity/session facts visible; missing activity or IP uses the stated fallback copy. |
| overflow | 4a operator support | 🧪 backstop | A deterministic browser fixture with long email, organization name, and status text keeps content inside rows/cards and leaves row actions visible. |
| zero-one-many | 4a operator support | ✅ covered | Zero uses named empty copy, one uses singular wording, and many use plural wording with existing pagination. |
| long-text | 4a operator support | 🧪 backstop | Browser coverage at 320px and 200% zoom verifies long identity/scope values wrap without clipping labels or controls. |
| empty | 4b admin pages | ✅ covered | Overview and collection empty states use the Copywriting Contract, explain what populates each collection, and offer only in-scope actions. |
| loading | 4b admin pages | ✅ covered | Existing skeleton/progressive loading keeps headers and scope stable and marks the containing region aria-busy. |
| error | 4b admin pages | ✅ covered | Admin action errors identify the failed operation and next step near its source, preserving current scope and values. |
| populated | 4b admin pages | ✅ covered | Per-user audit comes first; remaining pages reuse documented list/detail/overview compositions and shared components. |
| partial | 4b admin pages | ✅ covered | Available audit/organization facts remain visible when optional details are absent; unknowns use established fallbacks. |
| overflow | 4b admin pages | ✅ covered | Long prose wraps within 68ch; identifiers wrap within their own cells without widening the page. |
| zero-one-many | 4b admin pages | ✅ covered | Collections use named empty states at zero and existing singular/plural and pagination patterns at one or many. |
| long-text | 4b admin pages | ✅ covered | Audit details, notices, and branding preview copy wrap at the specified measure; identifiers stay inside their cells. |
| empty | 4c host auth and email | ✅ covered | Auth forms open with visible, explicitly labeled empty fields; email copy remains action-first. |
| loading | 4c host auth and email | ✅ covered | Keep forms and labels visible during submit, prevent duplicate submission, and announce progress politely. |
| error | 4c host auth and email | ✅ covered | Identity-boundary forms use generic wording for known and unknown identities and preserve entered values. |
| partial | 4c host auth and email | ✅ covered | Validation errors preserve entered field values and retain unique, programmatically associated labels and IDs. |
| overflow | 4c host auth and email | 🧪 backstop | Browser coverage at 320px and 200% zoom verifies generated auth content keeps controls reachable without page-level clipping. |
| long-text | 4c host auth and email | 🧪 backstop | Browser coverage verifies long product names and email copy wrap without midword clipping or loss of action links. |

<!-- Status vocabulary (locked by probe-core projectTruths):
     ✅ covered   → a plain truth string lifted into must_haves.truths
     🧪 backstop  → a flat scalar { statement, verification: backstop }; at verify time, no explicit
                    evidence → insufficient_spec → human_needed (never a silent pass, #1154)
     ⚠ unresolved → an explicit planner assumption (surfaced, never silently dropped)
     Rows are REPLACED (not appended) on a probe re-run — idempotent. -->

---

## Registry Safety

| Registry | Blocks Used | Safety Gate |
|----------|-------------|-------------|
| None | None | Not applicable; no third-party component registry or package is introduced. |

---

## Checker Sign-Off

- [x] Dimension 1 Copywriting: PASS
- [x] Dimension 2 Visuals: PASS
- [x] Dimension 3 Color: PASS
- [x] Dimension 4 Typography: PASS
- [x] Dimension 5 Spacing: PASS
- [x] Dimension 6 Registry Safety: PASS
- [x] Dimension 7 Inventory Provenance: PASS

**Approval:** approved — all seven dimensions passed.
