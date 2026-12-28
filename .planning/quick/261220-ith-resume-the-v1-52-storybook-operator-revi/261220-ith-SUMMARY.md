---
phase: quick-261220-ith
plan: "01"
subsystem: admin-ui
tags: [storybook, admin, sessions, playwright, design-baselines]
requires:
  - "Sigra.Admin.Live.UserSessionsLive production renderer"
  - "Tasklane demo seeds (admin + alice)"
provides:
  - "UserSessionsLive.confirm_action/2,3 production copy seam"
  - "Alice session fixtures and four User Sessions screen stories"
  - "Five-step Suspected Compromise operator flow"
  - "Browser proof of the flow, dialog, and empty session list"
affects:
  - lib/sigra/admin/live/user_sessions_live.ex
  - lib/sigra/admin/live/users_index_live.ex
  - test/example/lib/example_web/storybook
  - test/example/priv/playwright/storybook/review.spec.ts
tech-stack:
  added: []
  patterns:
    - "Preview interactions edit fixture assigns only; never call Actions/Auth/repo"
    - "Production renderer + confirm copy are the single source of truth"
key-files:
  created:
    - test/example/lib/example_web/storybook/sessions_screen_preview.ex
    - test/example/lib/example_web/storybook/screens/user_sessions/_user_sessions.index.exs
    - test/example/lib/example_web/storybook/screens/user_sessions/sessions.story.exs
    - test/example/lib/example_web/storybook/screens/user_sessions/revoke_session_confirmation.story.exs
    - test/example/lib/example_web/storybook/screens/user_sessions/revoke_all_confirmation.story.exs
    - test/example/lib/example_web/storybook/screens/user_sessions/after_revocation.story.exs
  modified:
    - lib/sigra/admin/live/user_sessions_live.ex
    - lib/sigra/admin/live/users_index_live.ex
    - test/example/lib/example_web/storybook/tasklane.ex
    - test/example/lib/example_web/storybook/user_flows/support_investigations/suspected_compromise.story.exs
    - test/example/priv/playwright/storybook/review.spec.ts
    - test/example/priv/playwright/.gitignore
    - .planning/notes/sigra-support-investigation-flows.md
decisions:
  - "Revert the six board-* PNGs from HEAD; never recapture or commit a darwin capture"
  - "Make UserSessionsLive.confirm_action/2,3 the single production confirmation-copy seam"
  - "Use synthetic sessions on documentation IP ranges and keep preview events local-only"
  - "Resolve the after-revocation fixture to an empty session list (matches the empty-state artifact, test, and done criteria)"
  - "Mark the Users h1 visually hidden to match the design gallery and the updated review spec"
metrics:
  duration: "1h 46m"
  completed: "2026-12-20"
status: complete
actuals:
  tokens: 75700
  tasks: 3
  commits: 8
plan_head_before: e0860d1ca759f18b7cb2d0418ad3a16a9d9e9a61
plan_head_after: 588986cc13f9f2762b4b4017463e244e27b75252
---

# Phase quick-261220-ith Plan 01: Resume the v1.52 Storybook Operator Review Summary

Restored the CI-native design baselines, landed the in-flight admin and Storybook work as coherent commits, and built the Suspected Compromise flow from real production screens with a browser check.

## What Was Built

- **CI-native baselines restored.** The six `board-*` admin-design PNGs were reverted from HEAD; no darwin capture was committed and the design lane was never run.
- **In-flight work landed.** The mixed working tree became four coherent commits (admin simplification, Storybook flow split, planning notes, runtime config), followed by gate-fix commits.
- **Suspected Compromise flow.** A five-step operator guide now renders the real production Users, User Audit, active-sessions, revoke-all confirmation, and empty-after-revocation screens as iframe previews. Preview clicks cancel and reopen the production dialog locally and never reach a real revoke action.
- **Production copy seam.** `UserSessionsLive.confirm_action/2,3` builds the confirm maps used by both the LiveView handlers and the previews, so titles, copy, and labels cannot drift.
- **Browser proof.** A new review spec asserts the five steps, five previews, three active sessions with both revoke controls, the revoke-all dialog cancel/reopen behavior, and the empty result.

## Tasks

| Task | Name | Commit(s) |
|------|------|-----------|
| 1 | Restore the six CI-native admin-design baselines | revert-only, no commit |
| 2 | Land the in-flight admin and Storybook work | `785702518`, `0b0dda21f`, `c862fd3ad`, `f9368730f`, plus `15f67dc21`, `fa44bd78f` |
| 3 | Build the Suspected Compromise flow from real production screens | `8238f61cd`, `588986cc1` |

## Gate Results

| Gate | Result |
|------|--------|
| `git diff --exit-code HEAD` for the six board PNGs | PASS |
| Root `mix compile --warnings-as-errors` | PASS |
| Root `mix test test/sigra/admin test/sigra/install/features/admin_test.exs` | PASS (143 tests, 0 failures) |
| Example focused admin ExUnit (7 files) | PASS (57 tests, 0 failures) |
| Example dev `mix compile --warnings-as-errors` (storybook on) | PASS |
| Storybook Playwright suite, `--grep-invert 'review disabled\|review access'` | PASS (20 tests) |
| Storybook `review access` with recorded asset paths | PASS (1 test) |
| Final tree clean apart from `.planning/quick/**`, HEAD = flow commit | PASS |

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] Updated the `audit_row` byte goldens**
- **Found during:** Task 2 gate
- **Issue:** The admin simplification changed the audit row to `<time>` elements and a `flat` seam; the characterization goldens still held the old bytes.
- **Fix:** Re-rendered the component and updated both golden constants; no PNG baseline was touched.
- **Files modified:** `test/sigra/admin/components_test.exs`
- **Commit:** `15f67dc21`

**2. [Rule 1 - Bug] Resynced the example auth stylesheet to the installer template**
- **Found during:** Task 2 gate
- **Issue:** `DIST-05` byte-parity failed; the example `sigra_auth.css` lagged the newer tokenised template.
- **Fix:** Copied the template over the example copy.
- **Files modified:** `test/example/priv/static/assets/sigra_auth.css`
- **Commit:** `15f67dc21`

**3. [Rule 1 - Bug] Aligned example breadcrumb tests with the flat chrome**
- **Found during:** Task 2 gate
- **Issue:** The admin simplification removed the Overview crumb, and a new nav-fragment assertion split the fragment twice.
- **Fix:** Dropped the removed crumb assertions and passed the full page to the nav helper.
- **Files modified:** `test/example/test/example_web/admin_shell_test.exs`, `.../admin_user_show_live_test.exs`, `.../admin_user_sessions_live_test.exs`
- **Commit:** `fa44bd78f`

**4. [Rule 1 - Bug] Marked the Users page title visually hidden**
- **Found during:** Task 3 browser gate
- **Issue:** The updated review spec (and the design gallery) expect the compact Users header `h1` to be `sg-visually-hidden`; the landed production renderer omitted it.
- **Fix:** Added `sg-visually-hidden` to the production `h1` and aligned three example test assertions.
- **Files modified:** `lib/sigra/admin/live/users_index_live.ex`, `test/example/test/example_web/admin_shell_test.exs`, `.../admin_user_filters_live_test.exs`
- **Commits:** `8238f61cd`, `588986cc1`

**5. [Rule 2 - Missing critical functionality] Ignored the Storybook Playwright output**
- **Found during:** Task 3 gate
- **Issue:** `test-results-storybook/` was untracked after every storybook run.
- **Fix:** Added `test-results-storybook/` to the Playwright `.gitignore`.
- **Files modified:** `test/example/priv/playwright/.gitignore`
- **Commit:** `8238f61cd`

**6. [Plan inconsistency] After-revocation fixture is empty**
- **Found during:** Task 3 implementation
- **Issue:** The plan said the after-revocation case "drops the 203.0.113.47 row" (leaving two sessions) but also required the production "No active sessions" empty state, an empty-list browser assertion, and an empty-result done criterion.
- **Fix:** Made the fixture's session list empty, which satisfies the artifact description, the browser proof, and the done criteria.
- **Files modified:** `test/example/lib/example_web/storybook/tasklane.ex`
- **Commit:** `588986cc1`

**7. [Environmental] Browser gate needed a tolerant timeout**
- **Found during:** Task 3 gate
- **Issue:** Host load averaged 40–130 from unrelated external workloads (other project CI and a VM). The storybook suite passed 15/20 with the default 60s timeout, with the failures all being LiveView-connect or `page.goto` timeouts, including pre-existing known-good stories.
- **Fix:** Re-ran the suite with `--timeout=180000`; all 20 passed in 9.9m. CI uses a dedicated runner and is not affected.
- **Files modified:** none

## Known Stubs

None. The after-revocation preview intentionally shows the production empty state; it is not a placeholder.

## Threat Surface Scan

No new network endpoints, auth paths, or trust-boundary schema changes. The confirm seam is `@doc false` and behavior-preserving; preview handlers edit fixture assigns only and never call `Sigra.Admin.Users.Actions`, `Sigra.Auth`, or a repo write. Session fixtures use documentation ranges `198.51.100.0/24` and `203.0.113.0/24`.

## Deferred Findings

- **Example JS bundle drift (pre-existing).** The served `test/example/priv/static/assets/js/app.js` embeds Phoenix LiveView JS 1.1.28 while the example depends on 1.1.34. LiveView logs a version-mismatch warning and occasionally falls back to longpoll under load. Not fixed here; it needs the vendored bundle regenerated. This is why the browser gate was sensitive to host load.
- The known `/dev/mailbox` verified-route warning in the example test env remains pre-existing and was not treated as a failure.

## Self-Check: PASSED

- [x] `test/example/lib/example_web/storybook/screens/user_sessions/sessions.story.exs` exists
- [x] `test/example/lib/example_web/storybook/screens/user_sessions/revoke_all_confirmation.story.exs` exists
- [x] `test/example/lib/example_web/storybook/screens/user_sessions/after_revocation.story.exs` exists
- [x] `test/example/lib/example_web/storybook/user_flows/support_investigations/suspected_compromise.story.exs` rewritten from `FlowDraft`
- [x] `test/example/priv/playwright/storybook/review.spec.ts` contains the suspected-compromise test
- [x] Commits `785702518`, `0b0dda21f`, `c862fd3ad`, `f9368730f`, `588986cc1` exist on HEAD
- [x] Six board PNGs match HEAD
