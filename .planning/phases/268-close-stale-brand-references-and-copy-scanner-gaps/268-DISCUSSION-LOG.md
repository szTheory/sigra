# Phase 268: Close stale brand references and copy scanner gaps - Discussion Log (Assumptions Mode)

> **Audit trail only.** Do not use as input to planning, research, or execution agents.
> Decisions captured in CONTEXT.md — this log preserves the analysis.

**Date:** 2026-11-20
**Phase:** 268-close-stale-brand-references-and-copy-scanner-gaps
**Mode:** assumptions with autonomous defaults
**Areas analyzed:** brand-reference scope, current scanner coverage, verification and delivery boundary

## Assumptions Presented

### Brand-reference scope
| Assumption | Confidence | Evidence |
|------------|-----------|----------|
| Fix the three live references listed in the residual-pointer record, without deleting or changing the legacy brandbook tree. | Confident | `.planning/todos/completed/2026-11-13-residual-brandbook-pointers.md`; Phase 262/263 scope in `.planning/ROADMAP.md` |
| Replace obsolete design claims as well as paths, using the current brand source. | Confident | `brand/BRAND.md`; `brand/tokens.json`; `scripts/panel/lenses.mjs` |

### Current copy-contract state
| Assumption | Confidence | Evidence |
|------------|-----------|----------|
| Several old review findings are already closed and should be preserved rather than reimplemented. | Confident | `test/support/brand/copy_scan.ex`; `test/sigra/brand/copy_contract_test.exs`; `test/sigra/brand/claims_docs_test.exs` |
| Remaining scanner work should be limited to gaps reproduced against current code, including possible entity/single-word/value-attribute and admin-scope mismatches. | Likely | `test/support/brand/copy_scan.ex`; `test/support/brand/copy_inventory.ex`; deferred findings in `.planning/todos/pending/2026-11-14-brand-harness-review-deferred-findings.md` |
| Upgrade templates stay excluded only while a contract proves they contain no user-facing copy forms. | Confident | `test/sigra/brand/copy_contract_test.exs` generated-scope tests |

### Verification and delivery
| Assumption | Confidence | Evidence |
|------------|-----------|----------|
| Cheap checks precede focused and broader tests; this phase does not change CI topology or claim unmeasured savings. | Confident | `.planning/phases/267-ci-integrity-and-iteration-efficiency/267-CONTEXT.md`; `AGENTS.md` automation-first verification |
| Work remains local until the approved PR workflow calls for delivery; no merge, release, tag, publication, or public OpenGSD issue is needed. | Confident | User's v1.51 autonomous direction and local issue clarification; Phase 267 delivery boundary |

## Corrections Made

No user corrections were needed. Direct source inspection corrected the stale review summary: the three named guide/panel sources already reference the current brand, and joined-literal scanning, OAuth generated templates, common enumeration claim controls, and several visible attributes already have implementation and tests. The phase context now targets the stale completion record and only scanner gaps that still reproduce.

## Auto-Resolved

- Selected the two directly related todo records (residual brandbook pointers and brand-harness deferred findings); ignored generic keyword matches from `todo.match-phase` that do not describe this phase's scope.
- Kept the current generated migration exclusion because the existing guard verifies upgrade templates do not contain HEEx, `dgettext`, or `put_flash` copy forms.
- No external research: the remaining decisions are determined by this repository's source, tests, and pinned brand book.

---

*Phase: 268-close-stale-brand-references-and-copy-scanner-gaps*
*Discussion log generated: 2026-11-20*
