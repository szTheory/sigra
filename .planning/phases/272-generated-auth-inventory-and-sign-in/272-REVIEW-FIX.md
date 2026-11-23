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
**Status:** fixed: requires human verification  
**Applied fix:** Non-browser mode now creates a unique `run.*` directory under the selected `TMP_ROOT` and scaffolds `APP_DIR` beneath it. App, install, server, and Playwright paths use that run directory, and setup no longer deletes any path. Browser mode still uses its unique `TMP_ROOT`; its cleanup removes only `RUN_ROOT`.

### WR-03: Cleanup contract misses the `--` root-deletion form

**Files modified:** `scripts/ci/passkeys-default-smoke.sh`, `test/sigra/install/generated_passkey_sign_in_ci_contract_test.exs`  
**Commits:** `8aeb7a62a`, `c5229ec9c`  
**Status:** fixed  
**Applied fix:** The focused contract checks the unique run-directory layout, rejects any `rm` command in both initialization and launch setup (including recursive deletion written with `--`), and checks that browser cleanup targets `RUN_ROOT`.

## Verification

Verification ran in the main checkout (`workflow.use_worktrees=false`). `bash -n`, Elixir source parsing, `mix format --check-formatted`, and `git diff --check` passed. Tests were not run as requested; the parent will run focused validation.

---

_Fixed: 2026-11-23T00:50:58Z_  
_Fixer: the agent (gsd-code-fixer)_  
_Iteration: 3_
