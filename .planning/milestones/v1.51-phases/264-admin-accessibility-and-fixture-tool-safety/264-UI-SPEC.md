---
phase: "264"
slug: "admin-accessibility-and-fixture-tool-safety"
status: approved
shadcn_initialized: false
preset: none
created: "2026-11-18"
amended_at: "2026-11-20"
reviewed_at: "2026-11-20"
---

# Phase 264 — UI Design Contract

> Visual and interaction contract for the audited Sigra admin states. This phase makes bounded focus and control-edge corrections and records accessibility/render evidence; it does not redesign layout or add product behavior. One owner-approved exception permits narrow text wrapping/constraining for the 255-character organization boundary so existing controls do not cause horizontal page overflow; complete visible and accessible text remains intact.

## Design System

| Property | Value |
|----------|-------|
| Tool | manual (`sg-*` cascade-layer/BEM system) |
| Preset | not applicable |
| Component library | Sigra.Admin.Components; hand-authored CSS |
| Icon library | existing inline SVG / text labels; no new icon dependency |
| Font | inherit host font through `--sg-font-sans`; code uses `--sg-font-mono` |

## Component Inventory

Enumerated by `rg -n '^  def (scope_ribbon|field_help|color_field)\\(assigns\\) do' lib/sigra/admin/components.ex` — 3 components — `sigra@1.7.2` — 2026-11-19.

This is a non-exhaustive list of existing components relevant to this phase, not a closed allowlist.

| Component | Import path | Notes |
|-----------|-------------|-------|
| `scope_ribbon/1` | `Sigra.Admin.Components` | Persistent scope indicator; retain its existing non-interactive semantics. |
| `field_help/1` | `Sigra.Admin.Components` | Existing accessible help trigger/panel behavior; preserve keyboard and Escape behavior. |
| `color_field/1` | `Sigra.Admin.Components` | Shared branding color input; use the documented control-edge and focus tokens. |

## Spacing Scale

Use existing `--sg-space-*` tokens and component sizing from the admin token reference. No spacing or layout changes are authorized by this phase.

| Token | Value | Usage |
|-------|-------|-------|
| xs | 4px | `--sg-space-1`, compact icon gaps |
| sm | 8px | `--sg-space-2`, compact element spacing |
| md | 16px | `--sg-space-4`, default element spacing |
| lg | 24px | `--sg-space-6`, section spacing |
| xl | 32px | `--sg-space-8`, larger layout gaps |
| 2xl | 48px | `--sg-space-12`, major section breaks |
| 3xl | 64px | Major page-level spacing; no new use in this phase |

This phase makes no spacing or layout changes except the owner-approved wrapping/constraining of long organization-derived labels inside the existing scope switch and command palette. Preserve current control sizing, spacing, and hierarchy while applying the existing scale contract.

## Typography

Preserve existing token assignments and host inheritance. No typography changes are in scope.

| Role | Size | Weight | Line Height |
|------|------|--------|-------------|
| Body | 16px (`--sg-text-base`) | 400 (`--sg-weight-regular`) | 1.5 (`--sg-leading-normal`) |
| Label | 14px (`--sg-text-sm`) | 400 (`--sg-weight-regular`) | 1.5 |
| Heading | 30px (`--sg-text-xl`) | 700 (`--sg-weight-bold`) | 1.1 (`--sg-leading-tight`) |
| Dense admin text | 12px (`--sg-text-xs`) | 400 (`--sg-weight-regular`) | 1.5 |

Weights used by this phase contract: regular 400 and bold 700 only.

## Color

Keep the existing theme tokens and exact Light, Dark, and System behavior. Token names remain stable; use selectors and tokens already documented in `guides/reference/admin-token-reference.md`.

| Role | Value | Usage |
|------|-------|-------|
| Dominant (60%), Light | `--sg-color-subtle` (`#F7F3EE`) | Page ground |
| Dominant (60%), Dark | Existing dark `--sg-color-subtle` theme value | Page ground |
| Secondary (30%) | `--sg-color-panel`, themed panel surface | Cards, fields, navigation surfaces |
| Accent (10%) | `--sg-color-brand` / `--sg-color-brand-strong`, themed focus/selected tokens | Existing identity, primary action, selected state and focus affordances only |
| Control edge | `--sg-color-control-edge` | Color fields, command-palette controls, and other existing control borders |
| Destructive | Existing risk token only | Destructive actions; none are added or changed in this phase |

Accent reserved for: Sigra identity, the existing primary action, selected/current navigation state, and the existing focus ring. Never apply accent to every interactive control. Use the existing 2px focus ring and 2px offset tokens. Control edges must use `--sg-color-control-edge`; divider tokens are not a substitute for a control boundary. Theme mappings are defined by the existing brand/token references; do not substitute literal colors or edit theme semantics.

Visual hierarchy (existing): The active page heading is the primary visual anchor on each audited admin surface, followed by its existing content panel as the main reading area. The current heading placement and hierarchy draw the eye first; preserve them without adding accent treatment or changing layout. Keyboard focus is a transient affordance for the focused control and does not alter the page’s visual hierarchy.

## Copywriting Contract

No product copy changes are in scope. Existing control labels and status text remain unchanged.

| Element | Copy |
|---------|------|
| Primary CTA | Existing control labels only; no new CTA introduced |
| Empty state heading | `No users found` (existing shared admin empty state; unchanged) |
| Empty state body | `Try adjusting your filters.` (existing copy; unchanged) |
| Error state | Preserve the existing accessible error/notice copy and its next-step guidance, including the existing invalid-branding-profile risk alert; no wording change in this phase |
| Destructive confirmation | None added or changed |

## UI Considerations

> Populated by the UI-consideration probe (Step 9.5) and lifted by plan-phase's UI consideration rule. These shape-rooted state checks complement the focus and control-edge contract above.

Applicable state considerations resolved: 13 covered, 7 not applicable, 0 unresolved.

The owner-approved 2026-11-20 scope amendment replaces every prior backstop below. These are
test obligations, not claims of passing evidence. Keep the no-redesign boundary: retain shell
loading/error behavior, the fixed branding palette, and the local synchronous command list;
change product behavior only if the planned deterministic evidence exposes a real gap in the
approved admin contract. Run cheap invariant/source contracts before focused Playwright; use role
locators, LiveView readiness, stable hooks, and measured geometry with no sleeps. Captures remain
current-state evidence and do not establish pixel parity.

| Category | Element(s) | Status | Resolution / Reason |
|----------|------------|--------|---------------------|
| loading | Admin navigation links and active item | ✅ covered | Route navigation uses the existing shell loading rail, never a per-link spinner. Planned deterministic evidence: source contract plus focused Playwright route-start/stop event assertions confirm the rail and shell busy state appear only for route navigation and clear on completion. |
| error | Admin navigation links and active item | ✅ covered | Route failure uses the existing shell route-error behavior: clear the loading rail, leave navigation usable, and add no per-link retry or partial menu. Planned deterministic evidence: source contract plus focused Playwright route-error event assertions confirm the cleared rail/busy state and usable role-located links. |
| overflow | Admin navigation links and active item | ✅ covered | A real organization name of 255 characters must not create horizontal page or navigation overflow. Existing scope summary/menu text wraps within a bounded control; source text and accessible name remain complete. Planned deterministic evidence: focused Playwright seeds that boundary value and measures shell/nav `scrollWidth <= clientWidth + 1` at required project viewports. |
| long-text | Admin navigation links and active item | ✅ covered | Navigation and its scope-derived context may wrap within the existing control to contain the 255-character organization name; the complete visible text and accessible name remain intact. Planned deterministic evidence: focused Playwright verifies full text/name and measured no-overflow geometry. |
| loading | Admin scope-switch control | ✅ covered | Scope switching is route navigation, so it uses the same shell loading rail and no control-local spinner. Planned deterministic evidence: the shared route-start/stop focused Playwright check proves the switch remains a normal summary/menu control while the shell rail owns progress. |
| error | Admin scope-switch control | ✅ covered | Scope-switch route failure follows the same shell route-error behavior: clear busy state and preserve the existing scope control; do not add a retry menu or partial targets. Planned deterministic evidence: the shared route-error focused Playwright check asserts the control remains reachable by role after the error event. |
| long-text | Admin scope-switch control | ✅ covered | The real 255-character organization boundary wraps within the bounded scope summary/menu; full visible/accessibility text remains complete without horizontal overflow. Planned deterministic evidence: focused Playwright creates a second organization, opens the switcher, and checks full name plus measured shell/control geometry. |
| empty | Admin branding color field | N/A | Each color field is a required-value member of a fixed complete palette, not a collection or optional media. Planned deterministic evidence: a cheap render/source invariant asserts every declared field has a value and no empty palette branch exists. |
| loading | Admin branding color field | N/A | Palette values are assigned locally with the rendered branding profile; there is no asynchronous field fetch or loading representation. Planned deterministic evidence: a cheap source/render invariant proves the fixed arrays and synchronous assigns are the only field source. |
| error | Admin branding color field | ✅ covered | An invalid branding profile retains the complete fixed palette and renders the existing actionable risk alert; the alert copy remains unchanged. Planned deterministic evidence: focused LiveView/Playwright setup of the invalid-profile path asserts `[role=alert]` and all seven fields in each Light and Dark palette. |
| partial | Admin branding color field | N/A | The contract renders complete Light and Dark fixed palettes (seven fields each), never a partially returned field set. Planned deterministic evidence: a cheap render/source invariant asserts the two complete arrays and rejects missing or extra rendered color controls. |
| long-text | Admin branding color field | N/A | Field labels are fixed product labels rather than organization- or user-supplied content; no long-label input exists in this contract. Planned deterministic evidence: a cheap source/render invariant enumerates the fixed labels and their bound inputs. |
| empty | Admin command palette input and result list | ✅ covered | A zero-result local filter renders the existing `sg-cmdk__empty` result with its established copy, not a blank dialog. Planned deterministic evidence: focused Playwright enters a guaranteed no-match query and asserts the empty row by stable class/role context. |
| loading | Admin command palette input and result list | N/A | The command list is constructed locally and filtered synchronously in the client hook; it has no remote load state. Planned deterministic evidence: a cheap hook-source contract asserts local list construction/filtering and no asynchronous fetch path. |
| error | Admin command palette input and result list | N/A | The local synchronous command list has no remote request or partial failure channel; navigation errors remain the shell-level route behavior above. Planned deterministic evidence: the same cheap hook-source contract rejects network/error-result branches in the palette renderer. |
| populated | Admin command palette input and result list | ✅ covered | An unfiltered palette shows the normal three local commands with one selected option. Planned deterministic evidence: focused Playwright opens the palette, asserts three role=`option` rows and exactly one `aria-selected=true` row, then checks keyboard selection. |
| partial | Admin command palette input and result list | N/A | Filtering returns a complete synchronous subset of the local command array, never a partially delivered remote page. Planned deterministic evidence: a cheap hook-source contract verifies filtering derives from the complete local array before render. |
| overflow | Admin command palette input and result list | ✅ covered | A 255-character organization-derived overview label wraps within its existing option so it remains usable without horizontal dialog or page overflow. Planned deterministic evidence: focused Playwright asserts full option accessible name/text and measures dialog/list/page `scrollWidth <= clientWidth + 1`. |
| zero-one-many | Admin command palette input and result list | ✅ covered | The local filter must deterministically render zero, one, and the normal three results without singular/plural copy changes or spacing redesign. Planned deterministic evidence: focused Playwright uses fixed queries and asserts 0 empty-row, 1 option, and 3 options respectively. |
| long-text | Admin command palette input and result list | ✅ covered | The organization-derived overview label wraps within the existing option and retains its complete accessible name and keyboard-selectable option semantics. Planned deterministic evidence: the long-label focused Playwright case checks full text, `role=option`, keyboard selection, and no horizontal overflow. |

## Registry Safety

| Registry | Blocks Used | Safety Gate |
|----------|-------------|-------------|
| None | None | Not applicable; no component registry is used |

## Checker Sign-Off

The 2026-11-20 state-coverage and narrow overflow amendments supersede the prior checker approval. Existing visual, theme, token, and accessibility decisions remain approved. The only layout exception is wrapping/constraining the long organization text inside the existing scope-switch and command-palette controls. The amended contract has been rechecked; see the current checker verdict below.

- [x] Dimension 1 Copywriting: no new CTA/product copy; empty/error copy remains actionable
- [x] Dimension 2 Visuals: heading remains the visual anchor; hierarchy is unchanged
- [x] Dimension 3 Color: explicit 60/30/10 allocation and constrained accent use
- [x] Dimension 4 Typography: four sizes, two weights, body line height; `--sg-text-xs` is 12px
- [x] Dimension 5 Spacing: existing scale retained; only in-control wrapping is allowed
- [x] Dimension 6 Registry Safety: no third-party registry or blocks
- [x] Dimension 7 Inventory Provenance: sourced inventory with count/version/date

**Approval:** APPROVED — 2026-11-20
