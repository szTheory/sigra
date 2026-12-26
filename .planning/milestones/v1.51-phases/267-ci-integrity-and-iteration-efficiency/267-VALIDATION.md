---
phase: "267"
slug: "ci-integrity-and-iteration-efficiency"
status: validated
nyquist_compliant: true
wave_0_complete: true
created: "2026-11-20"
---

# Phase 267 — Validation Strategy

## Test Infrastructure

| Property | Value |
|----------|-------|
| Framework | ExUnit, shell/Perl controls, Playwright |
| Config file | `mix.exs`, `test/example/priv/playwright/playwright.config.ts` |
| Quick run command | `bash scripts/ci/tracked-privacy-guard.test.sh` |
| Full suite command | `MIX_ENV=test mix ci`; full Playwright admin-eval harness is a separate local gate |
| Estimated runtime | About 6 minutes with browser setup and serial render matrix; local `mix ci` is about 40 seconds |

## Per-Task Verification Map

| Task ID | Plan | Wave | Requirement | Threat Ref | Secure Behavior | Test Type | Automated Command | File Exists | Status |
|---------|------|------|-------------|------------|-----------------|-----------|-------------------|-------------|--------|
| 267-01-01 | 01 | 1 | — | T-267-01 | Exact archive detection skips only locally and fails closed in required CI | unit | `MIX_ENV=test mix test test/sigra/ci/phx_new_archive_test.exs` | Yes | ✅ green |
| 267-01-02 | 01 | 1 | — | T-267-02 | Required archive ownership and upgrade assertions remain pinned to the library job | unit/contract | `MIX_ENV=test mix test test/sigra/planning/phase_267_ci_integrity_contract_test.exs` | Yes | ✅ green |
| 267-02-01 | 02 | 1 | — | T-267-04/05/06 | Text/binary findings, merge-base bootstrap, shrink-only exceptions, and ledger limits fail in planted cases | shell controls | `bash scripts/ci/tracked-privacy-guard.test.sh` | Yes | ✅ green |
| 267-02-02 | 02 | 1 | — | T-267-04/05/06 | Current tracked tree passes only with its reproducible merge-base baseline | integration | `perl scripts/ci/tracked-privacy-guard.pl --root . --base origin/main --baseline test/fixtures/ci/tracked-privacy-exceptions.tsv` | Yes | ✅ green |
| 267-03-01 | 03 | 1 | — | T-267-07/08/09 | Desktop setup creates one authenticated state without changing the eval matrix | discovery | Playwright `--list --project=admin-eval-setup --project=admin-eval` | Yes | ✅ green |
| 267-03-02 | 03 | 1 | — | T-267-07/08/09 | Mobile/dark use distinct setup state and all 192 cases remain discoverable with zero retries | discovery | Playwright `--list` for all three setup and eval projects | Yes | ✅ green |
| 267-04-01 | 04 | 2 | — | T-267-10 | Workflow runs syntax, self-test, and merge-base privacy scan before long ratchets without changing lane ownership | unit/contract | `MIX_ENV=test mix test test/sigra/planning/phase_267_ci_integrity_contract_test.exs` | Yes | ✅ green |
| 267-04-02 | 04 | 2 | — | T-267-11/12 | Ordered local, browser, and full-suite evidence retains all assertions, zero retries, and one setup per project | integration/e2e | Full Playwright admin-eval harness and `SIGRA_CI_REQUIRED=1 MIX_ENV=test mix ci` | Yes | ✅ green |
| 267-04-03 | 04 | 2 | — | T-267-11 | Hosted CI matches the locally tested PR SHA; no merge or release action occurs | hosted CI/receipt | `jq -e '.tested_source_sha as $sha | $sha == .pr.head_sha and $sha == .ci.head_sha and .ci.conclusion == "success" and .merged == false and .auto_merge == false and .released == false and .tagged == false and .published == false and .repository_settings_changed == false' .planning/phases/267-ci-integrity-and-iteration-efficiency/267-DELIVERY.json` | Yes | ✅ green |

## Wave 0 Requirements

Existing ExUnit, shell/Perl, and Playwright infrastructure covers all phase tasks; no Wave 0 setup was required.

## Manual-Only Verifications

All Phase 267 success criteria have automated verification. The PR remains open and unmerged by the explicit delivery boundary.

## Validation Sign-Off

- [x] All tasks have automated verification
- [x] Sampling continuity: every task has a focused check or exact-head evidence
- [x] Existing infrastructure covers all phase requirements
- [x] No watch-mode flags
- [x] Feedback latency is bounded by the recorded fast preflights
- [x] `nyquist_compliant: true` set in frontmatter

**Approval:** automated evidence complete 2026-11-20

## Phase 267 Plan 04 Validation Evidence

Source tested: `fd809fffe464ad21831e6b100b4ccaad74335a36` (`codex/phase-264-pr-reconcile`), pushed to PR #384 as `codex/phase-263-autonomous-pr`.

## Ordered local gates

| Order | Gate | Result | Evidence |
|---|---|---|---|
| 1 | `git diff --check origin/main`; format checks for the Phase 232 and Phase 267 contracts; Perl syntax; shell syntax; privacy guard self-test; baseline scan against `origin/main` | Pass | All checks passed after the Phase 232 contract was narrowed to the three `admin-design-*` state files. |
| 2 | `MIX_ENV=test mix test test/sigra/ci/phx_new_archive_test.exs test/sigra/planning/phase_232_playwright_economics_test.exs test/sigra/planning/phase_267_ci_integrity_contract_test.exs` | Pass | 19 tests, 0 failures. The archive policy and workflow contract were covered before the full alias. |
| 3 | Required-mode archive tests | Pass | 3 tests, 0 failures, 105.8 seconds including dependency startup. The pinned `phx_new` archive was available; `HEX_HOME` was isolated under `/private/tmp`. |
| 4 | Playwright discovery from `test/example/priv/playwright` using its local CLI | Pass | 195 discovered cases: 3 setup registrations plus 192 unchanged eval cases. A local binary avoids npm cache access. |
| 5 | Booted representative browser smoke | Pass | Setup plus one authenticated eval case passed: 2 tests in 5.2 seconds. App readiness returned HTTP 200 on port 4011. |
| 6 | Full three-project admin-eval harness | Pass | 195 tests passed in 5.1 minutes; 0 retries. Each project registered once: account counts changed desktop/mobile/dark from `1/0/0` to `2/1/1`. Coverage remained 64 cases per project. |
| 7 | Derived artifact guards after the full harness | Pass | Stale-render guard: 171 bundles; evidence-anchor guard: 171 bundles and 4,600 findings; fix-queue lint: 135 entries; quality monotonicity: pass; award guard: 32 cells; settled-findings lint: pass. Used Bash 5.2 to match Ubuntu CI; macOS system Bash 3.2 lacks `mapfile`. Generated render/fix-queue ledger changes were restored after validation and were not staged. |
| 8 | `MIX_ENV=test mix ci`, with `SIGRA_CI_REQUIRED=1` and isolated test DB/Hex state | Pass | Main suite: 33 doctests, 3 properties, 3,584 tests, 0 failures, 12 skipped and 28 excluded. Dependency-off threadline guard: 69 tests, 0 failures. Required archive discovery and the dep-off restoration/compile leg completed. Main ExUnit took 8.4 seconds; threadline guard took 3.8 seconds. Total shell wall time was not separately instrumented. |

### Cause-based correction

The first full local alias exposed a stale Phase 232 contract: it counted all six storage-state paths after eval gained three project states. The assertion now counts only the three admin-design paths. Two Phase 235 tests also failed because the managed shell denied nested `sandbox-exec`; the exact failed tests passed when run with the sandbox restriction lifted. After the contract correction, the updated cheap preflight passed and the full alias passed. No production behavior changed.

The full eval harness initially refreshed tracked render and fix-queue ledgers as a side effect. Those files were generated from this run, checked by all derivative guards, then restored to their committed versions; the scoped evidence is recorded here rather than retaining unrelated generated churn.

## Act decision

`act` was not run. The local alias and browser harness cover project-level tests, while the actual GitHub run exercises the exact workflow expressions, merge-base wiring, and hosted runner/service routing. A local simulation would duplicate existing checks and provide weaker evidence for hosted routing.

## Hosted CI

Required PR run `44829535493` passed on the same source SHA, attempt 1, with no retry. It ran from 22:30:41Z to 22:38:11Z: 450 seconds wall time. Summing the completed job durations from the watcher gives 2,423 runner-seconds (40m23s). Baseline green run `44747019875` took 459 seconds wall time and 2,420 runner-seconds. This run was 9 seconds faster wall-clock, with 3 additional runner-seconds; the difference is within noise, so no hosted CI savings claim is made.

Relevant job durations: fast checks 69s; library tests shard 97s; dependency-off library tests 53s; Example unit 63s; Example HTTP 50s; generated-admin Playwright 243s; install golden/idempotency 298s; fresh install smoke 152s; demo showcase 110s; design gallery 373s; non-admin smoke 264s; admin checkpoints 206s; admin behavior 413s. All required jobs passed. The standalone published-source `Upgrade smoke` and full admin-eval render job were skipped for the pull-request event by their existing conditions; the archive upgrade tests ran in the required Library tests `mix ci` shard, and the complete admin-eval matrix passed locally. The run also includes the existing baseline/ledger and Playwright coverage.

No retry or failed-job log retrieval was needed. `ci-gate` passed in 9 seconds. The fast-check privacy syntax, self-test, and tracked-tree scan all passed on Ubuntu. Other action lanes marked as skipped were their existing non-PR/manual-only jobs.

The local full alias history is retained for accuracy: the first completed run failed on one now-corrected stale Phase 232 assertion and two Phase 235 child-sandbox invocations denied by the managed macOS sandbox. The contract was corrected, the exact failed tests passed under the appropriate host permission, and the updated preflight passed 19/19. One subsequent full alias launch was interrupted immediately to honor the requested updated preflight order; it is not counted as a completed test attempt. The final full local alias then passed. No hosted retry was used.

PR #384 remains open and unmerged. No auto-merge, release, tag, publication, or repository-setting change was performed.

## Validation Audit 2026-11-20

| Metric | Count |
|---|---|
| Gaps found | 0 |
| Resolved | 0 |
| Escalated | 0 |
