---
phase: "260"
slug: deterministic-output-before-catalog-and-png-park
status: validated
nyquist_compliant: true
wave_0_complete: true
created: "2026-11-15"
---

# Phase 260 — Validation Strategy

> Per-phase validation contract for feedback sampling during execution. Derived from `260-RESEARCH.md` § Validation Architecture.

---

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | ExUnit (Elixir 1.19.5); `node --test` (prohibitions); Bash `.test.sh` twins; Playwright (generated-host behavior) |
| **Config file** | `mix.exs` (`aliases`, `test_load_filters`), `test/test_helper.exs`, `test/example/test/test_helper.exs` (`exclude: [:example_app]`), `test/example/priv/playwright/playwright.config.ts` |
| **Quick run command** | `source tmp/db.env && mix test test/sigra/brand test/sigra/install/asset_parity_test.exs test/sigra/install/features/admin_test.exs` |
| **Full suite command** | `source tmp/db.env && MIX_ENV=test mix ci && (cd test/example && MIX_ENV=test mix test --include example_app) && MIX_ENV=test mix sigra.fixture.rebless_golden --check` |
| **Estimated runtime** | quick ~30 s; full several minutes |

---

## Sampling Rate

- **After every task commit:** quick run command
- **After every plan wave:** full suite command
- **Before `/gsd-verify-work`:** full suite green + `scripts/ci/admin-acceptance-smoke.sh --test all` green + privacy grep (with planted control)
- **Max feedback latency:** ~30 s per task (no scaffolds)

---

## Per-Task Verification Map

Populated by the planner per task. Requirement-level map:

| Requirement | Behavior | Test Type | Automated Command | Result |
|-------------|----------|-----------|-------------------|-------------|
| BGEN-01 | Every copied asset byte-identical or documented divergence; planted mismatch reported | unit | `mix test test/sigra/install/asset_parity_test.exs` | Pass |
| BGEN-02 | Two fresh installs equal after normalization | integration | `mix test test/sigra/install/double_install_test.exs` | Pass |
| BGEN-02 | Golden fixture matches installer under pinned phx_new 1.8.8 | integration | `MIX_ENV=test mix sigra.fixture.rebless_golden --check` | Pass |
| BGEN-03 | Normalizer, manifest hashes, privacy scan, planted leak | unit | `mix test test/sigra/brand/catalog_test.exs` | Pass |
| BGEN-03 | Catalog pages render deterministically for seeded personas | integration | `cd test/example && mix test --include example_app test/example_web/catalog_test.exs` | Pass |
| BGEN-04 | Brand mark + explicit theme rules + version stamp in template/example/golden | unit | `mix test test/sigra/install/features/admin_test.exs` | Pass |
| BGEN-04 | Real generated host: lockup swaps, explicit theme applies | browser | `scripts/ci/admin-acceptance-smoke.sh --test all (CI)` | Pass |
| BGEN-05 | CSS guards pass on real file, fail on planted defects | script self-test | `bash scripts/ci/admin-css-conformance.test.sh && bash scripts/ci/admin-css-conformance.sh && bash scripts/ci/admin-token-completeness.sh` | Pass |
| BGEN-05 | Guards wired into `mix ci` | contract | `mix test test/sigra/planning/phase_260_ci_alias_contract_test.exs` | Pass |
| BGEN-06 | PR/push path never compares PNGs; dispatch + recapture do; canary unallowlisted | contract | `mix test test/sigra/planning/phase_260_png_park_contract_test.exs` | Pass |
| BGEN-06 | Enumeration guards still green | script/contract | `node --test scripts/ci/prohibitions/*.test.mjs && bash scripts/ci/ci-demotion-observer.test.sh` | Pass |
| BGEN-07 | Identical dirs report none; planted change/removal reported | script via ExUnit | `mix test test/sigra/brand/catalog_diff_test.exs` | Pass |
| BGEN-08 | Gallery sections render, stay out of board registries | render and browser | `cd test/example && mix test --include example_app test/example_web/live/admin_design_gallery_catalog_test.exs`; CI design-gallery shard | Pass |

Current and historical evidence for these results is listed below.

---

## Wave 0 Requirements

- [x] `test/sigra/install/asset_parity_test.exs`
- [x] `test/sigra/install/double_install_test.exs` (+ `ci.install_golden` alias entry)
- [x] `test/support/brand/catalog.ex`, `test/sigra/brand/catalog_test.exs`, `test/example/test/example_web/catalog_test.exs`
- [x] `test/fixtures/brand/before/` + `MANIFEST.json` + `.gitattributes -text` line
- [x] `test/sigra/planning/phase_260_png_park_contract_test.exs`
- [x] `scripts/brand/catalog-diff.sh` + `test/sigra/brand/catalog_diff_test.exs`
- [x] Playwright assertions in `admin-generated.spec.ts` (generated-host L1 proof)

**Positive controls required** (each guard must be seen to fire once): parity table (planted byte), conformance guard (planted hex), PNG-compare flag (flag on + perturbed expectation fails), privacy scan (planted home path), `ci.install_golden` listing (deliberately failing assertion once), catalog normalizer (planted csrf/uuid/relative time).

---

## Manual-Only Verifications

| Behavior | Requirement | Why Manual | Test Instructions |
|----------|-------------|------------|-------------------|
| Park PR merge approval | BGEN-06 | Owner decision #7: explicit approval to merge | Recorded as a plain-chat approval before merge |
| Wire-vs-retire of CSS guards | BGEN-05 | Owner decision #13 | Recorded approval at execution |

---

## Validation Sign-Off

- [x] All tasks have `<automated>` verify or Wave 0 dependencies
- [x] Sampling continuity: no 3 consecutive tasks without automated verify
- [x] Wave 0 covers all MISSING references
- [x] No watch-mode flags
- [x] Feedback latency < 60s
- [x] `nyquist_compliant: true` set in frontmatter

**Validation:** 2026-11-18. Approval records are in ADR 005, the Phase 260 gate ledger, and Plan 10’s summary.

## Current coverage evidence

- The current worktree passed 170 focused ExUnit tests for copied assets and generated admin CSS features, catalog integrity and reporting, and the PNG comparison gate. The separate CI alias contract passed all nine tests. Both CSS guards passed on the current stylesheet. The prohibition and demotion-observer self-tests passed all 112 cases. The Phase 260 verification report documents the guard mutation controls and their known limits.
- The current example app passed 23 catalog tests and 14 design-gallery render tests. The generated-host and design-gallery browser jobs also passed in [PR CI run 44352882050](https://github.com/szTheory/sigra/actions/runs/44352882050). The earlier isolated `--test chrome` invocations had timing-sensitive Dark assertions, documented as W2 in the verification report. The passing CI invocation uses `--test all`.
- The current PR run passed the library contributor gate, which calls the double-install test through `ci.install_golden`, and the separate golden/idempotency job, which runs the fixture drift check. The original catalog provenance and neutral before/after comparison are recorded in the Phase 260 summaries. The full catalog artifact from [run 44336228060](https://github.com/szTheory/sigra/actions/runs/44336228060) was previously downloaded and verified against all 62 manifest hashes.
- All eight Phase 260 requirements have existing automated verification. The park PR and the guard wiring decisions both have recorded owner approval. No new tests were needed.

## Validation Audit 2026-11-18

| Metric | Count |
|---|---|
| Gaps found | 0 |
| Resolved | 0 |
| Escalated | 0 |
