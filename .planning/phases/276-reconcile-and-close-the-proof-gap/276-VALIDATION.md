---
phase: "276"
slug: "reconcile-and-close-the-proof-gap"
# status lifecycle: draft (seeded by plan-phase) → validated (set by validate-phase §6)
# audit-milestone §5.5 distinguishes NOT-VALIDATED (draft) from PARTIAL (validated + nyquist_compliant: false) (#2117)
status: validated
nyquist_compliant: true
wave_0_complete: false
created: "2026-12-21"
---

# Phase 276 — Validation Strategy

> Per-phase validation contract for feedback sampling during execution.

---

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | ExUnit (Elixir 1.19.5 / OTP 28.5) + Playwright 1.59.1 for the generated-host browser lane |
| **Config file** | `mix.exs`; `test/example/priv/playwright/playwright.config.ts` |
| **Quick run command** | `mix test test/sigra/install/generated_token_journeys_ci_contract_test.exs` |
| **Full suite command** | `MIX_ENV=test mix ci` |
| **Estimated runtime** | quick ~5 s; full ~8-12 min locally |

---

## Sampling Rate

- **After every task commit:** Run the quick run command (the extended CI contract test)
- **After every plan wave:** Run `MIX_ENV=test mix ci`
- **Before `/gsd-verify-work`:** `gsd_run query audit-open --json` clear, and the two named privacy files report zero matches for the guard's home-path rule via the file-scoped counter, with the two-sided positive control green. The privacy guard lane itself is **expected-red** on this branch — **169** unreviewed findings measured after execution (down from 251 at plan revision, as plan 01 deleted 76 inside the `.1` trees and sanitized 6 more), and the baseline ratchet (`scripts/ci/tracked-privacy-guard.pl:201-205`) forbids an in-PR exception — so the lane is recorded with that measured count rather than asserted green.
- **Max feedback latency:** 60 seconds

---

## Per-Task Verification Map

| Task ID | Plan | Wave | Requirement | Threat Ref | Secure Behavior | Test Type | Automated Command | File Exists | Status |
|---------|------|------|-------------|------------|-----------------|-----------|-------------------|-------------|--------|
| 276-01-01 | 01 | 1 | PROOF-08 | — | Archived duplicate dirs removed without losing the two 261-only findings | source | `test -z "$(find .planning/milestones/v1.51-phases -maxdepth 1 -type d -name '*.1')"` | ✅ | ✅ green |
| 276-01-02 | 01 | 1 | PROOF-08 | — | Audit reports zero phantom open items | command | `gsd_run query audit-open --json` | ✅ | ✅ green |
| 276-01-03 | 01 | 1 | PROOF-08 | — | The two named planning files no longer match the guard's home-path rule, proven two-sided; the lane's expected-red state is recorded with its measured count (not asserted green) | command | the file-scoped match counter from plan 01 task 3 (first `<automated>`), then its two-sided positive control (second `<automated>`); the guard itself is expected-red and is not a phase gate | ✅ | ✅ green |
| 276-02-01 | 02 | 1 | PROOF-07 | — | ci.yml still runs the auth smoke on `pull_request` targeting `main` | unit | `mix test test/sigra/install/generated_token_journeys_ci_contract_test.exs` | ✅ | ✅ green |
| 276-03-01 | 03 | 2 | PROOF-06 | — | Scoped ref published against a named base | command | `git ls-remote --heads origin milestone/v1.54-reconcile-and-proof` | ✅ | ✅ green |
| 276-03-02 | 03 | 2 | PROOF-06 | — | Draft PR open against `main` | command | `gh pr list --head milestone/v1.54-reconcile-and-proof --state open --json isDraft,baseRefName` | ✅ | ✅ green |
| 276-03-03 | 03 | 2 | PROOF-07 | — | Auth smoke step passed on a real hosted run | command | `gh run view <run_id> --json jobs` | ✅ | ✅ green |

*Status: ⬜ pending · ✅ green · ❌ red · ⚠️ flaky*

---

## Wave 0 Requirements

Existing infrastructure covers all phase requirements — this phase adds no test framework and no new test harness. The only new test content is an extension of `test/sigra/install/generated_token_journeys_ci_contract_test.exs`.

---

## Manual-Only Verifications

| Behavior | Requirement | Why Manual | Test Instructions |
|----------|-------------|------------|-------------------|
| The hosted run is a real run on the pull-request ref | PROOF-07 | The run only exists after the push, and its job graph cannot be produced offline | After `gh pr create --draft`, poll `gh run list --branch milestone/v1.54-reconcile-and-proof --workflow=ci.yml`; then `gh run view <id> --json jobs` and confirm the step `Run generated public auth smoke` concluded `success` |

---

## Validation Sign-Off

- [ ] All tasks have `<automated>` verify or Wave 0 dependencies
- [ ] Sampling continuity: no 3 consecutive tasks without automated verify
- [ ] Wave 0 covers all MISSING references
- [ ] No watch-mode flags
- [ ] Feedback latency < 60s
- [ ] `nyquist_compliant: true` set in frontmatter

**Approval:** pending

## Validation Audit 2026-12-22

| Metric | Count |
|---|---|
| Gaps found | 0 |
| Resolved | 0 |
| Escalated | 0 |
