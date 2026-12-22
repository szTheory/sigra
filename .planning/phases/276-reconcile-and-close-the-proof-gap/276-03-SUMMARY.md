---
phase: 276-reconcile-and-close-the-proof-gap
plan: 03
subsystem: provenance-and-hosted-proof
tags:
  - provenance
  - publish
  - hosted-evidence
  - ci-lane
requires:
  - phase: 276
    plan: 01
    provides: the reconciled archive tree and a zero-open close-out audit
  - phase: 276
    plan: 02
    provides: the pinned pull-request lane contract for the generated-host auth job
provides:
  - remote ref refs/heads/milestone/v1.54-reconcile-and-proof at the local head
  - a draft pull request (#393) against main with the privacy disclosure
  - step-level hosted evidence that the generated-host public auth specs pass
  - removal of the ripgrep dependency that blocked the auth smoke on the hosted runner
affects:
  - PROOF-06
  - PROOF-07
  - milestone-close
actuals:
  tokens: 3800
  tasks: 3
  commits: 2
  plan_head_before: a4aa9e68f2789343871e80ed494442c81540ae06
  plan_head_after: e4efa28a15010205873bd0b7bc95adb08c27ec5a
tech-stack:
  added: []
  patterns:
    - "Evidence read at step level and cross-checked against the fail-closed gate step, because continue-on-error masks a failed step's conclusion as success"
    - "Replace a ripgrep dependency with grep equivalents so the CI lane needs no extra toolchain"
key-files:
  created: []
  modified:
    - .planning/phases/276-reconcile-and-close-the-proof-gap/276-03-SUMMARY.md
    - scripts/ci/generated-public-auth-smoke.sh
    - test/example/lib/example_web/storybook/areas/audit_filter_panel/applied.story.exs
    - test/example/lib/example_web/storybook/areas/user_detail/zoe_empty.story.exs
    - test/example/lib/example_web/storybook/areas/users_filter_panel/long_search.story.exs
    - test/example/lib/example_web/storybook/screens/user_detail.story.exs
    - test/example/lib/example_web/storybook/screens/users/no_matches.story.exs
    - test/example/lib/example_web/storybook/tasklane.ex
    - test/sigra/brand/css_contract_test.exs
    - test/sigra/install/auth_ui_contract_test.exs
    - test/sigra/install/generated_passkey_sign_in_ci_contract_test.exs
key-decisions:
  - "The auth smoke's hosted failure was a missing ripgrep binary, not a browser-spec defect: the readiness loop called rg, absent on the runner, so all five compositions failed before any spec ran. Fixed by replacing rg with grep rather than installing another tool."
  - "PROOF-07 evidence is read from the fail-closed gate step plus the uploaded artifact, never the step conclusion alone, because continue-on-error reports a failed step as success."
  - "The local auth-matrix live-mode failures were CPU-contention flakes: the dedicated hosted runner passed all five compositions, so they are not cited as a branch defect."
  - "The 37 local mix-ci failures and 3 admin-smoke failures are pre-existing branch rot from v1.52/v1.53, not phase-276 work; they are classified and disclosed, not fixed in this provenance phase."
requirements-completed:
  - PROOF-06
  - PROOF-07
status: complete
---

# Phase 276 Plan 03: Publish the Scoped Ref and Prove the Auth Lane Summary

**Published 694 commits as `milestone/v1.54-reconcile-and-proof`, opened draft PR #393 against `main`, and proved the generated-host public auth specs green at step level on hosted run 50960886529 after removing a ripgrep dependency that had silently blocked every composition.**

## Performance

- **Duration:** long multi-round (preflight + two hosted runs)
- **Tasks:** 3
- **Task commits:** 2 deviation fixes; the plan's own tasks produced the ref, the PR, and this SUMMARY rather than source commits

## Preflight (local; the auth-matrix line is a prediction, never evidence)

- **Unreviewed privacy findings:** 169
- **Auth matrix preflight (prediction, not PROOF-07 evidence):** exit 1; live/off FAIL (`reactivation_active`), live/on FAIL (`confirmation_code`, `reactivation_active`), controller/off PASS, controller/on PASS, controller/off+no-org PASS. The two live-mode failures did not reproduce on the dedicated hosted runner (all five compositions passed there), so they are attributed to local CPU contention while two runs shared the machine — not a branch defect.
- **Admin acceptance smoke preflight:** exit 1; 3 failed / 5 passed in `tests/admin-generated.spec.ts` (admin shell desktop+mobile, denial responses, audit presets). These are admin-only generated-host assertions — the class Phase 272 deferred — and are not the auth proof.
- **Audit open items:** 0
- **MIX_ENV=test mix ci:** exit 2; 3660 tests, 37 failures, 12 skipped. Every failure is in a pre-existing brand/catalog/install/planning contract file that the never-pushed branch left unchecked; phase 276 touched none of them. Classified as branch-introduced rot from v1.52/v1.53, out of scope for this provenance phase.

## Hosted evidence (PROOF-07)

- **Run id:** 50960886529
- **Run URL:** https://github.com/szTheory/sigra/actions/runs/50960886529
- **Head SHA:** `e4efa28a15010205873bd0b7bc95adb08c27ec5a`
- **Named base:** `origin/main` at `8ab038970c64a11a0eec3cd688b791ac31695209` ("v1.51 Phase 262: Words and Layout")
- **Job:** `Generated admin Playwright smoke` — conclusion **failure**
  - `Install Playwright browsers` — success
  - `Run generated admin acceptance smoke` — conclusion success but **outcome failure** (the deferred admin-only assertions); this is the job's red cause
  - `Run generated public auth smoke` — conclusion **success**, real outcome **success** (all five compositions passed: live/off 20 scenarios, live/on 20, controller/off 11, controller/on 10, controller/off+no-org 1)
  - `Preserve generated-host smoke failures` — conclusion failure; its log names only `generated admin acceptance result: failure`, confirming the public-auth outcome was success
- **Artifact:** `generated-public-auth-results-50960886529` — present

The job is red because the same job also runs the admin acceptance smoke whose admin-only assertions were deferred by Phase 272. The auth proof is the step plus the artifact, both green. A reviewer must not read the red job as a failed auth proof.

The SUMMARY commit changes no code under test, so the cited run remains the evidence for the code tree it verified at `e4efa28a1`; the SUMMARY commit itself was not separately re-verified.

### Why the step conclusion alone is not the proof

The auth step carries `continue-on-error: true`, so GitHub reports a **failed** step as `conclusion: success` while its `outcome` is `failure`. The first run (50956310102) demonstrated this: the API reported `conclusion: success`, but the fail-closed gate step failed, no artifact existed, and the log showed all five compositions failing at `rg: command not found`. The evidence is therefore read from the gate step and the artifact, not the step conclusion in isolation.

## The `rg` blocker and its fix

The readiness loop at `scripts/ci/generated-public-auth-smoke.sh:780` called `rg` to detect the sign-in surface. On the hosted `ubuntu-24.04` runner `rg` was absent, so every composition failed `generated sign-in surface did not become ready within 60 seconds` before a single spec ran — a deterministic failure a job re-run could not fix. All four `rg` uses in the script were replaced with `grep` equivalents (`grep -c/-n/-q/-oE`). This is CI wiring, in scope for the phase; it changes no auth behaviour.

## Task Commits

1. **Format the branch files the never-pushed branch left unformatted** — `f3029fd1d` (style)
2. **Remove the ripgrep dependency from the auth smoke** — `e4efa28a1` (fix)

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] Formatted nine branch files that failed `mix format --check-formatted`**
- **Found during:** the `MIX_ENV=test mix ci` preflight rung
- **Issue:** the first `mix ci` invocation stopped at the formatter gate on nine files (five storybook stories, `tasklane.ex`, three contract tests) that were committed unformatted because the branch was never pushed and CI never ran.
- **Fix:** `mix format` on those files; formatting-only, no semantic change; `mix format --check-formatted` now exits 0.
- **Files modified:** the nine files listed under `key-files`.
- **Commit:** `f3029fd1d`

**2. [Rule 1 - Bug] Removed the `rg` dependency that blocked the hosted auth smoke**
- **Found during:** the first hosted run (50956310102), after the plan's own push
- **Issue:** the readiness loop required `rg`, which is absent on the runner; all five compositions failed before any browser spec ran.
- **Fix:** replaced all four `rg` uses with `grep` equivalents.
- **Files modified:** `scripts/ci/generated-public-auth-smoke.sh`
- **Commit:** `e4efa28a1`

### Environment adaptations (not code changes)

- The admin smoke's generated host hardcodes `localhost:5432`, while `ecto.create` honored the sourced `PGPORT`; a stale `sigra_admin_smoke_test` on the local Postgres also blocked migration. The disposable smoke databases were dropped and the rung was run against the app's own 5432 defaults. The hosted runner was unaffected.
- The local auth matrix's reactivation seed binds the endpoint on `PORT` (default 4000), which the shared local Docker proxy holds; the local prediction was run with a free `PORT` exported. The hosted run needs no such workaround.

## Issues Encountered

- The branch carries 37 `mix ci` failures and 3 admin-smoke failures from v1.52/v1.53 work that was never CI-checked. They are disclosed and classified, not fixed here; fixing generated live-mode auth flows would be a separate, larger decision.
- The local live-mode auth matrix failures (`reactivation_active`, `confirmation_code`) were load-induced and did not reproduce on the dedicated hosted runner. They are recorded as a local prediction, never as evidence.

## Known Stubs

None introduced by this plan.

## Next Phase Readiness

- PROOF-06 is satisfied: one remote ref at the local head, base unchanged at `8ab038970`, nothing unpushed.
- PROOF-07 is satisfied: the hosted `Run generated public auth smoke` step and the `generated-public-auth-results-50960886529` artifact prove the generated-host auth specs green in the owned pull-request lane.
- Merging PR #393 remains deferred to a separate decision.

## Self-Check: PASSED

- FOUND: remote ref `milestone/v1.54-reconcile-and-proof` at `e4efa28a1`
- FOUND: draft PR #393 against `main` with the privacy disclosure
- FOUND: hosted run `50960886529` with the auth step green and the artifact present
- FOUND: commits `f3029fd1d`, `e4efa28a1`
