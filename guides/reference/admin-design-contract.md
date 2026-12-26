# Sigra Admin Design Contract

This document is the durable, citable authority for the Sigra admin UI component system. It satisfies requirement **COMP-03** and constrains Phases 155–160. The governing principle is **same job → same component**: when two places in the admin UI do the same job, they must use the same component. This document defines what those jobs are, which component wins, and when NOT to use each component.

All entries document **current reality** and **already-locked winners** only. No new design calls are made here.

## v1.36 Brand And Theme Addendum

The v1.36 admin brand pass preserved the v1.34 component contract while bringing brand treatment into admin chrome. The system the admin chrome is being aligned to is the v1.51 brand book in `brand/`.

- The `sg-*` token layer remains the admin UI source of truth. Token names stay, and class names should not churn unless there is a deliberate migration. Admin token values follow `brand/tokens.json` after the Phase 261 Kiln migration.
- The admin shell owns Sigra identity. Shipped lockups use the book's v2.0 assets in `brand/assets/logo/`; never use a placeholder tile or a black wordmark on dark surfaces.
- Admin supports Light, Dark, and System. Explicit Light/Dark choices set `data-sg-admin-theme` on the document root and `data-theme` on `.sg-admin-shell`; System removes the override and follows `prefers-color-scheme`.
- Theme controls are shell-level utilities, not page content. They must be reachable by keyboard, expose selected state, and persist without server state.
- New visual polish must be routed through reusable `sg-*` primitives or `Sigra.Admin.Components`; one-off padding, radius, hover, and color fixes are contract drift.
- Browser coverage must include theme behavior, no broken brand assets, and axe checks on curated admin checkpoints.

See also: [Admin UI Principles](admin-ui-principles.md).

---

## Job -> Component Mapping

### Canonical Component: stat_link

| Property                 | Value                                                                                                                                                                                                                                                                                                                 |
| ------------------------ | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Job**                  | Numeric KPI with a navigation destination. Used when a count itself is an entry point into a filtered view. Always a real `<a>` element.                                                                                                                                                                              |
| **Winning markup / CSS** | `<a href={@href} class="sg-metric-link"><span class="sg-metric-link__label">{@label}</span><span class="sg-metric-link__value">{@value}</span></a>` — CSS classes: `sg-metric-link`, `sg-metric-link__label`, `sg-metric-link__value`. Kept for future count-as-link use; not part of the current Overview archetype. |
| **ARIA role(s)**         | Native `<a>` — inherits link semantics. No additional ARIA needed. Screen readers announce the link text (label + value).                                                                                                                                                                                             |
| **Motion spec**          | Hover: `box-shadow` lift transition at 140ms `var(--sg-ease)`. Not animated on keyboard focus (focus-visible uses `box-shadow` ring only). Not animated on page load.                                                                                                                                                 |
| **When NOT to use**      | Do NOT use `stat_link` for a numeric KPI that has no navigation destination — use `stat` (read-only, Phase 155 COMP-01). Do NOT use for non-numeric content.                                                                                                                                                          |

---

### Canonical Component: stat

| Property                 | Value                                                                                                                                                                                                         |
| ------------------------ | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Job**                  | Numeric KPI without navigation. Read-only posture metric. No `<a>` element. Used when a count communicates state but does not link anywhere.                                                                  |
| **Winning markup / CSS** | Markup-consolidation target — no dedicated implementation yet. Closest analog is `sg-metric-link` markup without the `<a>` wrapper. Implemented in Phase 155 (COMP-01). Do NOT invent a `.sg-stat` CSS class. |
| **ARIA role(s)**         | Static text — no interactive role. Semantics depend on container context (e.g. `<dl>` with `<dt>`/`<dd>` for labelled counts).                                                                                |
| **Motion spec**          | Not animated. Static read-only display element.                                                                                                                                                               |
| **When NOT to use**      | Do NOT use `stat` when the KPI navigates to a filtered view — use `stat_link`. Do NOT invent `.sg-stat` CSS class (only the component abstraction is canonical).                                              |

---

### Canonical Component: task_card

| Property                 | Value                                                                                                                                                                                                                                                                                                                                                          |
| ------------------------ | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Job**                  | Verb-first action prompt for a primary admin task. Forms the main action grid in the Overview archetype. Its CTA links to the action view.                                                                                                                                                                                                                     |
| **Winning markup / CSS** | `<article class="sg-card sg-card-hover sg-stack sg-stack--3"><div class="sg-stack sg-stack--2"><h2 class="sg-section-heading">{@title}</h2><p class="sg-section-copy">{@body}</p></div><div class="sg-cluster"><a href={@href} class="sg-btn sg-btn--primary">{@action}</a></div></article>`. Source: `index_live.ex:132–144`, `organization_live.ex:183–195`. |
| **ARIA role(s)**         | `<article>` (implicit sectioning element) + `<h2>` heading. The `<a>` is the interactive element with descriptive text. No additional ARIA needed.                                                                                                                                                                                                             |
| **Motion spec**          | Hover lift: `translateY(-1px)` + `box-shadow` transition at 140ms, pointer-device only via `@media (hover: hover) and (pointer: fine)`. Not animated on keyboard focus (focus-visible ring only — `box-shadow`). Not animated on page load.                                                                                                                    |
| **When NOT to use**      | Do NOT use `task_card` for informational-only content with no CTA (non-actionable cards). Do NOT use for list items or detail cards — those use `sg-card` directly without `sg-card-hover`.                                                                                                                                                                    |

---

### Canonical Component: summary_chip

| Property                 | Value                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                     |
| ------------------------ | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Job**                  | Aggregate count or boolean-state posture badge in a list-screen header or compact dashboard snapshot. Non-interactive — communicates state, not action.                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                   |
| **Winning markup / CSS** | `<dl class="sg-metric-grid"><div class="sg-metric" data-sg-metric-enhanced><dt class="sg-metric__label">…</dt><dd class="sg-metric__value"><span class="sg-metric__number">…<span class="sg-metric__unit">%</span></span></dd><dd class="sg-metric__caption">…</dd><dd class="sg-metric__subvalue">…</dd></div></dl>`. Enhanced metrics use a consistent three-line text stack: number, one-line label, optional one-line detail. Enhanced cards may add `sg-metric__icon`, SVG or text icon content (`sg-metric__icon-svg` / `sg-metric__icon-text`), `sg-metric__unit`, and `sg-metric__help`; `sg-metric__subvalue` is optional, but the enhanced CSS still reserves the same three-row internal rhythm so value/caption/detail baselines align across neighboring cards. The basic `<dt>/<dd>` form remains valid for simple metrics. |
| **ARIA role(s)**         | `<dl>` with `<dt>`/`<dd>` pairs — definition list semantics. Optional help is card-level: the metric root carries `tabindex="0"`, `aria-describedby`, and `data-sg-metric-help-root`; the help panel is `role="tooltip"` and remains supplemental, not required to understand the metric. No visible `?` trigger is rendered.                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                             |
| **Motion spec**          | Read-only metric containers do not navigate. Optional help opens on hover/focus/touch by toggling visibility only; focus uses the standard ring and pointer hover may use a subtle shadow change. Tone does not add left side bands; risk/warn semantics are conveyed by copy plus icon tone. No counter animation.                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                       |
| **When NOT to use**      | Do NOT use `summary_chip` for interactive filter state — use `applied_chip`. Do NOT use for a metric that links somewhere — use `stat_link`. Do NOT add a visible question-mark help icon; supplemental help is discoverable from the metric card itself via hover/focus/touch.                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                           |

---

### Canonical Component: applied_chip

| Property                 | Value                                                                                                                                                                                                                                                                                                                                                                                       |
| ------------------------ | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Job**                  | Active filter indicator with a clear affordance. Shows which filters are currently active above the results table. Clicking the remove link deactivates the filter.                                                                                                                                                                                                                         |
| **Winning markup / CSS** | `<span class="sg-applied-chip"><span>{chip.label}</span><a class="sg-applied-chip__remove" href={remove_chip_path(...)} aria-label={"Remove filter " <> chip.label}><span aria-hidden="true">&times;</span><span class="sr-only">remove</span></a></span>`. CSS classes: `sg-applied-chip`, `sg-applied-chip__remove`. Source: `users_index_live.ex:167–180`, `audit_user_live.ex` applied-chip cluster (post-form, contiguous with filter panel — see Audit Explorer Archetype for elevated composition). |
| **ARIA role(s)**         | Remove link has explicit `aria-label={"Remove filter " <> chip.label}`. The `&times;` glyph is `aria-hidden="true"`. `<span class="sr-only">remove</span>` provides screen-reader text fallback.                                                                                                                                                                                            |
| **Motion spec**          | `sg-applied-chip__remove` has `transition: var(--sg-transition-tone)` for hover color change (140ms). Not animated on filter-apply (keyboard-frequent interaction — per GATE-03). Not animated on page load or keyboard navigation.                                                                                                                                                         |
| **When NOT to use**      | Do NOT use `applied_chip` for non-removable state badges — use `summary_chip`. Do NOT use for navigation links.                                                                                                                                                                                                                                                                             |

---

### Canonical Component: empty_state

| Property                 | Value                                                                                                                                                                                                                                                                                    |
| ------------------------ | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Job**                  | Dashed-border centred placeholder when a list or section has zero rows. Communicates the absence of content and optionally prompts a next step.                                                                                                                                          |
| **Winning markup / CSS** | `<div class="sg-empty-state sg-stack sg-stack--3"><p class="sg-empty-state__title">...</p><p class="sg-muted sg-text-sm">...</p></div>`. CSS: `sg-empty-state` (dashed border, centred, `sg-color-line-strong`). Source: `users_index_live.ex:285`, `user_show_live.ex:188,222,252,282`. |
| **ARIA role(s)**         | No additional ARIA. The `<p class="sg-empty-state__title">` provides a semantic heading for the empty region. Screen readers announce the content inline.                                                                                                                                |
| **Motion spec**          | Not animated. Static display.                                                                                                                                                                                                                                                            |
| **When NOT to use**      | Do NOT use `empty_state` for loading states — use `skeleton`. Do NOT use in non-list contexts (e.g., inside a form or notice). Do NOT use when there is an error — use `notice` with the appropriate tone.                                                                               |

---

### Canonical Component: page_back

| Property                 | Value                                                                                                                                                                                                                                                |
| ------------------------ | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Job**                  | Single-step navigation back to a prior screen when the current leaf cannot express its path as a breadcrumb. Not used on user detail or per-user audit, where breadcrumbs carry `Users / User / Audit` hierarchy and list return context. |
| **Winning markup / CSS** | `<a class="sg-btn sg-btn--ghost sg-btn--sm" href={@return_to}><span aria-hidden="true">&larr;</span> Back to users</a>`. CSS classes: `sg-btn sg-btn--ghost sg-btn--sm`. No dedicated `page_back` CSS class.                                         |
| **ARIA role(s)**         | Native `<a>` — inherits link semantics. Arrow (`&larr;`) is `aria-hidden="true"`. Link text is descriptive ("Back to users", "Back to user").                                                                                                        |
| **Motion spec**          | Standard button hover/active transitions. Not animated on keyboard navigation. Not animated on page load.                                                                                                                                            |
| **When NOT to use**      | Do NOT use `page_back` for multi-level hierarchy — use breadcrumbs for user detail and per-user audit. Do NOT use on non-leaf screens (Overview, List).                                                                                              |

---

### Canonical Component: scope_ribbon

| Property                 | Value                                                                                                                                                                                                                                                                                                                                            |
| ------------------------ | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| **Job**                  | Adds organization-specific scope context where it clarifies the boundary being operated on. The topbar remains the global source for Global or organization scope.                                                                                                                                                                               |
| **Winning markup / CSS** | Optional `<span class="sg-scope-ribbon sg-muted sg-text-sm">{scope_copy(@admin_scope)}</span>` when organization context needs a body-level boundary cue. The topbar `sg-scope-pill` carries the active Global or organization scope throughout the shell. |
| **ARIA role(s)**         | Decorative scope copy — no additional ARIA. Screen readers read the span text inline.                                                                                                                                                                                                                                                            |
| **Motion spec**          | Not animated. Static display.                                                                                                                                                                                                                                                                                                                    |
| **When NOT to use**      | Do NOT use `scope_ribbon` for primary navigation. Do NOT replace the topbar `sg-scope-pill` with `scope_ribbon` — they serve different contexts.                                                                                                                                                                                                 |

---

### Canonical Component: field_help

| Property                 | Value                                                                                                                                                                                                                                                                                                                                                                                              |
| ------------------------ | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Job**                  | Label-adjacent explanatory help for admin form fields whose effect is not obvious from the label alone. Answers the operator's likely "what does this affect?" question without adding permanent explanatory copy below every input.                                                                                                                                                               |
| **Winning markup / CSS** | `<span class="sg-field-label-row"><label class="sg-field-label" for="...">...</label><span class="sg-field-help" data-sg-field-help-root><button type="button" class="sg-field-help__trigger" aria-label="Help: ..." aria-controls="..." aria-expanded="false" data-sg-field-help-trigger>...</button><span id="..." class="sg-field-help__panel" role="tooltip" hidden>...</span></span></span>`. |
| **ARIA role(s)**         | The trigger is a native button with an explicit accessible name, `aria-controls`, `aria-describedby`, and `aria-expanded`. The panel is non-interactive text with `role="tooltip"` and is toggled by delegated JS on hover, focus, click/tap, Escape, and outside click. Do not place the button inside a wrapping `<label>`; use explicit `for`/`id` labels.                                      |
| **Motion spec**          | Trigger color and press scale only: exact-property transitions, `scale(0.96)` on active, standard focus ring on keyboard focus. Panel visibility toggles without layout shift. No looping animation, no page-load animation, and no `transition: all`.                                                                                                                                             |
| **When NOT to use**      | Do NOT use for obvious fields where the label is enough. Do NOT put links, buttons, or other controls inside the tooltip. Do NOT use native `title` attributes for admin form help.                                                                                                                                                                                                                |

---

### Canonical Component: admin_loading_bar

| Property                 | Value                                                                                                                                                                                                                                                                                                         |
| ------------------------ | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Job**                  | Lightweight route-level feedback for admin LiveView navigation (`initial`, `patch`, `redirect`) when a view change takes long enough to be perceptible.                                                                                                                                                       |
| **Winning markup / CSS** | `<span class="sg-admin-loading-bar" data-sg-admin-loading-bar aria-hidden="true"></span>` rendered inside `.sg-admin-topbar`. JS toggles `html[data-sg-admin-page-loading="true"]`; CSS draws a 2px rail on the top edge of the sticky topbar with no layout shift.                                           |
| **ARIA role(s)**         | The rail is decorative and `aria-hidden="true"`. While route loading is active, JS sets `aria-busy="true"` on `.sg-admin-shell`; no live-region copy is announced because navigation already changes page title, breadcrumb, and heading.                                                                     |
| **Motion spec**          | Visual show is delayed 180ms to avoid flicker, then remains visible for at least 220ms. The rail fills once from `0→100%`, never loops, and uses opacity/transform only. `error`, page-cache restore, and max-active failsafe paths reset the rail. `prefers-reduced-motion: reduce` keeps a static 2px rail. |
| **When NOT to use**      | Do NOT use for local form submits, table filters, field validation, preview updates, or element-level LiveView loading events. Use button pending state, skeletons, or field-level feedback for those narrower interactions.                                                                                  |

---

### Canonical Component: notice

| Property                 | Value                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                          |
| ------------------------ | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| **Job**                  | Block-level contextual alert with semantic tone (`ok` / `warn` / `risk` / `info`). Used for summary alerts inside identity cards and scoped-attention rows.                                                                                                                                                                                                                                                                                                                                                                                                                    |
| **Winning markup / CSS** | `<div class="sg-notice" data-tone={tone}><p class="sg-text-sm">…</p></div>`. Inline next-step links inside notices use `<.notice_link>` / `.sg-notice__action`: a native underlined link, not a button row. The `sg-notice` CSS class was added in Phase 154 (COMP-04) as a byte-clone of `.sg-list-row`. Call-site migration to `<.notice>` is Phase 156 (COHR-05). Source: `user_show_live.ex:131`, `organization_live.ex:71`.                                                                                                                                               |
| **ARIA role(s)**         | Load-present notices carry **no** live-region role; tone is conveyed visually via `data-tone` and textually via copy. A live-region role is added per-call-site (via `:rest`) only for genuinely post-load dynamic notices (future Phase 157 / LAND-01). Rationale: `role="alert"` is inert on load-present content (WAI-ARIA APG); `role="status"` is for post-load updates (MDN) and risks duplicate announcements on LiveView re-render; Phoenix `flash/1` uses `role="alert"` only because it is dynamically injected with focus-management JS — not Sigra's render model. |
| **Motion spec**          | `transition: var(--sg-transition-tone)` on the notice base rule (color/background-color/box-shadow, 140ms). Inline notice actions transition text color, underline color, and focus ring only; pointer hover shifts the link color and underline color without applying a fill/background. Keyboard focus uses the focus ring, not hover animation. Not animated on initial render. Not animated on filter-apply (keyboard-frequent interaction per GATE-03). `prefers-reduced-motion` handled automatically by the universal rule at `app.css:1463–1473`.                     |
| **When NOT to use**      | Do NOT use `notice` for inline form field validation — use `sg-error` / Phoenix form error helpers. Do NOT use `notice` for persistent navigation context — use `scope_ribbon`. Do NOT use `notice` where a `sg-list-row[data-tone]` row is part of tabular/list data rather than a standalone alert.                                                                                                                                                                                                                                                                          |

---

### Canonical Component: skeleton

| Property                 | Value                                                                                                                                                                                                                                                                                    |
| ------------------------ | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Job**                  | Loading placeholder that matches the shape of the content it will replace during async data fetch. Communicates that content is loading, not absent.                                                                                                                                     |
| **Winning markup / CSS** | `<div class="sg-skeleton">` — CSS defined in `app.css`. Deferred org overview roster sections render skeleton rows while disconnected/deferred data is loading.                                                                                                                          |
| **ARIA role(s)**         | No additional ARIA on the skeleton itself. The containing section carries `aria-busy="true"` while content is loading; screen readers announce the replacement content when loaded.                                                                                                      |
| **Motion spec**          | Shimmer animation via `sg-skeleton-shimmer` `@keyframes` using `translateX` only (composite-safe, GPU-accelerated). `prefers-reduced-motion: reduce` strips the animation via the universal `animation-duration: 0.01ms !important` rule at `app.css:1463–1473`, leaving a static block. |
| **When NOT to use**      | Do NOT use `skeleton` for error states — use `notice` with `risk` tone. Do NOT use `skeleton` for empty states — use `empty_state`. Do NOT use `skeleton` for content that is available synchronously.                                                                                   |

---

### Canonical Component: timestamp

| Property                 | Value                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                       |
| ------------------------ | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Job**                  | The single renderer for every admin **datetime** (audit Occurred, session last activity, users-index activity, user-detail last seen). One server helper derives the display text, the `<time datetime>`, and the copy payload from one input, so they cannot drift.                                                                                                                                                                                                                                                        |
| **Winning markup / CSS** | `<.timestamp value={value} class="…" />` → `<button type="button" class="sg-timestamp …" data-copy={iso} data-utc={iso} aria-describedby="sg-timestamp-copy-hint"><time datetime={iso}>{utc_render}</time></button>`. `iso` is ISO-8601 UTC with the input’s full fractional precision and an explicit `Z`; `utc_render` is `YYYY-MM-DD HH:MM:SS` (24-hour, no zone). `nil` renders `<span class="sg-muted">—</span>` with no `data-copy`, no `data-utc`, and no `title`. CSS `.sg-timestamp` styles the button as text, including **`user-select: text`** so the copy-failure recovery instruction is performable. The shell renders the `<span id="sg-timestamp-copy-hint" class="sr-only">Copies the timestamp in UTC</span>` described by `aria-describedby`. |
| **ARIA role(s)**         | Native `<button>` — focusable and Enter/Space activatable. The visible `<time>` text is the accessible name; `aria-describedby` announces the copy action. No inline zone text is announced because no zone prints inline.                                                                                                                                                                                                                                                                                                  |
| **Zone authority**       | **No timestamp prints a zone inline.** The zone is stated once at the shell by the timestamp preference control, re-stated on demand by the client-written `title` (the complementary rendering: `Local: …` in UTC mode, `UTC: …` in Local mode), and carried by the copy payload's ISO `Z`. The server always renders UTC; the browser rewrites the display for Local. This is a deliberate, recorded departure from the brand book's "every time has a zone on the same line" rule.                                        |
| **Copy payload**         | `data-copy` is always the full-precision ISO-8601 UTC string with an explicit `Z`, regardless of the display preference. Copying a timestamp never copies the display text. A timestamp button must **not** carry `title="Click to copy"` — `title` is reserved for the complementary zone.                                                                                                                                                                                                                                  |
| **Type rules**           | `%DateTime{}` is shifted to UTC; `%NaiveDateTime{}` is treated as UTC; `nil` renders the em dash; **any other non-nil value raises `ArgumentError`** rather than rendering a populated-but-wrong value (T-158-01). Never reintroduce a silent empty-string catch-all.                                                                                                                                                                                                                                                       |
| **When NOT to use**      | Do NOT route **date-only** values through `timestamp` — they keep `%Y-%m-%d`: the Users-index registered date (`registered_date/1`) and the organization invitation expiry (`organization_live.ex` `format_date/1`). Do NOT use `timestamp` for the coarse relative-recency cue (`relative_activity/1`). Do NOT print a zone suffix or a 12-hour clock on any admin datetime.                                                                                                                                             |

---

## Page Archetypes

The three archetypes define how components compose into full pages. All compositions are documented from current verified LiveView implementations — current reality, not target state.

### Overview Archetype

**Source:** `index_live.ex` (Global Overview), `organization_live.ex` (Org Overview)

**Phase 157 component composition (canonical after LAND-01/02/03/04):**

```
<section class="sg-stack sg-stack--6">
  <header class="sg-page-header">                          [1] open header — locked winner per COHR-02
    <p class="sg-page-kicker">
    <h1 class="sg-page-title">
    <p class="sg-page-copy">

  <.notice tone={:risk|:ok} role="status">                [2] LOUD ALARM — first after header
    ...inline alarm content (count + deep-link or "All clear")...
  </.notice>  (:if={not @loading})

  <div class="sg-grid sg-grid--{3|2}">                    [3] PRIMARY content — task_card grid
    task_card x N

  ── Org only — demoted scoped-detail tail (below shared archetype) ──
  <section class="sg-card sg-stack sg-stack--3">          [Org] Members roster
  <section class="sg-card sg-stack sg-stack--3">          [Org] Pending invitations
```

**Org variant:** Items 1–3 are byte-coherent across Global and Org Overviews. Org appends a demoted scoped-detail tail (Members roster + Pending invitations) below the shared front-door archetype. This tail is Org-only; it is NOT part of the shared archetype. No `page_back` on Overview screens (leaf-only constraint).

**Notes:**

- Top-level admin pages use a visible page title without a breadcrumb. User leaf breadcrumbs begin at `Users` (for example, `Users / email` and `Users / email / Audit`) and sit at the top of the main content column. The topbar carries Global or organization scope; body copy adds organization-specific context when needed.
- Admin navigation is one flat list. The landing destination is labeled `Overview`; the scope pill supplies the global or organization context.
- The alarm is now `<.notice tone={:risk|:ok}>` as the first child after the header, with `role="status"` opt-in for the org post-load dynamic count (Phase 157, LAND-01).
- All `<.notice>` slot content is inline — no block children. The `notice/1` component wraps the slot in the notice text wrapper, so callers should keep copy sentence-shaped. Use `<.notice_link>` for inline notice actions such as "Review users"; reserve buttons or split action rows for heavier future alert layouts.
- Deferred data load via `connected?(socket)` gate: disconnected mount assigns `loading: true` + empty structs; connected mount runs queries inline and assigns `loading: false`. Containing `<section>` carries `aria-busy="true"` during load.
- No `page_back` on Overview screens (leaf-only constraint).
- **role="status" adjudication (v1.34 close):** The alarm notice uses `role="status"` as an opt-in live-region attribute for the post-load dynamic count. This is intentional — `role="status"` is the correct ARIA live-region for polite post-load count updates on Overview screens (as opposed to `role="alert"` which is reserved for interrupting content). Resolved: no code change needed. Ratified at v1.34 close.
- **Dark WCAG-AA resolution (v1.34 close; value updated by the Kiln token migration):** The dark `--sg-color-brand-strong` token was lightened in Phase 160 (D-06) to clear WCAG-AA on dark brand-soft backgrounds. The Kiln migration replaced that lightened value with Kiln Bright `#F08A55`, which clears 4.5:1 on the dark grounds and on that tint, and the label on a dark Kiln Bright fill is Char (`--sg-color-on-brand`). The current values and the reasoning are in `admin-token-reference.md` (Dark AA Remediation Note).

---

### List Archetype

**Source:** `users_index_live.ex`

**Search-first composition:**

```
<main class="sg-admin-main">
  <section class="sg-stack sg-stack--6">
    <header class="sg-page-header sg-page-header--users">
      <h1>                                        Users
      <section class="sg-user-health--compact" aria-label="User health summary">
        <dl class="sg-metric-grid sg-metric-grid--compact">
          <.summary_chip> Total users
          <.summary_chip> Locked users
          <.summary_chip> Deletion scheduled

    <.scope_ribbon>                                organization scope only

    <form role="search" aria-label="User search" class="sg-stack sg-stack--3">
      <div class="sg-search-row">                 Search input + Submit + one Clear filters action
      <div class="sg-cluster sg-cluster--start">  applied filter chips (query stays in the input)
      <div class="sg-stack sg-stack--3">          “More filters” disclosure + status and advanced filters

  <div data-testid="admin-users-desktop-results" class="sg-table-panel sg-show-desktop">
    <table class="sg-table">                    User / Status / Organizations / Activity / Action
      <.user_name_stack> and <.user_status_cluster> are shared with mobile rows

  <div data-testid="admin-users-mobile-results" class="sg-stack sg-show-mobile">
    <article :for={row <- @rows} class="sg-card">
      <.user_name_stack>
      <.user_status_cluster>
      <dl class="sg-kv">                        org / activity / registered / extra_columns

  <.empty_state>                                zero-row state
  <nav>                                         pagination (only when multi_page?)
```

The visible Users title leads the page; the compact metrics sit in a short,
left-aligned group directly below it instead of stretching across the content
width. Their full labels remain
available to assistive technology while short captions stay visible. The strip
omits percentage subvalues so search stays close to the header. Search text is
not repeated as a chip, one Clear filters action resets the whole query, and
status plus advanced filters stay inside the disclosure. On the global Users
index, the topbar's Global pill carries scope, so no second global-scope line is
rendered in the page body. Organization scope keeps its boundary copy.

**Notes:**

- **Search remains primary:** The compact summary is part of the page header; it does not become a separate dashboard section or push the search field below large metric cards. The Search label is the visible task cue; there is no extra “Find users” heading.
- **Filters stay open:** The users search form has spacing between controls without the filter-panel card surface. Single-page result sets have no count summary; paginated results retain their range and page information.
- **Applied chips contiguous with the search controls (D-01):** The applied-chip row sits directly inside `<form>` below the search row — it is not a detached sibling after `</form>`. Chips are navigation-only `<a>` tags (no named inputs) so the GET form submission is unaffected (D-02).
- **Slim metric strip (D-03):** The User health section emits exactly 3 summary chips: Total (neutral), Locked (risk), Deletion scheduled (warn). The compact header shows each count with its short label and omits percentage subvalues; standalone health views may retain those details. Coverage KPIs (Confirmed, MFA, Passkeys) are omitted from the list view — they would add noise without decision value in a scan context.
- **Reduced pill vocabulary (D-04):** `status_pills/1` emits only decision-bearing signals: Unconfirmed (warn), No MFA (warn), Locked (risk), Deletion scheduled (warn). The always-present "Confirmed" branch is dropped — absence of Unconfirmed implies confirmed.
- **`<.user_row_fields>` DRY note (D-05):** Two private field-slice function components — `user_name_stack/1` (name/email/id identity stack) and `user_status_cluster/1` (status pills + extra_badges) — are each authored once and called from both the desktop `<td>` and the mobile `<article>`. The desktop `<td>` boundaries and mobile card shell are layout-specific; all inner field content is shared.
- **Five-column order FROZEN (D-06):** Desktop table columns are: User / Status / Organizations / Activity / Action. This order is frozen and must not change without updating the `td:nth-child(3)/(4)` positional selectors in `admin-design.spec.ts:assertUserResultEquivalence` in the same change.
- **Host seams preserved (D-07):** `extra_badges` is rendered inside `user_status_cluster/1` (called from both layouts). `extra_columns` is rendered in the layout-specific shells (desktop activity `<td>` and mobile `dl`). Both seams are preserved in both layouts.
- **Page header stays low ceremony:** Top-level Users has a visible `Users` H1 and no redundant Overview breadcrumb, “User operations” kicker, or “User health” heading. Keep compact metrics in a short group directly below the title, and leave search text in its input instead of repeating it as a chip.

---

### Detail Archetype

**Source:** `user_show_live.ex`

**Task-oriented component composition:**

```
<section class="sg-stack sg-stack--5">
  <.scope_ribbon>

  <header class="sg-page-header sg-page-header--user-detail">
    <div class="sg-user-detail-heading">
      <h1 class="sg-page-title">                  [display_name || email]
      <.status_mark size="detail">                [primary account status, shown once]
    <dl class="sg-user-identity">                  [labeled email and user id]
    <dl class="sg-summary-facts">                 [last seen]
    notice                                          [one priority alert when needed]

  <section class="sg-stack">                       Sessions preview and Manage sessions
    <div class="sg-table-panel">                   max 3 rows, no revoke buttons
    <p class="sg-section-copy">                    one-line zero-session state

  <div class="sg-detail-grid">                     Security and Identities, without card shells
  <section class="sg-stack">                       Organizations preview with simple list rows
  <section class="sg-stack">                       Recent audit + View full audit
    <div class="sg-list sg-audit-preview">
      <.audit_row flat>                             action once, actor summary, timestamp

  [extra_detail_sections/1 host seam]              host sections before Danger zone
  <section class="sg-danger-panel">               guarded support actions
```

**Notes:**

- The detail header uses labeled identity fields and one primary status mark. Do not repeat account state in a second status-pill cluster; keep a warning only when it adds an actionable explanation.
- Keep section headings and content directly on the page. Use list rows to separate actual records, not nested generic cards around each section and record.
- **Sessions first:** the sessions preview follows the identity header and offers the dedicated manage-sessions link. Security/Identities and Organizations follow as secondary context.
- **Bounded previews:** Sessions and Organizations show at most 3 rows, display-only. Session revoke controls live on `UserSessionsLive` (`/admin/users/:id/sessions`). The "Manage sessions" and "View all organizations" links connect each preview to its full surface.
- **Recent audit preview:** Each entry is a flat row. Show the action label once, followed by actor summary and time; reserve event cards and secondary action badges for the full audit explorer.
- **APG confirm dialog location:** the `sg-confirm-overlay` / `sg-confirm-dialog` confirm dialog now lives on `UserSessionsLive`, not on the detail page. Do not re-add a confirm overlay to `user_show_live.ex`; the detail page is intentionally calm (no destructive actions).
- **`extra_detail_sections/1` host seam (semver contract):** host apps inject custom sections via the `extra_detail_sections/1` callback. They render after lib-owned content and before the Danger zone. Atom and string `:title`/`:body` keys remain supported. This seam position and key contract are frozen.
- Summary alerts use the shared `<.notice>` component.
- Admin confirmation dialogs use the Sigra-owned `sg-confirm-overlay` / `sg-confirm-dialog` pattern. Do not use generic `.modal[open]` in the admin shell; the bundled default modal rules globally lock root scroll and can leak unstyled modal chrome into admin surfaces.

---

### Audit Explorer Archetype

**Source:** `audit_index_live.ex` (global audit, `/admin/audit`) + `audit_user_live.ex` (per-user audit, `/admin/users/:id/audit`)

**Elevated composition (Phase 202 — v1.41 ADMIN-UX-ELEVATION):**

```
<section class="sg-stack sg-stack--6">
  [per-user only] breadcrumbs + scope_ribbon + identity header

  [index only] <header class="sg-page-header">      [1] orientation bar
    <p class="sg-page-kicker">
    <h1 class="sg-page-title">

  <section class="sg-stack sg-stack--4"             [2] FIND EVENTS — single filter panel
    aria-labelledby="...">
    <form method="get" class="sg-filter-panel sg-stack">
      <div class="sg-cluster">                      Quick toggles (Failures / Impersonation)
        checkboxes — GET, always visible, folded into the panel (D-01)

      <details>                                     <details> advanced-disclosure — CSS-only (D-02)
        <summary>More filters</summary>
        <div class="sg-form-grid">                  Text / date / actor fields

      <div class="sg-cluster">                      Action row
        <button type="submit">Apply filters</button>
        <a ...>Clear</a>
        <a ...>Export CSV</a>                       Export surfaced in the action row (D-04)

      [per-user only] <input type="hidden" name="return_to">
      <input type="hidden" name="page_size" value="25">
      <input type="hidden" name="order_by">
      <input type="hidden" name="order_direction">

  <div :if={any_filter_active?} class="sg-cluster sg-cluster--start">  [3] applied chips
    <.applied_chip> x N + "Clear all" link         Navigation-only <a> tags, post-form

  <div data-testid="admin-audit-desktop-results"    [4] desktop table (sg-show-desktop)
       class="sg-table-panel sg-show-desktop">
    <table class="sg-table">
      <thead>                                       [column order FROZEN per D-06]
        <th>Occurred</th>
        <th>Event</th>                              action_label + action_badge (human-readable)
        <th>Actor</th>
        <th>Outcome</th>
      <tbody><tr :for={row <- @rows}>               shared <.audit_table_row row={row} />
        <td> timestamp
        <td> action_label + action_badge
             <details>                              in-row code disclosure (D-05)
               <summary>…</summary>
               <code class="sg-code">row.id</code>       both code.sg-code nodes stay in
               <code class="sg-code">row.action</code>   desktop results container (D-06)
        <td> actor identity
        <td> outcome badge + <.audit_empty_state>

  <div class="sg-stack sg-stack--3 sg-show-mobile"> [5] mobile card stack
    <.audit_row show_detail show_codes>             EXISTING shared component (D-07)

  <.audit_empty_state>                              [6] zero-row state — shared component (D-08)

  <.audit_pagination_nav meta={@meta} ...>          [7] pagination (only when multi_page?/1 true)
```

**Notes:**

- **Single filter panel (D-01):** Both pages are ONE `<form method="get" class="sg-filter-panel sg-stack">`. The per-user page previously had three separate forms (two standalone quick-toggle forms + main filter form). Wave 2 (Phase 202) collapsed them into a single panel, making the per-user page coherent with the index.
- **Native `<details>` advanced-disclosure (D-02):** Text and date filter fields live inside a CSS-only `<details><summary>More filters</summary>…</details>`. No `phx-hook`, no LiveView round-trip — browser owns the open/close state. Quick toggles (Failures / Impersonation) stay outside the disclosure as always-visible summary controls.
- **GET-form contract preserved (D-03):** `handle_params/3` is the only state path. Every toggle, chip remove, and page/sort link is a URL built via `append_query/2`. The `?action_prefix=admin.impersonation` checkpoint entry path, applied-chip `:checked` state, and per-user `return_to` round-trip are all preserved. No `phx-click` on filters.
- **Export in action row (D-04):** The Export CSV link is in the consolidated filter action row on both pages, not buried near pagination.
- **Inline code disclosure, codes stay DOM-accessible (D-05/D-06):** Raw event `id` and `action` codes moved out of the primary desktop column flow into an in-row native `<details>` inside the Event cell. Both `<code class="sg-code">` nodes remain inside the `[data-testid="admin-audit-desktop-results"]` container — `assertAuditResultEquivalence` still extracts exactly 2 codes. The CSV `event_id` column is independent of LiveView render (`csv_export.ex` reads the presenter map directly).
- **Four-column order FROZEN (D-06):** Desktop table columns are: Occurred / Event / Actor / Outcome. This order is frozen and must not change without updating the `td:nth-child(3)` positional selector in `admin-design.spec.ts:assertAuditResultEquivalence` in the same change.
- **Impersonation badge rule:** The `Impersonation` badge is set only when the event was performed under impersonation and the action is not itself an `admin.impersonation.*` event, so start/stop rows carry their label alone. An info-tone row therefore means exactly "this action was taken while impersonating", and the info tone carries no glyph because the label text already states the meaning. This supersedes the earlier "action_label + action_badge" reading of the desktop Event cell for start/stop rows.
- **Byte-coherent shared components (D-08):** Desktop table row (`<.audit_table_row>`), pagination nav (`<.audit_pagination_nav>`), and empty state (`<.audit_empty_state>`) are public function components in `lib/sigra/admin/components.ex`, emitting byte-identical markup from both LiveViews. Private helper duplication (`audit_tone/1`, `multi_page?/1`, `format_timestamp/1`) eliminated — both now call the shared helpers.
- **Legitimate per-page divergence (D-09):** Index `@chip_keys` is 6-key (incl. `actor`/`effective_user`); per-user is 5-key (excl. `effective_user`). Per-user has breadcrumbs, `display_name` identity header, `return_to` plumbing, and `clear_path`/`export_params` with `user_id`. Index has scope ribbon and Effective-user filter field. These differences stay per-page.
- **Honest cursor pagination (D-10):** `multi_page?/1` gates the `<nav>` on non-nil `next_page` or `prev_page` cursor (no `total_pages` math). Default `page_size=25`. Proven by deterministic ExUnit test: ≥26 events → `<nav aria-label="Next page">` present; ≤25 → absent.
- **Microcopy glossary-clean:** New copy is auto-guarded by `glossary_test.exs:28` (audit_index_live) and `:29` (audit_user_live).
- **No modal dialogs:** Neither page owns a modal overlay. Overlay-axe and APG focus-trap/restore proxies are N/A for both surfaces.

---

### Branding/Workbench Archetype

**Source:** `branding_live.ex` (`/admin/auth-branding`)

**Elevated composition (Phase 203 — v1.41 ADMIN-UX-ELEVATION):**

```
<section class="sg-stack sg-stack--6">
  <link phx-track-static rel="stylesheet" href="/assets/sigra_auth.css" />

  <header class="sg-page-header">               [1] identity / orientation bar
    <p class="sg-page-kicker">Branding</p>
    <h1 class="sg-page-title">Auth forms and emails</h1>
    <p class="sg-page-copy">                    [brief scope copy]

  <.scope_ribbon copy="Global auth/email profile" />  [2] global-only scope ribbon

  <.notice :if={@error} tone={:risk} role="alert">  [3] validation error notice (conditional)

  <section class="sg-branding-editor sg-stack sg-stack--4"  [4] workbench editor
    data-testid="admin-auth-branding-workbench">
    <div class="sg-toolbar">                    [toolbar: heading + source label + draft badge]

    <nav class="sg-tabs" aria-label="Branding sections">  [5] tab navigation
      <.link patch={panel_path(:light)}> Light     — three tabs, state managed via LiveView
      <.link patch={panel_path(:dark)}> Dark        assigns (:active_panel); patch navigation,
      <.link patch={panel_path(:details)}> Details  NOT JS toggle

    <section class="sg-stack sg-stack--4">     [6] active panel body
      <form id="auth-branding-form" phx-hook="AuthBrandingPreview" ...>

        [Panel: Light]                          [7a] disclosed panel — hidden when not active
        <section id="branding-panel-light" class="sg-branding-panel"
          aria-labelledby="branding-tab-light" hidden={@active_panel != :light}>
          <div class="sg-branding-workbench">
            <section class="sg-card ... sg-branding-workbench__controls">
              <fieldset>                        — color input grid
                <.color_field :for={...}> x 7  — promoted from private; now in components.ex
            <.preview_pair ...>                 — promoted from private; now in components.ex
                                               — per-panel preview rail (login + email previews)

        [Panel: Dark]                           [7b] disclosed panel (same structure as Light)

        [Panel: Details]                        [7c] disclosed panel — identity / links / email
        <section id="branding-panel-details" ... >
          <div class="sg-branding-workbench">
            <section class="sg-card ... sg-branding-workbench__controls">
              <.detail_input :for={...}>        — promoted from private; now in components.ex
            <.preview_pair ...>                 — per-panel preview rail

      [form footer — outside panel sections, inside <form>]
        <div class="sg-cluster">               [8] form action row
          <button type="submit">Save</button>
          <button type="button" phx-click="discard_changes">Discard changes</button>
          <button :if={admin_profile?} type="button"
            phx-click="open_restore_defaults"
            class="sg-btn sg-btn--danger">     — destructive action: triggers ConfirmDialog
            Restore config defaults

  <div :if={@restore_defaults_open?} id="restore-defaults-overlay"
    phx-hook="ConfirmDialog"                   [9] ConfirmDialog APG modal
    class="sg-confirm-overlay" role="presentation">
    <section class="sg-confirm-dialog"
      role="dialog" aria-modal="true"
      aria-labelledby="restore-defaults-title">
      <p id="restore-defaults-title">Restore defaults?</p>
      <p class="sg-text-sm">                   — consequence + reversibility body
      <div class="sg-confirm-dialog__actions">
        <button data-sg-confirm-cancel>Cancel</button>  — initial focus target (APG)
        <button class="... is-armed">Restore defaults</button>  — armed destructive confirm
```

**Notes:**

- **Single-instance workbench (not a list-driven surface):** The branding workbench is one per admin install — a configuration workbench, not a repeatable list or detail screen. Do NOT apply the List or Detail archetype to it; do NOT add a results table, pagination, or per-row action controls.
- **Tab navigation via LiveView assigns (D-07):** The `sg-tabs` nav uses LiveView `patch` navigation (URL `?panel=light|dark|details`), not JS toggle. Tab state lives in `@active_panel` assign; each disclosed panel section is `hidden={@active_panel != :panel_atom}`. This is the correct pattern for workbench-style tab state — it survives page refresh and supports deep-linking.
- **Three disclosed panels — Identity, Colors (Light/Dark), Details:** The Light and Dark panels each contain a color-input grid (using the promoted `color_field` component) plus a per-panel preview rail (using the promoted `preview_pair` component). The Details panel contains a form-input grid (using the promoted `detail_input` component) plus a preview rail. Panel activation is exclusive — only one panel is visible at a time.
- **Promoted components — `color_field` / `preview_pair` / `detail_input` (Phase 203 D-05):** These three components were private to `branding_live.ex` and are now public in `Sigra.Admin.Components`. This satisfies the same-job → same-component invariant (UI-Principles :29) by routing the preview-workbench markup through the shared component module, not hiding it inside the LiveView private helpers.
- **ConfirmDialog restore-defaults (D-06 / D-07):** The `#restore-defaults-overlay` dialog at line 349 uses the same `phx-hook="ConfirmDialog"` + `data-sg-confirm-cancel` contract as the user-sessions dialog. The 7 APG gates apply: overlay visible on trigger click, initial focus on `[data-sg-confirm-cancel]`, Tab containment, Shift+Tab containment, Escape closes (focus returns to trigger), click-outside scrim dismisses, and `role="dialog"` + `aria-modal="true"` + `aria-labelledby="restore-defaults-title"` all present. axe-while-open is clean at `wcag2a/wcag2aa/wcag21a/wcag21aa/wcag22aa`.
- **Content-equivalence proxy N/A:** There is no desktop/mobile results table to compare for content-equivalence. This proxy is explicitly N/A for the branding workbench (no result rows, no pagination).
- **No pagination:** The workbench renders a single configuration form across three tab panels. No paginated data.
- **No `page_back` control:** The branding workbench is reachable from the admin Overview as a top-level workspace page (breadcrumbs: `Overview / Auth branding`). `page_back` is not used because the path can be expressed as a breadcrumb hierarchy.
- **Microcopy glossary-clean:** All copy on this surface is auto-guarded by `glossary_test.exs`.

---

**Ratified:** v1.34 ADMIN-UI-COHERENCE (2026-06-05). This contract reflects the final Phases 154–160 implementation reality. All "same job → same component" principles are enforced by the committed Playwright baselines and the ExUnit component byte-golden suite.
