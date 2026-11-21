---
phase: 259-compatibility-policy-pinned-source-and-copy-contract
reviewed: 2026-11-21T06:14:33Z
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

**Reviewed:** 2026-11-21T06:14:33Z
**Depth:** standard
**Files Reviewed:** 7
**Status:** issues_found

## Summary

Reviewed the seven scoped Phase 259 follow-up files and checked the reset API, generated routes, and parity helpers they rely on. I found one parity-test control that raises when exercised, two gaps in the reset-call regression scanner, and copyable guide routes that do not exist in the generated router. No critical issues were found.

## Warnings

### WR-01: Missing-row control crashes the dimension helper

**File:** `test/example/test/example_web/enumeration_parity_test.exs:384-388`
**Issue:** The control deletes `password-signin` and expects `dropped_dimension_violations/1` to return `[]`, because the missing-id rule reports that case separately. The helper at lines 904-909 calls `row["compare"]` after `Map.get/2`; with the row absent, `required -- nil` raises instead. This makes the new control fail instead of checking the intended split between rules.
**Fix:** Skip absent rows in `dropped_dimension_violations/1` (or use `Map.fetch/2` and only compare dimensions for `{:ok, row}`); keep missing-row reporting in `named_surface_violations/1`.

### WR-02: Password-reset and testing snippets use a nonexistent login route

**File:** `guides/flows/password-reset.md:85`; `guides/recipes/testing.md:49`
**Issue:** Both copyable examples use `~p"/users/log-in"`. The generated router exposes `/users/log_in` (as the reset-request snippet itself uses at password-reset.md:33, and as shown by the generated route declarations). Copying either sample into the generated application points to a route that does not exist; the `~p` sigil may also reject it during compilation when verified against the host router.
**Fix:** Change both snippets to `~p"/users/log_in"` and check the remaining links in each flow guide against the generated routes.

### WR-03: Reset-call contract misses valid user-struct argument forms

**File:** `test/sigra/brand/claims_docs_test.exs:283-290`
**Issue:** The regression test says no published guide may pass a user struct, but `reset_call_args/1` only recognizes calls with `(` immediately after the function name, and `user_struct_arg?/1` recognizes only a bare/dotted identifier ending in `user`. It therefore misses valid Elixir examples such as `Accounts.deliver_user_reset_password_instructions user, callback` and `deliver_user_reset_password_instructions(socket.assigns[:user], callback)`. Either form recreates the function-clause failure while the sweep reports no offender. The planted controls at lines 838-859 do not cover these shapes.
**Fix:** Parse relevant Elixir code snippets where possible, or extend the scanner to recognize no-parentheses calls and bracket-access user expressions; add planted controls for both forms.

---

_Reviewed: 2026-11-21T06:14:33Z — Reviewer: gsd-code-reviewer — Depth: standard_
