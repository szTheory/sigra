# Phase 276: Reconcile and Close the Proof Gap - Research

**Researched:** 2026-12-21
**Domain:** Git provenance / GitHub Actions CI evidence / GSD planning-artifact audit hygiene
**Confidence:** HIGH on the audit mechanics and the CI wiring; MEDIUM on the PR run's outcome (unmeasurable until pushed)

## Summary

This phase has three independent jobs, and the research found that two of them are much simpler than the
phase description assumes while the third is materially riskier.

**The audit side is already solved by deletion alone.** I ran `query audit-open` on the tree (11 open
items: 1 `verification_gaps` + 10 `deferred_items`), then temporarily moved the three `.1` directories
out of `.planning/milestones/v1.51-phases/` and re-ran it. The output went from
`11 items require decisions before close` to `All artifact types clear (110 previously acknowledged
items still suppressed)`. No `audit-open acknowledge` invocation is needed: the maintained originals
already carry `- **Status:** resolved` on every deferred section and `status: passed` on
`261-VERIFICATION.md`, so the items read as *resolved*, not merely *acknowledged* — which satisfies
success criterion 4's "acknowledged or resolved" disjunction. The tree was restored clean
(`git status --porcelain` empty) after the experiment.

**The CI wiring is already in place and already has a partial contract test.** `ci.yml` on this branch
already contains the `Run generated public auth smoke` step inside `generated_admin_playwright_smoke`,
and `test/sigra/install/generated_token_journeys_ci_contract_test.exs` already asserts that step's
command line and its artifact upload. What is missing is an assertion on the *trigger*: nothing in the
suite asserts that the job is unconditioned and that `pull_request: branches: [main]` is the lane.

**The real risk is that the job the CONTEXT names as the PROOF-07 evidence vehicle will be red for a
reason that has nothing to do with auth.** `generated_admin_playwright_smoke` runs two
`continue-on-error` steps and then a gate that fails the job if *either* is not `success`. The other
step is `scripts/ci/admin-acceptance-smoke.sh --test all`, whose last recorded result on this branch is
"6 passed, 2 admin-only assertion failures, and 1 skipped case" — committed and deferred by Phase 272.
The admin spec has since been refactored on this branch, so the current outcome is genuinely unknown,
but the CONTEXT's stated evidence ("the `generated_admin_playwright_smoke` job conclusion") is unsafe as
written. PROOF-07's evidence should be **step-scoped** — the `Run generated public auth smoke` step
outcome plus the `generated-public-auth-results-<run_id>` artifact — and the plan should say so.

Second-order risk: `fast_checks` will be red on this pull request. I measured 248 unreviewed
home-path privacy findings on the branch (214 of them in the newly archived `v1.51-phases/` tree), and
the guard's baseline ratchet structurally forbids adding reviewed exceptions in the same PR that
introduces them. `fast_checks` is a `ci-gate` dependency but is *not* one of the five ruleset-required
status contexts, so it does not block a draft PR.

**Primary recommendation:** Sequence the phase as (1) delete the three `.1` dirs + reconcile the
`STATE.md` paragraph + extend the existing CI contract test, (2) run the cheap local gates
(`query audit-open`, the privacy guard, `MIX_ENV=test mix ci`, and ideally the admin acceptance lane)
*before* pushing, (3) push the branch to `origin/milestone/v1.54-reconcile-and-proof` and open the draft
PR, (4) capture PROOF-07 evidence at the **step** level with the job conclusion recorded alongside it
and its red cause explained.

<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions

#### Provenance ref
- Push the existing 676 commits to `origin/milestone/v1.54-reconcile-and-proof` and open a **draft** pull request against `main` — **Reversibility:** costly — the ref is published on a public repository and the PR is an outward-facing artifact; undoing it means closing the PR and deleting the remote branch, and any reviewer notification has already been sent.
- The named base is `origin/main` at `8ab038970` ("v1.51 Phase 262: Words and Layout"). That is the merge-base of the reconciliation branch and the only base `ci.yml` accepts for a pull request.
- The PR is opened as a draft and is not merged in this phase. Merging is a separate decision.

#### CI lane
- The generated-host auth specs run in the existing `generated_admin_playwright_smoke` job in `.github/workflows/ci.yml`, through the `Run generated public auth smoke` step (`scripts/ci/generated-public-auth-smoke.sh --matrix tests/generated-public-auth.spec.ts`) and its `Preserve generated-host smoke failures` gate.
- Evidence for PROOF-07 is a real hosted run on the pull-request ref: the run id, the `generated_admin_playwright_smoke` job conclusion, and the uploaded `generated-public-auth-results-<run_id>` artifact name, recorded in the phase SUMMARY.
- No new workflow file and no new trigger. `ci.yml` already fires on `pull_request` targeting `main`, which is exactly the lane the requirement names.

#### Archived-directory cleanup
- Delete the three superseded `.1` copies under `.planning/milestones/v1.51-phases/`: `259-compatibility-policy-pinned-source-and-copy-contract.1`, `260-deterministic-output-before-catalog-and-png-park.1`, and `261-tokens-type-logo-favicon-and-contrast.1`. The originals are the maintained trees and carry the higher verification status (261 original is `passed`; `261.1` is `human_needed`).
- After removal, re-run the acknowledgment writer so the 11 items stranded at v1.53 close (5 deferred items under 259, 5 under 261, and the `261-VERIFICATION.md` verification gap) resolve to the maintained originals and read as acknowledged or resolved.
- Update the `## Deferred Items` note in `.planning/STATE.md` once the 11 items are reconciled, so the "Not acknowledged at v1.53 close (11)" paragraph no longer describes a live defect.

#### Decided autonomously
- [Provenance] Q: "Rewrite or squash the 676 commits before publishing?" → Selected: "No — publish the existing commits as-is" — history is additive; a curated branch can be cut later without losing anything.
- [Provenance] Q: "What remote branch name?" → Selected: "origin/milestone/v1.54-reconcile-and-proof" — a remote branch is deletable and the local branch is untouched.
- [CI lane] Q: "Where do the generated-host auth specs run?" → Selected: "Keep the existing generated_admin_playwright_smoke step (--matrix)" — workflow edit only, no runtime contract.
- [CI lane] Q: "How do we stop that wiring silently rotting?" → Selected: "Add a contract test asserting ci.yml runs generated-public-auth-smoke.sh on pull_request" — one test file.
- [Cleanup] Q: "How are the duplicate archived dirs removed?" → Selected: "Delete the three .1 copies, keep the richer originals" — git history retains every byte.
- [Cleanup] Q: "How are the 11 stranded items acknowledged?" → Selected: "Re-run the acknowledgment writer once the duplicate dirs are gone" — the ledger is regenerable.

### Claude's Discretion

None — every question was either answered by the owner or decided autonomously.

### Deferred Ideas (OUT OF SCOPE)

- Merging the reconciliation PR to `main` — a separate decision, not this phase.
- Removing the `workflow_dispatch`-only `generated-app-login-runtime-proof.yml` or folding it into the PR lane — different seam (app-login controller), out of scope.
- Any change to the auth spec content itself beyond making it run and pass in the lane.
</user_constraints>

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|------------------|
| PROOF-06 | The mixed source tree is reconciled into a scoped remote ref, so this milestone's work has one reviewable provenance instead of roughly 667 unpushed commits. | §Provenance Ref Mechanics — exact push command, remote branch is free, gh scopes sufficient, no other workflow fires on a branch push, draft-PR event model, and the deterministic verification (`git ls-remote` + `gh pr view --json isDraft,baseRefName` + `rev-list --count`). |
| PROOF-07 | Generated-host authentication browser specs run in the owned pull-request/push CI lane and pass there, closing v1.53's unproved PROOF-05. | §CI Proof Lane — the exact job, step, gate, trigger, required-status map, the 5-composition matrix, the measured per-composition cost, the admin-step blocker that can redden the job, and the step-scoped evidence recipe. |
| PROOF-08 | The duplicate archived phase directories (`259-…`, `260-….1`, `261-…`) are removed so the close-out audit reports zero phantom open items. | §Audit Mechanics — proven-by-experiment that deletion alone yields `has_open_items: false`; the scanner/writer code paths that explain why; the one content-loss caveat (two 261 findings exist only in the `.1` copy). |
</phase_requirements>

## Architectural Responsibility Map

This phase is provenance/CI/hygiene, not application code. The tiers below are the systems that must each
perform their part, and misassigning any of them is the failure mode this phase exists to prevent.

| Capability | Primary Tier | Secondary Tier | Rationale |
|------------|-------------|----------------|-----------|
| Publishing the scoped ref | Local git → GitHub remote | — | The ref is created by `git push origin <local>:refs/heads/milestone/v1.54-reconcile-and-proof`. Nothing in the repo can publish it; only the remote can hold it. |
| Making the change reviewable | GitHub pull request | GitHub ruleset 14941512 | The PR is the reviewable artifact; the ruleset supplies the required status contexts that make the PR meaningful. |
| Running the auth browser proof | GitHub Actions (`ci.yml`, `pull_request` event) | Local Playwright (dev only) | The requirement names the owned PR lane. A local green run is not evidence for PROOF-07; only a hosted run on the PR ref is. |
| Deciding "is the audit clear" | GSD runtime (`gsd_run query audit-open`) | `.planning/milestones/*-phases/` tree | The scanner is the oracle. The tree is the input. Do not hand-derive the verdict from reading files. |
| Suppressing / resolving an audit item | The artifact itself (`status:` field / `audit_acknowledged` frontmatter) | `.planning/STATE.md` disclosure table | Suppression lives in the artifact. `STATE.md` is a disclosure record only and has no suppression power. |
| Removing the phantom items | `.planning/milestones/v1.51-phases/` tree | — | Deleting the `.1` directories is the whole fix; no writer invocation participates. |

## Standard Stack

This phase installs **no external packages**. The stack is the already-present toolchain plus the GSD
runtime verb surface.

### Core

| Tool | Version (verified this session) | Purpose | Why standard here |
|------|-------------------------------|---------|-------------------|
| `git` | system | Push the 677-commit ref, verify ancestry and ancestry counts | The only mechanism that can publish a ref. |
| `gh` CLI | 2.108.0, authenticated as `szTheory` with `gist, read:org, repo, workflow` scopes | Create the draft PR, read run/job/step/artifact state, read the ruleset | `repo` + `workflow` scopes are sufficient for branch push + draft PR creation. |
| `gsd_run query audit-open` | `@opengsd/gsd-core` 1.25.0 (identity-proved via `runtime-identity --raw`) | The audit oracle; `--json` gives `has_open_items` and `counts.total` | Hand-reading the tree is how the "phantom open items" defect survived; the verb is the oracle. |
| `scripts/ci/tracked-privacy-guard.pl` | in-repo | Pre-push predictor of the `fast_checks` privacy leg | It is the exact script CI runs; running it locally with the merge-base gives the same verdict. |
| Elixir / OTP | local `mix`/`elixir` report `Erlang/OTP 28`; `.tool-versions` pins `erlang 28.5` / `elixir 1.19.5-otp-28` | Local `mix ci` preflight | CI installs via `version-file: .tool-versions`, `version-type: strict`. |

### Supporting

| Tool | Purpose | When to use |
|------|---------|-------------|
| `scripts/ci/admin-acceptance-smoke.sh --test all` | Predict whether the *other* step in the same CI job is green | Run once locally before pushing; it is the only way to know whether the job conclusion will be `success` or `failure` before spending a hosted run. |
| `scripts/ci/generated-public-auth-smoke.sh --core live --passkeys off --journey registration tests/generated-public-auth.spec.ts` | Single-composition local smoke | Only for diagnosing a red auth step. Never as PROOF-07 evidence. |
| `python3 scripts/ci/generated-public-auth-results.py` | The receipt validator | Understand what "pass" means; it is already self-tested by `scripts/ci/test-generated-public-auth-results.py`, which the smoke script invokes. |

### Alternatives Considered

| Instead of | Could Use | Tradeoff |
|------------|-----------|----------|
| Draft PR on `milestone/v1.54-reconcile-and-proof` | Push the branch and skip the PR | A bare branch push runs **no** CI (only `push` to `main` / `release-please--branches--main` is triggered), so PROOF-07 would be unprovable. |
| Draft PR | Ready-for-review PR | A ready PR invites merge and triggers the ruleset's required checks as blocking. The CONTEXT explicitly defers merging. |
| Deleting the `.1` dirs | Running `audit-open acknowledge` against them | The writer resolves to the *original* (first match in sorted order), so acknowledging never touches the `.1` copies' open items — it cannot work. |
| Deleting the `.1` dirs | Adding `audit_acknowledged` frontmatter to the `.1` copies | Leaves the duplicate directories the requirement (PROOF-08) says must go, and leaves the 214 privacy findings in place. |
| Extending the existing contract test | Adding a new test file under `test/sigra/install/` | A new file is safe here (these `*_ci_contract_test.exs` files are not in `@scaffold_paths`), but extending avoids any risk of touching the Phase 233 partition contract. |

**Installation:** none — no `mix deps.get` / `npm install` is required by this phase.

## Package Legitimacy Audit

**Not applicable.** This phase installs no external packages — no npm, PyPI, crates, or Hex additions.
Every tool it uses (`git`, `gh`, `perl`, `python3`, `mix`) is already present and already used by the
repository's own CI. No `package-legitimacy check` run was warranted.

## Architecture Patterns

### System Architecture Diagram

```
                          LOCAL WORKING TREE (branch reconcile/v1.52-v1.53-local)
                          ├── .planning/milestones/v1.51-phases/   ← delete 3 × "*.1" dirs
                          ├── .planning/STATE.md                   ← rewrite the "11 items" paragraph
                          ├── test/sigra/install/generated_token_journeys_ci_contract_test.exs
                          │                                        ← add pull_request-trigger assertions
                          └── .github/workflows/ci.yml             ← UNCHANGED (already wired)
                                        │
                     local preflight (cheap, pre-push)  ──┐
                     ├── gsd_run query audit-open --json   │  each must be understood
                     ├── tracked-privacy-guard.pl --base   │  BEFORE the hosted run,
                     ├── MIX_ENV=test mix ci               │  because a hosted run
                     └── admin-acceptance-smoke.sh --test all ┘  costs ~27 min p50
                                        │
                                        ▼
                     git push origin reconcile/…:refs/heads/milestone/v1.54-reconcile-and-proof
                                        │
                                        ▼
                     gh pr create --draft --base main
                                        │
                          GitHub fires `pull_request` (opened) ──┐
                                        │                        │  NO other workflow
                                        ▼                        │  fires on this push
                     ┌──────────────────────────────────────────┴─────────┐
                     │  ci.yml  (pull_request → branches: [main])         │
                     │                                                     │
                     │  release_ref_guard ──► passes on any non-dispatch  │
                     │        │                                            │
                     │        ├──► generated_admin_playwright_smoke        │
                     │        │       ├─ step: admin-acceptance --test all │  ◄── may be RED
                     │        │       │      (continue-on-error: true)     │      (Phase 272
                     │        │       ├─ step: Run generated public auth    │      deferred it)
                     │        │       │      smoke --matrix (c-on-err)     │
                     │        │       │      └─ artifact                    │
                     │        │       │         generated-public-auth-      │
                     │        │       │         results-<run_id>            │
                     │        │       └─ step: Preserve generated-host      │
                     │        │              smoke failures                 │
                     │        │              (fails job if EITHER step ≠ ok)│
                     │        │                                            │
                     │        ├──► fast_checks  ◄── RED: 248 unreviewed     │
                     │        │                    home-path findings       │
                     │        └──► library/install/example lanes            │
                     │                     │                               │
                     │                     ▼                               │
                     │                 ci-gate (aggregates 9 lanes;         │
                     │                 `skipped` counts as pass)           │
                     └─────────────────────────────────────────────────────┘
                                        │
                                        ▼
                     EVIDENCE CAPTURE (read-only, after the run)
                     gh run view <id> --json jobs  → per-STEP conclusions
                     gh api …/actions/runs/<id>/artifacts → artifact name
```

### Recommended Project Structure (files this phase touches)

```
.planning/
├── milestones/v1.51-phases/
│   ├── 259-…-copy-contract/            # KEEP (maintained original)
│   ├── 259-…-copy-contract.1/          # DELETE
│   ├── 260-…-png-park/                 # KEEP
│   ├── 260-…-png-park.1/               # DELETE
│   ├── 261-…-and-contrast/             # KEEP
│   └── 261-…-and-contrast.1/           # DELETE
├── STATE.md                            # rewrite the "Not acknowledged at v1.53 close (11)" paragraph
└── phases/276-reconcile-and-close-the-proof-gap/
    ├── 276-CONTEXT.md
    ├── 276-RESEARCH.md                 # this file
    └── 276-…-SUMMARY.md                # records run id / step outcome / artifact name

test/sigra/install/
└── generated_token_journeys_ci_contract_test.exs   # extend, do not replace

.github/workflows/ci.yml                # NO EDIT
```

### Pattern 1: The audit verb is the oracle, never a hand-read

**What:** Determine "is the audit clear" exclusively by `gsd_run query audit-open --json` and reading
`has_open_items` / `counts.total`.
**When to use:** Every acceptance check for SC-3 and SC-4, both before and after the deletion.
**Why:** The defect being fixed exists precisely because the *scanner* reads a different directory set
than the *writer* writes. Any verification that reasons from "I deleted the dirs, therefore it's fine"
reproduces that mistake one level up.

```bash
gsd_run query audit-open --json | python3 -c \
  'import json,sys; d=json.load(sys.stdin); print(d["has_open_items"], d["counts"]["total"])'
# before: True 11
# after : False 0
```

### Pattern 2: Prefer extending an existing contract test over adding one

**What:** `test/sigra/install/generated_token_journeys_ci_contract_test.exs` already extracts the
`generated_admin_playwright_smoke` job body with a `section/3` helper and already asserts the run command,
the results-dir env var, and the upload step name.
**When to use:** PROOF-07's anti-rot contract test.
**Why:** The file is not scaffold-tagged, so it runs in the broad Library shard with no
`@scaffold_paths` / `ci.install_golden` bookkeeping. Adding assertions there is a one-file, zero-partition
change; the alternative (a new file) is also safe but strictly more surface.

### Pattern 3: Evidence is per-step, with the job conclusion recorded beside it

**What:** Capture `gh run view <run_id> --json jobs` and read the `generated_admin_playwright_smoke`
job's **steps** array, finding the step named `Run generated public auth smoke` and its `conclusion`.
Record the job `conclusion` too, plus, when the job is red, the `conclusion` of
`Run generated admin acceptance smoke` as the cause.
**When to use:** PROOF-07 evidence capture.
**Why:** The job bundles two independent proofs behind one gate. A job-level boolean cannot distinguish
"auth failed" from "the pre-existing admin failure is still there", and those are very different claims.

### Anti-Patterns to Avoid

- **Treating `STATE.md`'s `## Deferred Items` table as suppression.** The complete-milestone workflow is
  explicit that the table "is a disclosure record only" — suppression for `verification_gaps` is the
  `audit_acknowledged` frontmatter marker and for `deferred_items` the entry's own `status:` field.
  Editing the table changes nothing the audit reports.
- **Calling `audit-open acknowledge` for the 11 items.** `resolvePhaseTargetDir` returns the *first*
  target matching the phase token; the archive listing is sorted, so the un-suffixed original wins and
  the `.1` copies' open items are never touched. The call cannot succeed and will either write to the
  wrong (already-resolved) file or refuse.
- **Pushing the branch without a PR and calling PROOF-07 done.** A bare branch push triggers nothing.
- **Editing `ci.yml` to make the job green.** Relaxing the `Preserve generated-host smoke failures` gate
  to ignore the admin step would convert a known-red lane into a silently-green one — the exact
  GATE-02/D-06 defect the job's own comments document.
- **Squashing or rewriting the 677 commits.** Locked decision: publish as-is.

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| Deciding whether the audit is clear | A grep over `.planning/milestones/` for `status:` | `gsd_run query audit-open --json` | The scanner's phase-token regex, directory enumeration, `scopeToPhase` filter, and status vocabulary are non-obvious; a grep will disagree with it. |
| Suppressing an audit item | Hand-editing an `audit_acknowledged` map | `gsd_run query audit-open acknowledge --category … --phase … --file … [--archived-milestone …]` | The writer computes the snapshot value from the same derivation the scanner uses, so a hand-authored marker can silently disagree and stop suppressing. |
| Predicting the privacy verdict | Reading the guard and reasoning | `perl scripts/ci/tracked-privacy-guard.pl --root . --base <merge-base> --baseline test/fixtures/ci/tracked-privacy-exceptions.tsv` | It is the exact CI script; `--print-current-findings` enumerates every finding as `kind<TAB>sha256<TAB>path`. |
| Validating a generated-host auth receipt | A bespoke jq check | `python3 scripts/ci/generated-public-auth-results.py …` | It owns the expected-scenario set per composition, the sanitization rules, and the fingerprint; it is already self-tested. |
| Determining the required merge contexts | Reading `ci.yml` and guessing | `gh api repos/szTheory/sigra/rulesets/14941512` | The ruleset is server-side; `ci-gate` is *not* one of the five required contexts, which is counter-intuitive. |

**Key insight:** every "is this done?" question in this phase already has an owner executable. The phase's
whole failure mode is substituting human judgement for one of those executables.

## Runtime State Inventory

This phase is a deletion + publication, so runtime state matters more than usual.

| Category | Items Found | Action Required |
|----------|-------------|------------------|
| **Stored data** | The GSD audit reads the artifact files themselves, not a database. The only stored "state" is the `status:` fields inside `deferred-items.md` and the frontmatter of `261-VERIFICATION.md`. Both originals already read `resolved` / `passed`. | None — verified by the deletion experiment (audit went to zero). |
| **Live service config** | GitHub remote state: the branch `milestone/v1.54-reconcile-and-proof` does not exist (`git ls-remote --heads origin` shows only `milestone/v1.51-brand-identity-adoption`); no PR exists for `reconcile/v1.52-v1.53-local` (`gh pr list --head … --state all` is empty). Server-side ruleset 14941512 is live and constrains `main`. | Create the ref and the draft PR. Do not alter the ruleset. |
| **OS-registered state** | None — verified by inspection: no launchd/systemd/pm2/cron registration references this branch, the `.1` directories, or the phase. | None. |
| **Secrets and env vars** | `gh` auth is a keyring token with `gist, read:org, repo, workflow`. No new secret is needed to push a branch or open a draft PR. CI reads `HEX_API_KEY` only in the publish workflow, which this phase does not touch. `SIGRA_GENERATED_AUTH_RESULTS_DIR` is set by `ci.yml` itself. | None — but do not add a secret for this phase. |
| **Build artifacts / installed packages** | Local `_build/`, `deps/`, `tmp/`, `erl_crash.dump` exist but `erl_crash.dump` is **not tracked**, and the largest tracked files in the push are planning Markdown (`.planning/PROJECT.md` 212 KB, `.planning/MILESTONES.md` 159 KB, `.github/workflows/ci.yml` 120 KB) — no large binary enters the push. | None. Do not commit `_build/`, `deps/`, `tmp/`, or `erl_crash.dump`. |
| **Privacy-exception baseline** | `test/fixtures/ci/tracked-privacy-exceptions.tsv` holds 106 finding rows keyed on `(kind, sha256, path)`. The archive commits introduced paths the baseline has never seen. | See Pitfall 2 — this cannot be repaired in this PR. |

**The canonical question:** *after every file in the repo is updated, what runtime systems still have the
old state cached, stored, or registered?* Answer: **the GitHub-side ref and PR** (they must be created),
and **nothing else** — the audit has no cache, the scanner has no index, and the privacy guard reads the
tree and the baseline directly.

## Common Pitfalls

### Pitfall 1: Reading the job conclusion as the auth verdict
**What goes wrong:** The plan records `generated_admin_playwright_smoke` = `success` as PROOF-07. The job
comes back `failure` because `admin-acceptance-smoke.sh --test all` failed, and the phase cannot claim
PROOF-07 even though the auth specs passed.
**Why it happens:** `ci.yml:1603-1621` — the `Preserve generated-host smoke failures` step fails the job
when *either* `ADMIN_RESULT` or `PUBLIC_AUTH_RESULT` is not `success`:
```
          [ "$failed" = "false" ]
```
The two steps are `continue-on-error: true`, so the job verdict is entirely decided by that gate.
**How to avoid:** Capture step-level evidence (`gh run view <id> --json jobs` → the step's `conclusion`),
and record the admin step's conclusion as the explanation when the job is red. Decide this *before*
pushing so the SUMMARY's evidence shape is agreed up front.
**Warning signs:** A job conclusion of `failure` with the log line
`generated admin acceptance result: failure` and `generated public auth result: success`.

### Pitfall 2: Trying to baseline the privacy findings inside this PR
**What goes wrong:** The plan adds 248 rows to `test/fixtures/ci/tracked-privacy-exceptions.tsv`; the
guard still fails, now with `baseline finding is not present in merge-base`.
**Why it happens:** `scripts/ci/tracked-privacy-guard.pl:201-205`:
```
for my $finding (sort keys %{$head_state->{findings}}) {
  fail("baseline finding is not present in merge-base: $finding") unless $base_state->{findings}{$finding};
}
for my $finding (sort keys %head_f) {
  fail("unreviewed privacy finding: $finding") unless $head_state->{findings}{$finding};
}
```
The head baseline may only contain findings already present in the baseline **at the merge-base**. A new
exception must land on `main` first, in a prior PR.
**How to avoid:** Treat `fast_checks` as an expected-red, out-of-scope lane for this PR and say so in the
SUMMARY. `fast_checks` is a `ci-gate` dependency but **not** one of the five ruleset-required status
contexts, so it does not block the draft PR.
**Warning signs:** A red `Tracked privacy tree scan` step naming a `.planning/milestones/v1.51-phases/…`
file.

### Pitfall 3: Assuming deleting `.1` makes the privacy guard green
**What goes wrong:** The first privacy finding happens to live in `259-…copy-contract.1/259-VERIFICATION.md`,
so deleting the `.1` dirs looks like it will clear `fast_checks`. It does not.
**Why it happens:** Measured — after moving the `.1` dirs aside the guard fails again on a *different*
file, `.planning/milestones/v1.51-phases/259-compatibility-policy-pinned-source-and-copy-contract/259-08-PLAN.md`.
There are 248 unreviewed findings in total (214 under `v1.51-phases/`, 20 under `v1.53-phases/`,
13 under `v1.52-phases/`, 1 under `.planning/todos/`).
**How to avoid:** Run the guard locally with `--print-current-findings` and count *before* deciding the
lane's fate; do not infer from the single first-failure line.
**Warning signs:** A plan task that says "delete the duplicates and fast_checks will pass".

### Pitfall 4: The 15-minute job ceiling
**What goes wrong:** `generated_admin_playwright_smoke` has `timeout-minutes: 15` and now hosts two
sequential browser suites; the job times out and both proofs are lost.
**Why it happens:** Measured stage timings from the committed receipts under
`.planning/milestones/v1.53-phases/275-…/evidence/275-05/` put one composition at roughly
3 s fetch + 17 s dependency compile/install + 2 s generated compile + 8 s assets + 1-2 s migrate +
2 s host-ready + **14-26 s browser**, i.e. ~50-60 s per composition; the matrix is five compositions
(~5 min), and the admin acceptance step is measured at ~3.73 min, before runner setup and `npm ci`.
**How to avoid:** Measure the admin lane locally first; if the combined estimate approaches the ceiling,
raising `timeout-minutes` in `ci.yml` is a legitimate workflow edit consistent with "no new workflow file".
**Warning signs:** A cancelled job at exactly 15 minutes with the auth step mid-matrix.

### Pitfall 5: Flaky matrix compositions
**What goes wrong:** The run is red on a composition that passed a minute earlier.
**Why it happens:** `playwright.config.ts` sets `workers: 1`, `fullyParallel: false`, `retries: 0`, and the
smoke script `continue`s after a failed composition and returns non-zero at the end. The committed
`275-05` receipts show both passes and failures for the same `controller/off/organizations-on`
composition in the same evidence directory — these are real, intermittent outcomes, not config errors.
**How to avoid:** Budget for a re-run in the phase's time estimate; record the *final* green run id, not
the first attempt. Do not add retries (the repo's retry-zero policy is contractually pinned).
**Warning signs:** `FAIL: continuing matrix after core=… failure`.

### Pitfall 6: Deleting the `.1` dirs silently drops two 261 findings
**What goes wrong:** The record of two out-of-scope discoveries disappears.
**Why it happens:** `261-…-and-contrast.1/deferred-items.md` has five sections (`261-02`, `261-12`,
`261-03`, `261-04`, `261-07`); the maintained original has three (`261-02`, `261-12`, `261-07`) — the
`261-03` and `261-04` sections exist **only** in the `.1` copy. (No *file* exists only in a `.1` copy:
47 vs 46, 31 vs 31, 36 vs 30 files, with `comm -13` reporting nothing unique to any `.1`.)
**How to avoid:** Before deleting, move the two lost entries into the original's `deferred-items.md` (with
their `- **Status:** resolved` / superseded note) or file them as todos. This keeps the deletion honest
without changing the audit verdict — a `resolved` entry is dropped by the scanner either way.
**Warning signs:** A diff of the `.1` `deferred-items.md` against the original showing fewer sections.

### Pitfall 7: Pushing before the phase's own commits exist
**What goes wrong:** The PR is opened, then the phase's edits land locally, and PROOF-06's "no phase work
exists only in an unpushed local branch" is false again at phase end.
**Why it happens:** The natural order (push the existing 677 commits, then work) puts the phase's own
commits after the publication.
**How to avoid:** Commit the phase's changes first, then push once, then open the PR — or push again after
the phase's commits and re-read the run for the new head. The verification is
`git rev-list --count origin/milestone/v1.54-reconcile-and-proof..HEAD` = 0 at phase end.

### Pitfall 8: Recreating a stale-base worktree
**What goes wrong:** An executor worktree forks from a stale `origin/main` and halts on base-mismatch.
**Why it happens:** `use_worktrees` is `false` in `.planning/config.json`, so this phase runs in place; if
anything overrides that, the known worktree base-check gap returns.
**How to avoid:** Execute on `reconcile/v1.52-v1.53-local` in the primary working directory. Do not create
a branch or worktree.

## Code Examples

### Verify the audit is clear (SC-3 / SC-4)

```bash
# Source: ~/.claude/gsd-core/bin/lib/audit.cjs:1100-1210 (auditOpenArtifacts) — the counts object
gsd_run query audit-open --json \
  | python3 -c 'import json,sys; d=json.load(sys.stdin); print("open:", d["has_open_items"], "total:", d["counts"]["total"])'
# expected after the deletion: open: False total: 0
```

### Predict the privacy verdict exactly as CI computes it

```bash
# Source: .github/workflows/ci.yml:226-230 (the CI invocation this mirrors)
BASE=$(git merge-base origin/main HEAD)   # 8ab038970c64a11a0eec3cd688b791ac31695209
perl scripts/ci/tracked-privacy-guard.pl --root . --base "$BASE" \
  --baseline test/fixtures/ci/tracked-privacy-exceptions.tsv --print-current-findings \
  > /tmp/findings.tsv
# then diff against the baseline rows to count unreviewed findings
```

### Publish the ref and open the draft PR (SC-1)

```bash
# Source: CONTEXT.md decisions (Provenance ref) — branch name and draft/not-merged are locked
git push origin \
  refs/heads/reconcile/v1.52-v1.53-local:refs/heads/milestone/v1.54-reconcile-and-proof

gh pr create --draft --base main --head milestone/v1.54-reconcile-and-proof \
  --title "v1.54 Phase 276: reconcile v1.52/v1.53 work as one scoped ref" \
  --body "Named base: origin/main @ 8ab038970 (\"v1.51 Phase 262: Words and Layout\"). Draft: not for merge."
```

### Capture PROOF-07 evidence at the step level

```bash
# Source: .github/workflows/ci.yml:1592-1621 — the step id is `generated_public_auth`
RUN_ID=<run-id>
gh run view "$RUN_ID" --json jobs \
  | python3 -c '
import json,sys
d=json.load(sys.stdin)
for j in d["jobs"]:
    if j["name"] == "Generated admin Playwright smoke":
        print("JOB", j["conclusion"])
        for s in j["steps"]:
            if s["name"] in ("Run generated public auth smoke",
                             "Run generated admin acceptance smoke",
                             "Preserve generated-host smoke failures"):
                print(" STEP", s["conclusion"], "-", s["name"])
'
gh api "repos/szTheory/sigra/actions/runs/$RUN_ID/artifacts" \
  --jq '.artifacts[].name' | grep "generated-public-auth-results-$RUN_ID"
```

### Verify the provenance invariants (SC-1)

```bash
git ls-remote --heads origin milestone/v1.54-reconcile-and-proof     # must print a SHA
git rev-list --count origin/milestone/v1.54-reconcile-and-proof..HEAD  # must print 0 at phase end
git merge-base origin/main origin/milestone/v1.54-reconcile-and-proof  # must be 8ab038970…
gh pr view --json isDraft,baseRefName,headRefName                       # true / "main" / milestone/…
```

## State of the Art

| Old approach | Current approach | When changed | Impact |
|---|---|---|---|
| Close-out audit scanned only active `.planning/phases/` | `listAuditPhaseTargets` scans active **and** every archived milestone tree, with no dedupe | v1.51-era (`#3458`, `#3804`) | Archived items resurface at every close; suppression markers became necessary. This is *why* the duplicate dirs create phantom open items. |
| `[A] Acknowledge all` documented the decision in `STATE.md` only | The `audit_acknowledged` frontmatter marker suppresses; `STATE.md` is disclosure only | `#3458` follow-up | Editing the `STATE.md` table cannot suppress anything. |
| Generated-host auth proof via `workflow_dispatch` only | Auth specs ride the owned `pull_request`/`push` job (`generated_admin_playwright_smoke`) | Phase 273 (`a67afc26b`), 274 (`f04eb2cbe`) | PROOF-05's "owned lane" requirement is now satisfiable — the wiring exists, unproven. |
| `generated_admin_playwright_smoke` gated on a branch name | Unconditioned on every event | Phase 231 GATE-02 / D-06 | A branch-name condition had made parity green while verifying nothing; do not reintroduce an event or branch condition. |

**Deprecated / outdated:**
- `generated-app-login-runtime-proof.yml` (`workflow_dispatch` only) — a different seam (app-login controller); explicitly out of scope.
- Relying on the `STATE.md` `## Deferred Items` table as a suppression ledger — it is a disclosure record only.

## Assumptions Log

| # | Claim | Section | Risk if Wrong |
|---|-------|---------|---------------|
| A1 | The `generated_admin_playwright_smoke` job's conclusion on the PR is unknown; the last recorded `--test all` result on this branch is 6 passed / 2 failed / 1 skipped, and the admin spec was refactored afterwards (`785702518`) | Pitfall 1, §CI Proof Lane | If the admin lane is actually green, the step-scoped evidence is still valid but needlessly hedged; if it is red and the plan assumed job-level green, PROOF-07 cannot be claimed. Mitigation: run `admin-acceptance-smoke.sh --test all` locally before pushing. |
| A2 | The five matrix compositions plus the admin step fit inside the 15-minute job ceiling | Pitfall 4 | If they do not, the job is cancelled and PROOF-07 needs a `timeout-minutes` bump (a legitimate `ci.yml` edit) plus a re-run. The estimate is derived from committed receipts, not from a hosted run of this job. |
| A3 | No hosted CI has ever run on any commit of this branch, so *every* lane's status is unmeasured | §CI Proof Lane, Pitfall 2 | Other lanes (notably `library_tests_dep_off`, `example_playwright_smoke`) may also be red for pre-existing reasons, widening the set of lanes that must be explained in the SUMMARY. |
| A4 | The two findings present only in `261-…and-contrast.1/deferred-items.md` (`261-03`, `261-04`) are still live and worth preserving | Pitfall 6 | If they were resolved by Phase 262, preserving them is harmless noise; if they are live and dropped, a tracked defect leaves the ledger silently. |
| A5 | The local `mix`/`elixir` toolchain (`Erlang/OTP 28`) matches `.tool-versions` (`erlang 28.5`, `elixir 1.19.5-otp-28`) closely enough for a local `mix ci` preflight to predict CI | Environment Availability | A local/CI toolchain skew could make a locally-green preflight misleading. CI installs from `version-file: .tool-versions` with `version-type: strict`. |

## Open Questions (RESOLVED)

All three questions below were settled during `/gsd-discuss-phase` and are carried into the plans; none
remains open. Each carries an inline `RESOLVED` marker naming the decision that closed it.

1. **Should PROOF-07's evidence contract be amended from job-level to step-level?** — **RESOLVED: yes,
   step-level.** Settled by the CONTEXT decision "Evidence for PROOF-07 is **step-level**, not
   job-level"; plan 03 records both the step conclusion (`success`) and the job conclusion with its
   cause, so no deviation from CONTEXT needs flagging at execution time.
   - What we know: the CONTEXT records evidence as "the `generated_admin_playwright_smoke` job conclusion".
     That job also hosts a lane Phase 272 committed as failed/deferred.
   - What's unclear: whether the admin lane is green after the v1.52 admin refactor.
   - Recommendation: measure locally first. If the admin lane is red, the plan should record **both**
     the step conclusion (`success`) and the job conclusion (`failure`, with cause), and flag the
     deviation from CONTEXT for the owner in the SUMMARY rather than silently reinterpreting the decision.

2. **Should the 248 privacy findings be addressed in this phase at all?** — **RESOLVED: no, accept and
   document.** Settled by the CONTEXT decisions "`fast_checks` is expected-red on this branch" and "The
   baseline ratchet … rejects any exception absent at the merge-base, so re-baselining cannot land in
   this PR"; plan 01 task 3 sanitizes only the two named files as a correctness fix, and plan 03's
   pull-request body discloses the measured count. The count was re-measured at plan revision as 251
   unreviewed (the 248 above was an earlier measurement and is superseded).
   - What we know: they are pre-existing (introduced by the v1.51/v1.52/v1.53 archive commits, which have
     never been pushed), and the baseline ratchet makes an in-PR fix impossible.
   - What's unclear: whether a red `fast_checks` on the public PR is acceptable to the owner.
   - Recommendation: accept and document, because `fast_checks` is not a ruleset-required context and the
     phase boundary forbids product change. A follow-up quick task can land the baseline rows on `main`
     first, then this branch can be updated.

3. **Does the 11-item reconciliation need an `audit-open acknowledge` call for the record?** —
   **RESOLVED: no.** Settled by the CONTEXT decision "Do **not** call `audit-open acknowledge`"; plan 01
   deletes the duplicate trees, and both plans record in the SUMMARY that the writer was deliberately
   not invoked and why.
   - What we know: deletion alone makes the audit report zero open items; the items read `resolved`, and
     SC-4 accepts "acknowledged **or** resolved".
   - What's unclear: nothing technical — but the CONTEXT's wording ("re-run the acknowledgment writer")
     implies a call.
   - Recommendation: do not call the writer. Deleting the `.1` dirs satisfies the decision's intent
     (the items stop reading as open) and the writer would target the originals, which are already
     `resolved` — `acknowledgeDeferredItem` explicitly refuses a resolved item with
     `deferred item is already "status: resolved" — acknowledging a resolved item is a no-op`. Record in
     the SUMMARY that the writer was deliberately not invoked and why.

## Environment Availability

| Dependency | Required By | Available | Version | Fallback |
|------------|------------|-----------|---------|----------|
| `git` | PROOF-06 push + ancestry verification | ✓ | system | — |
| `gh` CLI | Draft PR creation, run/job/step/artifact reads, ruleset read | ✓ | 2.108.0, scopes `repo`, `workflow` | `curl` against the REST API with the same token |
| `gsd_run` shim | Audit oracle, `@opengsd/gsd-core` identity | ✓ | 1.25.0 (identity proved) | `node ~/.claude/gsd-core/bin/gsd-tools.cjs query …` |
| `perl` | Privacy guard preflight | ✓ | system | Skip; accept an unmeasured `fast_checks` |
| `python3` | Audit JSON parse, receipt validator | ✓ | 3.15.2 | `jq` for the audit; the receipt validator has no fallback (it is the gate) |
| `mix` / `elixir` | `MIX_ENV=test mix ci` preflight | ✓ | Erlang/OTP 28 | Skip the local preflight; accept a slower feedback loop |
| Docker | Ephemeral test Postgres (`scripts/db/up.sh`) for `mix ci` | ✓ | 29.5.2 | A local Postgres on 5432 (the readers fall back automatically) |
| `psql` | Test DB reachability check | ✓ | 14.17 (Homebrew) | — |
| `phx_new` archive | `admin-acceptance-smoke.sh --test all`, `install_smoke` | **Unverified** | must be `1.8.8` | `mix archive.install --force hex phx_new 1.8.8` |
| Playwright browsers (chromium) | Local admin/auth smoke | **Unverified** | — | `npx playwright install chromium` in `test/example/priv/playwright` |

**Missing dependencies with no fallback:**
- None identified for the required work. The `gh` token, `git`, and `gsd_run` are the load-bearing ones and all are present.

**Missing dependencies with fallback:**
- `phx_new 1.8.8` and the Playwright browsers are only needed for *local* preflight of the admin/auth
  lanes. If absent, the hosted run becomes the first measurement (slower feedback, not blocked execution).

## Validation Architecture

`workflow.nyquist_validation` is `true` in `.planning/config.json`, so this section is required.

### Test Framework

| Property | Value |
|----------|-------|
| Framework | ExUnit (Elixir) + bash guard scripts + Playwright (JS) |
| Config file | `test/test_helper.exs`; `test/example/priv/playwright/playwright.config.ts` |
| Quick run command | `MIX_ENV=test mix test test/sigra/install/generated_token_journeys_ci_contract_test.exs` |
| Full suite command | `MIX_ENV=test mix ci` (the repo's local gate; `mix test` alone misses formatting and `test/example`) |

### Phase Requirements → Test Map

| Req ID | Behavior | Test Type | Automated Command | File Exists? |
|--------|----------|-----------|-------------------|-------------|
| PROOF-06 | The ref exists on the remote at the branch head, with the named base | contract (shell) | `test "$(git rev-list --count origin/milestone/v1.54-reconcile-and-proof..HEAD)" = 0 && git ls-remote --heads origin milestone/v1.54-reconcile-and-proof \| grep -q .` | ❌ new assertion (Wave 0) |
| PROOF-06 | The PR is a draft against `main` | contract (shell) | `gh pr view --json isDraft,baseRefName --jq '.isDraft and (.baseRefName=="main")'` | ❌ new assertion (Wave 0) |
| PROOF-07 | `ci.yml` runs the auth smoke in the PR lane, unconditioned | contract (ExUnit) | extend `test/sigra/install/generated_token_journeys_ci_contract_test.exs`; run `MIX_ENV=test mix test test/sigra/install/generated_token_journeys_ci_contract_test.exs` | ✅ file exists, ❌ trigger assertions missing |
| PROOF-07 | The auth step passes on a real hosted run | evidence capture | `gh run view <id> --json jobs` → step `Run generated public auth smoke` conclusion `success`; artifact `generated-public-auth-results-<run_id>` present | ❌ new evidence step |
| PROOF-08 | No duplicate archived directories remain | contract (shell) | `test -z "$(find .planning/milestones -maxdepth 2 -type d -name '*.1' -print -quit)"` | ❌ new assertion (Wave 0) |
| PROOF-08 | The audit reports zero open items | integration (GSD verb) | `gsd_run query audit-open --json \| python3 -c 'import json,sys;d=json.load(sys.stdin);sys.exit(0 if not d["has_open_items"] and d["counts"]["total"]==0 else 1)'` | ✅ verb exists; ❌ no committed gate |
| PROOF-08 (SC-4) | The 11 items no longer appear | integration | same command; additionally assert `counts.verification_gaps == 0 and counts.deferred_items == 0` | ✅ verb exists |

### Sampling Rate

- **Per task commit:** `MIX_ENV=test mix test test/sigra/install/generated_token_journeys_ci_contract_test.exs` (sub-second) plus the `audit-open` JSON check (sub-second).
- **Per wave merge:** `MIX_ENV=test mix ci` (the repo's local gate) and `perl scripts/ci/tracked-privacy-guard.pl …` to keep the pre-push prediction honest.
- **Phase gate:** all four `audit-open` assertions green, the contract test green, the local admin-lane
  measurement recorded, and a hosted run whose auth step conclusion is `success` — before `/gsd-verify-work`.

### Wave 0 Gaps

- [ ] `test/sigra/install/generated_token_journeys_ci_contract_test.exs` — add trigger + job-condition assertions (extend the existing file; it already has a `section/3` helper and a `read/1` helper).
- [ ] A committed, deterministic gate for the audit verdict. Options, in order of preference:
      1. Add the `audit-open` JSON assertion to the phase's own verification task (no repo file).
      2. Add a small shell assertion to `scripts/ci/milestone-verification-gate.sh` — **not recommended**:
         that gate is scoped to phases 27-35 and is a `fast_checks` step, so it would make an
         already-red lane carry more risk.
      3. Add a planning contract test under `test/sigra/planning/` asserting no `*.1` archive dirs exist.
         This is the most durable anti-rot option and runs in the broad Library shard with no
         partition bookkeeping.
- [ ] No framework install needed — ExUnit, bash, python3, and Playwright are all present.

*(Existing infrastructure covers the rest: the receipt validator is self-tested by
`scripts/ci/test-generated-public-auth-results.py`, and the smoke script runs that self-test at
`generated-public-auth-smoke.sh:209` before any browser work.)*

## Security Domain

`security_enforcement` is absent from `.planning/config.json`, which means enabled.

### Applicable ASVS Categories

| ASVS Category | Applies | Standard Control |
|---------------|---------|-----------------|
| V2 Authentication | no | No auth surface is changed. |
| V3 Session Management | no | No session surface is changed. |
| V4 Access Control | **yes** | `permissions: contents: read` is the workflow default (`ci.yml:47`); the phase must not add a write scope. The draft PR needs no `contents: write`. |
| V5 Input Validation | **yes** | Every `github.*` context reaching a shell is passed through an `env:` map, never inlined into `run:` (`ci.yml:1737-1739` comment, ASVS V5). New assertions in the contract test must read files, not interpolate workflow content into a shell. |
| V6 Cryptography | no | No cryptographic surface. |
| V7 Error Handling / Logging | **yes** | The auth receipts are sanitized: credentials, emails, URLs, UUIDs and long tokens are redacted by `generated-public-auth-results.py` and the smoke script's `summarize_generated_host_failure`. Evidence capture must use the sanitized artifact, never raw logs. |
| V9 Communications | no | — |
| V12 Files & Resources | **yes** | The deletion is a tracked-tree deletion inside `.planning/`; it must go through `git rm`/commit, not a filesystem move that leaves the index stale. |

### Known Threat Patterns for this stack

| Pattern | STRIDE | Standard Mitigation |
|---------|--------|---------------------|
| Credential or PII leak into a public PR through browser receipts | Information Disclosure | Only consume the sanitized `generated-public-auth-results-<run_id>` artifact; never paste raw Playwright logs or `test-results/` contents into the SUMMARY or the PR body. |
| Home-path / maintainer-name leak into the public repo via planning artifacts | Information Disclosure | The tracked privacy guard is the control; this phase must not *add* findings. Because the baseline ratchet blocks an in-PR fix, do not touch the baseline — just avoid introducing new paths. |
| Evidence forgery: claiming a hosted pass that did not happen | Repudiation | Evidence must be a run id plus a step conclusion read from the API, not a local green run. `[ASSUMED]`-grade claims are unacceptable here. |
| Workflow tampering to make a red lane green | Tampering | Do not edit the `Preserve generated-host smoke failures` gate. `ci.yml` is unchanged by this phase. |
| Unintended publish / release on branch push | Elevation of Privilege | Verified: `hex-publish.yml` is `workflow_dispatch`-only, `release-please.yml` and `playwright-github-pages.yml` are `push: branches: [main]`, and `release-pr-automerge.yml` only fires for `release-please--branches--main` + `event == 'push'`. A push to `milestone/v1.54-reconcile-and-proof` triggers none of them. |

## Sources

### Primary (HIGH confidence — read this session)

- `<repo>/.github/workflows/ci.yml` — read lines 1-80 (triggers, concurrency, permissions), 72-146 (`release_ref_guard`), 199-268 (`fast_checks`), 1518-1667 (`generated_admin_playwright_smoke`), 1698-1810 (`ci-gate`). Triggers verbatim at 37-40; the auth step at 1592-1602; the failure gate at 1603-1621; `ci-gate.needs` at 1711-1721.
- `<gsd-home>/gsd-core/bin/lib/audit.cjs` — `listAuditPhaseTargets` (770-804), `scanVerificationGaps` (886-943, status gate at 927), `scanDeferredItems` (1042-1092, resolved/acknowledged split at 1075-1079), `resolvePhaseTargetDir` (1392-1414), `cmdAuditAcknowledge` (1455+), the no-dedupe contract at 767-768.
- `<gsd-home>/gsd-core/bin/lib/phase-locator.cjs` — `matchPhaseDirsForLookup` (154-162), `listArchiveVersionDirs` (194-245), `listAllPhaseDirs` (718), `getArchivedPhaseDirs` (736), `getAllArchivedPhaseDirs` (767).
- `<gsd-home>/gsd-core/bin/lib/uat.cjs` — `parseDeferredItemsWithStatus` (2194-2240).
- `<gsd-home>/gsd-core/workflows/complete-milestone.md` (line 65) and `workflows/complete-milestone/detail/elaboration.md` (steps 1-3) — the `STATE.md` table is "a disclosure record only"; `audit-open acknowledge` is the suppression path.
- `<repo>/scripts/ci/tracked-privacy-guard.pl` — baseline parse/emit (125-165), the ratchet at 201-205.
- `<repo>/test/sigra/install/generated_token_journeys_ci_contract_test.exs` (full file) — the existing contract, its `section/3` and `read/1` helpers, and what it does **not** assert.
- `<repo>/.planning/milestones/v1.53-phases/272-generated-auth-inventory-and-sign-in/272-VALIDATION.md:59` — "The committed `admin-acceptance-smoke.sh --test all` result remains **failed/deferred**, not green: the broad run recorded 6 passed, 2 admin-only assertion failures, and 1 skipped case."
- `<repo>/.planning/milestones/v1.51-phases/261-tokens-type-logo-favicon-and-contrast/deferred-items.md:5-12` — `## 261-02` / `- **Status:** resolved`; and `…and-contrast.1/deferred-items.md:5-14` — `## 261-02` with no status line, then `## 261-03`.
- `<repo>/.planning/milestones/v1.51-phases/259-compatibility-policy-pinned-source-and-copy-contract/deferred-items.md:5-8` — `## From Plan 259-07 (enumeration parity harness)` / `- **Status:** resolved`.
- `<repo>/.planning/STATE.md:54-119` — the `## Deferred Items` table and the "Not acknowledged at v1.53 close (11)" paragraph.
- `<repo>/.planning/REQUIREMENTS.md:13-17` — PROOF-06/07/08 text.

### Measured this session (reproducible)

- `query audit-open` on the tree: `has_open_items: true`, `verification_gaps: 1`, `deferred_items: 10`, `total: 11`; console footer `11 items require decisions before close` / `110 previously acknowledged items still suppressed`.
- With the three `.1` dirs moved aside: `All artifact types clear (110 previously acknowledged items still suppressed)`. Tree restored, `git status --porcelain` empty.
- `tracked-privacy-guard.pl --base 8ab038970…`: exit 1 on `.planning/milestones/v1.51-phases/259-…copy-contract.1/259-VERIFICATION.md`; after moving the `.1` dirs aside it exits 1 on `.planning/milestones/v1.51-phases/259-…copy-contract/259-08-PLAN.md`; `--print-current-findings` yields 273 findings, of which **248 are not in the 106-row baseline** (214 under `v1.51-phases/`, 20 under `v1.53-phases/`, 13 under `v1.52-phases/`, 1 under `.planning/todos/`).
- `bash scripts/ci/milestone-verification-gate.sh` → `OK` (unaffected by the deletion; scoped to phases 27-35).
- `gh api repos/szTheory/sigra/rulesets/14941512` → five required contexts: `Library tests`, `Example unit smoke (ExUnit + ConnTest)`, `Install smoke (fresh phx.new + sigra.install)`, `Example HTTP smoke (boot + curl critical routes)`, `Example Playwright smoke (full lifecycle)`; `strict_required_status_checks_policy: true`; `required_approving_review_count: 0`; `required_review_thread_resolution: true`.
- `gh auth status` → authenticated as `szTheory`, scopes `gist, read:org, repo, workflow`.
- `git ls-remote --heads origin` → no `milestone/v1.54-reconcile-and-proof`; `gh pr list --head reconcile/v1.52-v1.53-local --state all` → empty.
- Branch state: `reconcile/v1.52-v1.53-local`, clean tree, 677 commits ahead of `origin/main`, merge-base `8ab038970c64a11a0eec3cd688b791ac31695209`.
- `git log origin/main..HEAD -- .github/workflows/ci.yml` → 7 commits including `a67afc26b` (273-01, the auth step) and `f04eb2cbe` (274-06, results gating); diff vs `origin/main` is +86 lines, no deletions.

### Secondary (MEDIUM confidence)

- `.planning/milestones/v1.53-phases/275-…/evidence/275-05/*.json` — per-composition stage timings used for the timeout estimate (e.g. `assets_seconds: 8`, `browser_seconds: 25`, `dependency_compile_and_install_seconds: 17`; a `controller/off/organizations-on` composition measured `duration_seconds: 24.334`). Same directory contains both passing and failing receipts for the same composition.
- `.planning/milestones/v1.53-phases/273-…/273-01-PLAN.md:76` — the design intent that the auth step runs "even when the legacy admin acceptance step fails, while preserving failures from both steps".
- `test/sigra/planning/phase_234_playwright_inventory_contract_test.exs:314` — the existing "events" check is `String.contains?(workflow, &1)`, i.e. file-level only, which is why a job/trigger-level contract test is still needed.

### Tertiary (LOW confidence)

- None material. Every load-bearing claim above is either read from a source-of-truth file this session or measured by running the owner executable.

## Metadata

**Confidence breakdown:**
- Audit mechanics (A, B): **HIGH** — code paths read and quoted, plus a destructive-but-restored experiment that reproduced the exact expected end state.
- CI lane (C): **HIGH** on wiring/triggers/required-statuses (read + API); **MEDIUM** on the run's outcome, which cannot be measured before the push.
- Spec and validator (D): **HIGH** — spec titles, config, matrix loop and validator gate read directly.
- PR mechanics (E): **HIGH** — ruleset read from the API, workflow triggers enumerated, gh scopes confirmed.
- Pitfalls (F): **HIGH** for 1-3 and 6-8 (measured/quoted); **MEDIUM** for 4-5 (derived from committed receipts, not a hosted run of this job).

**Research date:** 2026-12-21
**Valid until:** 2027-01-20 (30 days) for the audit mechanics; treat the CI findings as valid only until
the branch head moves — re-run the privacy guard and `query audit-open` at plan time if commits land.
