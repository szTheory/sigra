# Phase 278: Admin Shell Correctness - Context

**Gathered:** 2026-12-22
**Status:** Ready for planning

<domain>
## Phase Boundary

Make the admin shell's controls actually work in a freshly generated host, and make time and clipboard behaviour identical on every admin surface. Three threads: the theme switch must register in a generated host (today it is inert because its script is not installed); timestamps must follow one UTC/Local preference through one formatter; and every copyable element must copy the same way with the same confirmation.

Out of scope: any change to the timestamp preference's semantics beyond what the grill settled; CSV timezone conversion (CSV stays ISO-8601 UTC); rebuilding the theme control (it exists — only its installation is broken).

</domain>

<decisions>
## Implementation Decisions

### Timestamp display
- The server always renders UTC, and each timestamp carries a `data-utc` attribute holding the full-precision ISO-8601 value. A single client-side formatter reads the preference and rewrites the displayed text on load and on toggle — **Reversibility:** costly — this is the contract every admin timestamp surface is built on; changing it later means touching every render site and the copy path together.
- The preference is stored in `localStorage`, never a cookie: it is a browser-local display preference, and the server never needs to know it.
- The default is UTC. An operator switching to Local sees the browser's zone; the choice persists across sessions.
- No timestamp prints a zone inline. Hovering reveals the complementary zone via a native `title` attribute carrying the other rendering — no custom tooltip component.
- Copying any timestamp always copies the full-precision ISO-8601 **UTC** value with an explicit `Z` designator, regardless of the display preference.

### Clipboard
- One delegated click handler serves every `[data-copy]` element, so all copyable admin elements share one code path and one toast confirmation. Adding a copyable element means adding the attribute, not wiring a handler.

### Theme
- The in-app Light/Dark/System switch already exists and is correct; it is inert in real installs because `admin_hooks.js` is absent from `lib/sigra/install/features/admin.ex` `files/1` and from the golden tree, so `ThemeSwitch` never registers. Fix the install and the golden tree — do not rebuild the control.
- The in-app theme control stays present in Sigra's own screens independently of Storybook's picker.

### Catalog
- Storybook's own theme picker drives every preview; there is no separate catalog timezone control, and catalog previews default to UTC.

### Decided autonomously
- [Timestamp] Q: "Where does the display preference live?" → Selected: "localStorage" — reversible; a browser-local display preference needs no server round-trip.
- [Timestamp] Q: "How is the complementary zone revealed on hover?" → Selected: "native `title` attribute" — reversible; no new component, and it degrades correctly with no JS.
- [Clipboard] Q: "Per-element handler or one delegated handler?" → Selected: "one delegated handler on `[data-copy]`" — reversible; guarantees identical behaviour by construction.
- [Theme] Q: "Rebuild the theme control or fix its installation?" → Selected: "fix the installation" — the control is already correct; only its script is missing.

### Claude's Discretion
None — every question was answered by the owner or decided autonomously.

</decisions>

<code_context>
## Existing Code Insights

### Reusable Assets
- `lib/sigra/install/features/admin.ex` — `files/1` at line 28; this is where `admin_hooks.js` must be listed.
- `lib/sigra/admin/components.ex` — the competing timestamp renderers the grill identified: `activity_value/1` at ~1309-1313 (`shift_zone!("Etc/UTC")` then `"%Y-%m-%d %-I:%M %p %Z"`, so it prints a zone) and `format_timestamp/1` at ~1277 (`"%Y-%m-%d %H:%M:%S"`), `format_date/1` at ~1285 (`"%Y-%m-%d %H:%M"`) — the latter two neither shift nor print a zone. That mismatch is the visible defect.
- The theme switch mechanism already exists: `data-sg-admin-theme` / `data-sg-admin-theme-preference` on the document root, per `guides/reference/admin-design-contract.md:13`. System removes the override and follows `prefers-color-scheme`.

### Established Patterns
- The admin design system is build-free: `sg-*` tokens in `sigra_admin.css`, no Tailwind in the example. Follow `guides/reference/admin-design-contract.md`.
- Hard-coded `Etc/UTC` shifts already appear at `audit/query_params.ex:151,154`, `users/query.ex:402,410,722-733`, `organizations/detail.ex:138` — parsing/query zones, not display.
- Install templates live in `priv/templates/sigra.install/`; `test/example/` is the hand-maintained reference the installer must match.

### Integration Points
- `lib/sigra/install/features/admin.ex` and the golden tree — the theme fix.
- Every admin LiveView that renders a timestamp under `lib/sigra/admin/live/`.
- The Storybook harness theme pin: `data-storybook-theme` in `test/example/lib/example_web/components/layouts.ex:32-39`.

</code_context>

<specifics>
## Specific Ideas

- The grill's exact clipboard contract: `2026-05-14T07:10:13Z` — full precision, explicit `Z`, regardless of display mode.
- The grill's exact theme diagnosis: the control is not broken, the script is not installed.
- The batch-3 feedback recorded the visible symptom: the Sessions table prints `2026-05-14 9:07 AM UTC` while other surfaces print no zone at all.

</specifics>

<deferred>
## Deferred Ideas

- CSV timezone conversion — CSV stays ISO-8601 UTC.
- A separate catalog timezone control — Storybook's theme picker covers previews.

</deferred>
