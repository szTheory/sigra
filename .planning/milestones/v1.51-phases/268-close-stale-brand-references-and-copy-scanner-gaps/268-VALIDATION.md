---
phase: "268"
slug: "close-stale-brand-references-and-copy-scanner-gaps"
# status lifecycle: draft (seeded by plan-phase) → validated (set by validate-phase §6)
status: validated
nyquist_compliant: true
wave_0_complete: true
created: "2026-11-20"
---

# Phase 268 — Validation Strategy

> Per-phase validation contract for feedback sampling during execution.

---

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | ExUnit (Elixir/Mix) |
| **Config file** | `test/test_helper.exs`; no new test framework or configuration required |
| **Quick run command** | `MIX_ENV=test mix format --check-formatted test/support/brand/copy_scan.ex test/sigra/brand/copy_contract_test.exs` |
| **Full suite command** | `MIX_ENV=test mix test test/sigra/brand/copy_contract_test.exs test/sigra/brand/copy_inventory_test.exs test/sigra/brand/claims_docs_test.exs` |
| **Estimated runtime** | ~30 seconds for the focused phase gate; no full-repository suite is required by this phase |

---

## Sampling Rate

- **After every task commit:** Run the task's focused `mix format --check-formatted` and `mix test` command.
- **After every plan wave:** Run the plan's source/baseline checks, then its focused tests.
- **Before `$gsd-verify-work`:** Run the full suite command above after cheap source, format, and diff checks pass.
- **Max feedback latency:** 30 seconds for the formatter; the focused phase gate is the longest planned feedback loop.

---

## Per-Task Verification Map

| Task ID | Plan | Wave | Requirement | Threat Ref | Secure Behavior | Test Type | Automated Command | File Exists | Status |
|---------|------|------|-------------|------------|-----------------|-----------|-------------------|-------------|--------|
| 268-01-01 | 01 | 1 | BCOPY-02 | — | Entity separators cannot split a banned phrase; unrelated entities do not manufacture a hit. | unit | `MIX_ENV=test mix format --check-formatted test/support/brand/copy_scan.ex test/sigra/brand/copy_contract_test.exs && MIX_ENV=test mix test test/sigra/brand/copy_contract_test.exs` | ✅ | ✅ pass |
| 268-01-02 | 01 | 1 | BCOPY-02 | — | Direct lowercase `put_flash`/`dgettext` messages are copy; unrelated literals remain excluded. | unit | `MIX_ENV=test mix format --check-formatted test/support/brand/copy_scan.ex test/sigra/brand/copy_contract_test.exs && MIX_ENV=test mix test test/sigra/brand/copy_contract_test.exs` | ✅ | ✅ pass |
| 268-02-01 | 02 | 2 | BCOPY-02 | — | Only semantically readable input `value` text is scanned; hidden and control tokens remain excluded. | unit | `MIX_ENV=test mix format --check-formatted test/support/brand/copy_scan.ex test/sigra/brand/copy_contract_test.exs && MIX_ENV=test mix test test/sigra/brand/copy_contract_test.exs` | ✅ | ✅ pass |
| 268-02-02 | 02 | 2 | BCOPY-02, BCOPY-04 | — | Every admin Elixir source is in `CopyScan`; reviewed baseline and library inventory remain consistent. | unit/contract | `git diff --check HEAD && MIX_ENV=test mix format --check-formatted test/support/brand/copy_scan.ex test/sigra/brand/copy_contract_test.exs && MIX_ENV=test mix test test/sigra/brand/copy_contract_test.exs test/sigra/brand/copy_inventory_test.exs && git diff --exit-code HEAD -- test/fixtures/brand/copy-baseline.json test/fixtures/brand/copy-inventory/library.tsv` | ✅ | ✅ pass |
| 268-02-03 | 02 | 2 | BCOPY-02, BCOPY-03, BCOPY-04 | — | Brand source references remain current; the completion record is accurate; all existing copy and claim controls stay green. | contract | `git diff --check HEAD && test "$(rg -l 'brand/BRAND\.md' guides/reference/admin-graphic-design-lens.md guides/reference/admin-fractal-scorecard.md scripts/panel/lenses.mjs | wc -l | tr -d ' ')" -eq 3 && test "$(rg -l 'brand/tokens\.json' guides/reference/admin-graphic-design-lens.md guides/reference/admin-fractal-scorecard.md scripts/panel/lenses.mjs | wc -l | tr -d ' ')" -eq 3 && rg -q 'Kiln accent.*#C2410C.*#F08A55' guides/reference/admin-graphic-design-lens.md && rg -q 'Instrument Sans and Red Hat Mono.*Tasklane host keeps Space Grotesk in host chrome' guides/reference/admin-graphic-design-lens.md && rg -q 'Kiln accent.*brand/tokens\.json' guides/reference/admin-fractal-scorecard.md && rg -q 'Instrument Sans and Red Hat Mono.*Tasklane may retain Space Grotesk in host chrome' guides/reference/admin-fractal-scorecard.md && rg -q 'Kiln #C2410C.*Kiln Bright #F08A55.*Instrument Sans and Red Hat Mono.*Tasklane host chrome may retain Space Grotesk' scripts/panel/lenses.mjs && rg -q 'live sources were confirmed current' .planning/todos/completed/2026-11-13-residual-brandbook-pointers.md && test ! -e .planning/todos/pending/2026-11-13-residual-brandbook-pointers.md && git diff --exit-code HEAD -- guides/reference/admin-graphic-design-lens.md guides/reference/admin-fractal-scorecard.md scripts/panel/lenses.mjs test/fixtures/brand/copy-baseline.json test/fixtures/brand/copy-inventory && MIX_ENV=test mix format --check-formatted test/support/brand/copy_scan.ex test/sigra/brand/copy_contract_test.exs && MIX_ENV=test mix test test/sigra/brand/copy_contract_test.exs test/sigra/brand/copy_inventory_test.exs test/sigra/brand/claims_docs_test.exs` | ✅ | ✅ pass |

*Status: ⬜ pending · ✅ green · ❌ red · ⚠️ flaky*

---

## Wave 0 Requirements

Existing ExUnit infrastructure covers all phase requirements. No framework, fixture, or dependency installation is needed; each new detector case is planted in the existing scanner contract suite before its implementation task.

---

## Manual-Only Verifications

All phase behaviors have automated verification. No visual review, live service, or owner approval is required.

---

## Validation Sign-Off

- [x] All tasks have `<automated>` verify or Wave 0 dependencies
- [x] Sampling continuity: no 3 consecutive tasks without automated verify
- [x] Wave 0 covers all MISSING references
- [x] No watch-mode flags
- [x] Feedback latency < 30s for quick checks
- [x] `nyquist_compliant: true` set in frontmatter after validation

**Approval:** Not applicable; all required verification is automated.

## Validation Audit 2026-11-21

| Metric | Count |
|---|---|
| Gaps found | 0 |
| Resolved | 0 |
| Escalated | 0 |
