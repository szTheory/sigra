---
phase: 270-tasklane-support-investigation
reviewed: 2026-11-22T03:37:55Z
depth: standard
files_reviewed: 18
files_reviewed_list:
  - lib/sigra/admin/live/users_index_live.ex
  - test/example/lib/example/demo/seeds.ex
  - test/example/lib/example_web/storybook/dave_locked.story.exs
  - test/example/lib/example_web/storybook/frank_scheduled.story.exs
  - test/example/lib/example_web/storybook/no_matches.story.exs
  - test/example/lib/example_web/storybook/support_controls.story.exs
  - test/example/lib/example_web/storybook/support_investigation.story.exs
  - test/example/lib/example_web/storybook/tasklane.ex
  - test/example/lib/example_web/storybook/user_audit.story.exs
  - test/example/lib/example_web/storybook/user_detail.story.exs
  - test/example/lib/example_web/storybook/users.story.exs
  - test/example/lib/example_web/storybook/zoe_empty.story.exs
  - test/example/priv/playwright/storybook/review.spec.ts
  - test/example/priv/playwright/tests/admin-flow-org-admin.spec.ts
  - test/example/priv/playwright/tests/admin-flow-support-investigator.spec.ts
  - test/example/test/example/demo/seeds_test.exs
  - test/example/test/example_web/live/admin_user_index_live_test.exs
  - test/example/test/storybook_tasklane_contract.exs
findings:
  critical: 0
  warning: 1
  info: 0
  total: 1
  necessity: 0
status: issues_found
---

# Phase 270: Code Review Report

**Reviewed:** 2026-11-22T03:37:55Z
**Depth:** standard
**Files Reviewed:** 18
**Status:** issues_found

## Summary

Reviewed the committed Phase 270 source changes from `a85642677` through `eb1bc7978`, including the fixed preview timeline, seeded identity lookup, mounted return links, status-pill correction, Storybook examples, and normal product route behavior. The recorded test evidence covers the standard seeded database, but it does not cover a collision with the no-match fixture address.

## Warnings

### WR-01: No-match fixture does not enforce an empty result

**Severity:** WARNING
**File:** `test/example/lib/example_web/storybook/tasklane.ex:82-90, 149-159`
**Issue:** `:no_matches` searches for the fixed, valid address `no-such-user@demo.tasklane.test`, then passes any returned rows straight to the production Users renderer. Example registration accepts user-entered email addresses (`test/example/lib/example_web/live/registration_live.ex:35, 113-116`), so an unconfirmed account can use this address and make the named “No matches” story display a real result. The returned link then opens that populated search despite the story describing it as empty.
**Fix:** Require the `:no_matches` query to return zero rows before building the preview. If it returns any row, choose an unused query and verify it is empty, or render the existing unavailable state instead of presenting a false empty-state specimen.

---

_Reviewed: 2026-11-22T03:37:55Z_
_Reviewer: the agent (gsd-code-reviewer)_
_Depth: standard_
