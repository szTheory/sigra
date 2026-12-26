---
phase: 278-admin-shell-correctness
plan: "11"
subsystem: admin-browser-verification
tags: [playwright, admin, fixtures, accessibility]
status: complete
requires: [278-10]
provides: [admin-journey-contracts, admin-behavior-local-gate]
affects: [278-12, 278-13]
tech-stack:
  added: []
  patterns: [isolated-postgres, role-and-scoped-selectors]
key-files:
  created: []
  modified: [test/example/lib/example/demo/seeds.ex, test/example/test/example/demo/seeds_test.exs, test/example/priv/playwright/tests/admin-coherence-sweep.spec.ts, test/example/priv/playwright/tests/admin-flow-platform-admin.spec.ts, test/example/priv/playwright/tests/admin-flow-support-investigator.spec.ts, test/example/priv/playwright/tests/admin-theme.spec.ts, test/example/priv/playwright/tests/admin-user-operations.spec.ts, test/example/priv/playwright/tests/impersonation.spec.ts]
decisions:
  - Refresh an expired demo lock when seeding so locked-state tests prove a current lock.
  - Measure compact metric contrast on its opaque painted ancestor and retain the 4.5 threshold.
metrics:
  completed: 2026-12-25
  duration: approximately 19 minutes
actuals:
  tasks: 2
  commits: 2
plan_head_before: 9e00420cc79f8087e03b4dbd45d482e19006776c
plan_head_after: e688ad321fd1c10058077b2db812f9d200474d2d
---

# Phase 278 Plan 11: Admin Browser Journeys Summary

The complete local admin behavior lane passed all 68 Chromium cases, including the 11 previously failed journeys and controls, timestamp and copy contracts, scope boundaries, and impersonation termination. The three-file journey tracer passed twice, and the final visibility checks passed separately.

## Before and after

The exact baseline case names and Chromium project are retained under `final_root` and `latest_hosted` in [278-06-EVIDENCE.json](278-06-EVIDENCE.json). Before changes, the six journey failures reproduced: the coherence sweep expected a global body ribbon; both Dave cases expected retired markup and the fixed May lock had expired; both Frank cases expected retired pills; and Alice's audit expected separate actor lines where the compact table presents the same actor and effective user together. The first repair exposed two further stale coherence assumptions: Pat has a passkey and is not an unsecured user, and quick filters now sit behind More filters. The checks now verify Global in the topbar, Carol's actual unsecured state, the filter motion, visible status marks, Dave's unconfirmed list signal and live locked state, both audit event codes, Alice's actor/target summary and exact filtered return, and Frank's deletion and empty states.

The five other failures reproduced at compact metric percentage, Overview breadcrumb, 65px topbar bound, collapsed Confirmed filter, and literal Admin header respectively. The current design contract omits the compact percentage and Overview crumb; the padded topbar measured 69px. The tests retain a bounded height and all four 2T clearance checks in both themes, open More filters, and verify the branded overview link and scoped label. The compact metric's transparent background exposed a second stale contrast assumption; its opaque ancestor is now measured with the unchanged 4.5:1 threshold. The scoped revoke and fresh-sudo impersonation journeys retain their actor, scope, banner, action and termination assertions.

## Verification

- Browser inventory listed 59 cases in the six target files and 68 in the workflow's complete `admin_behavior` list before startup.
- The tracer ran the three journey/coherence specs with `CI=true`, Chromium and zero retries: 13 passed in 1.3 minutes, then 13 passed again in 1.3 minutes. After restoring explicit visibility assertions, five focused cases passed in 27.5 seconds.
- The five originally failing control cases passed in focused runs; the complete workflow list passed 68 in 5.4 minutes with zero retries. The lane contains no screenshot comparisons or recapture; approved images were unchanged.
- Isolated demo seed tests passed 23 cases; the root asset-parity suite passed 36. The three admin stylesheet copies matched. `git diff --check` and Elixir format checks passed.
- The example ran on loopback port 4389 and an isolated PostgreSQL instance on port 55482. The effective dev repository target was verified as `task_owned` before setup. The live lock was refreshed in that task-owned database before the long gate. A mistaken root-directory seed invocation failed before running the seed; the correctly scoped example invocation succeeded. The isolated database and server were stopped after process identity checks; the pre-existing service on 4011 remained running.

## Deviations from Plan

- [Rule 1 - Bug] The demo seed's fixed lock timestamp had expired, so the named locked persona was no longer locked. Refresh an expired lock during seeding and assert the real lock status in the existing seed test. This is a demo fixture change, with no new endpoint or dependency.
- [Rule 1 - Bug] A compact transparent metric made the previous contrast measurement compare against transparent black. Walk to the opaque painted ancestor and fail closed on unsupported partial transparency.
- The exact 46-case second-task command was covered by the complete 68-case workflow command, avoiding a redundant long run. The tracer and targeted cases were also run independently.

The phase-wide hosted CI and visual gates remain open for plans 12 and 13; local success does not replace hosted evidence. No snapshots were recaptured. The existing dirty `.planning/config.json` was preserved.

## Self-Check: PASSED

The changed files and both task commits exist. No new stubs, dependencies, endpoints or trust boundaries were introduced.
