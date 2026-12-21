# Phase 276: Reconcile and Close the Proof Gap - Context

**Gathered:** 2026-12-21
**Status:** Ready for planning

<domain>
## Phase Boundary

Publish this milestone's work as one reviewable ref, prove the generated-host auth browser specs in the pull-request CI lane, and remove the duplicate archived phase directories that make the close-out audit report resolved items as open. This phase changes no product behaviour: it is provenance, CI wiring, and planning-artifact hygiene.

Out of scope: any change to the auth specs themselves beyond what is needed to make them run and pass in the lane; the v1.53 requirement text (PROOF-05 stays as the historical record, PROOF-06/07/08 supersede it).

</domain>

<decisions>
## Implementation Decisions

### Provenance ref
- Push the existing 676 commits to `origin/milestone/v1.54-reconcile-and-proof` and open a **draft** pull request against `main` — **Reversibility:** costly — the ref is published on a public repository and the PR is an outward-facing artifact; undoing it means closing the PR and deleting the remote branch, and any reviewer notification has already been sent.
- The named base is `origin/main` at `8ab038970` ("v1.51 Phase 262: Words and Layout"). That is the merge-base of the reconciliation branch and the only base `ci.yml` accepts for a pull request.
- The PR is opened as a draft and is not merged in this phase. Merging is a separate decision.

### CI lane
- The generated-host auth specs run in the existing `generated_admin_playwright_smoke` job in `.github/workflows/ci.yml`, through the `Run generated public auth smoke` step (`scripts/ci/generated-public-auth-smoke.sh --matrix tests/generated-public-auth.spec.ts`) and its `Preserve generated-host smoke failures` gate.
- Evidence for PROOF-07 is a real hosted run on the pull-request ref: the run id, the `generated_admin_playwright_smoke` job conclusion, and the uploaded `generated-public-auth-results-<run_id>` artifact name, recorded in the phase SUMMARY.
- No new workflow file and no new trigger. `ci.yml` already fires on `pull_request` targeting `main`, which is exactly the lane the requirement names.

### Archived-directory cleanup
- Delete the three superseded `.1` copies under `.planning/milestones/v1.51-phases/`: `259-compatibility-policy-pinned-source-and-copy-contract.1`, `260-deterministic-output-before-catalog-and-png-park.1`, and `261-tokens-type-logo-favicon-and-contrast.1`. The originals are the maintained trees and carry the higher verification status (261 original is `passed`; `261.1` is `human_needed`).
- After removal, re-run the acknowledgment writer so the 11 items stranded at v1.53 close (5 deferred items under 259, 5 under 261, and the `261-VERIFICATION.md` verification gap) resolve to the maintained originals and read as acknowledged or resolved.
- Update the `## Deferred Items` note in `.planning/STATE.md` once the 11 items are reconciled, so the "Not acknowledged at v1.53 close (11)" paragraph no longer describes a live defect.

### Decided autonomously
- [Provenance] Q: "Rewrite or squash the 676 commits before publishing?" → Selected: "No — publish the existing commits as-is" — history is additive; a curated branch can be cut later without losing anything.
- [Provenance] Q: "What remote branch name?" → Selected: "origin/milestone/v1.54-reconcile-and-proof" — a remote branch is deletable and the local branch is untouched.
- [CI lane] Q: "Where do the generated-host auth specs run?" → Selected: "Keep the existing generated_admin_playwright_smoke step (--matrix)" — workflow edit only, no runtime contract.
- [CI lane] Q: "How do we stop that wiring silently rotting?" → Selected: "Add a contract test asserting ci.yml runs generated-public-auth-smoke.sh on pull_request" — one test file.
- [Cleanup] Q: "How are the duplicate archived dirs removed?" → Selected: "Delete the three .1 copies, keep the richer originals" — git history retains every byte.
- [Cleanup] Q: "How are the 11 stranded items acknowledged?" → Selected: "Re-run the acknowledgment writer once the duplicate dirs are gone" — the ledger is regenerable.

### Claude's Discretion
None — every question was either answered by the owner or decided autonomously.

</decisions>

<code_context>
## Existing Code Insights

### Reusable Assets
- `.github/workflows/ci.yml` job `generated_admin_playwright_smoke` — already contains the `Run generated public auth smoke` step and the `Preserve generated-host smoke failures` gate; it runs on every `pull_request` with no branch condition (Phase 231 GATE-02 / D-06 deliberately removed the condition).
- `scripts/ci/generated-public-auth-smoke.sh` — `--matrix` runs five compositions (live/off, live/on, controller/off, controller/on, controller/off + no-organizations), aborting on first failure per composition and continuing.
- `scripts/ci/generated-public-auth-results.py` — sanitizes and validates the receipts; `SIGRA_GENERATED_AUTH_RESULTS_DIR` is already wired into the CI step.
- `.github/workflows/generated-app-login-runtime-proof.yml` — a separate `workflow_dispatch`-only proof. It is a different seam (app-login controller) and is not the lane PROOF-07 names.

### Established Patterns
- `ci.yml` triggers: `push` on `[main, release-please--branches--main]`, `pull_request` on `[main]`, `schedule` nightly, plus `workflow_dispatch`. A branch push alone runs nothing.
- Concurrency groups on `github.run_id` for non-PR events; `cancel-in-progress` is a bare boolean, never an expression.
- Contract tests that grep workflow YAML live under `test/sigra/planning/` and `test/sigra/install/` (e.g. `phase_246_runtime_evidence_contract_test.exs`, `generated_confirmation_ci_contract_test.exs`).
- Archived milestones live under `.planning/milestones/v<X.Y>-phases/`; `complete-milestone` archives them there.

### Integration Points
- `origin/main` = `8ab038970`; local `main` (`4cf5829ea`, brand book v2 commits) is also an ancestor of the reconciliation branch, merged in via the branch's three merge commits.
- `.planning/STATE.md` `## Deferred Items` — the table plus the "Not acknowledged at v1.53 close (11)" paragraph is the record that must stop describing a live defect.

</code_context>

<specifics>
## Specific Ideas

- Measured cost: one generated-public-auth composition is ~31s wall (receipt `report.duration_seconds` 31.187, `browser_seconds` 32); the five-composition matrix is therefore ~3 min, which fits the job's 15-minute timeout alongside the admin acceptance smoke's measured ~3.73 min.
- The 11 stranded items are enumerated in `.planning/STATE.md:119`: 5 deferred items under phase 259, 5 under phase 261, and the `261-VERIFICATION.md` verification gap.
- The draft PR must state the named base explicitly so a reviewer can read the change as one scoped diff against `8ab038970`.

</specifics>

<deferred>
## Deferred Ideas

- Merging the reconciliation PR to `main` — a separate decision, not this phase.
- Removing the `workflow_dispatch`-only `generated-app-login-runtime-proof.yml` or folding it into the PR lane — different seam (app-login controller), out of scope.
- Any change to the auth spec content itself beyond making it run and pass in the lane.

</deferred>
