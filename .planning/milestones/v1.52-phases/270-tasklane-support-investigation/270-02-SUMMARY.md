---
phase: 270-tasklane-support-investigation
plan: "02"
subsystem: admin
tags: [tasklane, phoenix-storybook, liveview, playwright]
requires:
  - phase: 270-tasklane-support-investigation
    provides: Alice seed chronology, Users status corrections, and Morgan scope boundary from Plan 01
  - phase: 269-review-runtime-and-feasibility
    provides: Guarded Storybook runtime, pinned package baseline, and mounted browser boundary
provides:
  - Task-first native Tasklane review catalog with a production Alice and Acme path
  - Shared allowlisted fixture projections for deterministic controls, detail, audit, and named cases
  - Connected seeded links for Dave, Frank, Zoe, and a real filtered-empty Users query
affects: [admin-users, support-audit, organization-scope]
actuals:
  tokens: 28382
  tasks: 4
  commits: 7
plan_head_before: e7368f93116cd00c3a23a8c8526ec627d3ecdaaf
plan_head_after: 2e1b45ffaea42ba3dfd7f47b1f55cf39ebdf679e
commits: 7
tech-stack:
  added: []
  patterns:
    - Example-owned allowlisted fixture adapter shared by production render seams
    - Fixed Storybook preview time with mounted routes retaining live product expiry
key-files:
  created:
    - .planning/phases/270-tasklane-support-investigation/270-02-EVIDENCE.json
    - .planning/phases/270-tasklane-support-investigation/270-02-SUMMARY.md
    - test/example/lib/example_web/storybook/dave_locked.story.exs
    - test/example/lib/example_web/storybook/frank_scheduled.story.exs
    - test/example/lib/example_web/storybook/zoe_empty.story.exs
    - test/example/lib/example_web/storybook/no_matches.story.exs
  modified:
    - test/example/lib/example_web/storybook/tasklane.ex
    - test/example/lib/example_web/storybook/users.story.exs
    - test/example/lib/example_web/storybook/support_investigation.story.exs
    - test/example/lib/example_web/storybook/user_detail.story.exs
    - test/example/lib/example_web/storybook/user_audit.story.exs
    - test/example/lib/example_web/storybook/support_controls.story.exs
    - test/example/test/storybook_tasklane_contract.exs
    - test/example/test/storybook_route_contract.exs
    - test/example/priv/playwright/storybook/review.spec.ts
decisions:
  - Keep the ordinary Alice and Acme flow representative and route story links to real allowlisted seeded identities.
  - Keep preview timestamps deterministic while the mounted product applies its live lockout expiry.
  - Reuse the existing Storybook lock, guards, production renderers, CSS layers, and native shell.
requirements-completed: [TASK-01, TASK-02]
metrics:
  duration: "At least 1h23m observed from the first plan commit; executor start time was not recorded"
  completed: 2026-11-21
status: complete
---

# Phase 270 Plan 02: Task-first Tasklane Storybook Catalog Summary

**A task-first Storybook catalog now follows Alice’s real Acme investigation through production-rendered Users, detail, audit, controls, and distinct seeded outcomes.**

## Accomplishments

- Added one deterministic, example-owned adapter for allowlisted demo identities, fixed audit facts, production Users projections, detail excerpts, and mounted paths. The ordinary entry keeps Alice and the viewing Admin distinct, uses Alice’s actual Acme membership, preserves the search on return, and displays the audit feed in ingestion order.
- Connected native links to production controls, Alice detail and audit, and separate Dave locked, Frank deletion-scheduled, Zoe empty-detail, and no-match stories. The no-match iframe uses the production Users filtered-empty renderer and opens the exact mounted search.
- Reused production status, notice, empty-state, audit-row, Users renderer, and Presenter behavior. Dense results and the named long identity use real seeded rows with only a display-only stress override.
- Verified actual mounted destinations against the same seeded subjects. Dave’s preview is fixed at May 14, 2026 09:10 UTC, where his 09:00 lock is active; the mounted route correctly applies the live 15-minute expiry and shows the same account as unconfirmed without an active lock.
- Kept the existing lockfile, package ownership, auth boundary, CSS cascade, and native shell unchanged. No new route, schema, or dependency was introduced.

## Task Commits

1. **Task 1 TDD RED: Add the failing Tasklane fixture contract** — 121f17c74
2. **Task 1: Open Alice’s real filtered Users view** — 491c442bd
3. **Task 2: Connect review controls, detail, audit, and return** — 469a8754a
4. **Task 3: Link and verify named Tasklane outcomes** — b4366e7f2
5. **Audit repair: Isolate fixed Tasklane fixture projections** — 2e1b45ffa

The seven commits measured from the plan ledger through the audit repair include the five implementation commits, the initial evidence commit, and one concurrent parent-owned Phase 271 planning commit. The Phase 271 commit is recorded here for an accurate branch-range count; it is not part of this plan's files.

## Verification

- Diff and changed-file Elixir format checks passed. The focused fixed-projection contract passes all six TAP assertions, the enabled and default-off compiled route contracts pass, and the default-off build leaves `ExampleWeb.Storybook.Tasklane` absent.
- The focused tracer and fidelity tests passed for the seeded Alice preview, matching mounted result, Storybook assets, theme, and responsive layout. The focused journey test passed for Alice/Acme, production detail and audit renderers, audit order, and return to the original search.
- Final focused headless Chromium run passed all four selected cases: tracer, fidelity, journey levels, and named cases. It verifies the seeded Alice preview against the same mounted UUID/email, exact return search, and preview/mounted audit order. Dave’s fixed snapshot (May 14, 2026 09:10 UTC) intentionally differs from current mounted lock state: the real account is unconfirmed and no longer locked after the product’s live 15-minute expiry. Frank’s deletion schedule, Zoe’s actual empty detail, and the exact mounted no-match query also passed.
- The fixed preview is now independent of ambient database rows. It returns only exact allowlisted UUID/email pairs, derives summary counts from the fixed 10-person fixture set, has a fixed empty no-match projection, and renders only fixed named detail/audit facts. Alice’s preview includes only her expected Acme membership and fixed audit actors; named sparse cases have intentionally empty sessions, identities, organizations, or audit where specified. Mounted links resolve only allowlisted seeded UUIDs.
- The task-owned server remains live at [the Tasklane review journey](http://127.0.0.1:4389/admin/storybook/support_investigation). Its source root is `/Users/jon/projects/sigra/test/example`, BEAM PID 4483, with build `/private/tmp/sigra-storybook-270-01/build`, dev database `storybook_tasklane_27001`, and test database `example_test_27001`. The source and beam both report `2026-11-21 22:50:19 -0500`, after the enabled compile emitted `Compiling 1 file (.ex)`. An unauthenticated GET returns the guarded 302; the focused browser tests authenticate as the seeded platform admin. The persistent launcher log is `/private/tmp/sigra-storybook-270-01/server.log`.
- Full commands, pass results, runtime identity, and evidence boundaries are in [machine-readable evidence](./270-02-EVIDENCE.json). The failed first assertions exposed selector/readiness assumptions in the focused test and were corrected before the final passing run.

## Deviations from Plan

**1. Keep Morgan’s scope contrast limited to Alice’s ordinary case.** Dave, Frank, and Zoe use smaller case-specific identity allowlists, so they must not eagerly resolve Morgan’s separate scope record. The shared projection now loads that contrast only for Alice.

**2. Keep Dave’s preview clock separate from mounted lockout policy.** The seeded lock timestamp is historical by the current review date. The Storybook copy states the fixed snapshot time, while the mounted assertion verifies the real unconfirmed state after the live expiry. The product lockout policy and seed were not changed.

**3. Align browser readiness assertions with the actual container.** The no-match story is hosted in an iframe, and its Storybook shell has no connected LiveView marker. The test now waits for the production preview inside the iframe and checks the mounted empty state in the main content region.

**4. Replace ambient preview queries with exact fixture projections and enforce the compile boundary.** The audit found that fuzzy result loading, global summary metrics, and mutable detail data could make previews depend on unrelated rows. The adapter now renders fixed allowlisted projections and performs only exact email-to-UUID resolution for actual mounted links. The Tasklane adapter uses the same compile-time Storybook flag, and enabled/default-off route contracts assert its presence or absence.
- **Verification:** Six focused fixture assertions, enabled and default-off route contracts, plus all four focused browser cases pass.
- **Files modified:** `test/example/lib/example_web/storybook/tasklane.ex`, `test/example/test/storybook_tasklane_contract.exs`, `test/example/test/storybook_route_contract.exs`.
- **Commit:** 2e1b45ffa

## Self-Check: PASSED

- The five implementation commits are ancestors of the recorded plan head; the measured seven-commit range also includes the evidence commit and one parent-owned Phase 271 planning commit.
- The plan summary and evidence files exist at their declared paths.
- The final four-case browser run passed, the review server is listening on 127.0.0.1:4389, and generated Playwright result files were removed after the machine-readable evidence was recorded.

## Known Stubs

None.
