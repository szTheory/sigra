# Phase 278: Admin Shell Correctness - Discussion Log

> **Audit trail only.** Do not use as input to planning, research, or execution agents.
> Decisions are captured in CONTEXT.md — this log preserves the alternatives considered.

**Date:** 2026-12-22
**Phase:** 278-admin-shell-correctness
**Areas discussed:** Timestamp display, Clipboard, Theme, Catalog

---

## Timestamp display

| Option | Description | Selected |
|--------|-------------|----------|
| Server UTC + JS reformat | Server renders UTC with `data-utc`; one client-side formatter reads localStorage and rewrites the display. Purely browser-local, one formatter governs display everywhere. | ✓ |
| Cookie + server formats | Preference in a cookie; the Elixir formatter renders the chosen zone. Works without JS, but the preference stops being browser-local and every timestamp becomes per-request. | |
| Hybrid | Server applies a cookie-supplied preference and JS handles hover/copy. No flash of wrong zone, but two sources of truth. | |

**User's choice:** Follow the recommendation — server UTC + JS reformat.
**Notes:** Matches the grill's "server always renders UTC" and keeps the preference browser-local.

---

## Clipboard, Theme, Catalog

All three were already settled by the batch-3 grill outcomes and were recorded rather than re-asked:
one delegated handler on `[data-copy]`; fix the theme installation rather than rebuild the control;
no separate catalog timezone control.

---

## Decided autonomously

[auto] [Timestamp] — Q: "Where does the display preference live?" → Selected: "localStorage" (reversible technical — decided autonomously: a browser-local display preference needs no server round-trip)
[auto] [Timestamp] — Q: "How is the complementary zone revealed on hover?" → Selected: "native title attribute" (reversible technical — decided autonomously: no new component, degrades correctly with no JS)
[auto] [Clipboard] — Q: "Per-element handler or one delegated handler?" → Selected: "one delegated handler on [data-copy]" (reversible technical — decided autonomously: guarantees identical behaviour by construction)
[auto] [Theme] — Q: "Rebuild the theme control or fix its installation?" → Selected: "fix the installation" (reversible technical — decided autonomously: the control is already correct; only its script is missing)

## Claude's Discretion

None — no question was delegated.

## Deferred Ideas

- CSV timezone conversion.
- A separate catalog timezone control.
