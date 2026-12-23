---
phase: 278-admin-shell-correctness
plan: 04
subsystem: ui
tags: [phoenix, heex, liveview, javascript, hooks, clipboard, playwright, node-vm]

# Dependency graph
requires:
  - phase: 278-admin-shell-correctness
    provides: 278-02 put data-copy (full-precision ISO-8601 UTC) on every timestamp and code chip
  - phase: 278-admin-shell-correctness
    provides: 278-03 reserved timestamp title for the complementary zone and left the copy delegate untouched
provides:
  - One delegated [data-copy] click handler in all three synced hook copies
  - Replace-not-stack toast with "Copied to clipboard" / "Could not copy. Select the text and copy it."
  - Demo credential chip migrated onto data-copy with an explicit click-to-copy title
  - node:vm harness for the delegate that runs in the default mix ci step
affects: [278-05 catalog preview UTC pin (no copy surface changes needed)]

# Actuals (#2632) — same estimateTokens scale (chars/4 over the realized diff)
actuals:
  tokens: 8374
  tasks: 2
  commits: 2

# Tech tracking
tech-stack:
  added: []
  patterns:
    - "One document-level click listener keyed on [data-copy]; adding a copyable element is an attribute, not a handler"
    - "Payload is the element's own attribute, trimmed — never the display text, never an ancestor's"
    - "One toast at a time: showToast removes any existing .sg-toast in the region before appending"
    - "A plain-script hook is executed in a node:vm sandbox with document/window/navigator stubs, so no browser or npm is needed"

key-files:
  created:
    - test/sigra/install/features/admin_hooks_js_test.exs
    - test/example/test/example_web/components/demo_bar_test.exs
  modified:
    - priv/templates/sigra.install/admin/admin_hooks.js
    - test/example/assets/js/admin_hooks.js
    - test/example/priv/static/assets/js/app.js
    - test/example/lib/example_web/components/demo_bar.ex
    - test/sigra/install/asset_parity_test.exs
    - test/example/priv/playwright/tests/admin-theme.spec.ts

key-decisions:
  - "The failure toast is shown from three distinct paths (no clipboard, rejected promise, synchronous throw) so no clipboard failure can be silent"
  - "The CopyToClipboard LiveView hook stays exported for adopters but is no longer registered in the served bundle's hooks map, because no admin markup names it"
  - "The node harness counts listeners that ask for [data-copy] rather than all click listeners, because the shell installs several delegated click handlers"
  - "The served-bundle mirror keeps its existing condensed comment style; the code body is identical to the other two copies"

requirements-completed: [SHELL-06]

# Coverage metadata (#1602)
coverage:
  - id: D1
    description: "One delegated handler serves every [data-copy]; the payload is the clicked element's trimmed attribute, so a timestamp copies ISO-8601 UTC in either display mode and a code chip copies its own code."
    requirement: SHELL-06
    verification:
      - kind: e2e
        ref: "test/example/priv/playwright/tests/admin-theme.spec.ts#copies the attribute payload from data-copy and confirms once"
        status: pass
      - kind: unit
        ref: "test/sigra/install/features/admin_hooks_js_test.exs#the delegated [data-copy] handler copies the trimmed attribute payload"
        status: pass
    human_judgment: false
  - id: D2
    description: "Success shows exactly one toast reading `Copied to clipboard`; a second copy replaces it; a rejection or an unavailable clipboard shows `Could not copy. Select the text and copy it.`"
    requirement: SHELL-06
    verification:
      - kind: e2e
        ref: "test/example/priv/playwright/tests/admin-theme.spec.ts#a second copy replaces the toast instead of stacking a duplicate"
        status: pass
      - kind: e2e
        ref: "test/example/priv/playwright/tests/admin-theme.spec.ts#a rejected clipboard write reports the failure instead of silence"
        status: pass
      - kind: e2e
        ref: "test/example/priv/playwright/tests/admin-theme.spec.ts#an unavailable clipboard reports the failure instead of silence"
        status: pass
    human_judgment: false
  - id: D3
    description: "The demo credential chip carries data-copy and an explicit click-to-copy title; the divergence guard no longer references the removed class selector."
    requirement: SHELL-06
    verification:
      - kind: unit
        ref: "test/example/test/example_web/components/demo_bar_test.exs#carries its email as the copy payload and keeps the click-to-copy hint"
        status: pass
      - kind: integration
        ref: "test/sigra/install/asset_parity_test.exs (documented divergences: admin_hooks.js row passes; only the pre-existing passkey_hooks divergence fails)"
        status: pass
      - kind: other
        ref: "throwaway Playwright check against the booted example: /users/log_in?demo=alice chip copied alice@demo.tasklane.test with toast 'Copied to clipboard'"
        status: pass
    human_judgment: false
  - id: D4
    description: "The delegate is proven without a browser: trimmed payload, empty-payload no-op, non-element no-throw, and a single install across two loads — and the harness is not :scaffold-tagged, so it runs in the default mix ci step."
    requirement: SHELL-06
    verification:
      - kind: unit
        ref: "test/sigra/install/features/admin_hooks_js_test.exs (4 tests, 0 failures; no :scaffold tag)"
        status: pass
    human_judgment: false

# Metrics
duration: 35min
completed: 2026-12-22
status: complete
commits: 2
plan_head_before: 47fa112019911a75494126f54c57dce1b62e5ec6
plan_head_after: 5254d7a9ab9281819811684f6445e56219f09807
---

# Phase 278 Plan 04: One Delegated Copy Contract Summary

**Every `[data-copy]` element now copies its own attribute payload through one document-level listener, with a single replace-not-stack toast, an honest failure message that names a performable recovery, and a node harness that proves the delegate in the default `mix ci` step.**

## Performance

- **Duration:** ~35 min
- **Started:** 2026-12-22T19:18:00-05:00 (approx.)
- **Completed:** 2026-12-22T19:53:00-05:00
- **Tasks:** 2/2
- **Files created/modified:** 8 code/test files

## Accomplishments

- **One code path for every copy.** `installCopyDelegate()` now keys on `target.closest("[data-copy]")` only. The payload is `getAttribute("data-copy")`, trimmed; the old `.sg-admin-shell code.sg-code, code.vt-code--copy` selector and the runtime `title` labelling pass are gone. A timestamp therefore copies `2026-05-14T07:10:13Z` in UTC *and* Local mode, because the payload never comes from the display text.
- **Honest failure, three ways.** The handler reports `Could not copy. Select the text and copy it.` when `navigator.clipboard` is absent, when `writeText` rejects, and when the write throws synchronously. Nothing is swallowed. `.sg-timestamp` keeps `user-select: text` (confirmed at `sigra_admin.css:1655`), which is what makes "Select the text and copy it" performable on the element that failed.
- **The toast never stacks.** `showToast` removes any existing `.sg-toast` in the region before appending the new one, keeping the 2000 ms visible window and the 240 ms leave-class removal. Success reads exactly `Copied to clipboard`.
- **The dead registration is gone.** `CopyToClipboard` was removed from the served bundle's explicit `hooks:` map; the `window.SigraAdminHooks.CopyToClipboard` export remains for adopters whose own markup names it, and it still just re-runs the idempotent installer.
- **The demo chip migrated.** `demo_bar.ex` renders `data-copy={@persona.email}` with an explicit `title="Click to copy"` (the runtime labeller that used to add that hint is gone). A throwaway live check on `/users/log_in?demo=alice` copied `alice@demo.tasklane.test` and showed `Copied to clipboard`.
- **Proven without a browser.** `test/sigra/install/features/admin_hooks_js_test.exs` runs the template hook inside a `node:vm` sandbox with `document`/`window`/`navigator` stubs and asserts the trimmed payload, the empty/missing-payload no-op, the non-element no-throw, and a single copy listener after two loads. It is not `:scaffold`-tagged, so it runs in the default `mix ci` step.

## Task Commits

Each task was committed atomically:

1. **Task 1: End-to-end "one click copies the attribute payload and confirms once"** — `3d2d10a39` (feat)
2. **Task 2: Toast replacement, honest failure, demo chip migration, and the delegate harness** — `5254d7a9a` (feat)

**Plan metadata:** see the final `docs(278-04)` commit.

## Files Created/Modified

- `priv/templates/sigra.install/admin/admin_hooks.js` — `COPY_SUCCESS_MESSAGE`/`COPY_FAILURE_MESSAGE`, replace-not-stack `showToast`, the rewritten `installCopyDelegate`, and the adopter-compatibility comment on the `CopyToClipboard` shell.
- `test/example/assets/js/admin_hooks.js` — the same body (its demo helpers untouched).
- `test/example/priv/static/assets/js/app.js` — the same body in the inline mirror, minus the `CopyToClipboard` entry in the explicit `hooks:` map.
- `test/example/lib/example_web/components/demo_bar.ex` — the credential chip gains `data-copy` and `title="Click to copy"`.
- `test/sigra/install/features/admin_hooks_js_test.exs` — the node harness (created).
- `test/example/test/example_web/components/demo_bar_test.exs` — render test for the chip payload and hint (created).
- `test/sigra/install/asset_parity_test.exs` — `code.vt-code--copy` removed from `only_in_example`; the row's reason reworded to the demo helpers alone.
- `test/example/priv/playwright/tests/admin-theme.spec.ts` — a new `admin copy contract` describe with four tests.

## Decisions Made

- **Failure is reported from every path.** The delegate shows the failure toast for a missing clipboard, a rejected promise, and a synchronous throw — the previous handler swallowed all three, which let an operator believe a credential had been copied.
- **`CopyToClipboard` stays exported, not registered.** No admin markup names it, so the hooks-map entry was dead; adopters' own markup may still name it, so the export remains and is a no-op that re-runs the idempotent installer.
- **The node harness counts copy listeners, not all click listeners.** The shell installs three delegated document click listeners (metric help, field help, copy), so an absolute count would be meaningless; the guard asserts exactly one listener reacts to `[data-copy]` before and after a second load.
- **The served-bundle mirror keeps its condensed comment style.** Its code body matches the other two copies; only the explanatory comments differ, matching the file's existing convention.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 3 - Blocking] The tracer's `/admin` page renders no timestamps**
- **Found during:** Task 1 (writing the browser test)
- **Issue:** The plan said the test "loads `/admin`, clicks a timestamp". The overview page renders no `[data-utc]` element at all — timestamps live on the audit surfaces (`audit_index_live`, `audit_user_live`, `user_show_live`, `user_sessions_live`, `users_index_live`).
- **Fix:** The test loads `/admin/audit`, which carries both a timestamp button and the `code.sg-code` chips the second half of the same test needs. The assertion set is unchanged: clipboard equals `data-copy`, matches the ISO-8601 UTC shape, and differs from the display text.
- **Files modified:** `test/example/priv/playwright/tests/admin-theme.spec.ts`
- **Verification:** `npx playwright test ... --grep "copies the attribute payload"` → 1 passed.
- **Committed in:** `3d2d10a39`

**2. [Rule 2 - Missing critical coverage] The demo chip lost its only title affordance**
- **Found during:** Task 2 (migrating `demo_bar.ex`)
- **Issue:** The removed runtime labelling pass was the only thing adding `title="Click to copy"` to the demo chip; the plan said to "keep its existing click-to-copy title", but that title was never in the markup.
- **Fix:** Added `title="Click to copy"` explicitly alongside `data-copy`, and added `test/example/test/example_web/components/demo_bar_test.exs` (not in the plan's `files_modified`) so the payload and the hint are pinned by a test rather than by inspection.
- **Files modified:** `test/example/lib/example_web/components/demo_bar.ex`, `test/example/test/example_web/components/demo_bar_test.exs`
- **Verification:** `cd test/example && MIX_ENV=test mix test test/example_web/components/demo_bar_test.exs` → 1 test, 0 failures.
- **Committed in:** `5254d7a9a`

**3. [Rule 3 - Blocking] The browser lane needed a booted, seeded example**
- **Found during:** Task 1 (precondition)
- **Issue:** `tmp/db.env` points at a closed port (60509) and the precondition requires a reachable seeded example at `SIGRA_EXAMPLE_URL`.
- **Fix:** Dropped the stale `test/example/_build/dev`, created and seeded a dedicated `sigra_p278_04` database on the Homebrew Postgres at 127.0.0.1:5432 with `PG*` set explicitly and `SIGRA_TEST_PG_*` unset, booted the example with `PORT=4011`, and tore both down afterwards (server stopped, database dropped).
- **Verification:** `curl -o /dev/null -w "%{http_code}" http://127.0.0.1:4011/users/log_in` → 200 before the runs; `lsof -iTCP:4011` empty after.
- **Committed in:** no repository change (environment only).

---

**Total deviations:** 3 auto-fixed (2 blocking/coverage, 1 environment)
**Impact on plan:** No scope creep. The URL change keeps the plan's assertions intact; the extra demo-bar test pins an affordance the plan assumed already existed.

## Known Stubs

None. Every copyable element carries a real payload derived from server data; the delegate has no placeholder path.

## Issues Encountered

**Verification results, including pre-existing reds (unchanged from `deferred-items.md`):**

- `MIX_ENV=test mix test test/sigra/install/features/admin_hooks_js_test.exs test/sigra/install/asset_parity_test.exs` → 40 tests, **1 failure**: the pre-existing `passkey_hooks.js` template/example divergence. The `admin_hooks.js` divergence row passes with the reworded reason and the reduced marker list.
- `npx playwright test tests/admin-theme.spec.ts --project=chromium --grep "admin copy contract"` → **4 passed**.
- `npx playwright test tests/admin-theme.spec.ts --project=chromium --grep "admin timestamp"` → **6 passed** (regression check for the shared toast helper).
- `node --check` on all three hook copies → OK. `mix format --check-formatted` on the changed Elixir files → OK.
- Not run: the full `admin-theme.spec.ts` lane, which carries the three pre-existing failures recorded by 278-03 (locked-users subvalue, filtered breadcrumb `Overview` link, 69px topbar ceiling). None is touched by this plan.

## Threat Flags

None beyond the plan's `<threat_model>`. The delegate reads only the clicked element's own attribute and makes no network call (T-278-08); every clipboard failure path now shows the failure toast (T-278-09); the handler returns early on a non-element target and wraps the write (T-278-10). No new dependency, no package install.

## User Setup Required

None - no external service configuration required.

## Next Phase Readiness

- 278-05 can pin the catalog preview to UTC: nothing in the copy path reads or writes the time preference, and the delegate never touches `title`.
- Blocker for a green branch gate remains the pre-existing drift in `deferred-items.md` (passkey hooks divergence, undefined CSS classes, golden `accounts.ex`/STDOUT, three stale `admin-theme` assertions). None is caused by this plan.

---

*Phase: 278-admin-shell-correctness*
*Completed: 2026-12-22*

## Self-Check: PASSED

- All task commits (`3d2d10a39`, `5254d7a9a`) are ancestors of HEAD.
- Created/modified files exist: all three hook copies, `demo_bar.ex`, the node harness, the demo-bar test, the parity guard, and the Playwright spec.
- `STATE.md` / `ROADMAP.md` untouched by this plan.
