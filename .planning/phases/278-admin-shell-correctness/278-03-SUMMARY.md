---
phase: 278-admin-shell-correctness
plan: 03
subsystem: ui
tags: [phoenix, heex, liveview, javascript, hooks, timestamps, css, playwright]

# Dependency graph
requires:
  - phase: 278-admin-shell-correctness
    provides: 278-01 bundled admin_hooks.js into the generated host so a phx-hook can actually mount
  - phase: 278-admin-shell-correctness
    provides: 278-02 shipped Sigra.Admin.Components.timestamp/1, so every admin datetime is a [data-utc] button with UTC text
provides:
  - .sg-time-switch UTC/Local radiogroup in both shells, immediately before the theme switch
  - TimeSwitch hook plus one [data-utc] formatter in all three synced hook copies
  - timestamp-scoped 1500 ms failsafe attribute (data-sg-admin-time-js) bounding the Local-mode suppression rule
  - TimeSwitch registration in the served bundle's explicit hooks map
affects: [278-04 delegated copy contract (the same [data-utc] elements are copy targets), 278-05 catalog preview UTC pin]

# Actuals (#2632) — same estimateTokens scale (chars/4 over the realized diff)
actuals:
  tokens: 18011
  tasks: 2
  commits: 2

# Tech tracking
tech-stack:
  added: []
  patterns:
    - "One formatter owns every [data-utc]; the server renders UTC and the browser rewrites display text and title"
    - "Time-bounded CSS suppression: a timestamp-scoped attribute cleared by setTimeout, never the theme switch's gate"
    - "Grouped structural selectors (.sg-theme-switch, .sg-time-switch) instead of copied declarations"
    - "MutationObserver that re-formats on any mutation inside a [data-utc] and only writes text when it differs"

key-files:
  created: []
  modified:
    - priv/templates/sigra.install/admin/admin_hooks.js
    - test/example/assets/js/admin_hooks.js
    - test/example/priv/static/assets/js/app.js
    - priv/templates/sigra.install/admin/components/admin_shell.ex
    - test/example/lib/example_web/components/admin_shell.ex
    - priv/templates/sigra.install/admin/sigra_admin.css
    - test/example/priv/static/assets/sigra_admin.css
    - test/fixtures/install_golden/tree/priv/static/assets/sigra_admin.css
    - test/fixtures/install_golden/tree/lib/sigra_install_golden_tmp_web/components/admin_shell.ex
    - test/example/priv/playwright/tests/admin-theme.spec.ts
    - test/example/test/example_web/admin_shell_test.exs

key-decisions:
  - "The failsafe lever is data-sg-admin-time-js, never data-sg-admin-js: the latter also gates .sg-theme-switch, so removing it would hide a working theme switch until reload"
  - "The observer re-formats on mutations inside an existing [data-utc] because LiveView patches the <time> text node in place and drops the marker attributes; text is only written when it differs so the observer cannot re-trigger itself"
  - "admin_hooks.js does not apply the stored preference at module load, so the example's storybook preview root pin (Plan 05) is not overwritten by a reviewer's stored Local choice"
  - "Golden rebless was scoped to the two files this plan owns; the 11 other files it rewrote are pre-existing drift and were reverted, not masked"

requirements-completed: [SHELL-02, SHELL-04]

# Coverage metadata (#1602)
coverage:
  - id: D1
    description: "Both shells render a UTC/Local radiogroup immediately before the theme switch, with UTC selected by default and roving tabindex; the example gates it on storybook_preview."
    requirement: SHELL-02
    verification:
      - kind: integration
        ref: "test/example/test/example_web/admin_shell_test.exs#renders Admin and Global for the global admin shell"
        status: pass
      - kind: e2e
        ref: "test/example/priv/playwright/tests/admin-theme.spec.ts#defaults to UTC, persists Local across reload, and formats every timestamp"
        status: pass
      - kind: other
        ref: "git diff test/fixtures/install_golden/tree/lib/sigra_install_golden_tmp_web/components/admin_shell.ex (reblessed markup)"
        status: pass
    human_judgment: false
  - id: D2
    description: "The inline bootstrap resolves the stored preference before paint, sets data-sg-admin-time-js, and clears it after 1500 ms; with the hooks bundle aborted the timestamps stay readable and the theme switch stays visible."
    requirement: SHELL-02
    verification:
      - kind: e2e
        ref: "test/example/priv/playwright/tests/admin-theme.spec.ts#a missing hooks bundle reveals UTC text and keeps the theme switch visible"
        status: pass
      - kind: e2e
        ref: "test/example/priv/playwright/tests/admin-theme.spec.ts#renders stable topbar controls and overview notice before deferred app JS"
        status: pass
    human_judgment: false
  - id: D3
    description: "One client formatter rewrites every [data-utc] on load, on phx:page-loading-stop, and on toggle, producing YYYY-MM-DD HH:MM:SS and writing the complementary zone into title."
    requirement: SHELL-02
    verification:
      - kind: e2e
        ref: "test/example/priv/playwright/tests/admin-theme.spec.ts#timestamp preference formats every timestamp and reveals the complementary zone"
        status: pass
      - kind: e2e
        ref: "test/example/priv/playwright/tests/admin-theme.spec.ts#a fresh context defaults to UTC and leaves the server text unchanged"
        status: pass
    human_judgment: false
  - id: D4
    description: "The timestamp control reuses the theme switch's structural CSS by grouped selectors, its active segment is keyed on the time preference, and the template/example/golden stylesheets are byte-identical."
    requirement: SHELL-04
    verification:
      - kind: integration
        ref: "test/sigra/install/asset_parity_test.exs (all cases pass except the pre-existing passkey_hooks divergence)"
        status: pass
      - kind: other
        ref: "bash scripts/ci/admin-css-conformance.sh"
        status: pass
      - kind: other
        ref: "bash scripts/ci/admin-token-completeness.sh"
        status: pass
      - kind: other
        ref: "diff priv/templates/sigra.install/admin/sigra_admin.css test/fixtures/install_golden/tree/priv/static/assets/sigra_admin.css"
        status: pass
    human_judgment: false
  - id: D5
    description: "Keyboard parity with ThemeSwitch (arrows move focus and select, Home/End, Space/Enter), persistence to sigra.admin.timestamps, and an in-memory fallback with no error copy when storage throws."
    requirement: SHELL-02
    verification:
      - kind: e2e
        ref: "test/example/priv/playwright/tests/admin-theme.spec.ts#keyboard navigation uses radiogroup semantics"
        status: pass
      - kind: e2e
        ref: "test/example/priv/playwright/tests/admin-theme.spec.ts#keeps working in memory when storage is unavailable"
        status: pass
    human_judgment: false

# Metrics
duration: 50min
completed: 2026-12-22
status: complete
commits: 2
plan_head_before: 3c01d89c371ea0a490a986780539be6c1a4da2fb
plan_head_after: ab5a23c85f54086d2723011dd0834bac229e2adc
---

# Phase 278 Plan 03: UTC/Local Timestamp Preference Summary

**A UTC/Local radiogroup that mirrors the theme switch, one formatter that rewrites every `[data-utc]` in the chosen zone with the complementary zone in `title`, and a 1500 ms timestamp-scoped failsafe that keeps timestamps readable when the hooks bundle never runs.**

## Performance

- **Duration:** ~50 min
- **Started:** 2026-12-22T19:05:00-05:00 (approx.)
- **Completed:** 2026-12-22T19:55:00-05:00 (approx.)
- **Tasks:** 2/2
- **Files modified:** 11 code/test/fixture files + `deferred-items.md`

## Accomplishments

- **The control exists and mirrors `ThemeSwitch` structurally.** Both shells render `<div id="admin-time-switch" class="sg-time-switch" phx-hook="TimeSwitch" role="radiogroup" aria-label="Timestamps">` with `UTC` selected (`aria-checked="true" tabindex="0"`) and `Local` unselected, immediately before the theme switch. The example gates it on `storybook_preview` exactly as the theme switch does.
- **One formatter owns every timestamp.** `storedTimePreference/applyTimePreference/renderUtc/renderLocal/shortZoneName/formatTimestamp/formatAllTimestamps/rewriteAllTimestamps/installTimestampFormatter` live identically in the install template, the example source, and the served bundle. The server keeps rendering UTC; the browser writes `YYYY-MM-DD HH:MM:SS` in the selected zone and the complementary rendering into `title` (`UTC: …` in Local mode, `Local: … EST` in UTC mode).
- **The failure mode is bounded and proven.** The bootstrap sets `data-sg-admin-time-js` and clears it after 1500 ms; the suppression rule is keyed on that attribute, so aborting `assets/js/app.js` still leaves every timestamp readable with UTC text **and** leaves `.sg-theme-switch` visible (it stays gated on `data-sg-admin-js`, which is never removed).
- **CSS is reused, not copied.** `.sg-time-switch` / `.sg-time-switch__button` were added to the existing theme-switch structural selector lists (hidden default, un-hide, segment geometry, focus ring, press transform, pointer-fine hover, narrow-viewport rule). Only the active-segment rules are new and keyed on `html[data-sg-admin-time-preference="utc"|"local"]`, with the same dark-theme `--sg-color-on-brand-solid` resolution.
- **`TimeSwitch` is registered in the served bundle's hand-maintained `hooks:` map**, so `phx-hook="TimeSwitch"` actually mounts in the example. `CopyToClipboard` was left in place for Plan 04.
- **The golden tree was reblessed and scoped.** Only `tree/.../components/admin_shell.ex` (+43 lines) and `tree/priv/static/assets/sigra_admin.css` (+72/−24) changed; the CSS is byte-identical to the template.

## Task Commits

Each task was committed atomically:

1. **Task 1: End-to-end "a stored Local preference rewrites one timestamp before paint"** — `2c01b13b5` (feat)
2. **Task 2: Toggle markup, grouped CSS, bounded suppression, and the control contract tests** — `ab5a23c85` (feat)

**Plan metadata:** see the final `docs(278-03)` commit.

## Files Created/Modified

- `priv/templates/sigra.install/admin/admin_hooks.js` — `TIME_STORAGE_KEY`, the time helpers, `TimeSwitch`, `installTimestampFormatter()`, the `TimeSwitch` export, and the header comment.
- `test/example/assets/js/admin_hooks.js` — the same body, with the demo-only functions kept intact.
- `test/example/priv/static/assets/js/app.js` — the same body in the inline mirror plus `TimeSwitch:` in the explicit `hooks:` map.
- `priv/templates/sigra.install/admin/components/admin_shell.ex` — bootstrap extension and the `.sg-time-switch` markup.
- `test/example/lib/example_web/components/admin_shell.ex` — same, gated on `storybook_preview`.
- `priv/templates/sigra.install/admin/sigra_admin.css` — grouped structural selectors, time active-state rules, and the bounded suppression rule.
- `test/example/priv/static/assets/sigra_admin.css` — verbatim copy.
- `test/fixtures/install_golden/tree/priv/static/assets/sigra_admin.css` — reblessed, byte-identical.
- `test/fixtures/install_golden/tree/lib/sigra_install_golden_tmp_web/components/admin_shell.ex` — reblessed rendered shell.
- `test/example/priv/playwright/tests/admin-theme.spec.ts` — two formatting tests and four control-contract tests.
- `test/example/test/example_web/admin_shell_test.exs` — radiogroup/hook/bootstrap assertions.
- `.planning/phases/278-admin-shell-correctness/deferred-items.md` — the pre-existing drift found here.

## Decisions Made

- **The failsafe is timestamp-scoped.** `data-sg-admin-time-js` (cleared at 1500 ms) bounds the Local-mode suppression; `data-sg-admin-js` is never the lever because it also gates `.sg-theme-switch` visibility.
- **No module-load preference application.** `admin_hooks.js` deliberately does not call `applyTimePreference(storedTimePreference())` at load: the inline bootstrap owns the pre-paint resolution, and a load-time write would overwrite the storybook preview root's forced UTC (Plan 05).
- **The observer keys on mutations inside a `[data-utc]`, not only on added `[data-utc]` nodes.** See deviation 1.
- **Golden rebless kept to two files.** The 11 unrelated files the rebless rewrote are recorded as pre-existing drift, not absorbed.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] The plan's observer trigger missed LiveView's in-place `<time>` patches**
- **Found during:** Task 1 (running the Playwright test)
- **Issue:** The plan specified a `MutationObserver` that acts "only when an added node contains an unformatted `[data-utc]`". A real LiveView page formats correctly at `DOMContentLoaded`, then LiveView's connected mount replaces the `<time>` **text node** and drops `data-sg-time-formatted` and `title` from the button. The added node is a text node inside `<time>`, so the planned trigger never fired and all 50 audit timestamps stayed in UTC with no `title`.
- **Fix:** The observer now also inspects `mutation.target.closest("[data-utc]")` and re-formats that element. `formatTimestamp` writes `textContent` only when it differs from the desired text, so the observer's own write cannot re-trigger it (verified: no loop, no hang). The `phx:page-loading-stop` listener also moved from `document` to `window`, matching LiveView's dispatch target and the existing `installPageLoadingIndicator`.
- **Files modified:** all three hook copies.
- **Verification:** `npx playwright test tests/admin-theme.spec.ts --grep "admin timestamp"` → 6 passed; the formatted count equals the `[data-utc]` count (50/50) in the populated-page assertion.
- **Committed in:** `2c01b13b5`

**2. [Rule 2 - Scope discipline] The golden rebless absorbed pre-existing drift**
- **Found during:** Task 2 (`mix sigra.fixture.rebless_golden`)
- **Issue:** The rebless rewrote 13 golden files; only two are this plan's.
- **Fix:** Reverted the 11 unrelated files (STDOUT.txt, accounts.ex, accounts/emails.ex, sudo_controller.ex, sudo_html.ex, session_live.ex, mfa_challenge_live.ex, mfa_settings_live.ex, settings_live.ex, router.ex, TIMESTAMP_create_audit_events.exs). The residual is recorded in `deferred-items.md`, not masked.
- **Verification:** `git status --short test/fixtures/install_golden/` shows exactly the two intended files; `GoldenDiffTest` names only the pre-existing `accounts.ex`/STDOUT drift.
- **Committed in:** `ab5a23c85`

**3. [Rule 3 - Blocking] Stale `_build/dev` blocked the browser lane**
- **Found during:** Task 1 (booting the example for the Playwright run)
- **Issue:** The example's `_build/dev` had been compiled with `SIGRA_STORYBOOK=1`, so `mix` refused to start with a `:storybook_review` compile-env mismatch.
- **Fix:** Removed `test/example/_build/dev` and rebuilt for `PORT=4011` with a dedicated `sigra_p278_03` database (the stale `tmp/db.env` port is closed, so the Homebrew Postgres on 5432 was used with `PG*` set explicitly).
- **Verification:** server booted at `127.0.0.1:4011`; all browser assertions ran against it.
- **Committed in:** no repository change (local build artifact).

---

**Total deviations:** 3 auto-fixed (1 correctness bug, 1 scope discipline, 1 blocking environment issue)
**Impact on plan:** The observer fix is required for the feature to work at all on a real LiveView page; the other two keep the diff honest. No scope creep.

## Known Stubs

None. No placeholder data, no unwired component. The `title` and the formatted text are both produced from the same parsed `data-utc` value.

## Issues Encountered

**Verification results, including pre-existing reds (all recorded in `deferred-items.md`):**

- `MIX_ENV=test mix test test/sigra/install/css_undefined_classes_test.exs test/sigra/install/asset_parity_test.exs` → 43 tests, **2 failures**, both pre-existing: the `passkey_hooks.js` template/example divergence and the undefined `sg-admin-crumbs` / `sg-page-header--user-detail` classes. Neither names a `sg-time-switch` class.
- `cd test/example && MIX_ENV=test mix test test/example_web/admin_shell_test.exs` → 15 tests, **0 failures**.
- `MIX_ENV=test mix ci.install_golden` → 43 tests, **4 failures**, the same pre-existing set 278-01 recorded (2 `GoldenDiffTest`, 2 `GeneratorPasskeysOptOutTest`). No new failure.
- `npx playwright test tests/admin-theme.spec.ts --project=chromium --grep "admin timestamp"` → **6 passed**.
- `npx playwright test tests/admin-theme.spec.ts --project=chromium --grep "admin theme switch"` → 23 passed, **3 pre-existing failures** unrelated to this plan: the locked-users `% of total users` subvalue is gone, the filtered user-detail breadcrumb has no `Overview` link, and the topbar measures 69px against a `<= 65` ceiling. The topbar height was measured directly with and without `.sg-time-switch` in the DOM: **69px both ways**, so the new toggle is not the cause.
- `bash scripts/ci/admin-css-conformance.sh` → PASS. `bash scripts/ci/admin-token-completeness.sh` → PASS.

## Threat Flags

None beyond the plan's `<threat_model>`. The new client code reads one localStorage string with strict equality (T-278-05), bounds the suppression with a timestamp-scoped attribute cleared at 1500 ms (T-278-06), and wraps each element in `try/catch/finally` that still sets the formatted marker (T-278-07). No new network surface, no new dependency.

## User Setup Required

None - no external service configuration required.

## Next Phase Readiness

- 278-04 can move the copy delegate to `[data-copy]`: every timestamp already carries it, and the timestamp `title` is reserved for the complementary zone, so the delegate must not touch it.
- 278-05 must add `data-sg-admin-time-preference="utc"` to the example layout's storybook script; the shell's own bootstrap is gated off under `storybook_preview`, and `admin_hooks.js` never applies the stored preference at load, so the preview pin will hold.
- Blocker for a green branch gate: the pre-existing drift in `deferred-items.md` (passkey hooks, undefined CSS classes, golden `accounts.ex`/STDOUT, three stale `admin-theme` assertions) must be resolved by the reconciliation owner. None is caused by this plan.

---

*Phase: 278-admin-shell-correctness*
*Completed: 2026-12-22*

## Self-Check: PASSED

- All task commits (`2c01b13b5`, `ab5a23c85`) are ancestors of HEAD.
- Created/modified files exist: both shell copies, all three hook copies, the three stylesheet copies, both golden files, and both test surfaces.
- `STATE.md` / `ROADMAP.md` untouched by this plan.
