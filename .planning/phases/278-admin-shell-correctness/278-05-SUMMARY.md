---
phase: 278-admin-shell-correctness
plan: 05
subsystem: ui
tags: [phoenix, heex, liveview, javascript, hooks, playwright, storybook, catalog, theme]

# Dependency graph
requires:
  - phase: 278-admin-shell-correctness
    provides: 278-03 added the UTC/Local control and left admin_hooks.js without a module-load preference apply, so the preview pin can hold
  - phase: 278-admin-shell-correctness
    provides: 278-04 moved every copy target onto data-copy, leaving the timestamp title reserved for the complementary zone
provides:
  - The example storybook root script forces data-sg-admin-time-preference=utc, so a catalog preview cannot inherit a reviewer's stored preference
  - An ExUnit render proof that storybook_preview hides both preference switches and the in-app shell keeps them
  - An iframe-level catalog proof that the preview root is UTC and every timestamp still shows the server-rendered UTC text
  - A generated-host runtime proof that the hooks module executed and a theme click changes the rendered theme and survives a reload (ROADMAP SC1)
  - A formatter-completeness proof across every timestamp-bearing admin screen
affects: [the CI-native snapshot recapture handoff (this plan's checkpoint), the branch reconciliation of the pre-existing reds recorded in deferred-items.md]

# Actuals (#2632) — same estimateTokens scale (chars/4 over the realized diff)
actuals:
  tokens: 4681
  tasks: 2
  commits: 2

# Tech tracking
tech-stack:
  added: []
  patterns:
    - "Pin catalog state at the root layout script, not in the component: the shell component cannot see root.html.heex"
    - "Prove hook execution by the module's shape and a real interaction, never by the bootstrap attribute the inline script sets"
    - "Seed the stored preference before any frame loads (addInitScript) so a preview test actually exercises the leak path"

key-files:
  created: []
  modified:
    - test/example/lib/example_web/components/layouts/root.html.heex
    - test/example/test/example_web/admin_shell_test.exs
    - test/example/priv/playwright/storybook/review.spec.ts
    - test/example/priv/playwright/tests/admin-generated.spec.ts
    - test/example/priv/playwright/tests/admin-theme.spec.ts
    - .planning/phases/278-admin-shell-correctness/deferred-items.md

key-decisions:
  - "The preview UTC pin lives in the storybook root layout script beside the theme pin; the shell component render cannot observe root.html.heex, so the component test asserts only that both switches are hidden"
  - "The storybook iframe test seeds a stored Local preference and a New York timezone, so a leaked preference would visibly change the rendered text; it asserts the root attribute plus UTC text equality rather than the formatter's marker, which a nested-LiveView patch strips in that surface"
  - "The generated-host hook proof asserts the hook object's callable mounted lifecycle (LiveView hooks are objects, not functions) and the copy-delegate marker, then a Light/Dark click and a reload"
  - "The formatter-completeness test runs in the example app lane, where the markers and titles persist, and covers the five timestamp-bearing surfaces"

requirements-completed: [SHELL-07]

# Coverage metadata (#1602)
coverage:
  - id: D1
    description: "A storybook_preview render carries neither the timestamp nor the theme switch, while the in-app shell renders both."
    requirement: SHELL-07
    verification:
      - kind: integration
        ref: "test/example/test/example_web/admin_shell_test.exs#hides both preference switches in a catalog preview and keeps them in the app shell"
        status: pass
    human_judgment: false
  - id: D2
    description: "The catalog iframe root is forced to the UTC preference even with a stored Local preference, and every timestamp still shows the server-rendered UTC text."
    requirement: SHELL-07
    verification:
      - kind: e2e
        ref: "test/example/priv/playwright/storybook/review.spec.ts#review catalog time preference › pin previews to UTC despite a stored reviewer choice"
        status: pass
      - kind: e2e
        ref: "test/example/priv/playwright/storybook/review.spec.ts#review fidelity: preserve native shell and prove the production Users iframe (regression)"
        status: pass
    human_judgment: false
  - id: D3
    description: "The generated host's hooks module executed, a theme click changes the rendered theme, and the choice survives a reload (ROADMAP SC1)."
    requirement: SHELL-07
    verification:
      - kind: e2e
        ref: "test/example/priv/playwright/tests/admin-generated.spec.ts#generated host admin hooks execute and a theme choice survives a reload"
        status: pass
    human_judgment: false
  - id: D4
    description: "Every timestamp on every timestamp-bearing admin screen is formatted into the 19-character shape and carries a complementary-zone title."
    requirement: SHELL-07
    verification:
      - kind: e2e
        ref: "test/example/priv/playwright/tests/admin-theme.spec.ts#admin timestamp formatter completeness › every admin surface formats every timestamp and keeps a complementary title"
        status: pass
    human_judgment: false
  - id: D5
    description: "The amd64-only snapshot recapture and allowlist review are handed to the operator with the intended slugs named; nothing is recaptured locally."
    requirement: SHELL-07
    verification:
      - kind: other
        ref: "Task 3 checkpoint: dispatch commands and intended slugs recorded in this SUMMARY; no local recapture run"
        status: pending
    human_judgment: true

# Metrics
duration: 45min
completed: 2026-12-22
status: checkpoint
commits: 2
plan_head_before: c07078be92ed12086cbf7d667370024c0d4c5a43
plan_head_after: 553a9a20ace626f79de02f5c8e0af67f2068089d
---

# Phase 278 Plan 05: Catalog UTC Pin, Generated-Host Proof, and Formatter Completeness Summary

**Catalog previews are pinned to UTC at the root layout and proven preference-independent at the iframe level, the generated host now proves its hooks actually execute and a theme choice survives a reload, and every timestamp on every timestamp-bearing admin screen is formatted with a complementary title — with the amd64 recapture handed to the operator as a checkpoint.**

## Performance

- **Duration:** ~45 min
- **Tasks:** 2/3 executed (Task 3 is the `checkpoint:human-verify` and was not started, by design)
- **Files modified:** 5 code/test files + `deferred-items.md`

## Accomplishments

- **Catalog previews cannot capture a reviewer's preference.** The example storybook root script now sets `data-sg-admin-time-preference="utc"` beside the existing theme pin. The shell's own bootstrap is gated off under `storybook_preview`, and `admin_hooks.js` deliberately does not apply the stored preference at module load, so the pin holds. The in-app shell still renders both switches.
- **The pin is proven at the level that can see it.** The shell component render cannot observe `root.html.heex`, so the ExUnit test proves only that a `storybook_preview` render carries neither switch; a new storybook review test seeds `sigra.admin.timestamps=local` before any frame loads, runs in `America/New_York`, and asserts the audit preview iframe's root is `utc` with every timestamp still showing the server-rendered UTC text (12/12).
- **The generated host proves execution, not intent.** `admin-generated.spec.ts` now asserts `window.SigraAdminHooks` is an object, `ThemeSwitch.mounted` and `TimeSwitch.mounted` are callable, and `__sigraCopyDelegateInstalled` is true — then clicks Light and Dark, asserts the rendered `data-sg-admin-theme` and `data-sg-admin-theme-preference` change, reloads, and asserts both persist along with the checked Dark segment (ROADMAP SC1's "survives a reload").
- **Formatter completeness is proven on every surface.** A new example-lane test visits `/admin/audit`, `/admin/users`, and the demo admin's detail, audit, and sessions pages; on each it polls until no unformatted `[data-utc]` remains, requires at least one timestamp, and asserts every text matches `YYYY-MM-DD HH:MM:SS` and every element carries a `Local:`/`UTC:` complementary title.
- **The phase gate's pre-existing reds are recorded, not masked.** `deferred-items.md` gained the root suite's 34 reds, the golden lane's 4, the generated-host lane's 3, the example suite's 1, the root `mix format` blocker, and the storybook iframe's marker-stripping observation.

## Task Commits

Each task was committed atomically:

1. **Task 1: Catalog preview UTC pin, hidden switches, and the iframe proof** — `f9d9ea5a4` (feat)
2. **Task 2: Generated-host hook execution, formatter completeness, and the phase gate** — `553a9a20a` (feat)

**Task 3 (checkpoint):** not executed — awaiting the operator's CI-native recapture.

**Plan metadata:** see the final `docs(278-05)` commit.

## Files Created/Modified

- `test/example/lib/example_web/components/layouts/root.html.heex` — the storybook root script sets the UTC time preference beside the theme pin.
- `test/example/test/example_web/admin_shell_test.exs` — preview render hides both switches; in-app shell keeps them.
- `test/example/priv/playwright/storybook/review.spec.ts` — the `review catalog time preference` describe (stored Local preference, New York timezone, root pin, UTC text equality).
- `test/example/priv/playwright/tests/admin-generated.spec.ts` — `generated host admin hooks execute and a theme choice survives a reload`.
- `test/example/priv/playwright/tests/admin-theme.spec.ts` — `admin timestamp formatter completeness` over the five timestamp-bearing screens.
- `.planning/phases/278-admin-shell-correctness/deferred-items.md` — the pre-existing reds and the iframe marker-stripping observation.

## Decisions Made

- **Pin at the layout, prove at the iframe.** The component test cannot see the root layout, so the split is deliberate: ExUnit for the switch gating, Playwright for the root attribute and text.
- **The iframe test asserts text equality, not formatter markers.** A nested LiveView's post-connect patch strips `data-sg-time-formatted` and `title` from the storybook preview's timestamps (see the deferred observation). The marker/title assertions therefore live in the example app lane, where they persist (50/50 on `/admin/audit`, and on all five screens).
- **Hook execution is proven by shape plus interaction.** LiveView hooks are objects with lifecycle callbacks, so the proof is a callable `mounted` plus a real click that changes the rendered theme — never the bootstrap attribute.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] The plan's hook-shape assertion was factually wrong**
- **Found during:** Task 2 (the generated-host smoke)
- **Issue:** The plan said to assert `typeof (window.SigraAdminHooks || {}).ThemeSwitch === "function"`. A LiveView hook is an object with lifecycle callbacks, so a correct implementation returns `"object"` and the planned assertion can never pass.
- **Fix:** Assert the namespace is an object, `ThemeSwitch.mounted` and `TimeSwitch.mounted` are functions, and the copy-delegate marker is true; the click/reload assertions are unchanged.
- **Verification:** `npx playwright test tests/admin-generated.spec.ts --project=admin-generated --grep "hooks execute"` → 1 passed against the scaffolded host; the smoke-equivalent lane → 6 passed, 1 skipped, 3 pre-existing failures.
- **Committed in:** `553a9a20a`

**2. [Rule 1 - Bug] The storybook iframe cannot keep formatter markers**
- **Found during:** Task 1 (the new review spec)
- **Issue:** Polling for zero unformatted `[data-utc]` in the audit preview failed: the formatter runs (12/12 at `phx:page-loading-stop`), then the nested LiveView's patch removes `data-sg-time-formatted` and `title` ~3 ms later, because `installTimestampFormatter` observes `childList` only.
- **Fix:** The iframe test asserts what the plan actually requires of this surface — the root is UTC and every timestamp still shows the server-rendered UTC text (with a stored Local preference seeded and a New York timezone, so a leak would be visible). The marker/title contract is asserted in the example app lane instead.
- **Verification:** the review spec test passes (3.6 s); the `review fidelity` regression passes (26.7 s); the example-lane completeness test passes with markers and titles intact.
- **Committed in:** `f9d9ea5a4` (test shape) and `553a9a20a` (deferred observation)

**3. [Rule 3 - Blocking] The local environment pointed every PG reader at a closed port**
- **Found during:** Task 1/2 (booting the example and the generated host)
- **Issue:** the shell environment carries `PGPORT=60509`/`PGDATABASE=sigra_test` from the stale `tmp/db.env`, so the first smoke run could not connect and the example had to be started with explicit overrides.
- **Fix:** every run used the Homebrew Postgres on 127.0.0.1:5432 with `SIGRA_TEST_PG_*` unset and `PGDATABASE` cleared, a dedicated `sigra_p278_05` database for the example (dropped afterwards), and `ASDF_*` versions for the `/tmp` generated app. Servers stopped and the dedicated database dropped after the runs.
- **Verification:** ports 4011/4017/4389 free after cleanup; `sigra_p278_05` dropped.
- **Committed in:** no repository change (environment only).

---

**Total deviations:** 3 auto-fixed (2 correctness, 1 environment)
**Impact on plan:** no scope creep. The hook-shape fix is required for a correct implementation to pass; the iframe assertion split keeps the catalog proof honest and moves the marker contract to the surface that can hold it.

## Known Stubs

None. Every assertion reads server data or a shipped attribute; no placeholder path was added.

## Issues Encountered

**Verification results, including pre-existing reds (all recorded in `deferred-items.md`):**

- `cd test/example && MIX_ENV=test mix test test/example_web/admin_shell_test.exs` → 16 tests, **0 failures**.
- `npx playwright test --config=storybook/playwright.config.ts --grep "review catalog time preference"` → **1 passed**; `--grep "review fidelity"` → **1 passed**.
- `npx playwright test tests/admin-theme.spec.ts --project=chromium --retries=0` → **35 passed, 3 failed**, the same three pre-existing assertions 278-03 recorded (locked-users `% of total users` subvalue, filtered breadcrumb `Overview`, 69px topbar against a `<= 65` ceiling). The new completeness test passes.
- Generated host: `scripts/ci/admin-acceptance-smoke.sh` with the smoke's own `--grep-invert @generated-passkeys-on` → **6 passed, 1 skipped, 3 failed**, all three pre-existing (`adminShellHeader`'s `header`+`Admin` filter and the collapsed Actor filter). The new hooks/reload test passes.
- `MIX_ENV=test mix test --exclude scaffold` (root) → 3701 tests, **34 failures**, all in `test/sigra/**` (install/brand/planning) — none in `test/example/**`, none reachable from this plan's diff.
- `MIX_ENV=test mix ci.install_golden` → 43 tests, **4 failures**, the same pre-existing set 278-01 recorded (2 `GoldenDiffTest`, 2 `GeneratorPasskeysOptOutTest`).
- `cd test/example && MIX_ENV=test mix test --include example_app` → 490 tests, **1 failure**, the pre-existing audit-row `sg-code` assertion.
- `MIX_ENV=test mix format --check-formatted` → **exits 1** on `test/sigra/admin/components_test.exs` (278-02's line, unformatted), so `mix ci` aborts at its first step. The remaining alias steps were run individually: `deps.get --check-locked` PASS, `deps.unlock --check-unused` PASS, `compile --warnings-as-errors` PASS, `admin-css-conformance.sh` PASS, `admin-token-completeness.sh` PASS. `sigra.dep_off` was not run.

## Threat Flags

None beyond the plan's `<threat_model>`. T-278-11 is mitigated by the layout-level UTC pin plus the hidden switches; T-278-13 by asserting the hook object and its callable `mounted` plus a real theme click and reload. T-278-12 (recapture) is untouched — it is the Task 3 checkpoint.

## User Setup Required

None.

## Next Phase Readiness

- **Task 3 is the open checkpoint.** Both snapshot-recapture paths are `workflow_dispatch`-only amd64 CI jobs; nothing was recaptured locally.
- **Dispatch (once, on this branch):**
  ```
  gh workflow run ci.yml --ref reconcile/v1.52-v1.53-local \
    -f recapture_branch=reconcile/v1.52-v1.53-local
  ```
  This runs `admin_checkpoint_recapture` and `admin_design_recapture` (plus the rest of the workflow) and opens recapture PRs whose base is `reconcile/v1.52-v1.53-local`.
- **Intended checkpoint slugs:** `audit-explorer`, `global-overview`, `global-user-index`, `org-overview`, `org-scoped-admin`, `user-audit`, `user-detail`, `user-sessions`. `impersonation-banner` is the canary: it must not appear in either allowlist.
- **Intended design boards:** `board-audit_row`, `board-cfg-audit`, `board-cfg-user-detail`, plus any board the job reports embedding an audit row. `board-notice` is the canary.
- **After merge:** reset `test/example/priv/playwright/snapshot-allowlist` and `snapshot-allowlist-design` to empty in a follow-up change.
- **Branch-level blockers** remain the pre-existing reds in `deferred-items.md` (including the `mix format` blocker that stops `mix ci` at step 1). None is caused by this plan.

---

*Phase: 278-admin-shell-correctness*
*Completed: 2026-12-22 (tasks 1-2; task 3 checkpoint pending)*

## Self-Check: PASSED

- Both task commits (`f9d9ea5a4`, `553a9a20a`) are ancestors of HEAD.
- Created/modified files exist: the layout, the shell test, both Playwright specs, the storybook spec, and `deferred-items.md`.
- `STATE.md` / `ROADMAP.md` untouched by this plan.
