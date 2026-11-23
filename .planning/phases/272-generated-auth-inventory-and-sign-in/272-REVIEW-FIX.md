---
phase: 272-generated-auth-inventory-and-sign-in
fixed_at: 2026-11-23T00:50:58Z
review_path: .planning/phases/272-generated-auth-inventory-and-sign-in/272-REVIEW.md
iteration: 3
findings_in_scope: 2
fixed: 2
skipped: 0
status: all_fixed
---

# Phase 272: Code Review Fix Report

**Fixed at:** 2026-11-23T00:50:58Z  
**Source review:** `.planning/phases/272-generated-auth-inventory-and-sign-in/272-REVIEW.md`  
**Iteration:** 3

**Summary:**
- Findings in scope: 2
- Fixed: 2
- Skipped: 0

## Fixed Issues

### CR-02: Smoke setup can delete an unowned app directory

**Files modified:** `scripts/ci/passkeys-default-smoke.sh`, `test/sigra/install/generated_passkey_sign_in_ci_contract_test.exs`  
**Commit:** `8aeb7a62a`  
**Status:** fixed; automated verification passed  
**Applied fix:** Non-browser mode now creates a unique `run.*` directory under the selected `TMP_ROOT` and scaffolds `APP_DIR` beneath it. App, install, server, and Playwright paths use that run directory, and setup no longer deletes any path. Browser mode still uses its unique `TMP_ROOT`; its cleanup removes only `RUN_ROOT`.

### WR-03: Cleanup contract misses the `--` root-deletion form

**Files modified:** `scripts/ci/passkeys-default-smoke.sh`, `test/sigra/install/generated_passkey_sign_in_ci_contract_test.exs`  
**Commits:** `8aeb7a62a`, `c5229ec9c`  
**Status:** fixed  
**Applied fix:** The focused contract checks the unique run-directory layout, rejects any `rm` command in both initialization and launch setup (including recursive deletion written with `--`), and checks that browser cleanup targets `RUN_ROOT`.

## Verification

The fixer’s static checks passed: `bash -n`, Elixir source parsing, `mix format --check-formatted`, and `git diff --check`. Post-fix verification then passed:

- `mix test test/sigra/install/generated_passkey_sign_in_ci_contract_test.exs` — 6 tests, 0 failures.
- `bash -n scripts/ci/passkeys-default-smoke.sh` and `git diff --check` — passed.
- Playwright `--list` for `@generated-passkeys-on` — selected the expected 6 tests.
- `GITHUB_WORKSPACE="$PWD" scripts/ci/passkeys-default-smoke.sh --browser` — 6/6 generated-host browser cases passed. HTML and JUnit reports were written under `test/example/priv/playwright/playwright-report/`.
- Final standard review of the original 14-file scope — clean.

The first sandboxed browser attempt stopped before assertions because Chromium could not register its macOS bootstrap service; the same command passed outside that sandbox restriction. The non-browser installer was not run end to end; the unique temporary-directory and no-delete contract is covered by the passing source contract and the clean review.

---

_Fixed: 2026-11-23T00:50:58Z_  
_Fixer: the agent (gsd-code-fixer)_  
_Iteration: 3_
