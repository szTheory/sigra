---
phase: 278-admin-shell-correctness
plan: 01
subsystem: installer
tags: [install, admin, theme-switch, app-js, injection, golden-fixture]
requires:
  - Sigra.Install.Injector (existing :app_js_passkeys anchor and hooks merge primitives)
  - priv/templates/sigra.install/admin/admin_hooks.js (existing hook body)
provides:
  - Admin.files/1 ships assets/js/admin_hooks.js
  - :app_js_admin_hooks anchor + inject_app_js_admin_hooks/2
  - passkeys incremental merge into an existing hooks object
affects:
  - assets/js/app.js (generated host) — theme hook now bundled
  - mix.exs ci.install_golden lane
tech-stack:
  added: []
  patterns:
    - side-effect ES import for a non-exporting IIFE module
    - in-place hooks-object contents rewrite (never a second hooks key)
key-files:
  created:
    - priv/templates/sigra.install/admin/app_js_admin_hooks_injection.js
    - test/sigra/install/features/admin_js_test.exs
    - .planning/phases/278-admin-shell-correctness/deferred-items.md
  modified:
    - lib/sigra/install/features/admin.ex
    - lib/sigra/install/injector.ex
    - test/sigra/install/asset_parity_test.exs
    - test/sigra/install/features/admin_test.exs
    - test/sigra/install/features/passkeys_js_test.exs
    - test/sigra/install/injector_test.exs
    - test/fixtures/install_golden/STDOUT.txt
    - mix.exs
    - CHANGELOG.md
decisions:
  - Side-effect import (import "./admin_hooks") rather than a named binding, because admin_hooks.js is an IIFE with no export and is mirrored into a classic-script bundle where an ES export cannot exist.
  - Rewrite the single hooks object's contents in place instead of appending a second hooks key, so both admin and passkey spreads survive.
  - Loosen find_colocated_hooks_line/1 and merge ...PasskeyHooks so a later passkeys install on an admin host auto-injects instead of degrading to manual instructions.
  - Count "hooks: {" (not "hooks:") in tests, because the // Sigra admin hooks:start|end markers also contain the substring "hooks:".
metrics:
  duration: ~45m (incl. scaffold/golden runs)
  completed: 2026-12-22
status: complete
actuals:
  tokens: 7248
  tasks: 3
  commits: 3
plan_head_before: 6bc39a661ea6dbe1eff79413eb4cbd299214459b
plan_head_after: 2aefc79965b0d5b9428205b870cd943739da51c8
---

# Phase 278 Plan 01: Admin theme-hook install chain Summary

The Admin install feature now ships `assets/js/admin_hooks.js` and bundles it into the generated `assets/js/app.js` via a new `:app_js_admin_hooks` anchor, so `ThemeSwitch` (Light/Dark/System) actually registers in a freshly generated host. SHELL-01 was a packaging bug: the hook body and the control already existed, but the file was never listed in `files/1` and never imported, so esbuild never bundled it.

## What changed

- **`Admin.files/1`** appends `{:eex, "admin/admin_hooks.js", "assets/js/admin_hooks.js"}` after the `sigra_admin.css` entry.
- **New template** `admin/app_js_admin_hooks_injection.js`: a marker-wrapped (`// Sigra admin hooks:start` / `:end`) side-effect import `import "./admin_hooks"`.
- **`Injector.inject_app_js_admin_hooks/2`** + `apply_anchor(:app_js_admin_hooks, …)`: inserts the import block after the colocated-hooks import, then rewrites the single `hooks: { … }` object contents by appending `...(window.SigraAdminHooks || {})` only when absent, preserving indentation and trailing comma. Falls back to exact manual instructions when the file is non-standard.
- **Passkeys incremental fix**: `find_colocated_hooks_line/1` now captures any hooks object containing `...colocatedHooks` (not just the pristine line), and `inject_app_js_passkeys/2` merges `...PasskeyHooks` into the existing contents instead of substituting the template line. A later `mix sigra.install --passkeys` on an admin-only host auto-injects and keeps the admin spread.
- **Tests**: new `admin_js_test.exs` scaffold suite (default order, idempotency, both spreads + one key, admin-then-passkeys auto-inject, non-standard fallback, and that the copied module assigns `ThemeSwitch` on `window.SigraAdminHooks`); `asset_parity_test` classifies the new snippet; `admin_test` pins the new files/1 tuple and injection; `injector_test` covers plain / passkeys-present / ordering / idempotency / manual-action; `passkeys_js_test` scoped to `--no-admin`; `mix.exs` adds `admin_js_test.exs` to `ci.install_golden`.
- **Golden STDOUT**: one new `* creating assets/js/admin_hooks.js` line. No file added under the golden tree.
- **CHANGELOG**: Unreleased note records the fresh-install behavior and the manual re-run / `mix sigra.upgrade` limitation.

## Verification

- `MIX_ENV=test mix test test/sigra/install/features/admin_js_test.exs test/sigra/install/features/passkeys_js_test.exs` → **18 tests, 0 failures**.
- `MIX_ENV=test mix test test/sigra/install/asset_parity_test.exs:221 test/sigra/install/asset_parity_test.exs:449 test/sigra/install/features/admin_test.exs test/sigra/install/injector_test.exs` → **64 tests, 0 failures** (completeness + injected-snippet + admin + injector).
- `MIX_ENV=test mix test test/sigra/install/double_install_test.exs test/sigra/install/idempotency_test.exs test/sigra/install/generator_passkeys_opt_out_test.exs` → 19 tests, 2 failures — both in `GeneratorPasskeysOptOutTest` and **pre-existing/unrelated** (see below). `double_install_test` and `idempotency_test` pass.
- `git status --porcelain test/fixtures/install_golden/tree` → empty (no new tree file); `git status --porcelain test/fixtures/install_golden/STDOUT.txt` → modified.

### Golden lane: red on pre-existing drift (not caused by this plan)

`MIX_ENV=test mix ci.install_golden` is **not green** on this reconciliation branch, but every residual failure is pre-existing and independent of 278-01. Evidence:

- `GoldenDiffTest` tree: `lib/sigra_install_golden_tmp/accounts.ex` differs (expected 48955 B, actual 58544 B; first mismatch byte 47) — an unchanged template.
- `GoldenDiffTest` STDOUT: fixture lacks the pre-existing `* creating priv/repo/migrations/TIMESTAMP_create_user_passkeys.exs` line and carries an older wrap of the Admin post-instructions paragraph. A line-oriented diff of the freshly generated stdout against the fixture shows the only 278-01 delta (`* creating assets/js/admin_hooks.js`) is present and matches; it does not appear in the residual diff.
- `GeneratorPasskeysOptOutTest`: `--no-passkeys` "enroll_passkey" residue; `--no-passkeys --no-organizations` `admin_shell.ex` `~p"/admin/organizations/#{slug}"` warnings under `--warnings-as-errors`.

All three are recorded in `deferred-items.md`. Reblessing the `accounts.ex` tree and the unrelated STDOUT lines is out of scope for this plan and would mask drift.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] The plan's `count_occurrences(app_js, "hooks:") == 1` assertion is unsatisfiable**
- **Found during:** Task 1 (validating the merge logic before the scaffold run)
- **Issue:** The `// Sigra admin hooks:start` / `// Sigra admin hooks:end` marker comments themselves contain the substring `hooks:`, so a correct file counts 3 occurrences, not 1.
- **Fix:** Count `"hooks: {"` instead, which matches only the actual hooks key. Same intent ("exactly one hooks key"), correct assertion.
- **Files modified:** `test/sigra/install/features/admin_js_test.exs`
- **Commit:** dbfa53283

**2. [Rule 2 - Missing critical functionality] `Admin.post_instructions/2` did not surface manual actions**
- **Found during:** Task 1 (non-standard `app.js` fallback must print instructions)
- **Issue:** `Passkeys.post_instructions/2` filters `report.manual_actions`, but `Admin.post_instructions/2` ignored the report, so the admin manual-action block would be silently dropped.
- **Fix:** Thread `report` through and append `report.manual_actions` filtered to `admin_hooks`, preserving the golden STDOUT (the golden fixture has no `app.js`, so no manual action is recorded).
- **Files modified:** `lib/sigra/install/features/admin.ex`
- **Commit:** dbfa53283

### Deferred (out of scope, logged to deferred-items.md)

- Pre-existing `passkey_hooks.js` template/example byte divergence.
- Pre-existing golden fixture drift (`accounts.ex` tree + two STDOUT lines).
- Pre-existing passkeys opt-out lane failures (`enroll_passkey` residue; `admin_shell.ex` organizations-disabled route warnings).

## Known Stubs

None. The install chain is fully wired: the file is copied, imported as a side effect, and the spread value carries `ThemeSwitch` (asserted by the scaffold test). Plan 05 owns the runtime registration proof.

## Threat Flags

None. No new network endpoint, auth path, or trust-boundary surface. The only shipped file (`admin_hooks.js`) already exists in-repo and is pinned by `asset_parity_test`/`installer_drift_test`.

## Self-Check: PASSED

- All 3 task commits present: dbfa53283, 36c971290, 2aefc7996.
- Created files exist: `priv/templates/sigra.install/admin/app_js_admin_hooks_injection.js`, `test/sigra/install/features/admin_js_test.exs`.
- `STATE.md` / `ROADMAP.md` untouched by this plan.
