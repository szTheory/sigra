---
phase: 259-compatibility-policy-pinned-source-and-copy-contract
fixed_at: 2026-11-18T17:51:14Z
review_path: .planning/phases/259-compatibility-policy-pinned-source-and-copy-contract/259-REVIEW.md
iteration: 3
findings_in_scope: 4
fixed: 4
skipped: 0
status: all_fixed
---

# Phase 259: Code Review Fix Report

**Fixed at:** 2026-11-18T17:51:14Z
**Source review:** `.planning/phases/259-compatibility-policy-pinned-source-and-copy-contract/259-REVIEW.md`
**Iteration:** 3 (new findings from the November 18 re-review)

**Summary:**
- Findings in scope: 4
- Fixed: 4
- Skipped: 0

## Fixed Issues

### WR-01: Concatenated literals can split prohibited copy across scanner segments

**Files modified:** `test/support/brand/copy_scan.ex`, `test/sigra/brand/copy_contract_test.exs`
**Commit:** `b66502e6d`
**Applied fix:** The scanner now coalesces adjacent double-quoted literals joined with `<>` before matching. Planted controls cover same-line and wrapped concatenations.

### WR-02: Visible confirmation and submit labels are excluded from the copy scan

**Files modified:** `test/support/brand/copy_scan.ex`, `test/sigra/brand/copy_contract_test.exs`, `priv/templates/sigra.install/core/session_live.ex`
**Commits:** `5e8716c4b`, `f7777c50f`
**Applied fix:** Added `data-confirm`, `phx-disable-with`, and `aria-description` to the visible-copy attributes and their planted controls. Reworded the generated session confirmation using the brand book's “sign in” vocabulary. Updated the existing copy-segment expectation to include confirmation text.

### WR-03: Generated OAuth templates carry prohibited vocabulary outside the copy gate

**Files modified:** `test/support/brand/copy_scan.ex`, `test/support/brand/copy_inventory.ex`, `test/sigra/brand/copy_contract_test.exs`, `test/sigra/brand/copy_inventory_test.exs`, `test/fixtures/brand/copy-inventory/generated.tsv`, `priv/templates/sigra.gen.oauth/oauth_controller.ex`, `priv/templates/sigra.gen.oauth/oauth_settings.html.heex`, `priv/templates/sigra.gen.oauth/oauth_settings_live.ex`
**Commit:** `8daa4a323`
**Applied fix:** Added generated OAuth code and standalone `.heex` files to the scanner and copy inventory, corrected nested EEx extraction, and regenerated the generated inventory. Replaced the OAuth templates' “log in” and “email login” wording with “sign in” and “email sign-in”. Confirmed by planted scope tests that `priv/templates/sigra.upgrade` contains migration code without the user-facing HEEx, gettext, or flash forms covered by this lane, so it remains deliberately excluded. The scanner baseline had no new or stale entries after the source wording changes.

### WR-04: Enumeration-claim sweep misses common promises

**Files modified:** `test/sigra/brand/claims_docs_test.exs`
**Commits:** `65ab5abe9`, `7bd679825`, `3486a70f0`
**Applied fix:** Broadened the claim patterns to recognize blocking, stopping, username enumeration, proof labels, and statements about which emails are registered. Follow-up review controls now catch equivalent-response claims in both response-first and account-first order, preserve a same-attempt qualified statement, and leave claims about differing responses neutral.

## Verification

All checks ran from the isolated review worktree at `/private/tmp/sigra-phase262/.claude/worktrees/rf-259-22206-1795023167`. Formatting checks and `git diff --check` passed. The scanner reported no new or stale baseline entries. The generated copy inventory was regenerated and contains OAuth copy rows.

The three focused contract modules passed: **170 tests, 0 failures**. The original isolated review worktree's ordinary `mix test` entry point stopped before test execution because its inherited build cache lacked `Sigra.MockRepo.Behaviour`; the agent ran those tests directly through ExUnit instead. After integrating the fixes, the standard `MIX_ENV=test mix test` command passed the same three modules in the source worktree: **170 tests, 0 failures**. The claims test module also passed independently: **61 tests, 0 failures**. The full Phase 259 brand suite then passed **773 tests, 0 failures**. Final PR CI is still pending.

---

_Fixed: 2026-11-18T17:51:14Z_
_Fixer: the agent (gsd-code-fixer)_
_Iteration: 3_
