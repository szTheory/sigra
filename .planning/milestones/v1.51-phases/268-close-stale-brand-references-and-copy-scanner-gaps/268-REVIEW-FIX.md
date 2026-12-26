---
phase: 268
fixed_at: 2026-11-21T04:48:32Z
review_path: .planning/phases/268-close-stale-brand-references-and-copy-scanner-gaps/268-REVIEW.md
iteration: 4
findings_in_scope: 8
fixed: 8
skipped: 0
status: all_fixed
---

# Phase 268: Code Review Fix Report

**Fixed at:** 2026-11-21T04:48:32Z  
**Source review:** `.planning/phases/268-close-stale-brand-references-and-copy-scanner-gaps/268-REVIEW.md`  
**Iteration:** 1

**Summary:**
- Findings in scope across four review rounds: 8
- Fixed: 8
- Skipped: 0

## Fixed Issues

### CR-01: Comments inside a direct message call bypass one-word copy detection

**Files modified:** `test/support/brand/copy_scan.ex`, `test/sigra/brand/copy_contract_test.exs`  
**Commit:** `617d28ea5`  
**Applied fix:** The direct-call argument reader now skips Elixir line comments before recognizing argument separators. Added direct and piped `put_flash` controls with commas inside comments.

### CR-02: Static HEEx text input types evade readable-value scanning

**Files modified:** `test/support/brand/copy_scan.ex`, `test/sigra/brand/copy_contract_test.exs`  
**Commit:** `09040deb3`  
**Applied fix:** A `type={"..."}` expression is treated as static only when it contains one direct string literal, then checked against the existing allowlist. Added text, email, and submit positives and dynamic-type exclusions.

### WR-01: Function definitions are mistaken for direct user-message calls

**Files modified:** `test/support/brand/copy_scan.ex`, `test/sigra/brand/copy_contract_test.exs`  
**Commit:** `9f5418904`  
**Applied fix:** Direct-message extraction skips parenthesized function heads for `def`, `defp`, `defmacro`, `defmacrop`, `defguard`, and `defguardp`. Added `put_flash` and `dgettext` function-head negatives.

## Verification

All checks ran in the main overlay checkout at `/private/tmp/sigra-v151-current`; project configuration sets `workflow.use_worktrees` to `false`.

```text
git diff --check
MIX_ENV=test mix format --check-formatted test/support/brand/copy_scan.ex test/sigra/brand/copy_contract_test.exs
MIX_ENV=test mix test test/sigra/brand/copy_contract_test.exs test/sigra/brand/copy_inventory_test.exs test/sigra/brand/claims_docs_test.exs
178 tests, 0 failures
```

The comment, static-type, and function-head tests each first failed on the reported behavior, then passed after their corresponding fix. No package, CI, public issue, or delivery configuration was changed.

## Follow-Up Review Findings

### Unknown static input types use the browser's Text default

**Commit:** `04873eebd`  
**Applied fix:** Exclude known non-text input states explicitly and treat other statically known values as the HTML invalid-value Text state. Added controls for `unknown`, `future-browser-type`, and invalid `datetime`; unresolved dynamic types remain excluded.

### Direct-message captures are not invoked calls

**Commits:** `46f77d64a`, `e0893e0fd`, `f11a07cb9`, `e6379ab89`  
**Applied fix:** Skip bare, alias-qualified, variable-qualified, and parenthesized captures before direct-message extraction. Keep ordinary and piped calls eligible. Controls cover both `put_flash` and `dgettext` capture forms.

### Statically grouped message strings retain the one-word check

**Commit:** `10dfa4577`  
**Applied fix:** Accept grouped strings, whitespace-separated `<>` concatenation, and non-interpolated `~s`/`~S` literals in direct-message positions. Variables, dynamic calls, and interpolated sigils remain excluded.

The final independent review in `268-REVIEW.md` is clean. The final focused contracts passed 178 tests with no failures.

---

_Fixed: 2026-11-21T04:10:13Z_  
_Fixer: gsd-code-fixer_  
_Iteration: 1_
