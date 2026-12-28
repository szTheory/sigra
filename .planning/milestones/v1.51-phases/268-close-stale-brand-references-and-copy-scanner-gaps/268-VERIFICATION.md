---
phase: 268-close-stale-brand-references-and-copy-scanner-gaps
verified: 2026-11-21T05:11:16Z
status: passed
score: 8/8 must-haves verified
covered_files:
  - .planning/phases/268-close-stale-brand-references-and-copy-scanner-gaps/268-01-PLAN.md
  - .planning/phases/268-close-stale-brand-references-and-copy-scanner-gaps/268-01-SUMMARY.md
  - .planning/phases/268-close-stale-brand-references-and-copy-scanner-gaps/268-02-PLAN.md
  - .planning/phases/268-close-stale-brand-references-and-copy-scanner-gaps/268-02-SUMMARY.md
  - .planning/todos/completed/2026-11-13-residual-brandbook-pointers.md
  - test/sigra/brand/claims_docs_test.exs
  - test/sigra/brand/copy_contract_test.exs
  - test/sigra/brand/copy_inventory_test.exs
  - test/support/brand/copy_scan.ex
covered_digest: "v4:sha256:1f045d8485cdeb19c2cbd783f24666b5498789148f4044e66055afb9884e949f"
behavior_unverified: 0
overrides_applied: 0
re_verification:
  previous_status: passed
  previous_score: 8/8
  gaps_closed: []
  gaps_remaining: []
  regressions: []
---

# Phase 268: Close stale brand references and copy scanner gaps — Verification

**Phase Goal:** Close the verified copy-scanner blind spots and admin-source coverage mismatch with planted controls and reviewable baseline/inventory proof, while preserving existing copy and claim boundaries and correcting only the stale brand-pointer completion record after current-source verification.
**Verified:** 2026-11-21T05:11:16Z
**Status:** passed
**Re-verification:** Yes — the only covered-file change was correcting shorthand summary references to their actual repository paths.

## Goal Achievement

### Observable Truths

| # | Truth | Status | Evidence |
|---|---|---|---|
| 1 | Word-separator HTML entities cannot hide a banned phrase. | ✓ VERIFIED | The named control at test/sigra/brand/copy_contract_test.exs:628 exercises string literals, HEEx text, and title attributes for named, decimal, and hexadecimal nonbreaking-space forms; the unrelated entity control stays excluded. CopyScan.normalize replaces only the fixed separator pattern before whitespace collapse. |
| 2 | Lowercase one-word messages are scanned only at direct put_flash or dgettext message positions; unrelated literals remain excluded. | ✓ VERIFIED | The named control at test/sigra/brand/copy_contract_test.exs:648 covers ordinary and piped put_flash, dgettext, assignments, unrelated calls, routes, and non-copy markup. The scanner selects the message argument by function and arity, leaving generic literal rules unchanged. |
| 3 | Existing joined-literal, OAuth, visible-attribute, claim, and shrink-only baseline behavior remains intact. | ✓ VERIFIED | The final recorded focused gate passed 178 tests across `copy_contract_test.exs`, `copy_inventory_test.exs`, and `claims_docs_test.exs`. The current scanner and contract source is unchanged since that gate. A direct rerun in this temporary worktree is blocked before compilation because its `deps` symlink has stale lock metadata; this is environment evidence, not a product failure. |
| 4 | Raw input value text is scanned only for readable input semantics; control values and non-input value attributes remain excluded. | ✓ VERIFIED | Tests at copy_contract_test.exs:669, :699, and :712 pass for default/text-like/button types, both attribute orders, and excluded hidden/password/control types, option values, component values, and arbitrary element values. The parser retains input type/value until the tag closes and fails closed for dynamic or duplicate types. |
| 5 | CopyScan includes every lib/sigra/admin/**/*.ex file and keeps raw Sigra.Error out of that scope. | ✓ VERIFIED | files_for(:admin) uses a sorted wildcard. The independent equality control at copy_contract_test.exs:921 matched all 24 admin Elixir files, includes audit/presenter.ex, and explicitly excludes lib/sigra/error.ex. |
| 6 | OAuth remains in generated scanning, upgrade templates remain migration-only, and reviewed baseline and inventory files remain current. | ✓ VERIFIED | The generated-scope and upgrade-boundary controls pass; copy_inventory_test.exs:83 checks OAuth and migration-only scope, :261 checks exact library TSV extraction parity, and the full focused gate passes all scope-baseline controls. A direct diff check found no changes to copy-baseline.json or copy-inventory/library.tsv. |
| 7 | The three live brand references are current and unchanged, and the completed TODO records the verified evidence without claiming legacy-tree retirement. | ✓ VERIFIED | Direct checks found `brand/BRAND.md` and `brand/tokens.json` in all three named sources, the current Kiln/type wording, the completed record, and the absence of the stale pending copy. The protected guides and panel source are unchanged. |
| 8 | Cheap source, format, and diff checks precede focused tests, and the phase stays local with no out-of-scope delivery or runtime changes. | ✓ VERIFIED | This verifier ran source/reference, pending-copy, immutable-file, formatter, and `git diff --check` preflights. Phase commits change only the scanner, its contract test, and scoped planning records. No runtime source, dependency, or CI file changed; no issue, hosted CI, PR, merge, release, tag, publication, or repository-setting action was taken. |

**Score:** 8/8 truths verified (0 behavior-unverified)

### Required Artifacts

| Artifact | Expected | Status | Details |
|---|---|---|---|
| test/support/brand/copy_scan.ex | Semantic copy scanner with narrow entity/message/value rules and complete admin discovery | ✓ EXISTS + SUBSTANTIVE | Contains the normalization, direct-message extraction, tag-aware input-value handling, and sorted admin wildcard implementation. |
| test/sigra/brand/copy_contract_test.exs | Planted behavior controls and real-scope contracts | ✓ EXISTS + SUBSTANTIVE | Exercises positive and negative forms, admin-scope equality, and real baseline parity. |
| .planning/todos/completed/2026-11-13-residual-brandbook-pointers.md | Accurate completion evidence | ✓ EXISTS + SUBSTANTIVE | Records current source checks and explicitly limits the claim about the legacy brandbook tree. |
| test/fixtures/brand/copy-baseline.json | Reviewed shrink-only scanner baseline | ✓ EXISTS + CURRENT | Real-scope equality tests pass and the fixture is unchanged. |
| test/fixtures/brand/copy-inventory/library.tsv | Reviewed library copy inventory | ✓ EXISTS + CURRENT | Exact extraction parity test passes and the fixture is unchanged. |

**Artifacts:** 5/5 verified

### Key Link Verification

| From | To | Via | Status | Details |
|---|---|---|---|---|
| copy_contract_test.exs | copy_scan.ex | scan_lines/3 and copy_segments/3 | ✓ WIRED | Planted controls invoke the scanner and assert returned semantic hits. |
| copy_scan.ex | lib/sigra/admin/**/*.ex | files_for(:admin) sorted wildcard | ✓ WIRED | Source uses the wildcard and the test compares it to an independently computed sorted wildcard. |
| copy_scan.ex and copy_contract_test.exs | copy-baseline.json | scan, load_baseline, diff_baseline | ✓ WIRED | The test calls CopyScan.scan(:admin), loads the fixture via CopyScan.load_baseline(), and checks CopyScan.diff_baseline(). The plan's automatic pattern check searched for the test assertion in the scanner file; manual tracing confirms the implementation-to-test-to-fixture path. |
| copy_inventory.ex | copy-inventory/library.tsv | extract(:library) and exact parity | ✓ WIRED | The focused library inventory test compares committed TSV rows with current extraction. |

**Wiring:** 4/4 connections verified

### Data-Flow Trace

| Artifact | Data | Source | Produces Real Data | Status |
|---|---|---|---|---|
| CopyScan | semantic segments and banned-term hits | Repository source files discovered by scope, normalized then matched | Yes | ✓ FLOWING |
| CopyInventory | reviewed library rows | Current library source extraction compared with the committed TSV | Yes | ✓ FLOWING |

### Behavioral Spot-Checks

| Behavior | Command | Result | Status |
|---|---|---|---|
| Entity, message-position, visible-value, admin-scope, OAuth/upgrade, baseline, inventory, and claim controls | `MIX_ENV=test mix test test/sigra/brand/copy_contract_test.exs test/sigra/brand/copy_inventory_test.exs test/sigra/brand/claims_docs_test.exs --seed 0` | Final recorded local run: 178 tests, 0 failures. This verifier's direct rerun is unavailable until the temporary worktree's dependency symlink matches its unchanged `mix.lock`. | ✓ PASS (recorded evidence) |
| Cheap preflight | `git diff --check` plus source counts, pending-copy absence, protected-file parity, and formatter check | Passed in this verifier's checkout. | ✓ PASS |

### Probe Execution

No probes were declared by this scanner-and-contract phase.

### Test Quality Audit

| Test File | Linked Requirement | Active | Skipped | Circular | Assertion Level | Verdict |
|---|---|---:|---:|---|---|---|
| `copy_contract_test.exs` | BCOPY-02 | Present | 0 disabled | No | Behavioral/value | Planted positive and negative controls assert concrete semantic hits. |
| `copy_inventory_test.exs` | BCOPY-04 | Present | 0 disabled | No | Value/parity | Current extraction is compared with committed review data; initialization is opt-in. |
| `claims_docs_test.exs` | BCOPY-03 | Present | 0 disabled | No | Behavioral/value | Positive controls prove unqualified-claim detection. |

The source has explicit opt-in writers for baseline/inventory initialization, but ordinary test execution compares data and does not generate expected values, so these parity contracts are not circular.

### Decision Coverage

All 8 trackable `CONTEXT.md` decisions are honored by shipped artifacts. This advisory check does not change the verdict.

### Requirements Coverage

| Requirement | Description | Status | Evidence |
|---|---|---|---|
| BCOPY-02 | Extend scanner coverage while retaining semantic exclusions and shrink-only baseline controls. | ✓ SATISFIED | Entity, direct-message, input-value, full admin-scope, and real-baseline tests pass. |
| BCOPY-03 | Preserve enumeration-boundary and honest-claim contracts. | ✓ SATISFIED | claims_docs_test.exs focused contract passes; no claim-scanner source was changed. |
| BCOPY-04 | Keep reviewed copy inventories in exact source parity. | ✓ SATISFIED | copy_inventory_test.exs exact library TSV parity passes; baseline and inventory fixtures are unchanged. |

### Anti-Patterns Found

None. The word placeholder appears only as an HTML attribute name in scanner tests and documentation; no TODO, FIXME, XXX, HACK, or implementation placeholder was found in the changed scanner, contract tests, or completed TODO record.

### Human Verification Required

None. This phase changes scanner support code and automated contracts; all goal truths are deterministically exercised.

### Gaps Summary

No product gaps found. Phase 268’s scanner boundaries, source coverage, fixture parity, claim controls, and stale completion record match the stated goal. The temporary worktree needs dependency metadata aligned before a fresh ExUnit rerun can replace the recorded green focused-test evidence.

---
*Verified: 2026-11-21T05:11:16Z*
*Verifier: Codex (gsd-verifier)*
