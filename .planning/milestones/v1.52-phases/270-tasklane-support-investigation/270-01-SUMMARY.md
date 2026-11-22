---
phase: 270-tasklane-support-investigation
plan: "01"
subsystem: admin
tags: [tasklane, phoenix-liveview, audit, playwright, postgres]
requires:
  - phase: 269-review-runtime-and-feasibility
    provides: Verified example runtime, guarded browser boundary and locked package baseline
provides:
  - Fixed Alice audit facts with persisted chronology, actor/subject attribution and read-only Users return
  - Correct Users status pills for persisted security, confirmation, lock and deletion conditions
  - Mounted Morgan organization-scope positive control and generic global Alice denial
affects: [270-02, admin-users, support-audit, organization-scope]
actuals:
  tokens: 6954
  tasks: 3
  commits: 5
plan_head_before: a8564267744999eb8c00c58e34d581e21ead08fc
plan_head_after: c89bc55110d0ea1603933110371314e60a73a6c4
tech-stack:
  added: []
  patterns:
    - Row-scoped LazyHTML assertions for responsive admin results
    - Example-owned projection of fixed audit facts shared by seed and review tests
key-files:
  created:
    - .planning/phases/270-tasklane-support-investigation/270-01-EVIDENCE.json
    - .planning/phases/270-tasklane-support-investigation/270-01-task-2-red-evidence.json
  modified:
    - test/example/lib/example/demo/seeds.ex
    - test/example/test/example/demo/seeds_test.exs
    - test/example/priv/playwright/tests/admin-flow-support-investigator.spec.ts
    - lib/sigra/admin/live/users_index_live.ex
    - test/example/test/example_web/live/admin_user_index_live_test.exs
    - test/example/priv/playwright/tests/admin-flow-org-admin.spec.ts
key-decisions:
  - Keep occurred_at as fixed occurrence facts while preserving seed insertion order and the product feed's inserted_at DESC display.
  - Ignore false and nil status conditions while continuing to accept non-nil scheduled-deletion timestamps.
  - Resolve Alice's global detail probe from Morgan's actual permitted Acme detail URL in the same session.
patterns-established:
  - Use LazyHTML class and text queries to keep mounted renderer checks independent of LiveView attribute order.
requirements-completed: [TASK-02, TASK-03]
coverage:
  - id: D1
    description: Alice's seeded events retain exact occurrence facts, display in ingestion order and return to the original Users search.
    requirement: TASK-02
    verification:
      - kind: unit
        ref: test/example/test/example/demo/seeds_test.exs#Alice support audit facts retain fixed chronology and insertion order across reruns
        status: pass
      - kind: automated_ui
        ref: playwright admin-flow-support-investigator.spec.ts#read-only Alice audit returns to the same Users search through the breadcrumb
        status: pass
    human_judgment: false
  - id: D2
    description: Responsive Users rows show only status pills supported by the persisted account state.
    requirement: TASK-02
    verification:
      - kind: unit
        ref: test/example/test/example_web/live/admin_user_index_live_test.exs#status pills only show confirmed account warnings in desktop and mobile rows
        status: pass
    human_judgment: false
  - id: D3
    description: Morgan can open Alice inside Acme, while global routes deny her without disclosing target details or admin controls.
    requirement: TASK-03
    verification:
      - kind: automated_ui
        ref: playwright admin-flow-org-admin.spec.ts#org admin reaches Acme Corp admin scope, views member list, navigates to user detail
        status: pass
      - kind: automated_ui
        ref: playwright admin-flow-org-admin.spec.ts#morgan hitting global /admin and Alice detail gets a generic denial without target disclosure
        status: pass
    human_judgment: false
duration: "23m+ observed from first task commit"
completed: 2026-11-21
status: complete
---

# Phase 270 Plan 01: Tasklane Support Investigation Summary

**Fixed Alice's seeded audit chronology and return path, corrected Users status pills, and verified Morgan's real global detail denial.**

## Performance

- **Observed span:** At least 23 minutes from the first task commit (2026-11-21 20:20:57 ET) through final browser verification. The original executor start time was not retained in the continuation handoff.
- **Completed:** 2026-11-21
- **Tasks:** 3
- **Plan files modified:** 6
- **Task commits:** 5

## Accomplishments

- The example seed now projects Alice's login, Admin's impersonation start and stop as fixed occurrence facts: Apr 25, 26 and 27, 2026 at 12:00 UTC. It preserves the existing login/start/stop insertion sequence, so the mounted feed continues to display stop → start → login by inserted_at DESC. The connected Alice audit test verifies actor, effective user, target, Acme scope, labels and the actual Users breadcrumb return without impersonation.
- The Users renderer now omits false and nil conditions while preserving its status-mark and pill ordering, host badges, and non-nil scheduled-deletion timestamp behavior. The mounted renderer test covers the persisted secured, unsecured, locked and scheduled-deletion cases in both desktop and mobile results.
- Morgan's browser flow first opens Alice through the real Acme-scoped route, takes Alice's ID from that URL, then verifies generic denial on global /admin and /admin/users/:id. It checks target data and restricted detail sections are absent, global admin chrome is absent, and Morgan's own account hub still shows her Acme membership.

## Task Commits

1. **Task 1: Follow Alice's seeded audit and return to the original Users search** — 8f46de5d4
2. **Task 2 TDD RED: Add failing status pill regression** — cba7c2fcc
3. **Task 2 TDD GREEN: Ignore false status pill conditions** — 30f60beb4
4. **Task 2 verification repair: Parse status marks through the LiveView DOM** — 61586a5f9
5. **Task 3: Verify Morgan cannot reach global Alice** — c89bc5511

## Verification

- Locked dependency checks passed in dev and test; the lockfile remained byte-identical (SHA-256 5d10c2e3e87afd197b89631fd22316c54f59346a02f07d21359dd8b7d536042c).
- Seed regression: 23 tests, 0 failures.
- Alice browser case: 1 selected test, 1 passed. Morgan browser cases: 2 selected tests, 2 passed.
- Users renderer test file: 7 tests, 0 failures. The new TDD target also passed independently after implementation.
- git diff --check, changed Elixir format checks, and Playwright test discovery passed.
- The original status-pill regression failed on the secured Active desktop row as expected. Its persisted TAP report passed gsd_run check tdd-red-evidence with RED_EVIDENCE_OK; details are in [the RED evidence](./270-01-task-2-red-evidence.json).
- Full commands and observed outcomes are recorded in [machine-readable evidence](./270-01-EVIDENCE.json).

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] Make the existing status-mark assertion tolerate LiveView attribute order**
- **Found during:** Task 2 verification
- **Issue:** The existing regex required class to be the first span attribute, while rendered spans include data-phx-loc first. This made the pre-existing desktop/mobile status-mark check fail before it could verify its expected labels.
- **Fix:** Query .sg-status-mark with the existing LazyHTML dependency and read data-status and rendered text. The desktop/mobile sections, expected labels, and Suspended absence assertion remain intact.
- **Files modified:** test/example/test/example_web/live/admin_user_index_live_test.exs
- **Verification:** The complete focused file passes with 7 tests and 0 failures.
- **Commit:** 61586a5f9

**Total deviations:** 1 auto-fixed test correctness issue.  
**Impact on plan:** This repaired the planned verification command; no product scope or dependency changed.

## TDD Gate Compliance

- **RED:** The secured Active row produced Unconfirmed, No MFA, and Locked on the original renderer. Machine evidence accepted the exact target test failure.
- **GREEN:** A false guard now leaves the accumulator unchanged; the existing nil guard and non-nil deletion timestamp path remain. The full renderer test file passes.
- **REFACTOR:** None required.

## Issues Encountered

- The example test app's default connection pool exceeded the local Postgres connection limit. Focused ExUnit runs used ERL_FLAGS='+S 2:2' to keep the task-local pool within the available connection budget; the final focused file run passed.
- Darwin blocked the first headless Chromium launch on Mach permissions. The exact authorized scoped reruns completed successfully.

## User Setup Required

None. No external service or credential setup is required.

## Next Phase Readiness

Wave 2 can reuse the warm example runtime:

- **Server:** PID 82675, listening on 127.0.0.1:4389; /admin/storybook returned HTTP 302.
- **Seeded dev database:** storybook_tasklane_27001
- **Test database:** example_test_27001
- **Build path:** /private/tmp/sigra-storybook-270-01/build
- **Locked dependencies:** /Users/jon/projects/sigra/test/example/deps
- **Restart command:** from /Users/jon/projects/sigra/test/example, run MIX_ENV=dev PGDATABASE=storybook_tasklane_27001 PORT=4389 SIGRA_STORYBOOK=1 SIGRA_EXAMPLE_BIND=127.0.0.1 MIX_DEPS_PATH=/Users/jon/projects/sigra/test/example/deps MIX_BUILD_PATH=/private/tmp/sigra-storybook-270-01/build mix phx.server.
- **Cleanup owner:** Parent executor retains the server and both task-scoped databases for Wave 2, then owns their cleanup after that wave.

The package lock and Storybook auth/asset boundary were not changed. ROADMAP and STATE bookkeeping remain with the parent executor.

## Self-Check: PASSED

- SUMMARY, plan evidence and RED evidence files exist and both JSON evidence files parse.
- All five task commits are ancestors of the current plan head.

---
*Phase: 270-tasklane-support-investigation*
*Completed: 2026-11-21*
