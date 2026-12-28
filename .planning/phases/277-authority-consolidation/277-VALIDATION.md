---
phase: "277"
slug: "authority-consolidation"
# status lifecycle: draft (seeded by plan-phase) → validated (set by validate-phase §6)
# audit-milestone §5.5 distinguishes NOT-VALIDATED (draft) from PARTIAL (validated + nyquist_compliant: false) (#2117)
status: validated
nyquist_compliant: true
wave_0_complete: true
created: "2026-12-22"
---

# Phase 277 — Validation Strategy

> Per-phase validation contract for feedback sampling during execution.

---

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | ExUnit (Elixir 1.19.5 / OTP 28.5); the catalog lives in `test/example`, whose suite is `MIX_ENV=test mix test` from that directory |
| **Config file** | `mix.exs`; `test/example/mix.exs` |
| **Quick run command** | `MIX_ENV=test mix test test/sigra/brand/vocabulary_docs_test.exs test/sigra/admin/glossary_test.exs` |
| **Full suite command** | `MIX_ENV=test mix ci` (root) and `MIX_ENV=test mix test` (from `test/example`) |
| **Estimated runtime** | quick ~5 s; full ~8-12 min |

---

## Sampling Rate

- **After every task commit:** Run the quick run command for the plan's own test file.
- **After every plan wave:** `MIX_ENV=test mix test` from `test/example` (the catalog suite — measured 278 tests / 0 failures / 198 excluded at plan time).
- **Before `/gsd-verify-work`:** `MIX_ENV=test mix ci` green at root, the example suite green, and `277-RESEARCH.md`'s named pre-existing reds (`golden_diff_test.exs` 2 failures, the `:generated` copy scope) recorded with their causes rather than silently tolerated.
- **Max feedback latency:** 60 seconds.

---

## Per-Task Verification Map

| Task ID | Plan | Wave | Requirement | Threat Ref | Secure Behavior | Test Type | Automated Command | File Exists | Status |
|---------|------|------|-------------|------------|-----------------|-----------|-------------------|-------------|--------|
| 277-01-01 | 01 | 1 | FLOW-01 | T-277-01 | The rubric's seven `flow` blocks parse at compile time; a malformed block raises rather than yielding an empty step list | unit | `cd test/example && MIX_ENV=test mix test` | ✅ | ✅ green |
| 277-01-02 | 01 | 1 | FLOW-01, FLOW-03 | T-277-01 | The catalog renders its steps from the parsed rubric, not from restated prose; `doc/0` is a pointer | unit | `cd test/example && MIX_ENV=test mix test` | ✅ | ✅ green |
| 277-01-03 | 01 | 1 | FLOW-02 | T-277-01 | The planning note points at the rubric and restates no flow step title | unit | `cd test/example && MIX_ENV=test mix test test/storybook_flows_contract_test.exs` | ✅ | ✅ green |
| 277-02-01 | 02 | 1 | LANG-02 | T-277-06 | Every glossary anchor resolves to a file and an in-range line | unit | `MIX_ENV=test mix test test/sigra/brand/vocabulary_docs_test.exs` | ✅ | ✅ green |
| 277-02-02 | 02 | 1 | LANG-02 | T-277-06 | The anchored line holds the row's registered term, so a drifted line number fails | unit | `MIX_ENV=test mix test test/sigra/brand/vocabulary_docs_test.exs` | ✅ | ✅ green |
| 277-02-03 | 02 | 1 | LANG-02 | T-277-06 | The nine stale references are repaired and the short-form ban holds document-wide | unit | `MIX_ENV=test mix test test/sigra/brand/vocabulary_docs_test.exs` | ✅ | ✅ green |
| 277-03-01 | 03 | 2 | LANG-04 | T-277-10 | No shipped admin surface uses a glossary-banned term | unit | `MIX_ENV=test mix test test/sigra/admin/glossary_test.exs` | ✅ | ✅ green |
| 277-03-02 | 03 | 2 | LANG-04 | T-277-10 | The banned-term guard is `CopyScan`-based, so HEEx expressions cannot produce false positives | unit | `MIX_ENV=test mix test test/sigra/admin/glossary_test.exs` | ✅ | ✅ green |
| 277-03-03 | 03 | 2 | LANG-04 | T-277-10 | The copy baseline is shrink-only and re-pointed rather than widened | unit | `MIX_ENV=test mix test test/sigra/brand/copy_contract_test.exs` | ✅ | ✅ green |
| 277-04-01 | 04 | 3 | LANG-01 | T-277-14 | Every covered domain noun resolves to a glossary entry | unit | `MIX_ENV=test mix test test/sigra/admin/glossary_coverage_test.exs` | ✅ | ✅ green |
| 277-04-02 | 04 | 3 | LANG-01, LANG-03 | T-277-14 | The two detection terms exist and are distinct; the sixteen new rows are present | unit | `MIX_ENV=test mix test test/sigra/admin/glossary_coverage_test.exs` | ✅ | ✅ green |
| 277-04-03 | 04 | 3 | LANG-01, LANG-02, LANG-03, LANG-04 | T-277-14 | The phase gate passes over the whole documentation + copy suite, allowing only the recorded pre-existing reds | unit | `MIX_ENV=test mix test test/sigra/brand/vocabulary_docs_test.exs test/sigra/admin/glossary_test.exs test/sigra/admin/glossary_coverage_test.exs` | ✅ | ✅ green |

| 277-05-01 | 05 | 4 | FLOW-01 | T-277-19 | Compilation rejects a malformed second flow | unit | `cd test/example && MIX_ENV=test mix test test/storybook_flows_contract_test.exs` | ✅ | ✅ green |
| 277-05-02 | 05 | 4 | FLOW-03 | T-277-20 | Nested examples fail and ordinary fences preserve the catalog | unit | `cd test/example && MIX_ENV=test mix test test/storybook_flows_contract_test.exs` | ✅ | ✅ green |

*Status: ⬜ pending · ✅ green · ❌ red · ⚠️ flaky*

---

## Wave 0 Requirements

- [ ] `test/sigra/admin/glossary_coverage_test.exs` — created by plan 04 task 1; asserts the coverage rule over the `CopyScan`-derived noun set and the presence/distinctness of `suspicious sign-in` and `sign-in report`.
- [ ] `test/example/test/` flow tests — created by plan 01; assert the parsed flow set, the malformed-block raise, and step-instruction equality.

Existing infrastructure covers the rest: `vocabulary_docs_test.exs` and `glossary_test.exs` already exist and are the enforcement mechanisms the glossary's `Enforcement` column names.

---

## Manual-Only Verifications

| Behavior | Requirement | Why Manual | Test Instructions |
|----------|-------------|------------|-------------------|
| None | — | — | All phase behaviours have automated verification. |

*`review.spec.ts` is scheduled by plan 01 rather than left manual: it hard-codes prose that FLOW-03 removes, and no CI workflow currently runs it, so leaving it unrun would let it rot silently.*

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
