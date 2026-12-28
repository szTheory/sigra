---
phase: "267"
plan: "04"
subsystem: ci
tags: [github-actions, privacy-guard, upgrade-tests, playwright, delivery]
dependency-graph:
  requires:
    - "267-01: required archive discovery for upgrade tests"
    - "267-02: tracked-tree privacy and evidence-size guard"
    - "267-03: three-project admin-eval state reuse"
  provides:
    - "Exact-head local and hosted verification for Phase 267"
    - "Closed upgrade, privacy, and admin-eval TODO records with evidence"
    - "Updated v1.51 milestone audit with three actionable CI findings closed"
  affects: [ci-delivery, milestone-audit]
actuals:
  tokens: 15030
  tasks: 3
  commits: 3
tech-stack:
  added: []
  patterns:
    - "Order local verification from cheap contracts to browser and full CI gates"
    - "Compare hosted wall time and summed runner time without claiming savings within noise"
key-files:
  created:
    - .planning/phases/267-ci-integrity-and-iteration-efficiency/267-DELIVERY.json
    - .planning/phases/267-ci-integrity-and-iteration-efficiency/267-VALIDATION.md
    - .planning/phases/267-ci-integrity-and-iteration-efficiency/267-04-SUMMARY.md
    - .planning/todos/completed/2026-11-13-ci-guard-for-personal-name-and-home-paths.md
    - .planning/todos/completed/2026-11-13-upgrade-tests-silently-excluded-on-main.md
  modified:
    - .github/workflows/ci.yml
    - test/sigra/planning/phase_267_ci_integrity_contract_test.exs
    - test/sigra/planning/phase_232_playwright_economics_test.exs
    - .planning/todos/completed/2026-09-15-admin-eval-webkit-registration-flake-recurrence.md
    - .planning/v1.51-MILESTONE-AUDIT.md
    - .planning/STATE.md
    - .planning/ROADMAP.md
key-decisions:
  - "Use the exact GitHub run as proof of workflow expressions and hosted runner routing; act would duplicate local checks without adding evidence."
  - "Do not claim hosted CI savings: 450 seconds wall and 2,423 runner-seconds are effectively equal to the 459-second/2,420-second baseline."
  - "Retain the full 192-case admin-eval matrix and zero retries while reducing account registrations from 192 to 3."
patterns-established:
  - "Run updated cheap syntax, formatting, self-test, baseline, and contract checks before repeating an expensive local gate."
  - "Keep non-gating admin-eval and published-source upgrade-smoke lanes outside PR gating while requiring archive upgrade tests in the Library mix ci shard."
requirements-completed: []
coverage:
  - id: D1
    description: "Privacy syntax, self-test, and tracked-tree scan run early in fast checks, with CI topology and required archive behavior covered by contracts."
    verification:
      - kind: unit
        ref: "test/sigra/planning/phase_267_ci_integrity_contract_test.exs; required PR run 44829535493 fast checks"
        status: pass
    human_judgment: false
  - id: D2
    description: "The unchanged 192-case admin-eval matrix passes with one account registration per project."
    verification:
      - kind: e2e
        ref: "Full 195-test three-project admin-eval harness on fd809fffe"
        status: pass
      - kind: other
        ref: "Database account deltas: desktop/mobile/dark 1/0/0 to 2/1/1"
        status: pass
    human_judgment: false
  - id: D3
    description: "Exact source SHA passes the complete local mix ci alias and required hosted PR CI; three TODOs close only with evidence."
    verification:
      - kind: integration
        ref: "MIX_ENV=test mix ci on fd809fffe; 3584 tests and 69 threadline guard tests pass"
        status: pass
      - kind: other
        ref: "PR #384 run 44829535493 on fd809fffe; DELIVERY.json identity assertion"
        status: pass
    human_judgment: false
metrics:
  duration: "about 41 minutes from the initial plan-state timestamp to exact-head CI completion"
  completed: 2026-11-20
  status: complete
commits: 3
plan_head_before: 36c6273f6b3f68730eb1416b803cf52e7756415b
plan_head_after: fd809fffe464ad21831e6b100b4ccaad74335a36
---

# Phase 267 Plan 04: Exact-Head CI Delivery Summary

**CI now runs early privacy checks, requires upgrade-test archive discovery, and preserves all admin-eval cases with three registrations; local and hosted gates pass on one exact source SHA.**

## Performance

- **Duration:** About 41 minutes observed from the initial Plan 04 state timestamp through final hosted CI success; task wall time was not separately instrumented.
- **Started:** 2026-11-20T22:02:44Z (prior STATE.md update)
- **Completed:** 2026-11-20T22:38:11Z (required hosted CI success)
- **Tasks:** 3.
- **Files modified:** 15 scoped file paths, including 3 TODO moves.

## Accomplishments

- Put Perl/shell syntax, the privacy-guard planted-failure self-test, and the tracked-tree scan before longer fast-check ratchets. Contracts pin their ordering and preserve archive ownership, browser test coverage, zero retries, and non-gating admin-eval behavior.
- Passed ordered cheap and focused checks, the required-mode archive tests, a representative browser smoke, the full 195-test admin-eval harness, and the full local `MIX_ENV=test mix ci` alias.
- Kept all 192 admin-eval cases (64 per project) with one registration per project, reducing registrations from 192 to 3 without retries or coverage loss.
- Pushed exact tested source `fd809fffe464ad21831e6b100b4ccaad74335a36` to PR #384. Required CI run `44829535493` passed on attempt 1 with no retry; PR remains open.
- Closed the upgrade-test discovery, tracked-tree privacy/evidence, and admin-eval registration TODOs with exact-head evidence. The audit now retains three unrelated project TODOs and nine historical deferred notes.
- Recorded measured CI comparison: 450 seconds wall and 2,423 runner-seconds versus baseline 459/2,420. This is effectively unchanged; no hosted savings claim is made.

## Task Commits

1. **Task 1: Wire privacy ratchet and pin CI topology** — `503e19426` (test), `03c5d46f1` (feat).
2. **Task 2: Run ordered browser/local verification and correct the stale design-state contract** — `fd809fffe` (test).
3. **Task 3: Exact-head hosted CI and audit reconciliation** — planning evidence is captured in metadata commits `c2f10bce3` and `540f16125`.

## Decisions Made

- Skipped `act`: the local project suite and full browser harness passed, and the actual hosted run gives stronger evidence for exact workflow expressions and runner/service routing.
- Kept existing CI cache, concurrency, retry, gating, and required-check settings unchanged.
- Left the separate published-source upgrade smoke skipped for pull requests under its existing condition; the required archive upgrade tests ran in the Library `mix ci` shard.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] Narrowed an outdated Phase 232 storage-state contract.**
- **Found during:** Task 2 full local CI.
- **Issue:** The test counted every Playwright state path, so it failed after the planned admin-eval work added three eval states.
- **Fix:** Limit its uniqueness assertion to the three `admin-design-*` state files.
- **Files modified:** `test/sigra/planning/phase_232_playwright_economics_test.exs`.
- **Verification:** Updated cheap preflight passed 19 tests; full local `mix ci` passed.
- **Committed in:** `fd809fffe`.

**Total deviations:** 1 auto-fixed issue.
**Impact on plan:** The fix repaired a stale contract directly exposed by this phase and changed no product behavior.

## Issues Encountered

- The first full local alias exposed the stale Phase 232 assertion and two Phase 235 tests blocked by the managed macOS sandbox denying nested `sandbox-exec`. The assertion was corrected; the exact sandbox-dependent failures passed under the required host permission. Updated cheap checks then passed before the final full alias rerun.
- One full alias launch was interrupted immediately to honor the requested updated-preflight order. It is recorded in `267-DELIVERY.json` and was not counted as a completed test attempt.
- The full browser harness refreshed render/fix-queue ledgers as a side effect. All derived guards passed; generated ledger churn was restored and is not part of the scoped change.
- A final planning commit initially swept unrelated pre-existing `.planning/` changes because the GSD commit helper was invoked without an explicit file scope. The local planning branch was returned to its preceding scoped commit; all 118 unrelated file contents were restored byte-for-byte, and only the three TODO removals were committed through the helper's `--files-removed` scope. The source checkout and PR were not affected.

## User Setup Required

None.

## Next Phase Readiness

Phase 267 implementation and exact-head delivery are complete. The milestone remains `tech_debt` because the audit still lists three open project TODOs (UI-process machinery, shared-cache writer, and brand-harness findings) and nine historical deferred notes. PR #384 is open and unmerged; merging and milestone archival remain separate boundaries.

---
*Phase: 267-ci-integrity-and-iteration-efficiency*
*Completed: 2026-11-20*

## Self-Check: PASSED

- Delivery JSON parses and proves the tested source SHA matches PR #384 and successful CI run 44829535493; merge, auto-merge, release, tag, publication, and repository-setting flags are false.
- Validation report, delivery receipt, summary, audit, updated state, roadmap, and all three completed TODO records exist.
- The three Plan 04 source commits are ancestors of `fd809fffe464ad21831e6b100b4ccaad74335a36`; the measured commit range from Plan 03 final head is 3.
- The source working tree has no tracked changes; only the pre-existing untracked dependency directories remain.
