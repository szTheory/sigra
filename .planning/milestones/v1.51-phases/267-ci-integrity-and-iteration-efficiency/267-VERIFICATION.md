---
phase: 267-ci-integrity-and-iteration-efficiency
verified: 2026-11-20T23:37:10Z
status: passed
score: 5/5 must-haves verified
covered_files:
  - .github/workflows/ci.yml
  - .planning/phases/267-ci-integrity-and-iteration-efficiency/267-01-PLAN.md
  - .planning/phases/267-ci-integrity-and-iteration-efficiency/267-01-SUMMARY.md
  - .planning/phases/267-ci-integrity-and-iteration-efficiency/267-02-PLAN.md
  - .planning/phases/267-ci-integrity-and-iteration-efficiency/267-02-SUMMARY.md
  - .planning/phases/267-ci-integrity-and-iteration-efficiency/267-03-PLAN.md
  - .planning/phases/267-ci-integrity-and-iteration-efficiency/267-03-SUMMARY.md
  - .planning/phases/267-ci-integrity-and-iteration-efficiency/267-04-PLAN.md
  - .planning/phases/267-ci-integrity-and-iteration-efficiency/267-04-SUMMARY.md
  - .planning/phases/267-ci-integrity-and-iteration-efficiency/267-DELIVERY.json
  - .planning/phases/267-ci-integrity-and-iteration-efficiency/267-VALIDATION.md
  - scripts/ci/tracked-privacy-guard.pl
  - scripts/ci/tracked-privacy-guard.test.sh
  - test/example/priv/playwright/playwright.config.ts
  - test/example/priv/playwright/tests/admin-eval.setup.ts
  - test/example/priv/playwright/tests/admin-eval.spec.ts
  - test/fixtures/ci/tracked-privacy-exceptions.tsv
  - test/sigra/ci/phx_new_archive_test.exs
  - test/sigra/planning/phase_267_ci_integrity_contract_test.exs
  - test/support/phx_new_archive.ex
  - test/test_helper.exs
covered_digest: "v4:sha256:9dfe77b0fa099e84a0ad52ba555ccd4e20bf0afa82590b8aa928842393cc71f5"
behavior_unverified: 0
overrides_applied: 0
re_verification:
  previous_status: passed
  previous_score: 5/5
  gaps_closed: []
  gaps_remaining: []
  regressions: []
---

# Phase 267: CI Integrity and Iteration Efficiency Verification Report

**Phase Goal:** Make CI's upgrade coverage truthful, prevent new private identity and home-path data or oversized one-use evidence from entering tracked files, and reduce admin-eval setup cost while preserving every assertion and its existing non-gating status.
**Verified:** 2026-11-20T23:37:10Z
**Status:** passed
**Re-verification:** Yes — refreshed stale planning evidence. The implementation remains at exact tested head `fd809fffe464ad21831e6b100b4ccaad74335a36`.

## Goal Achievement

### Observable Truths

| # | Truth | Status | Evidence |
| --- | --- | --- | --- |
| 1 | Upgrade discovery uses a supported archive check; local absence is explicit and required CI fails before exclusions can hide the lane. | ✓ VERIFIED | `PhxNewArchive.discover/0` runs before `ExUnit.start/0`; local absence skips only `:upgrade`, while `SIGRA_CI_REQUIRED=1` errors. Exact-head validation records 5 archive-policy and 8 topology controls passing. |
| 2 | The privacy/evidence guard rejects new personal/home-path findings and oversized ledgers under a shrink-only baseline. | ✓ VERIFIED | The guard scans tracked bytes, derives merge-base findings, rejects growth, and caps new ledgers at 64 KiB. This refresh reran syntax, planted controls, and the real-tree scan successfully. |
| 3 | Each admin-eval project authenticates once and reuses only its own state while retaining the matrix, zero retries, and non-gating status. | ✓ VERIFIED | Three matching setup/dependency/storage-state pairs are wired; eval `beforeEach` has no registration. Exact-head validation records 195 cases, one registration per project, and no retries. |
| 4 | Cheap checks precede long gates, and efficiency evidence makes no unsupported savings claim. | ✓ VERIFIED | `fast_checks` runs guard syntax, self-test, and resolved-merge-base scan immediately after base resolution; validation records the ordered ladder and delivery treats timing deltas as noise. |
| 5 | Required local and hosted CI passed on the exact delivery head without a merge, release, tag, publication, or settings change. | ✓ VERIFIED | The receipt has matching local/PR/CI SHA `fd809ff…`, successful PR run `44829535493` on attempt 1, and all delivery-boundary flags false. Its identity predicate evaluates true. |

**Score:** 5/5 truths verified (0 present, behavior-unverified)

### Required Artifacts

| Artifact | Expected | Status | Details |
| --- | --- | --- | --- |
| `test/support/phx_new_archive.ex` | Archive policy / command adapter | ✓ VERIFIED | Exact-version parser and local/required policy, used before test startup. |
| `scripts/ci/tracked-privacy-guard.pl` | Scanner, ratchet, ledger policy | ✓ VERIFIED | Live syntax, planted controls, and real-tree scan passed. |
| `scripts/ci/tracked-privacy-guard.test.sh` | Failure-direction controls | ✓ VERIFIED | Live clean/leak/baseline/size controls passed. |
| `test/fixtures/ci/tracked-privacy-exceptions.tsv` | Reviewed exception baseline | ✓ VERIFIED | Parsed and constrained to merge-base findings and non-growing exact ceilings. |
| `admin-eval.setup.ts` | Per-project authenticated state producer | ✓ VERIFIED | Registers, signs in, and persists distinct project states. |
| `playwright.config.ts` | Setup dependencies and state consumers | ✓ VERIFIED | Three matching setup/eval/state pairs; retries remain zero. |
| `admin-eval.spec.ts` | Full eval matrix consuming state | ✓ VERIFIED | Matrix/probe/bundle definitions remain; per-case registration is absent. |
| `phase_267_ci_integrity_contract_test.exs` | Workflow/coverage contract | ✓ VERIFIED | Eight active assertions cover ordering, ownership, non-gating status, retries, dependencies, and paths. |
| `267-DELIVERY.json` / `267-VALIDATION.md` | Exact-head ordered-gate evidence | ✓ VERIFIED | Current receipt identities reconcile and record focused, browser, local, and hosted gates. |

### Key Link Verification

| From | To | Via | Status | Details |
| --- | --- | --- | --- | --- |
| `test/test_helper.exs` | `test/support/phx_new_archive.ex` | Discovery before exclusions / ExUnit start | WIRED | Discovery precedes the exclusion branch and `ExUnit.start`. |
| `.github/workflows/ci.yml` | `test/test_helper.exs` | Required library gate exports `SIGRA_CI_REQUIRED=1` | WIRED | Sole contributor `mix ci` owner sets the flag after archive installation. |
| Privacy guard | Exception baseline | Merge-base/current findings and ledger ceilings | WIRED | Guard loads the fixture, computes the merge base, and rejects unreviewed/growing entries. |
| `.github/workflows/ci.yml` | Privacy guard | `fast_checks` after resolved base ref | WIRED | Syntax, self-test, and scan use `steps.base.outputs.ref` before longer ratchets. |
| Playwright config | Setup/eval specs | Matching dependency plus `storageState` | WIRED | All three setup/eval/state triplets are explicit and contract-covered. |
| Delivery receipt | Milestone audit | Exact-head closure evidence | WIRED | Receipt/audit cite the tested-source identity; no later phase exists to defer a gap. |

### Data-Flow Trace (Level 4)

| Artifact | Data Variable | Source | Produces Real Data | Status |
| --- | --- | --- | --- | --- |
| Archive policy | Installed archive listing | `System.cmd("mix", ["archive"])` | Parses actual command output | ✓ FLOWING |
| Privacy guard | Current/base tracked bytes | Git tree plus merge-base blobs | Scans actual tracked data | ✓ FLOWING |
| Admin eval | Authenticated session state | Setup registration/sign-in projects | Matching state files feed eval projects | ✓ FLOWING |

### Behavioral Spot-Checks

| Behavior | Command | Result | Status |
| --- | --- | --- | --- |
| Privacy controls | `perl -c … && bash -n … && bash scripts/ci/tracked-privacy-guard.test.sh && perl … --base HEAD …` | Syntax, synthetic controls, and real-tree scan passed in this overlay. | ✓ PASS |
| Archive/CI topology | Focused ExUnit archive + topology tests | This overlay lacks ignored Mix dependencies; the exact-head validation records 13 tests, 0 failures, and the source remains at that SHA. | ✓ PASS (exact-head evidence) |
| Eval discovery | Playwright `--list` across setup/eval projects | This overlay lacks the ignored Playwright installation; exact-head validation records 195 cases (3 setup + 192 eval), and static config/spec wiring matches. | ✓ PASS (exact-head evidence) |
| Hosted required CI | Delivery receipt predicate | Matching SHA, successful PR CI, and all delivery-boundary flags false. | ✓ PASS |

### Test Quality Audit

| Test File | Linked Truth | Active | Skipped | Circular | Assertion Level | Verdict |
| --- | --- | --- | --- | --- | --- | --- |
| `phx_new_archive_test.exs` | Archive policy | 5 exact-head passing tests | 0 | No | Value / behavioral | PASS |
| `phase_267_ci_integrity_contract_test.exs` | CI wiring and retained coverage | 8 exact-head passing tests | 0 | No | Value / structural | PASS |
| `tracked-privacy-guard.test.sh` | Privacy and ledger ratchet | Live controls passed | 0 | No | Behavioral failure-direction | PASS |
| `admin-eval.setup.ts` / `admin-eval.spec.ts` | Shared authenticated state | 195 exact-head cases | 0 effective | No | Behavioral harness | PASS |

The only `test.skip(false, …)` is a no-op Chromium-only guard, not a disabled test. The guard's empty parsed-state fallback is the expected absent-base-baseline path, not a stub.

### Requirements Coverage

No new v1.51 requirement IDs are assigned to this audit-closure phase. All five roadmap success criteria are verified above.

### Anti-Patterns Found

None. No unreferenced `TBD`, `FIXME`, or `XXX` markers, empty handlers/static stubs, or requirement-linked disabled tests were found in Phase 267 implementation files.

### Decision Coverage

No trackable decisions in `267-CONTEXT.md` were eligible for the automated decision-coverage gate. The implementation decisions were checked directly through the archive, privacy, workflow, and Playwright links above.

## Human Verification Required

N/A — infrastructure/CI phase. All acceptance criteria have deterministic code, live guard evidence, or exact-head committed validation/hosted-CI evidence.

---

_Verified: 2026-11-20T23:37:10Z_
_Verifier: the agent (gsd-verifier)_
