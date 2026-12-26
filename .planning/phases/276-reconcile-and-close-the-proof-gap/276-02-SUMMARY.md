---
phase: 276-reconcile-and-close-the-proof-gap
plan: 02
subsystem: testing
tags:
  - ci-contract
  - anti-rot
  - github-actions
  - exunit
requires: []
provides:
  - "The generated-host auth job's whole pull-request contract pinned in one file: trigger, unconditioned header, auth step placement, and the fail-closed gate"
  - "First test coverage of the Preserve generated-host smoke failures step (no test referenced it before)"
affects:
  - "PROOF-07 evidence capture (plan 03 reads the lane this contract now pins)"
actuals:
  tokens: 838
  tasks: 3
  commits: 2
tech-stack:
  added: []
  patterns:
    - "Job-header truncation at the services block before asserting job-level `if:` absence"
    - "Named-step extractor that raises ArgumentError with the step name when extraction fails"
key-files:
  created: []
  modified:
    - test/sigra/install/generated_token_journeys_ci_contract_test.exs
key-decisions:
  - "Trigger and header assertions are deliberate duplication of existing pins, placed in the file that owns the auth lane's contract; the gate assertion is the net-new, load-bearing coverage"
  - "Kept read/1 reading the working tree rather than switching to a committed-HEAD read, because the phase's own edits are uncommitted when the test first runs"
  - "Negative controls mutate the tracked workflow file transiently and restore it with git checkout --, asserting an empty porcelain status; nothing is committed from a mutated state"
patterns-established:
  - "Extend an existing CI contract module in place; no new file and no scaffold-partition bookkeeping"
requirements-completed: [PROOF-07]
coverage:
  - id: D1
    description: "The pull-request lane assertion: ci.yml fires on pull_request targeting main, and the auth step id, matrix run line, and artifact name live inside the generated_admin_playwright_smoke job"
    requirement: PROOF-07
    verification:
      - kind: unit
        ref: "test/sigra/install/generated_token_journeys_ci_contract_test.exs#the generated-host auth smoke rides the pull-request lane into main"
        status: pass
    human_judgment: false
  - id: D2
    description: "The job header carries no if: after truncation at the services block, and the Preserve generated-host smoke failures gate keeps if: always(), both step outcome variables, and its fail-closed exit test"
    requirement: PROOF-07
    verification:
      - kind: unit
        ref: "test/sigra/install/generated_token_journeys_ci_contract_test.exs#the generated-host auth job is unconditioned and its failure gate stays fail-closed"
        status: pass
    human_judgment: false
  - id: D3
    description: "Each new assertion is proven load-bearing by three reverted mutations of ci.yml, each failing exactly its named assertion; the workflow file ships unchanged"
    requirement: PROOF-07
    verification:
      - kind: other
        ref: "three reverted mutations of .github/workflows/ci.yml recorded under Negative Controls; final MIX_ENV=test mix test test/sigra/install/generated_token_journeys_ci_contract_test.exs reports 7 tests, 0 failures and git status --porcelain -- .github/workflows/ci.yml prints nothing"
        status: pass
    human_judgment: false
duration: 3min
completed: 2026-12-21
status: complete
---

# Phase 276 Plan 02: Pin the generated-host auth lane's CI contract Summary

**Two new ExUnit tests pin the pull-request trigger, the unconditioned generated-host job header, and its fail-closed failure gate in the file that owns the auth lane's contract, with three reverted workflow mutations proving each assertion can actually fail.**

## Performance

- **Duration:** ~3 min
- **Started:** 2026-12-21T18:53:36Z
- **Completed:** 2026-12-21T18:55:57Z
- **Tasks:** 3
- **Files modified:** 1 (`test/sigra/install/generated_token_journeys_ci_contract_test.exs`, +54 lines)

## Accomplishments

- Added `the generated-host auth smoke rides the pull-request lane into main`, which asserts the two-space `pull_request:` block with the four-space `branches: [main]` line using an anchored multiline regex (not a substring check), then asserts `id: generated_public_auth`, the `--matrix tests/generated-public-auth.spec.ts` run line, and the `generated-public-auth-results-${{ github.run_id }}` artifact name inside the extracted `generated_admin_playwright_smoke` job body.
- Added `the generated-host auth job is unconditioned and its failure gate stays fail-closed`, which truncates the job text at its `    services:` block and rejects any job-level `if:`, then extracts the `Preserve generated-host smoke failures` step and pins `if: always()`, both step outcome variables (`steps.generated_admin_acceptance.outcome`, `steps.generated_public_auth.outcome`), and the fail-closed exit test `[ "$failed" = "false" ]`.
- Added two private helpers: `job_header/1` (truncates at the `services:` block, since eight step-level `if:` expressions live in the job body) and `named_step!/2` (raises `ArgumentError, "missing workflow step: <name>"` when extraction returns nothing, so a renamed step fails loudly).
- Proved every new assertion load-bearing with three reverted workflow mutations (see Negative Controls). The module now runs 7 tests, 0 failures.
- `.github/workflows/ci.yml` is byte-identical to its committed state: `git status --porcelain -- .github/workflows/ci.yml` prints nothing, and no commit touches the file.

## Coverage, stated honestly

- The **trigger** assertion deliberately duplicates the existing pin at `test/sigra/planning/phase_146_release_validation_test.exs:26`.
- The **header** assertion deliberately duplicates the existing pins at `test/sigra/install/generated_confirmation_ci_contract_test.exs:13` and `test/sigra/install/generated_passkey_sign_in_ci_contract_test.exs:12`.
- Both duplications are for locality: the auth lane's whole contract now lives in the one file that already owns it.
- The **gate** assertion is net-new coverage: before this plan, no test referenced the `Preserve generated-host smoke failures` step at all, so deleting its exit test or dropping a step outcome variable would have left the suite green while a red auth step stopped failing the job (the Phase 231 GATE-02 / D-06 defect class).
- This plan is not a broader rot fix; it pins what exists and proves the pins bite.

## Task Commits

1. **Task 1: End-to-end "assert the pull-request lane carries the auth smoke"** - `5504f2216` (test)
2. **Task 2: Pin the unconditioned job header and the fail-closed gate** - `595cbf85e` (test)
3. **Task 3: Prove every new assertion is load-bearing with three reverted mutations** - no commit; the task's net change is zero by design (the workflow file is restored byte-identically and the test file is unchanged from Task 2)

## Files Created/Modified

- `test/sigra/install/generated_token_journeys_ci_contract_test.exs` - two new tests plus the `job_header/1` and `named_step!/2` private helpers; existing helpers and the five pre-existing tests untouched.

## Negative Controls (Task 3)

Each mutation was applied to `.github/workflows/ci.yml`, the contract file was run, and the file was restored with `git checkout -- .github/workflows/ci.yml` before the next mutation.

1. **Delete the `pull_request:` trigger block.** Run: 7 tests, 1 failure. The failing test was `the generated-host auth smoke rides the pull-request lane into main`, with `Assertion with =~ failed` and code `assert workflow =~ ~r/^  pull_request:\n    branches: \[main\]/m`. The other six tests (including the header/gate test) still passed.
2. **Insert a four-space `if: github.event_name != 'pull_request'` in the job header, immediately before `needs: release_ref_guard`.** Run: 7 tests, 1 failure. The failing test was `the generated-host auth job is unconditioned and its failure gate stays fail-closed`, printing `the job must run on every event including pull requests; a reintroduced job-level condition is the Phase 231 GATE-02 / D-06 defect restated` with code `refute job_header(job) =~ "if:"`. The trigger test still passed.
3. **Delete the fail-closed exit line `[ "$failed" = "false" ]` from the gate step's run block.** Run: 7 tests, 1 failure. The failing test was `the generated-host auth job is unconditioned and its failure gate stays fail-closed`, printing `the gate must keep its fail-closed exit test so either failing step fails the job` with code `assert gate =~ ~S([ "$failed" = "false" ])`.

After the third restore: `MIX_ENV=test mix test test/sigra/install/generated_token_journeys_ci_contract_test.exs` reports 7 tests, 0 failures, and `git status --porcelain -- .github/workflows/ci.yml` prints nothing.

## Decisions Made

- Trigger and header assertions are intentional duplication for locality; the gate assertion is the net-new, load-bearing coverage.
- Kept `read/1` on the working tree (not a committed-HEAD read) so the phase's own uncommitted test edits are what the first run measures.
- Negative controls mutate a tracked file only transiently; restoration is `git checkout --` on that single path with an empty-porcelain assertion, and nothing is committed from a mutated state.

## Deviations from Plan

None - plan executed exactly as written. The one clarification worth recording: Task 3 intentionally produced no commit because its net change is zero.

## Issues Encountered

None. The test Postgres was already reachable at the configured host/port, so no container was booted or torn down by this plan.

## User Setup Required

None - no external service configuration required.

## Next Phase Readiness

- PROOF-07's anti-rot half is satisfied: the fail-closed gate is pinned for the first time, the trigger and header are pinned locally in the same file, and every new assertion provably fails when its wiring changes.
- Plan 03 (the draft pull request) is the remaining half of PROOF-07: it supplies the hosted run whose step-level evidence the milestone audit reads.
- `fast_checks` remains expected-red on this branch for the archive-relocation privacy findings; this plan adds no new finding and does not touch that lane.

---
*Phase: 276-reconcile-and-close-the-proof-gap*
*Completed: 2026-12-21*

## Self-Check: PASSED

- FOUND: `test/sigra/install/generated_token_journeys_ci_contract_test.exs`
- FOUND: `5504f2216` (task 1 commit)
- FOUND: `595cbf85e` (task 2 commit)
- FOUND: `.github/workflows/ci.yml` clean (`git status --porcelain` empty for the path)


## Post-review strengthening

The code review of this phase found two vacuous-assertion defects in the assertions this plan shipped,
both fixed in `e6713e64c`:

- **WR-01** — the unconditioned-job guard truncated at `    services:`, so a job-level `if:` placed
  after that block (valid YAML) slipped past. It now asserts `refute job =~ ~r/^    if:/m` over the
  whole job body at the four-space job-key indent. `job_header/1` was removed as dead code.
- **WR-02** — the fail-closed pin asserted the exit test but never the two `failed=true`
  accumulations, so deleting them left the gate fail-open while the suite stayed green. Both
  accumulations are now pinned by count (2, one per guarded step).

Each fix was proven by mutation: reverting either one fails the test. The description above records
the assertions as originally shipped.
