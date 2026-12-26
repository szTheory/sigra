---
phase: "276"
slug: "reconcile-and-close-the-proof-gap"
status: verified
# threats_open = count of OPEN threats at or above workflow.security_block_on severity (the blocking gate)
threats_open: 0
asvs_level: 1
created: "2026-12-21"
---

# Phase 276 — Security

> Per-phase security contract: threat register, accepted risks, and audit trail.

---

## Trust Boundaries

| Boundary | Description | Data Crossing |
|----------|-------------|---------------|
| local tree → public remote | Every planning byte committed here is published by plan 03 to a public repository | Committed history, planning artifacts, workflow YAML |
| archived milestone tree → audit scanner | The scanner reads this tree as its input and is the sole oracle for "is the close-out clear" | Planning markdown frontmatter and status lines |
| acknowledgment writer → artifact files | The writer mutates artifact frontmatter; a wrong target silently leaves items open | Deferred-item status records |
| workflow YAML → contract test | The test reads `ci.yml` as its only source of truth; a stale or over-narrow assertion verifies nothing | CI trigger and job definitions |
| contract test → reviewer | A green suite is read as "the lane is pinned"; a test that cannot fail is false assurance | Test outcomes |
| test process → repository | The negative-control task mutates a tracked workflow file and must restore it exactly | `ci.yml` working-tree state |
| remote ref → GitHub Actions | The pull-request event is the only thing that runs the proof lane | Push event, workflow triggers |
| hosted run → phase SUMMARY | A recorded claim is trusted by the milestone audit and by reviewers | Run ids, step conclusions, artifact names |
| pull-request body → public reviewer | Anything pasted here is published and permanent | Disclosure text, measured counts |

---

## Threat Register

| Threat ID | Category | Component | Severity | Disposition | Mitigation | Status |
|-----------|----------|-----------|----------|-------------|------------|--------|
| T-276-01 | Information Disclosure | `.planning/milestones/v1.51-phases/` planning documents | high | mitigate | Home-path literals cleared from the one named archived plan and from this phase's pattern map, verified by a file-scoped match counter plus a two-sided positive control so a zero cannot be a false negative. Measured: both files report 0 matches. No new baseline rows added. | closed |
| T-276-02 | Repudiation | Audit verdict | medium | mitigate | The verdict is read only from `gsd_run query audit-open --json`, never derived by hand. Plan 01 proved the oracle responds mid-deletion (11 → 6 → 0) before completing the remaining removals. | closed |
| T-276-03 | Tampering | `.planning/STATE.md` disclosure table | medium | mitigate | The rewrite was scoped to the closing paragraph. Verified: the 60-row disclosure table is byte-identical to its pre-plan-01 state (`diff` against `7e2c219c9`). | closed |
| T-276-04 | Tampering | Deletion mechanics | medium | mitigate | All three trees were removed through the index with `git rm -r --` (107 files), so the removals are recorded and publishable rather than left as an untracked filesystem move. | closed |
| T-276-05 | Tampering | `.github/workflows/ci.yml` job `generated_admin_playwright_smoke` | high | mitigate | The unconditioned-job guard rejects any job-level `if:` at the four-space job-key indent across the whole job body (strengthened from a header-only truncation after review finding WR-01 — `services:` is not necessarily the last job key); the gate assertion pins `if: always()`, both step outcome variables, the fail-closed exit test `[ "$failed" = "false" ]`, and both `failed=true` accumulations (added after WR-02, without which the exit test is vacuous). A future edit that drops the auth lane from the pull-request path or relaxes the gate fails the suite. The workflow file is never edited by the plan. | closed |
| T-276-06 | Repudiation | The contract test itself | high | mitigate | Three negative controls were executed: removing the `pull_request` trigger, adding a job-level `if:`, and deleting the gate's fail-closed exit test each failed exactly the corresponding assertion. The observed failure text was recorded per mutation. | closed |
| T-276-07 | Tampering | Negative-control mutations | medium | mitigate | Each mutation was reverted with `git checkout --` on the single file; end state asserted with an empty `git status --porcelain` for that path, and no commit was made from a mutated state. | closed |
| T-276-08 | Information Disclosure | Commits, pull-request body, SUMMARY | high | mitigate | The privacy count was measured before the push and disclosed with its cause (169 unreviewed, expected-red, not a ruleset-required context). Body and SUMMARY were written from sanitized artifacts only. Plan 01 cleared the phase's own artifacts and the named archived plan first; the research artifact's 12 literal home paths were sanitized to `<repo>/` and `<gsd-home>/` before commit. | closed |
| T-276-09 | Tampering | Reconciliation history on the remote | high | mitigate | The push used a plain refspec with no force flag. Re-verified after the push: merge-base with `origin/main` is still `8ab038970c64a11a0eec3cd688b791ac31695209`, and the remote head equals local HEAD. | closed |
| T-276-10 | Repudiation | PROOF-07 evidence | high | mitigate | Evidence read from the API at step level plus the artifact list, never from a local green run and never from a job-level boolean. The local auth-matrix preflight is recorded in its own block labelled a prediction. An evidence caveat was recorded: `continue-on-error: true` lets GitHub report a failed step as `conclusion: success`, so the run's fail-closed gate log and artifact presence are the corroborating evidence. | closed |
| T-276-11 | Elevation of Privilege | Branch push triggering an unintended release or publish | medium | mitigate | Verified before and after the push: `hex-publish.yml` is `workflow_dispatch`-only; `release-please.yml` pushes only to its own branch; `release-pr-automerge.yml` is scoped to `release-please--branches--main`; `playwright-github-pages.yml` pushes only on `main`. The draft state keeps the automerge path inert. | closed |
| T-276-12 | Information Disclosure | Hosted browser receipts | medium | mitigate | Only the sanitized `generated-public-auth-results-<run_id>` artifact is consumed. Raw JUnit and browser attachments stay inside the disposable runner workdir and were never pasted into the body or SUMMARY. | closed |
| T-276-SC | Tampering | Package installs | low | accept | No plan installs a package, adds a dependency, or runs a package manager. | closed |

*Status: open · closed · open — below high threshold (non-blocking)*
*Severity: critical > high > medium > low — only open threats at or above workflow.security_block_on count toward threats_open*
*Disposition: mitigate (implementation required) · accept (documented risk) · transfer (third-party)*

---

## Accepted Risks Log

| Risk ID | Threat Ref | Rationale | Accepted By | Date |
|---------|------------|-----------|-------------|------|
| R-276-01 | T-276-SC | This phase ships no dependency and runs no package manager, so the package-legitimacy gate has nothing to evaluate. | phase plan (accepted at plan time) | 2026-12-21 |

*Accepted risks do not resurface in future audit runs.*

---

## Security Audit Trail

| Audit Date | Threats Total | Closed | Open | Run By |
|------------|---------------|--------|------|--------|
| 2026-12-21 | 12 | 12 | 0 | orchestrator (ASVS L1 short-circuit; register authored at plan time) |

---

## Sign-Off

- [x] All threats have a disposition (mitigate / accept / transfer)
- [x] Accepted risks documented in Accepted Risks Log
- [x] `threats_open: 0` confirmed
- [x] `status: verified` set in frontmatter

**Approval:** verified 2026-12-21
