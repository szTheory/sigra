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
- Evidence for PROOF-07 is **step-level**, not job-level — **Reversibility:** costly — this is the evidence vehicle the milestone audit will read, so changing it later invalidates a recorded proof. Capture `gh run view <run_id> --json jobs` showing the step `Run generated public auth smoke` concluded `success`, plus the uploaded `generated-public-auth-results-<run_id>` artifact name, plus the `generated_admin_playwright_smoke` job conclusion with its cause when red. Rationale: the job also runs `admin-acceptance-smoke.sh --test all`, whose last committed record on this branch is 2 failing admin-only assertions deferred by Phase 272 (`272-VALIDATION.md:59`); requiring the job green would make the proof depend on unrelated work.
- No new workflow file and no new trigger. `ci.yml` already fires on `pull_request` targeting `main`, which is exactly the lane the requirement names.

### Archived-directory cleanup
- Delete the three superseded `.1` copies under `.planning/milestones/v1.51-phases/`: `259-compatibility-policy-pinned-source-and-copy-contract.1`, `260-deterministic-output-before-catalog-and-png-park.1`, and `261-tokens-type-logo-favicon-and-contrast.1`. The originals are the maintained trees and carry the higher verification status (261 original is `passed`; `261.1` is `human_needed`).
- After removal, the 11 items resolve without invoking the acknowledgment writer. The originals already carry `- **Status:** resolved` on every deferred section and `status: passed` on `261-VERIFICATION.md`, so they read as resolved, which satisfies "acknowledged or resolved". Do **not** call `audit-open acknowledge`: `resolvePhaseTargetDir` returns the first target matching the phase token, and `acknowledgeDeferredItem` refuses a resolved entry outright.
- Update the `## Deferred Items` note in `.planning/STATE.md` once the 11 items are reconciled, so the "Not acknowledged at v1.53 close (11)" paragraph no longer describes a live defect.
- Preserve the two findings that exist only in `261-…and-contrast.1/deferred-items.md` (`261-03` focus-visible ring on two example selectors; `261-04` control-edge on `.sg-color-field__input`/`.sg-cmdk__trigger` plus 31 stale Brand Ref cells) into the maintained original or into todos before deleting the `.1` copy.

### Privacy guard
- `fast_checks` runs `tracked-privacy-guard.pl`, which keys each finding on `sha256(kind, path, value)` — so archiving a phase tree under `.planning/milestones/v1.5x-phases/` invalidates every baseline row whose path moved. Measured against the CI base (`merge-base(origin/main, HEAD)` = `8ab038970`): **251 unreviewed findings** (106 baseline rows vs 276 current findings; 76 of the unreviewed sit inside the three `.1` trees), dominated by the v1.51 (214), v1.53 (20) and v1.52 (13) archive relocations. This is relocated pre-existing content, not newly leaked data.
- The guard **exits on the first failure**, so a single-line read understates it; enumerate with `--print-current-findings` and diff hashes against the baseline.
- `fast_checks` is expected-red on this branch. It is **not** one of the five ruleset-required contexts (`Library tests`, `Example unit smoke`, `Install smoke`, `Example HTTP smoke`, `Example Playwright smoke`), so it does not block the draft PR. The baseline ratchet (`tracked-privacy-guard.pl:201-205`) rejects any exception absent at the merge-base, so re-baselining cannot land in this PR.
- Two findings are this phase's own artifacts and must not ship: `276-RESEARCH.md` carried 12 literal home paths (sanitized to `<repo>/` and `<gsd-home>/`), and `276-CONTEXT.md` quoted a `/Users/...` placeholder. Keep this phase's planning artifacts free of home-path literals.
- Independently, sanitize the same placeholder at `.planning/milestones/v1.51-phases/259-…/259-08-PLAN.md:177` by switching the `printf` to `printf 'x %s/someone/y\n' /Users`. That is a correctness fix consistent with the idiom already used at `260-04-PLAN.md:84` and `259-11-PLAN.md:140`; it is not a route to a green `fast_checks`.
- The draft PR body must state plainly that `fast_checks` is red on 248 unreviewed privacy findings caused by the archive relocation, that none of them is new content, and that the lane is not a ruleset-required context. A reviewer must not be left to infer a leak.

### Decided autonomously
- [Provenance] Q: "Rewrite or squash the 676 commits before publishing?" → Selected: "No — publish the existing commits as-is" — history is additive; a curated branch can be cut later without losing anything.
- [Provenance] Q: "What remote branch name?" → Selected: "origin/milestone/v1.54-reconcile-and-proof" — a remote branch is deletable and the local branch is untouched.
- [CI lane] Q: "Where do the generated-host auth specs run?" → Selected: "Keep the existing generated_admin_playwright_smoke step (--matrix)" — workflow edit only, no runtime contract.
- [CI lane] Q: "How do we stop that wiring silently rotting?" → Selected: "Extend the existing `test/sigra/install/generated_token_journeys_ci_contract_test.exs` with a trigger assertion" — one test file, no scaffold bookkeeping (the file is not scaffold-tagged).
- [Cleanup] Q: "How are the duplicate archived dirs removed?" → Selected: "Delete the three .1 copies, keep the richer originals" — git history retains every byte.
- [Cleanup] Q: "How are the 11 stranded items acknowledged?" → Selected: "Not at all — deletion alone resolves them" — verified empirically: `query audit-open` goes from 11 open to fully clear once the `.1` dirs are gone, and the acknowledgment writer would refuse a resolved entry anyway.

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
- `.planning/STATE.md` `## Deferred Items` — the table plus the "Not acknowledged at v1.53 close (11)" paragraph is the record that must stop describing a live defect. The table itself is a **disclosure record only** (`complete-milestone.md:65`); editing it suppresses nothing.
- `.github/workflows/ci.yml` `fast_checks` step `Tracked privacy tree scan` runs `perl scripts/ci/tracked-privacy-guard.pl --root . --base "${{ steps.base.outputs.ref }}" --baseline test/fixtures/ci/tracked-privacy-exceptions.tsv`; on a pull request the base is `merge-base(origin/main, HEAD)`.
- Ruleset 14941512 requires five contexts — `Library tests`, `Example unit smoke`, `Install smoke`, `Example HTTP smoke`, `Example Playwright smoke` — with `strict_required_status_checks_policy: true`. `fast_checks` is **not** required.
- `release-pr-automerge.yml` fires only on `release-please--branches--main` with `event == 'push'`; every other `push:` workflow is scoped to `main`. A draft PR is not auto-merged or otherwise acted on.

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
