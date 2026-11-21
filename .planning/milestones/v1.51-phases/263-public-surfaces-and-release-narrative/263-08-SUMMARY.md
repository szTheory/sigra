---
phase: 263-public-surfaces-and-release-narrative
plan: "08"
subsystem: release-verification
tags: [pull-request-ci, dependency-resolution, public-surfaces, gap-closure]

# Dependency graph
requires:
  - phase: 263-public-surfaces-and-release-narrative
    provides: README and guide pins, resolver script, and pull-request CI wiring.
provides:
  - Pull-request CI proof that `~> 1.7.1` selects non-retired Sigra 1.7.1.
  - Exact code-only PR delivery evidence with the PR open and unmerged.
  - BPUB-05 marked complete with the resolver evidence recorded.
affects: [v1.51-milestone-closeout, release-verification]

# Actuals (#2632)
actuals:
  tokens: 3500
  tasks: 1
  commits: 5
plan_head_before: 2ba9d99bc
plan_head_after: 18eb82a15

# Tech tracking
tech-stack:
  added: []
  patterns:
    - Run inexpensive syntax, formatter, diff, workflow-wiring, and path-inventory checks before dispatching long remote CI.
    - Record the exact PR and CI head SHAs together with resolver output before closing a CI-only requirement gap.

key-files:
  created:
    - .planning/phases/263-public-surfaces-and-release-narrative/263-PR-DELIVERY.json
    - .planning/phases/263-public-surfaces-and-release-narrative/263-08-SUMMARY.md
  modified:
    - README.md
    - mix.exs
    - doc/llms.txt
    - test/sigra/brand/name_clearance_test.exs
    - test/sigra/brand/policy_docs_test.exs
    - test/sigra/brand/vendored_assets_test.exs
    - test/sigra/planning/phase_148_evaluator_funnel_and_first_run_dx_test.exs
    - test/sigra/planning/phase_242_shift_left_contract_test.exs
    - .planning/phases/263-public-surfaces-and-release-narrative/263-VERIFICATION.md
    - .planning/phases/263-public-surfaces-and-release-narrative/263-REVIEW.md
    - .planning/REQUIREMENTS.md

key-decisions:
  - "Record 150 tracked PR paths after incorporating the two narrow CI contract fixes; the diff contains no planning paths or planning deletions."
  - "Close BPUB-05 from the successful resolver run while keeping PR #384 open and unmerged pending approval for that specific merge."
  - "Keep social-preview configuration deferred; no release, tag, publication, or repository setting change occurred."

patterns-established:
  - "Before a long CI run, check formatting, docs index consistency, shell syntax, workflow trigger/invocation count, and exact diff boundaries."
  - "A PR head and its required CI head must match before recording remote evidence as proof."

requirements-completed: [BPUB-05]

coverage:
  - id: D1
    description: "Pull-request CI resolves the approved `~> 1.7.1` requirement to a non-retired Sigra release."
    requirement: BPUB-05
    verification:
      - kind: integration
        ref: "PR #384 CI run 44196736378 passed on head 4a30f0aee6e123874039091f487d85edb8d131fb; Library tests shard passed. Exact resolver output was captured in run 44184311664; resolver code is unchanged."
        status: pass
    human_judgment: false
  - id: D2
    description: "The delivery record proves the exact code-only PR base/head, zero planning paths/deletions, and open/unmerged state."
    requirement: BPUB-05
    verification:
      - kind: other
        ref: "263-PR-DELIVERY.json and jq predicate checks"
        status: pass
    human_judgment: false

# Metrics
duration: "untracked across session continuation"
completed: 2026-11-17
status: complete
---

# Phase 263 Plan 08: BPUB-05 Resolver CI Gap Closure Summary

**Proved the published Sigra pin resolves in pull-request CI and recorded the clean, still-unmerged Phase 263 delivery.**

## Performance

- **Duration:** Not tracked across the prior session handoff.
- **Started:** The plan resumed from existing PR and CI evidence.
- **Completed:** 2026-11-17.
- **Tasks:** 1.
- **Product files modified:** 8. Phase evidence and requirement-state files are listed below.

## Accomplishments

- Opened Phase 263 code-only [PR #384](https://github.com/szTheory/sigra/pull/384) against `main` at `8ab038970c64a11a0eec3cd688b791ac31695209`; its current head is `4a30f0aee6e123874039091f487d85edb8d131fb`.
- Required pull-request CI run [44196736378](https://github.com/szTheory/sigra/actions/runs/44196736378) passed on the current head, including the resolver-containing Library tests shard. The exact resolver output was captured on the earlier passing run [44184311664](https://github.com/szTheory/sigra/actions/runs/44184311664), and the resolver implementation did not change.
- Recorded all 150 tracked paths. The PR has zero `.planning/` paths and zero `.planning/` deletions, and its product tree matches the source branch.
- Preserved the README hierarchy and `Install Sigra` action, then pinned the ExDoc extra title to `Sigra` so generated `doc/llms.txt` remains stable. `mix docs --warnings-as-errors` and `scripts/ci/check-docs-index.sh` passed.
- Tightened the claims-status and font-at-rule guards, removed duplicate routing assertions, and added the README-title contract. The three directly affected test files passed with 68 tests and no failures; the final eight-file code review is clean.
- Marked BPUB-05 complete after the passing current-head CI run. The final review also covered the explicit ExDoc README title fix and its index contract; it found no issues. UI review remains 18/24 with rendered ExDoc light/dark, 375px overflow, and GitHub README appearance still awaiting visual review.
- Kept the PR open and unmerged. No release, tag, package publication, or repository setting change occurred.

## Task Commits

1. **Task 1: Repair formatting and docs-index CI checks** — `0e5b7bffa` (fix).
2. **Task 1: Align contracts with the code-only release diff** — `828d5a037` (test).
3. **Task 1: Align README hierarchy with the UI spec** — `1361ced2d` (fix).
4. **Task 1: Tighten brand contract guards** — `57f9d7693` (fix).
5. **Task 1: Preserve README docs title** — `18eb82a15` (fix).

**Plan metadata:** `2ba9d99bc` (docs: plan BPUB-05 resolver CI gap closure).

The five phase code commits were mirrored to PR branch as `0415be73c`, `b80b0f310`, `d31cd7362`, `5346f7805`, and `4a30f0aee`.

## Files Created/Modified

- `.planning/phases/263-public-surfaces-and-release-narrative/263-PR-DELIVERY.json` — exact path inventory, PR/CI SHAs, resolver output, and unmerged delivery state.
- `.planning/phases/263-public-surfaces-and-release-narrative/263-VERIFICATION.md` — updated goal and requirement verification with the passing resolver evidence.
- `.planning/REQUIREMENTS.md` — BPUB-05 marked complete.
- `.planning/ROADMAP.md` and `.planning/STATE.md` — updated by GSD after the refreshed goal verification.

## Decisions Made

- The PR remains open until the owner approves merge of PR #384 specifically.
- The social-preview setting remains a separate deferred operator action.
- Run the cheap consistency checks before dispatching another long CI suite; they surfaced the formatting/docs-index issue before the successful final run.

## Deviations from Plan

### Auto-fixed CI failures

**1. Formatting and generated docs index mismatch**

- **Found during:** First qualifying CI attempt, run `44180207994`.
- **Issue:** `test/sigra/brand/policy_docs_test.exs` formatting and `doc/llms.txt` disagreed with the docs index check.
- **Fix:** Formatted the test and regenerated the docs index.
- **Verification:** Formatter and `scripts/ci/check-docs-index.sh` passed; committed in `0e5b7bffa`.

**2. Contracts assumed planning files would ship in the strict PR**

- **Found during:** Second CI attempt, run `44182088746`.
- **Issue:** Two contract tests depended on planning TODO moves absent from the filtered PR; one pinned an old Sigra range and another expected previous showcase wording.
- **Fix:** Narrowed the name-clearance contract to the public evidence, updated the pin contract to `~> 1.7.1`, and aligned the showcase expectation with current copy.
- **Verification:** 26 targeted tests passed locally; final pull-request CI run `44184311664` passed across required jobs.
- **Committed in:** `828d5a037` and mirrored PR commit `b80b0f310`.

**3. README hierarchy changed ExDoc's inferred page title**

- **Found during:** PR CI run `44194913423`, `Library tests (dep-off — Threadline absent)`.
- **Issue:** With the contract-required title below the lockup and install action, ExDoc inferred the filename `README`, changing the generated llms index entry.
- **Fix:** Set the README ExDoc extra title explicitly to `Sigra` and added a contract assertion for `- [Sigra](readme.md)`.
- **Verification:** `mix docs --warnings-as-errors`, the docs-index guard, and the focused tests passed; required PR CI run `44196736378` passed on the updated head.
- **Committed in:** `18eb82a15` and mirrored PR commit `4a30f0aee`.

**Total deviations:** 3 auto-fixed CI issues. Each was required to make the code-only PR pass its intended checks; no product scope was added.

## Issues Encountered

- An earlier preflight count recorded 148 paths. The final PR includes two narrow contract files needed by CI, so the exact final inventory is 150; the delivery JSON records the current branch diff.
- The resolver is deliberately PR-only and does not run locally. The successful CI job supplies the required registry-resolution evidence.
- The local GSD regression-gate auto-detection has no Elixir runner and resolves to `true`; the gate's no-op command ran and executed no tests, so it is not represented as test evidence. The affected local contract files passed (68 tests), and the current-head required CI suite passed.

## User Setup Required

The remaining UI visual review is limited to ExDoc light/dark rendering, 375px overflow, and the rendered GitHub README. These are persisted in `263-UAT.md`; the phase's logo/favicon approval is already recorded.

## Next Phase Readiness

- BPUB-05 is verified on the current PR head, all eight plans have summaries, and the goal verification now records all five roadmap truths as satisfied. Phase 263 remains pending because three rendered visual checks require human review; `263-UAT.md` is the next step.
- PR #384 is open and unmerged. Its merge is outside the authorization for this gap-closure run; the milestone must not be archived or represented as fully shipped before the phase UAT and PR boundary are resolved.
- Social-preview configuration, release, tag, and publication remain separate actions requiring their own authorization.

---
*Phase: 263-public-surfaces-and-release-narrative*
*Completed: 2026-11-17*
