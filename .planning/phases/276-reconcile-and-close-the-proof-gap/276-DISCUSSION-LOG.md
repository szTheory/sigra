# Phase 276: Reconcile and Close the Proof Gap - Discussion Log

> **Audit trail only.** Do not use as input to planning, research, or execution agents.
> Decisions are captured in CONTEXT.md — this log preserves the alternatives considered.

**Date:** 2026-12-21
**Phase:** 276-reconcile-and-close-the-proof-gap
**Areas discussed:** Provenance ref, CI lane, Archived-directory cleanup

---

## Provenance ref

| Option | Description | Selected |
|--------|-------------|----------|
| Push + draft PR | Push to `origin/milestone/v1.54-reconcile-and-proof` and open a DRAFT PR against `main`. The only route that activates the pull-request CI lane, which is what PROOF-07 requires. | ✓ |
| Push branch only | Push the branch, then dispatch CI manually on that ref. No PR is opened, so no reviewable pull-request ref exists. | |
| Curate a smaller branch | Cut a narrower branch first (subset or squashed history). Smaller diff, but rewrites history and risks losing provenance. | |

**User's choice:** Push + draft PR
**Notes:** The push is outward-facing on the public `szTheory/sigra` repository, so it was surfaced as the one decision the owner had to make. The PR stays a draft; merging is a separate decision.

---

## CI lane

| Option | Description | Selected |
|--------|-------------|----------|
| Keep the existing step | Use `generated_admin_playwright_smoke` in `ci.yml`, which already runs the `--matrix` auth smoke on every pull request. | ✓ (auto) |
| Split into its own job | Dedicated job with its own timeout. | |
| Narrow the PR-lane run | One composition in the PR lane, full matrix nightly. | |

**User's choice:** Decided autonomously — the step already exists and already fires on `pull_request`; the only real work is proving it green and guarding the wiring.

---

## Archived-directory cleanup

| Option | Description | Selected |
|--------|-------------|----------|
| Delete the `.1` copies | Remove the three superseded `.1` trees; the originals carry the higher verification status. | ✓ (auto) |
| Keep both | Leave the duplicates and special-case the audit scanner. | |
| Rebuild from the `.1` trees | Treat the `.1` copies as canonical. | |

**User's choice:** Decided autonomously — the originals are strictly richer (261 original is `passed`, `261.1` is `human_needed`) and git history retains every byte.

---

## Decided autonomously

[auto] [Provenance] — Q: "Rewrite or squash the 676 commits before publishing?" → Selected: "No — publish the existing commits as-is" (reversible technical — decided autonomously: history is additive; a curated branch can be cut later without losing anything)
[auto] [Provenance] — Q: "What remote branch name?" → Selected: "origin/milestone/v1.54-reconcile-and-proof" (reversible technical — decided autonomously: a remote branch is deletable and the local branch is untouched)
[auto] [CI lane] — Q: "Where do the generated-host auth specs run?" → Selected: "Keep the existing generated_admin_playwright_smoke step (--matrix)" (reversible technical — decided autonomously: workflow edit only, no runtime contract)
[auto] [CI lane] — Q: "How do we stop that wiring silently rotting?" → Selected: "Add a contract test asserting ci.yml runs generated-public-auth-smoke.sh on pull_request" (reversible technical — decided autonomously: one test file)
[auto] [Cleanup] — Q: "How are the duplicate archived dirs removed?" → Selected: "Delete the three .1 copies, keep the richer originals" (reversible technical — decided autonomously: git history retains every byte)
[auto] [Cleanup] — Q: "How are the 11 stranded items acknowledged?" → Selected: "Re-run the acknowledgment writer once the duplicate dirs are gone" (reversible technical — decided autonomously: the ledger is regenerable)

## Claude's Discretion

None — no question was delegated.

## Deferred Ideas

- Merging the reconciliation PR to `main` — a separate decision.
- Retiring or folding `generated-app-login-runtime-proof.yml` into the PR lane — different seam.
