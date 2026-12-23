---
phase: 278-admin-shell-correctness
plan: 02
subsystem: ui
tags: [phoenix, heex, liveview, timestamps, iso-8601, catalog, admin-ui]

# Dependency graph
requires:
  - phase: 278-admin-shell-correctness
    provides: 278-01 shipped admin_hooks.js into the generated host and bundled it, so the shell this plan's markup feeds can run the client formatter
provides:
  - Sigra.Admin.Components.timestamp/1 — the single admin datetime renderer
  - .sg-timestamp button styling (user-select: text, focus-visible ring) in the template, example, and golden CSS
  - Shell-level sr-only copy hint in both the template and example shells
  - ISO-8601 capture-stamp scrubbing in the catalog clock pin
  - Regenerated generated/library copy inventories
affects: [278-03 timestamp preference toggle and client formatter, 278-04 delegated copy contract]

# Actuals (#2632) — same estimateTokens scale (chars/4 over the realized diff)
actuals:
  tokens: 11414
  tasks: 3
  commits: 4

# Tech tracking
tech-stack:
  added: []
  patterns:
    - "Single-producer datetime: one ISO-8601 string feeds data-copy, data-utc, and <time datetime>"
    - "Server renders UTC only; the browser rewrites display text, so no zone prints inline"

key-files:
  created: []
  modified:
    - lib/sigra/admin/components.ex
    - lib/sigra/admin/live/user_sessions_live.ex
    - lib/sigra/admin/live/user_show_live.ex
    - lib/sigra/admin/live/users_index_live.ex
    - priv/templates/sigra.install/admin/sigra_admin.css
    - priv/templates/sigra.install/admin/components/admin_shell.ex
    - test/example/lib/example_web/components/admin_shell.ex
    - test/example/priv/static/assets/sigra_admin.css
    - test/sigra/admin/components_test.exs
    - test/example/test/example_web/catalog_test.exs
    - test/example/test/example_web/admin_shell_test.exs
    - test/example/test/example_web/live/admin_user_show_live_test.exs
    - test/example/test/example_web/live/admin_user_sessions_live_test.exs
    - test/fixtures/install_golden/tree/lib/sigra_install_golden_tmp_web/components/admin_shell.ex
    - test/fixtures/install_golden/tree/priv/static/assets/sigra_admin.css
    - test/fixtures/brand/copy-inventory/generated.tsv
    - test/fixtures/brand/copy-inventory/library.tsv
    - guides/reference/admin-design-contract.md

key-decisions:
  - "nil renders the em dash, not 'Not available' — the approved nil contract on the Sessions table and the user-detail Last seen value"
  - "The two date-only callers (users-index registered date, organization invitation expiry) stay outside the single-formatter rule"
  - "Pre-existing golden-tree and copy-inventory drift was recorded, not masked; only plan-required files were regenerated"

requirements-completed: [SHELL-03, SHELL-04, SHELL-05]

# Coverage metadata (#1602)
coverage:
  - id: D1
    description: "One timestamp/1 helper derives the ISO string, <time datetime>, data-copy, data-utc, and the UTC display from one input; nil renders an em dash with no copy affordance; a wrong-typed value raises."
    requirement: SHELL-03
    verification:
      - kind: unit
        ref: "test/sigra/admin/components_test.exs#timestamp derives data-copy, data-utc, <time datetime>, and display from one input"
        status: pass
      - kind: unit
        ref: "test/sigra/admin/components_test.exs#timestamp renders a muted em dash with no copy affordance for nil"
        status: pass
      - kind: unit
        ref: "test/sigra/admin/components_test.exs#timestamp treats a NaiveDateTime as UTC"
        status: pass
      - kind: unit
        ref: "test/sigra/admin/components_test.exs#timestamp raises ArgumentError on a wrong-typed value instead of rendering a blank"
        status: pass
    human_judgment: false
  - id: D2
    description: "Every in-scope admin datetime renders through timestamp/1 (audit table, audit rows, sessions, users-index activity, user-detail last seen); the competing helpers are deleted; the two date-only values are untouched."
    requirement: SHELL-03
    verification:
      - kind: unit
        ref: "test/sigra/admin/components_test.exs#rendered audit rows carry no zone suffix and no 12-hour clock"
        status: pass
      - kind: unit
        ref: "test/sigra/admin/components_test.exs#audit_table_row renders the Occurred cell through timestamp/1"
        status: pass
      - kind: integration
        ref: "test/example/test/example_web/live/admin_user_show_live_test.exs + admin_user_sessions_live_test.exs + admin_user_index_live_test.exs"
        status: pass
    human_judgment: false
  - id: D3
    description: "The .sg-timestamp button styling (including user-select: text and a focus-visible ring) ships in the template CSS and is byte-identical in the example and golden copies."
    requirement: SHELL-04
    verification:
      - kind: integration
        ref: "test/sigra/install/asset_parity_test.exs#priv/templates/sigra.install/admin/sigra_admin.css: example copy equals the installer template"
        status: pass
      - kind: integration
        ref: "test/sigra/install/asset_parity_test.exs#priv/templates/sigra.install/admin/sigra_admin.css: golden install tree copy equals the installer template"
        status: pass
      - kind: other
        ref: "bash scripts/ci/admin-css-conformance.sh"
        status: pass
    human_judgment: false
  - id: D4
    description: "Both shells render the single sr-only copy hint (<span id=\"sg-timestamp-copy-hint\">Copies the timestamp in UTC</span>) that every timestamp button describes."
    requirement: SHELL-04
    verification:
      - kind: integration
        ref: "test/example/test/example_web/admin_shell_test.exs#renders Admin and Global for the global admin shell"
        status: pass
    human_judgment: false
  - id: D5
    description: "The catalog clock pin scrubs the ISO-8601 copy payload so the capture session's own row cannot trip it."
    verification:
      - kind: integration
        ref: "test/example/test/example_web/catalog_test.exs#capture-session stamp is replaced by exact value and a seeded stamp is left alone"
        status: pass
    human_judgment: false
  - id: D6
    description: "The copy inventory reflects the new shell hint and the removed helper strings."
    verification:
      - kind: unit
        ref: "test/sigra/brand/copy_inventory_test.exs#the committed inventory equals the extraction (generated and library lanes)"
        status: pass
    human_judgment: false

# Metrics
duration: 25min
completed: 2026-12-22
status: complete
commits: 4
plan_head_before: cf8d4883b5b37df61e26da9a681dcd06a0e14a05
plan_head_after: 95e43b34ad2ab98fe9038ec5451502de1b32f561
---

# Phase 278 Plan 02: One Timestamp Helper Summary

**Collapsed seven competing admin datetime renderers onto `Sigra.Admin.Components.timestamp/1`, with one ISO-8601 string feeding the copy payload, `<time datetime>`, and the UTC display.**

## Performance

- **Duration:** ~25 min
- **Started:** 2026-12-22T18:35:00-05:00 (approx.)
- **Completed:** 2026-12-22T19:00:00-05:00 (approx.)
- **Tasks:** 3/3
- **Files modified:** 18

## Accomplishments

- `timestamp/1` is the single admin datetime renderer: `iso/1` is the only producer of the ISO-8601 string (`YYYY-MM-DDTHH:MM:SSZ`), and the display text (`YYYY-MM-DD HH:MM:SS`), `<time datetime>`, `data-utc`, and `data-copy` all derive from it. `nil` renders a muted em dash with no copy affordance; a wrong-typed non-nil value raises `ArgumentError` instead of rendering a blank (the silent `""` catch-all is gone).
- Migrated every in-scope site (audit table Occurred, both audit-row variants, both Sessions cells, user-detail Last seen, users-index activity desktop + card) and deleted the competing helpers (`format_timestamp/1`, `format_date/1`, `activity_value/1`, `users_index_live`'s `activity_date/1`). The two date-only values are untouched.
- `.sg-timestamp` ships with `user-select: text` and a focus-visible ring; the template, example, and golden CSS are byte-identical. The shell-level `sr-only` copy hint is present in both shells.
- The catalog capture scrubs the new ISO form, so the capture session's own row cannot trip the clock pin.

## Task Commits

Each task was committed atomically:

1. **Task 1: End-to-end "one timestamp, one ISO string, one display shape"** - `be91e7ccb` (feat)
2. **Task 2: Migrate every in-scope render site and delete the competing helpers** - `d9351eff8` (refactor)
3. **Task 3: Scrub the ISO capture stamp and regenerate the copy inventory** - `47e1023ff` (test)
4. **Follow-up: shell copy-hint assertion** - `95e43b34a` (test)

**Plan metadata:** see the final `docs(278-02)` commit.

## Files Created/Modified

- `lib/sigra/admin/components.ex` — added `timestamp/1`, private `iso/1` / `utc_render/1`; deleted `format_timestamp/1`, `format_date/1`, `activity_value/1`; migrated audit rows; added `data-copy`/`title` to the four code chips.
- `lib/sigra/admin/live/user_sessions_live.ex`, `user_show_live.ex`, `users_index_live.ex` — migrated the datetime cells; `last_activity/1` now returns the raw value.
- `priv/templates/sigra.install/admin/sigra_admin.css` (+ example and golden copies) — `.sg-timestamp` block.
- `priv/templates/sigra.install/admin/components/admin_shell.ex` (+ example and golden copies) — `sr-only` copy hint.
- `test/sigra/admin/components_test.exs` — new component contract tests, updated byte goldens, formatter/guard tests.
- `test/example/test/example_web/catalog_test.exs` — ISO form in `replace_capture_stamps/2` plus a planted-control assertion.
- `test/example/test/example_web/admin_shell_test.exs`, `live/admin_user_show_live_test.exs`, `live/admin_user_sessions_live_test.exs` — example-side proofs.
- `test/fixtures/brand/copy-inventory/{generated,library}.tsv` — regenerated.
- `guides/reference/admin-design-contract.md` — `timestamp` canonical-component entry.

## Decisions Made

- `nil` renders the em dash rather than "Not available"; this is the UI-SPEC's approved nil contract and changes copy on the Sessions table and the user-detail Last seen value.
- The date-only callers stay outside the single-formatter rule exactly as the UI-SPEC requires.
- The server never prints a zone inline; the shell control states it, `title` carries the complementary zone, and the copy payload carries the ISO `Z`.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] Two example LiveView tests pinned the deleted `activity_value/1` output**
- **Found during:** Task 2
- **Issue:** `admin_user_show_live_test.exs` and `admin_user_sessions_live_test.exs` asserted `"2025-02-02 2:07 PM UTC"`, the exact 12-hour-plus-zone string this plan removes.
- **Fix:** Updated both to assert the new seconds-bearing UTC display (`"2025-02-02 14:07:00"`).
- **Files modified:** `test/example/test/example_web/live/admin_user_show_live_test.exs`, `.../admin_user_sessions_live_test.exs`
- **Verification:** both files pass.
- **Committed in:** `d9351eff8`

**2. [Rule 2 - Missing critical functionality] The shell copy hint had no runtime proof**
- **Found during:** Task 1 follow-up
- **Issue:** The `sr-only` hint lives in an EEx template the component tests cannot render; only a booted example shell exercises it.
- **Fix:** Added `id="sg-timestamp-copy-hint"` / `"Copies the timestamp in UTC"` assertions to the example admin shell test.
- **Files modified:** `test/example/test/example_web/admin_shell_test.exs`
- **Verification:** the file passes (15 tests).
- **Committed in:** `95e43b34a`

**3. [Rule 2 - Scope discipline] Golden rebless absorbed pre-existing drift**
- **Found during:** Task 1
- **Issue:** `mix sigra.fixture.rebless_golden` rewrote 13 golden files; only the shell and CSS changes are this plan's.
- **Fix:** Reverted the 11 unrelated golden files so only the intended `admin_shell.ex` (+1 hint line) and `sigra_admin.css` (+21-line block) changes landed. The residual is recorded under Issues Encountered rather than masked.
- **Files modified:** only the two intended golden files.
- **Verification:** `asset_parity_test` CSS parity passes; the golden shell diff is exactly the hint line.
- **Committed in:** `be91e7ccb`

**4. [Rule 2 - Scope discipline] Copy-inventory regeneration absorbed pre-existing drift**
- **Found during:** Task 3
- **Issue:** The sanctioned regen rewrites whole lanes. `generated.tsv` and `library.tsv` (plan-required) also absorbed v1.52/v1.53 source drift; `raw_auth.tsv` (not plan-required) drifted by 341 lines.
- **Fix:** Kept the plan-required `generated.tsv`/`library.tsv` regeneration (the new hint row is present) and reverted `raw_auth.tsv`. The residual is recorded below.
- **Verification:** the `generated` and `library` currency tests pass.
- **Committed in:** `47e1023ff`

---

**Total deviations:** 4 auto-fixed (2 Rule 1/2 correctness, 2 scope-discipline recordings)
**Impact on plan:** No scope creep. All fixes are required for the suite to compile and for the new contract to be provable.

## Known Stubs

None. No placeholder data or unwired component was introduced.

## Issues Encountered

**Pre-existing branch drift, unchanged by this plan (verified present at `cf8d4883b`):**

- `test/sigra/install/css_undefined_classes_test.exs` fails: `sg-admin-crumbs` and `sg-page-header--user-detail` are emitted by markup that predates this plan and are not defined in the shipped CSS at HEAD.
- `test/sigra/install/asset_parity_test.exs` fails on `passkeys/passkey_hooks.js` (example copy diverged from the template; untouched here).
- `test/sigra/brand/copy_inventory_test.exs` fails on the product-truth anchors (`Deletion scheduled`, `Locked` no longer exist in `user_show_live.ex`) and on the un-regenerated `raw_auth` lane.
- `test/sigra/brand/copy_contract_test.exs` fails on a generated banned-term baseline that no longer matches `settings_live.ex`.
- The golden tree differs from a fresh install in 11 files (`accounts.ex`, `emails.ex`, `sudo_*`, `mfa_*`, `settings_live`, `router.ex`, an audit migration, and `STDOUT.txt`). These were deliberately not absorbed.
- `mix ci.install_golden` was run end-to-end: 43 tests, 4 failures, all pre-existing and all recorded by 278-01 in `deferred-items.md`:
  - `GoldenDiffTest` (2): the committed tree's `accounts.ex` is stale (expected 48955 bytes, actual 58544) and `STDOUT.txt` lacks the passkeys migration line plus carries an older admin post-instruction line-wrap.
  - `GeneratorPasskeysOptOutTest` (2): `--no-passkeys` leaves `enroll_passkey` residue, and `--no-passkeys --no-organizations` fails `compile --warnings-as-errors` on `admin_shell.ex` org-route warnings.
  - This plan's two golden files (`admin_shell.ex` +1 hint line, `sigra_admin.css` +21-line block) match the generated output; `asset_parity_test` proves the CSS byte-identity.
- `test/example` compiles with pre-existing `ExampleWeb.Storybook.Tasklane` undefined warnings.

## User Setup Required

None - no external service configuration required.

## Next Phase Readiness

- 278-03 can build the UTC/Local toggle and the client formatter on top of this markup: every datetime is now a `[data-utc]` button whose display text is the UTC rendering.
- 278-04 can move the copy delegate to `[data-copy]`: the four audit code chips and every timestamp already carry the attribute.
- Blocker for a green branch gate: the pre-existing drift above must be resolved separately (it is not caused by this plan).

---
*Phase: 278-admin-shell-correctness*
*Completed: 2026-12-22*

## Self-Check: PASSED

- All four task commits (`be91e7ccb`, `d9351eff8`, `47e1023ff`, `95e43b34a`) are ancestors of HEAD.
- `lib/sigra/admin/components.ex`, both `sigra_admin.css` copies, and this SUMMARY exist.
