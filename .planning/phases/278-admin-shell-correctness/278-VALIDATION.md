---
phase: "278"
slug: "admin-shell-correctness"
# status lifecycle: draft (seeded by plan-phase) → validated (set by validate-phase §6)
# audit-milestone §5.5 distinguishes NOT-VALIDATED (draft) from PARTIAL (validated + nyquist_compliant: false) (#2117)
status: draft
nyquist_compliant: false
wave_0_complete: false
created: "2026-12-22"
---

# Phase 278 — Validation Strategy

> Per-phase validation contract for feedback sampling during execution.

---

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | ExUnit (Elixir 1.19.5 / OTP 28.5) for server markup and the installer; Playwright 1.59.1 for the admin shell; a small Node harness for the client formatter and copy delegate |
| **Config file** | `mix.exs`; `test/example/priv/playwright/playwright.config.ts` |
| **Quick run command** | `MIX_ENV=test mix test test/sigra/admin/components_test.exs` |
| **Full suite command** | `MIX_ENV=test mix ci` (root) and `MIX_ENV=test mix test` (from `test/example`) |
| **Estimated runtime** | quick ~5 s; full ~8-12 min |

---

## Sampling Rate

- **After every task commit:** the quick run command for the plan's own test file.
- **After every plan wave:** `MIX_ENV=test mix test` from `test/example` plus the admin ExUnit suites.
- **Before `/gsd-verify-work`:** `MIX_ENV=test mix ci` green, the example suite green, and the snapshot recapture dispatched on CI (never on darwin).
- **Max feedback latency:** 60 seconds.

---

## Per-Task Verification Map

| Task ID | Plan | Wave | Requirement | Threat Ref | Secure Behavior | Test Type | Automated Command | File Exists | Status |
|---------|------|------|-------------|------------|-----------------|-----------|-------------------|-------------|--------|
| 278-01-01 | 01 | 1 | SHELL-01 | T-278-01 | The hooks file ships and the generated `app.js` carries a side-effect import whose value is not undefined | unit | `MIX_ENV=test mix test test/sigra/install/features/admin_js_test.exs` | ❌ W0 | ⬜ pending |
| 278-01-02 | 01 | 1 | SHELL-01 | T-278-01 | The new `:app_js_admin_hooks` anchor merges without adding a second `hooks:` key, and a later passkeys install still auto-injects | unit | `MIX_ENV=test mix test test/sigra/install/injector_test.exs` | ✅ | ⬜ pending |
| 278-01-03 | 01 | 1 | SHELL-01 | T-278-02 | The golden fixture reflects only the intended STDOUT delta | unit | `MIX_ENV=test mix ci.install_golden` | ✅ | ⬜ pending |
| 278-02-01 | 02 | 2 | SHELL-03 | T-278-03 | One formatter renders every in-scope timestamp and raises on a wrong type | unit | `MIX_ENV=test mix test test/sigra/admin/components_test.exs` | ✅ | ⬜ pending |
| 278-02-02 | 02 | 2 | SHELL-03, SHELL-05 | T-278-03 | Every timestamp carries `data-utc` and a UTC-`Z` `data-copy`; no zone prints inline | unit | `MIX_ENV=test mix test test/sigra/admin/components_test.exs` | ✅ | ⬜ pending |
| 278-02-03 | 02 | 2 | SHELL-03 | T-278-04 | The golden tree and the parity-pinned CSS match their templates | unit | `MIX_ENV=test mix ci.install_golden` | ✅ | ⬜ pending |
| 278-03-01 | 03 | 3 | SHELL-02, SHELL-04 | T-278-05 | The toggle mounts, persists to localStorage, and hover reveals the complementary zone | browser | `cd test/example/priv/playwright && npx playwright test tests/admin-theme.spec.ts` | ✅ | ⬜ pending |
| 278-03-02 | 03 | 3 | SHELL-02 | T-278-06 | The `data-sg-admin-time-js` failsafe reveals UTC text without hiding the theme switch | browser | `cd test/example/priv/playwright && npx playwright test tests/admin-theme.spec.ts` | ✅ | ⬜ pending |
| 278-04-01 | 04 | 4 | SHELL-06 | T-278-08 | Every `[data-copy]` copies UTC-`Z` and shows one toast; a second copy replaces rather than stacks | unit | `MIX_ENV=test mix test test/sigra/install/features/admin_hooks_js_test.exs` | ❌ W0 | ⬜ pending |
| 278-04-02 | 04 | 4 | SHELL-06 | T-278-09 | Clipboard failure names a recovery the operator can perform on the element | browser | `cd test/example/priv/playwright && npx playwright test tests/admin-theme.spec.ts` | ✅ | ⬜ pending |
| 278-05-01 | 05 | 5 | SHELL-07 | T-278-11 | Catalog previews default to UTC and hide both switches | unit | `cd test/example && MIX_ENV=test mix test test/example_web/admin_shell_test.exs` | ✅ | ⬜ pending |
| 278-05-02 | 05 | 5 | SHELL-01, SHELL-07 | T-278-12 | A generated host's theme switch registers, changes the theme, and survives a reload | integration | `scripts/ci/admin-acceptance-smoke.sh --test all` | ✅ | ⬜ pending |
| 278-05-03 | 05 | 5 | SHELL-03, SHELL-04, SHELL-05, SHELL-06 | T-278-13 | The phase gate passes with only the recorded pre-existing reds outstanding | command | `MIX_ENV=test mix ci` | ✅ | ⬜ pending |
| 278-06-01 | 06 | 6 | SHELL-03, SHELL-05 | T-278-14 | Preserve fractional precision and scrub capture stamps | unit | `MIX_ENV=test mix test test/sigra/admin/components_test.exs` and example catalog tests | ✅ | ✅ green |
| 278-06-02 | 06 | 6 | SHELL-04, SHELL-07 | T-278-15 | Recover titles after attribute patches and settle without further writes | browser | `npx playwright test --config=storybook/playwright.config.ts --grep "review catalog time preference"` | ✅ | ✅ green |
| 278-06-03 | 06 | 6 | SHELL-06 | T-278-16 | Known chips copy by keyboard and click. Missing IP stays inert. | browser | `npx playwright test tests/admin-theme.spec.ts --project=chromium --grep "admin copy contract"` | ✅ | ✅ green |

*Status: ⬜ pending · ✅ green · ❌ red · ⚠️ flaky*

Plan 05's third task is the `checkpoint:human-verify` snapshot recapture; it has no automated command and is recorded under Manual-Only below.

---

## Wave 0 Requirements

- [ ] `test/sigra/install/features/admin_js_test.exs` — scaffold test modelled on `passkeys_js_test.exs`; added to the `ci.install_golden` alias so the merge proof runs in the phase gate.
- [ ] `test/sigra/install/features/admin_hooks_js_test.exs` — the node harness plan 04 creates for the delegated copy handler (an inline `document`/`window`/`navigator` stub; no `.mjs` file and no `playwright/harness/` directory).

---

## Manual-Only Verifications

| Behavior | Requirement | Why Manual | Test Instructions |
|----------|-------------|------------|-------------------|
| Snapshot baselines recaptured | SHELL-03, SHELL-04, SHELL-05 | Both recapture paths are `workflow_dispatch`-only amd64 CI jobs; recapturing on darwin produces wrong baselines | Dispatch the CI recapture jobs, then confirm the 9 checkpoint slugs × 3 projects and the affected `board-*` boards updated, with `impersonation-banner` and `board-notice` canaries unchanged. |

---

## Validation Sign-Off

- [ ] All tasks have `<automated>` verify or Wave 0 dependencies
- [ ] Sampling continuity: no 3 consecutive tasks without automated verify
- [ ] Wave 0 covers all MISSING references
- [ ] No watch-mode flags
- [ ] Feedback latency < 60s
- [ ] `nyquist_compliant: true` set in frontmatter

**Approval:** pending
