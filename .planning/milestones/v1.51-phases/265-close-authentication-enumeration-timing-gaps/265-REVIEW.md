---
phase: 265-close-authentication-enumeration-timing-gaps
reviewed: 2026-11-21T13:42:33Z
depth: standard
files_reviewed: 9
files_reviewed_list:
  - lib/sigra/auth.ex
  - lib/sigra/lockout.ex
  - test/sigra/auth_test.exs
  - test/sigra/architecture_guides_contract_test.exs
  - test/sigra/brand/claims_docs_test.exs
  - test/fixtures/brand/public-surfaces.json
  - guides/introduction/code-walkthrough.md
  - guides/flows/login-and-logout.md
  - test/sigra/lockout_test.exs
findings:
  critical: 0
  warning: 1
  info: 0
  total: 1
status: issues_found
---

# Phase 265: Code Review Report

**Reviewed:** 2026-11-21T13:42:33Z  
**Depth:** standard  
**Files Reviewed:** 9  
**Status:** issues_found

## Summary

Reviewed the lockout-before-password-verification branch, its focused assertions, and the related documentation and claims contracts. The locked and unknown account branches in the config-based authenticator return the same generic failure after invoking the configured no-user verifier. The injectable clock exposes an expiry boundary inconsistency: lockout still denies at the configured duration while reporting zero seconds remaining.

## Warnings

### WR-01: Lockout denies at its expiry instant with zero time remaining

**Severity:** WARNING  
**File:** `lib/sigra/lockout.ex:203`; boundary assertion: `test/sigra/lockout_test.exs:55`  
**Issue:** `DateTime.diff/3` truncates to whole seconds, and `>` treats an elapsed duration equal to `duration` as still locked. Consequently, `check/2` returns `{:error, :account_locked, 0}` at the expiry instant (and can continue denying until the next whole-second difference is greater). This disagrees with “auto-unlocks after duration expires” and exposes a zero-second lock that still rejects sign-in. The new boundary assertion currently pins that behavior.  
**Fix:** Treat the expiry instant as expired by using `>=` for the elapsed-duration comparison, and update the exact-boundary test to expect `:ok`.

---

_Reviewed: 2026-11-21T13:42:33Z_  
_Reviewer: the agent (gsd-code-reviewer)_  
_Depth: standard_
