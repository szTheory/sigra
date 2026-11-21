---
phase: 259-compatibility-policy-pinned-source-and-copy-contract
reviewed: 2026-11-21T07:30:41Z
depth: standard
files_reviewed: 7
files_reviewed_list:
  - README.md
  - guides/flows/password-reset.md
  - guides/introduction/getting-started.md
  - guides/recipes/testing.md
  - test/example/test/example_web/enumeration_parity_test.exs
  - test/fixtures/brand/public-surfaces.json
  - test/sigra/brand/claims_docs_test.exs
findings:
  critical: 0
  warning: 3
  info: 0
  total: 3
  necessity: 0
status: issues_found
---

# Phase 259: Code Review Report

**Reviewed:** 2026-11-21T07:30:41Z
**Depth:** standard
**Files Reviewed:** 7
**Status:** issues_found

## Summary

Re-reviewed the seven scoped files in the current temp checkout, including their newer durable-recovery wording and parity claims. The README's expanded registration and passkey claims match the current registry and adjacent probes. Three warnings remain in a test control, a reset-call contract scanner, and copyable login routes. No critical issues were found.

## Warnings

### WR-01: Missing-row control crashes the dimension helper

**File:** `test/example/test/example_web/enumeration_parity_test.exs:378-382`
**Issue:** The control deletes `password-signin` and expects `dropped_dimension_violations/1` to return `[]`, because the missing-id rule reports that case separately. The helper at lines 1017-1021 calls `row["compare"]` after `Map.get/2`; with the row absent, `required -- nil` raises. The new control therefore fails instead of checking the intended split between rules.
**Fix:** Skip absent rows in `dropped_dimension_violations/1` (or use `Map.fetch/2` and only compare dimensions for `{:ok, row}`); keep missing-row reporting in `named_surface_violations/1`.

### WR-02: Password-reset and testing snippets use a nonexistent login route

**File:** `guides/flows/password-reset.md:136`; `guides/recipes/testing.md:49`
**Issue:** Both examples use `~p"/users/log-in"`. The generated router exposes `/users/log_in` (also used by the reset-request snippet at password-reset.md:21 and the getting-started guide). Copying these examples into a generated application targets a route that does not exist; verified-route handling may also reject the sigil at compile time.
**Fix:** Change both paths to `~p"/users/log_in"` and check the remaining sample routes against the generated router.

### WR-03: Reset-call contract misses valid user-struct argument forms

**File:** `test/sigra/brand/claims_docs_test.exs:356-366`
**Issue:** The regression test says no published guide may pass a user struct, but `reset_call_args/1` only recognizes calls with `(` after the function name, and `user_struct_arg?/1` recognizes only bare or dotted identifiers ending in `user`. It misses valid Elixir examples such as `Accounts.deliver_user_reset_password_instructions user, callback` and `deliver_user_reset_password_instructions(socket.assigns[:user], callback)`. Either form recreates the function-clause failure while the sweep reports no offender. The planted controls at lines 1057-1078 do not cover these shapes.
**Fix:** Parse relevant Elixir samples where possible, or recognize no-parentheses calls and bracket-access user expressions; add planted controls for both forms.

---

_Reviewed: 2026-11-21T07:30:41Z_
_Reviewer: the agent (gsd-code-reviewer)_
_Depth: standard_
