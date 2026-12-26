---
phase: 260-deterministic-output-before-catalog-and-png-park
verified: 2026-11-18T20:20:19Z
status: passed
score: 5/5 roadmap truths verified
covered_files:
  - ".planning/phases/260-deterministic-output-before-catalog-and-png-park/260-01-PLAN.md"
  - ".planning/phases/260-deterministic-output-before-catalog-and-png-park/260-01-SUMMARY.md"
  - ".planning/phases/260-deterministic-output-before-catalog-and-png-park/260-02-PLAN.md"
  - ".planning/phases/260-deterministic-output-before-catalog-and-png-park/260-02-SUMMARY.md"
  - ".planning/phases/260-deterministic-output-before-catalog-and-png-park/260-03-PLAN.md"
  - ".planning/phases/260-deterministic-output-before-catalog-and-png-park/260-03-SUMMARY.md"
  - ".planning/phases/260-deterministic-output-before-catalog-and-png-park/260-04-PLAN.md"
  - ".planning/phases/260-deterministic-output-before-catalog-and-png-park/260-04-SUMMARY.md"
  - ".planning/phases/260-deterministic-output-before-catalog-and-png-park/260-05-PLAN.md"
  - ".planning/phases/260-deterministic-output-before-catalog-and-png-park/260-05-SUMMARY.md"
  - ".planning/phases/260-deterministic-output-before-catalog-and-png-park/260-06-PLAN.md"
  - ".planning/phases/260-deterministic-output-before-catalog-and-png-park/260-06-SUMMARY.md"
  - ".planning/phases/260-deterministic-output-before-catalog-and-png-park/260-07-PLAN.md"
  - ".planning/phases/260-deterministic-output-before-catalog-and-png-park/260-07-SUMMARY.md"
  - ".planning/phases/260-deterministic-output-before-catalog-and-png-park/260-08-PLAN.md"
  - ".planning/phases/260-deterministic-output-before-catalog-and-png-park/260-08-SUMMARY.md"
  - ".planning/phases/260-deterministic-output-before-catalog-and-png-park/260-09-PLAN.md"
  - ".planning/phases/260-deterministic-output-before-catalog-and-png-park/260-09-SUMMARY.md"
  - ".planning/phases/260-deterministic-output-before-catalog-and-png-park/260-10-PLAN.md"
  - ".planning/phases/260-deterministic-output-before-catalog-and-png-park/260-10-SUMMARY.md"
  - ".planning/phases/260-deterministic-output-before-catalog-and-png-park/260-11-PLAN.md"
  - ".planning/phases/260-deterministic-output-before-catalog-and-png-park/260-11-SUMMARY.md"
  - "test/example/priv/playwright/tests/admin-generated.spec.ts"
covered_digest: "v4:sha256:564fa8e467044283c9407b0f9136afa2cba59e97f179cf3ad92b832dbe3994c4"
behavior_unverified: 0
overrides_applied: 0
decision_coverage:
  honored: null
  total: null
  not_honored: []
re_verification:
  previous_status: passed
  previous_score: 5/5
  gaps_closed:
    - "Current source still satisfies the five roadmap truths after the Phase 261–263 follow-up changes."
    - "The Phase 07 shrink-only class baseline is superseded by the live all-emitted-classes selector test added in Phase 261."
    - "The committed catalog manifest was rechecked: 62 entries, no missing or extra files, and all SHA-256 values match."
  gaps_remaining: []
  regressions: []
gaps: []
human_verification: []
advisory: []
---

# Phase 260: Deterministic Output, Before Catalog and PNG Park — Verification Report

**Phase Goal:** Generated output is byte-stable and verifiably in sync with its sources, the latent CSS defects are repaired, the "before" state of every in-scope screen is captured while output is still byte-identical to main, and the PNG-compare lanes are parked so later visual changes can merge.
**Verified:** 2026-11-19 against current implementation, with supporting evidence from successful PR #384 CI run [44446861522](https://github.com/szTheory/sigra/actions/runs/44446861522) at `4a44593b1d7779e73262dbf0189ad73204a0a28c`.
**Status:** passed (5/5 roadmap truths verified)
**Re-verification:** Yes — previous report was `passed` with `gaps: []`.

## Re-verification Method

I carried forward the five ROADMAP success criteria and checked the current source rather than relying on the 11 plan summaries. The implementation change since the prior verification is the readiness-ordering correction in `admin-generated.spec.ts`: after navigating to `/admin`, the spec now waits for the LiveView connection before checking the shell and theme rules. PR #384 CI completed successfully on the corresponding head, including the test-owning library shard, install golden/idempotency contract, generated-admin browser smoke, example unit smoke, and example Playwright shards. I did not count the thin `Library tests` aggregator, the CI regression-gate no-op, or the CI `ci-gate` result as test execution.

PR #384 run 44373749503 uploaded `brand-before-html-catalog` (123,005 bytes; seven-day retention). This pass did not download that transient artifact. I rehashed the committed catalog locally and verified its manifest exactly; the previous report also records a successful download/hash check from run 44336228060. The latest PR run's admin-checkpoint, design-gallery, and demo-showcase jobs passed, but their PNG pixel comparisons are intentionally skipped on pull requests; no pixel-comparison result is claimed here.

## Goal Achievement

### Observable Truths

| # | Truth | Status | Evidence |
|---|-------|--------|----------|
| 1 | A maintainer can read the committed normalized before catalog, captured at the pinned SHA on seeded `.test` personas, with its manifest and copy inventory; no PNG baselines were added, and the complete catalog is published as a CI artifact. | ✓ VERIFIED | `test/fixtures/brand/before/` has 62 data files, 44 HTML and 18 text, with no PNG/CSS. An independent Node check compared every local file to the manifest: 0 missing, 0 extra, 0 hash mismatches; manifest pins `origin_main_sha` `4cf5829eaa96973c064b9b32a215439ae200cf42`. Run 44373749503 created the named CI artifact; it was not downloaded again in this pass. |
| 2 | Two installs are byte-identical; the golden check is clean under pinned `phx_new 1.8.8`; copied assets have template/example/golden parity tests. | ✓ VERIFIED | Current source has `phx_new 1.8.8` in the CI setup, `ci.install_golden` is in `mix ci`, and the successful current run includes the install golden/idempotency contract job. `asset_parity_test.exs` covers the template asset set; direct `cmp` found the admin CSS equal across template/example/golden and auth CSS equal across template/example/golden. |
| 3 | The generated host uses shipped CSS alone for the brand mark and explicit Light/Dark rules; duplicated rules are absent from example `app.css`; the CSS version stamp and both CI guards are present. | ✓ VERIFIED | Current template begins with `/* sigra-admin-css: 2 */`; template/example/golden admin and auth CSS copies are byte-identical. The example `app.css` contains no brand-mark/theme duplicate selectors. `mix.exs` wires both conformance scripts into `mix ci`, and the successful current library shard executes `MIX_ENV=test mix ci`. The generated-admin Playwright smoke passed in current CI. Its `/admin` check now waits for LiveView readiness before shell and theme assertions. |
| 4 | PNG comparisons are parked from PR/push while behavior, axe, generated-host and install checks stay active; the canary remains guarded; park PR was merged with owner approval before Phase 261. | ✓ VERIFIED | `.github/workflows/ci.yml` sets `SIGRA_PNG_COMPARE_SKIP` on exactly the three target steps; the spec files gate only the screenshot compare, with behavior/axe code retained. The current PR run's checkpoint, gallery, and demo shards passed (PNG comparisons skipped by design). The fast-check workflow still calls `snapshot-canary-guard.sh`; ADR 005 and `260-04-GATE-LEDGER.md` preserve the approved PR #381 merge and approval record. This does not claim screenshot pixel comparisons ran. |
| 5 | Phase 260 did not change protected token values, logos, copy, component markup, or Profile keys; its CSS ratchet, privacy/process limits, one-rebless cap, and fresh-host check hold. | ✓ VERIFIED | The phase-range source diff and freeze/privacy evidence from the prior verification remain unchanged. Later Phase 261–263 work changed CSS after Phase 260; those later edits do not alter the historical phase diff. Current CI's generated-admin and install jobs pass on the same source as this worktree. |

**Score:** 5/5 roadmap truths verified (0 present, behavior-unverified).

### Changed-Surface Regressions

| Surface | Current evidence | Result |
|---|---|---|
| Shipped admin CSS after later theme adjustments | Template, example, and golden copies match; current CSS stamp is version 2; current CI library and generated-admin jobs pass. | No regression found. |
| Full catalog artifact | Workflow upload follows `MIX_ENV=test mix ci`, is pinned, errors when absent, and has seven-day retention. Current run produced the named artifact; local manifest/file hashes match. | Requirement remains satisfied; current transient artifact was not downloaded again. |
| Removed `css-undefined-classes.txt` plan artifact | Plan 07's shrink-only baseline file is absent. Phase 261 replaced it with `CssUndefinedClassesTest`, which checks every class emitted by library/installer markup has a shipped selector and includes a planted missing-class failure assertion. | Superseded; no gap. |
| Generated-host theme assertion ordering (formerly W2) | `admin-generated.spec.ts` calls `waitForLiveViewReady(page)` immediately after `page.goto("/admin")`, before shell and theme assertions. PR #384's generated-admin browser smoke passed on the corresponding head. | Ordering issue fixed; no current warning. |
| CSS conformance review warnings (W5) | The previously reproduced matcher edge cases and active switch-segment focus-ring concern remain recorded in `260-REVIEW-DISPOSITION.md`; no new failing test or reproducible regression surfaced in this re-verification. | Existing non-blocking warning, no new blocker. |

### Required Artifacts

| Artifact | Expected | Status | Details |
|---|---|---|---|
| `test/fixtures/brand/before/` + `MANIFEST.json` | Immutable normalized catalog | ✓ VERIFIED | 62/62 files and hashes match locally; run 44373749503 uploaded the named artifact. |
| `test/support/brand/catalog.ex` + `catalog_test.exs` | Opt-in writer, normalization, manifest and privacy checks | ✓ VERIFIED | Source routes opt-in through `RegenGuard.requested?/3`; CI library shard passed. |
| Tier-2 and generated-host catalog producers | Real page/email output | ✓ VERIFIED | Example test writes rendered page HTML; generated-host smoke writes real HTTP page/email output to raw lane paths consumed by catalog build. |
| `scripts/brand/catalog-diff.sh` + contract test | Before/after text report | ✓ VERIFIED | Script and planted-change contract test are present; test-owning CI shard passed. |
| Installer assets and parity tests | Template/example/golden parity | ✓ VERIFIED | Three-way `cmp` passed for both shipped stylesheets; asset parity test is in CI. |
| `scripts/ci/admin-css-conformance.sh`, token guard and `mix.exs` | Guards wired into CI | ✓ VERIFIED | Both scripts are in `mix ci`; the current library test shard runs that alias. |
| `.github/workflows/ci.yml` and PNG-park specs | Three-step comparison gate and preserved behavior checks | ✓ VERIFIED | Current source shows three switch entries; current PR browser shards pass with pixel compares intentionally parked. |
| `test/fixtures/brand/css-undefined-classes.txt` | Original Phase 07 shrink-only list | ⚠️ SUPERSEDED | Removed after Phase 261 added complete live selector coverage with a planted failure control. |

**Artifact helper result:** 22/23 declared plan artifacts pass the machine check. The single absent artifact is the superseded CSS-gap baseline above. `verify.key-links` reports false negatives for several semantic/non-file targets and the replaced baseline; manual source inspection confirms the current wiring below.

### Key Link Verification

| From | To | Via | Status | Details |
|---|---|---|---|---|
| Catalog writer | `RegenGuard` | `write!/2` checks `requested?/3` before writing | ✓ WIRED | `test/support/brand/catalog.ex` checks the guard before `write_after!/2` or `write_before!/2`. |
| Example catalog tests | Raw tier-2 page lane | rendered page HTML written under the requested raw directory | ✓ WIRED | `ExampleWeb.CatalogTest` writes the rendered HTML file; the root catalog builder normalizes the lane. |
| Generated-host catalog smoke | Raw generated page/email lanes | real generated-host HTTP responses written under `generated-host/{pages,emails}` | ✓ WIRED | `admin-acceptance-smoke.sh --test catalog` has a dedicated producer branch; `Catalog.build/1` reads these lanes. |
| CI shard environment | Three Playwright specs | `SIGRA_PNG_COMPARE_SKIP` controls screenshot compares | ✓ WIRED | Three workflow steps define the environment; admin-checkpoints, admin-design and demo-showcase specs consume it. |
| `mix ci` | CSS conformance and token completeness scripts | explicit `cmd bash` alias entries | ✓ WIRED | `mix.exs` entries precede test steps; current library shard runs `MIX_ENV=test mix ci`. |
| CSS coverage test | Emitted markup → shipped stylesheet selectors | `CssGap.used_classes/0` vs `defined_classes/0` | ✓ WIRED | Test asserts full coverage and that a planted missing class fails; this replaces the old file baseline. |

### Data-Flow Trace (Level 4)

| Artifact | Data | Source | Produces real data | Status |
|---|---|---|---|---|
| Tier-1 catalog | Rendered HTML | Pure render of library admin LiveViews with explicit assigns | Yes | ✓ FLOWING |
| Tier-2 catalog | Rendered admin pages | Example router and seeded `.test` personas | Yes | ✓ FLOWING |
| Generated-host catalog | Auth pages and email bodies | Fresh generated host and real HTTP/email builders | Yes | ✓ FLOWING |

### Behavioral Spot-Checks / CI Evidence

| Behavior | Command/evidence | Result | Status |
|---|---|---|---|
| Catalog manifest integrity | Read-only local Node SHA-256 and file-set check | 62 expected/actual; 0 missing, extra or hash mismatches | ✓ PASS |
| Installer stylesheet parity | `cmp` template/example/golden admin CSS and auth CSS | All comparisons byte-identical | ✓ PASS |
| Library guard + tests | PR #384 run 44446861522, `Library tests shard` (`MIX_ENV=test mix ci`) | Successful | ✓ PASS |
| Install golden/idempotency | Same run, `Install golden + idempotency contract (subprocess harness)` | Successful | ✓ PASS |
| Generated-host admin behavior | Same run, `Generated admin Playwright smoke` | Successful after readiness-ordering fix | ✓ PASS |
| Example behavior/UI tests | Same run, example unit smoke and Playwright shards | Successful; target shards pass | ✓ PASS |
| PNG pixel comparisons | Pull-request run behavior | Intentionally skipped by park switch | ? NOT RUN |

The current run's successful aggregate `Library tests`, `ci-gate`, and GSD regression-gate no-op are not counted as tests. No local broad suite was run.

### Probe Execution

SKIPPED: no conventional `scripts/*/tests/probe-*.sh` exists and no Phase 260 plan or summary declares a probe.

### Requirements Coverage

| Requirement | Source plans | Status | Evidence |
|---|---|---|---|
| BGEN-01 | 06, 11 | ✓ SATISFIED | CSS asset parity table plus passing install contract job. |
| BGEN-02 | 06, 11 | ✓ SATISFIED | `phx_new 1.8.8` setup and successful install golden/idempotency job. |
| BGEN-03 | 02, 03, 05, 11 | ✓ SATISFIED | Manifest-pinned catalog and local hash/file-set verification. |
| BGEN-04 | 07, 09, 11 | ✓ SATISFIED | Shipped CSS, live selector coverage and current generated-admin smoke. |
| BGEN-05 | 07, 10, 11 | ✓ SATISFIED | Both guards wired in `mix ci`; library test shard passed. |
| BGEN-06 | 01, 04, 11 | ✓ SATISFIED | Park switch, preserved behavior jobs, canary guard and recorded owner approval. |
| BGEN-07 | 08, 11 | ✓ SATISFIED | Diff script and planted-change contract test. |
| BGEN-08 | 08, 11 | ✓ SATISFIED | Live catalog cards and pure-render tests; example tests passed in CI. |

REQUIREMENTS.md maps exactly BGEN-01 through BGEN-08 to Phase 260; there are no orphaned requirements. Decision coverage was not evaluated because Phase 260 has no CONTEXT.md: `No CONTEXT.md - nothing to check.`

### Test Quality Audit

| Test files | Linked requirements | Disabled tests | Assessment |
|---|---|---|---|
| Catalog, asset parity, CSS coverage, install, gallery, and Phase 260 contract tests | BGEN-01–08 | None found; `test.skip` text appears only inside the contract test that asserts the intentional Playwright skip call | No disabled requirement test found. Current test-owning CI jobs passed. |

The committed catalog is an immutable baseline protected by its manifest check and refuse-to-overwrite path; it is not generated from the system under test during assertions. No circular expected-value generation was found in the linked tests.

### Anti-Patterns Found

| File | Pattern | Severity | Impact |
|---|---|---|---|
| Current scoped implementation files | Unreferenced `TBD`/`FIXME`/`XXX` | None found | No debt-marker blocker. |
| `admin-css-conformance.sh`, shipped CSS | Previously documented matcher/focus-ring review concerns (W5) | Warning | Known concerns; no new deterministic failure or regression identified. |

### Decision Coverage

No CONTEXT.md exists for this phase; the decision-coverage check was skipped cleanly.

### Advisory (New Scope, Unevidenced)

None. The earlier W2 readiness-ordering warning is resolved by the awaited LiveView-ready check. W5 remains a previously recorded advisory warning, with no new deterministic failure or regression identified.

### Human Verification Required

None. Current generated-host browser checks cover the relevant rendered behavior; pixel-comparison checks were intentionally not run on the PR path and are not claimed as passing evidence.

## Gaps Summary

No goal gap remains. Plan 07's missing shrink-only baseline is explicitly superseded by the stronger live selector-coverage test. The current PR CI run passed on the corresponding implementation head. Evidence limits are recorded: the current transient catalog artifact was not re-downloaded in this pass, PNG pixel comparisons were parked by design, and the GSD regression-gate no-op was not treated as test evidence.

---

_Verified: 2026-11-18T20:20:19Z_
_Verifier: the agent (gsd-verifier)_
