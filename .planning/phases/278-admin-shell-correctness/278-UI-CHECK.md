# Phase 278 — UI-SPEC Review (Re-verification)

**Status: APPROVED**
**Reviewed:** 2026-12-22 (re-verification after `4a5cf54b1`)
**Spec under review:** `278-UI-SPEC.md`
**Result:** 7 PASS dimensions. The prior Dimension 1 BLOCK is resolved by a concrete fix that was re-examined and empirically confirmed; the prior FLAG and all seven pre-planning corrections are addressed. No regression found.

> Anti-capitulation note: the BLOCK was not downgraded because the researcher disagreed. It was downgraded because the revised spec now contains the exact missing property — `.sg-timestamp` carries `user-select: text` (`278-UI-SPEC.md:61`, restated in the error-coverage row at `:365`) — and that mechanism was re-tested against the same Chromium behavior that produced the block.

---

## Dimension Verdicts

| Dimension | Verdict | Evidence |
|-----------|---------|----------|
| 1 — Copywriting | **PASS** | The copy-failure recovery is now performable: `.sg-timestamp` carries `user-select: text`, which restores drag-selection inside the button (re-confirmed in Chromium: default button drag yields `""`; with `user-select: text` it yields the full text). Success copy `Copied to clipboard` is specific; failure copy is specific and now actionable on both the timestamp and the code chips; no destructive action; empty state N/A is justified. The hover-title arithmetic is corrected: UTC `07:10:13` → `Local: 03:10:13 EDT` (and the no-zone fallback `03:10:13`), which is correct for EDT (UTC−4). |
| 2 — Visuals | **PASS** | Unchanged. The control declares its visual weight ("two pills", 8px apart, do not merge, do not restyle the theme switch). No new screen; per-archetype focal composition is inherited from the binding contract; no icon-only action. |
| 3 — Color | **PASS** | Unchanged. 60/30/10 declared; accent reserved for an enumerable set; the two accent tokens have distinct semantic roles and exactly mirror the existing theme switch; no new token, no raw hex. |
| 4 — Typography | **PASS** | The new mobile-audit role (12px `--sg-text-xs`, 400, 1.5) is added explicitly. Distinct sizes remain 11 / 12 / 14 (three), distinct weights 400 / 700 (two), all line heights declared. No new size or weight. |
| 5 — Spacing | **PASS** | Unchanged. 4 / 8 / 12 / 16 / 24 are all multiples of 4; 12px is the existing `--sg-space-3` token, not a new off-grid value; 2.5rem/2rem control heights are multiples of 4. |
| 6 — Registry Safety | **PASS** | Unchanged. No third-party registry; `workflow.ui_safety_gate` is true; manual `sg-*` design system declared. |
| 7 — Inventory Provenance | **PASS** | Unchanged. Complete provenance line (command, 30 components, `sigra@1.7.2` matching `mix.exs:4`, 2026-12-22), preceding the table, explicitly non-exhaustive. The `.sr-only` row was corrected to the host's `default.css` (scoped in `sigra_auth.css`) and no longer claims to be a `sigra_admin.css` utility. |

---

## Prior Findings — Resolution Check

| Prior finding | Status | Evidence in revised spec |
|---------------|--------|--------------------------|
| **BLOCK — copy-failure recovery unperformable on the button** | **Resolved** | `.sg-timestamp` carries `user-select: text` (`:61`); the error-coverage row states this is what makes "Select the text and copy it" performable (`:365`). Re-tested in Chromium: the property restores drag-selection inside a button carrying the specified text-button styles. |
| FLAG — hover-title arithmetic | Resolved | `03:10:13 EDT` and the no-zone fallback `03:10:13` (`:140`), consistent with the UTC base `07:10:13` (`:141`). |
| Correction 1 — theme installation mechanism incomplete | Resolved | `:320-339` now states copying is insufficient, names the esbuild entry point and the 404 risk, requires an `assets/js/app.js` Injection mirroring `app_js_passkeys_injection.js`, requires distinct markers and tolerance for the passkeys block, and requires asserting a hooks-set marker rather than `data-sg-admin-js`. |
| Correction 2 — pre-formatter fail-closed | Resolved (with a note below) | `:242-249` requires time-bounded suppression and an explicit "bundle missing" test. |
| Correction 3 — "audit surface unchanged" inaccurate | Resolved | `:160-163` now states the desktop table is unchanged and the mobile `audit_row` timestamp gains seconds (renders `format_date` at `sg-text-xs` today). |
| Correction 4 — `.sr-only` misattributed | Resolved | `:56` attributes it to the host's `default.css` / `sigra_auth.css` as a pre-existing dependency and forbids duplicating it into `sigra_admin.css`. |
| Correction 5 — toast replacement ambiguity | Resolved | `:272-273` now says "a second copy of any kind". |
| Correction 6 — mobile audit typography undeclared | Resolved | `:91` declares the 12px mobile-audit timestamp role. |
| Correction 7 — toast-region attribution | Resolved | `:266-268` now says the region carries `aria-live="polite"` and the toast carries `role="status"`. |

---

## Remaining Non-Blocking Notes

These do not change any dimension verdict; they are precision improvements for the plan.

1. **Repeat `user-select: text` in the canonical style list.** The server-markup bullet still enumerates the button styles (`278-UI-SPEC.md:196-200`) without `user-select: text`; the property is specified at `:61` and `:365`. Adding it to the bullet makes the implementation checklist complete and prevents a checklist-driven executor from omitting the very rule that resolves the block.

2. **Prefer a timestamp-specific failsafe attribute over removing `data-sg-admin-js`.** The failsafe offers "a `setTimeout` fallback that removes `data-sg-admin-js`" (`:247`). But `data-sg-admin-js` is also the visibility gate for `.sg-theme-switch` (`sigra_admin.css:670`), and `admin_hooks.js` does not re-set it (verified: no `data-sg-admin-js` write in either hooks file). Removing it on a slow bundle would hide a working theme switch until reload. A timestamp-specific attribute (e.g. `data-sg-admin-time-js` / `data-sg-time-ready` with a deadline) keeps the failsafe scoped to timestamps and leaves the theme gate alone. Also make the `data-sg-time-ready` option an actual deadline (a readiness marker alone does not bound the suppression).

3. **Golden-tree path is abbreviated.** `:334` uses `test/fixtures/install_golden/tree/…`; the golden fixture's baseline is a path subset, so name the exact paths (or point at the golden-diff regeneration runbook) in the plan.

---

## What Still Passes (re-verified against the revised text)

- **Toggle** geometry, selected/hover/press/focus rules, placement, storage key, root attribute, keyboard contract, mobile rule — unchanged and still matched to `.sg-theme-switch` and the real `ThemeSwitch` implementation.
- **Timestamp** format, ISO `Z` payload, nil/type/date-only rules, `<time datetime>`, `aria-describedby`, focus ring — unchanged.
- **Pre-formatter** suppression rule, no-JS/UTC safety, and now the time-bounded failsafe — the required outcome is explicit.
- **Catalog** UTC default via `storybook_preview: true` — unchanged.
- **Theme diagnosis** and the now-complete install mechanism — the passkeys precedent is named.
- **No new tokens**; the three new class names are justified and reuse existing primitives.

---

## Action Required

No blocking issues. The researcher may set `status: approved` and `reviewed_at` in the UI-SPEC frontmatter. Planning can proceed; carry notes 1–3 into the plan.
