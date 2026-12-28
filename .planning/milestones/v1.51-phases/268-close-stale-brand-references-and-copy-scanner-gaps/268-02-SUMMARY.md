---
phase: 268-close-stale-brand-references-and-copy-scanner-gaps
plan: "02"
subsystem: testing
tags: [elixir, exunit, copy-scanner, brand-contract, tdd]

requires:
  - phase: 268-close-stale-brand-references-and-copy-scanner-gaps (plan 01)
    provides: Entity normalization and direct-message scanner controls.
  - phase: 259-compatibility-policy-pinned-source-and-copy-contract
    provides: CopyScan rules and the reviewed shrink-only copy baseline.
provides:
  - Readable raw-input values scanned through the existing copy extraction paths.
  - Complete sorted discovery of library admin Elixir files, with raw Sigra.Error excluded.
  - Exact admin scope, copy baseline, and library inventory parity controls.
  - An evidence-backed correction to the completed brand-reference record.
affects: [phase-268-verification, brand-copy-scanner, v1.51-milestone-audit]

actuals:
  tokens: 10081
  tasks: 3
  commits: 5
commits: 5
plan_head_before: f1129075c64914b13b1901594ebdc15ae100861c
plan_head_after: 6464c2c25b7fdf98a1f83066267191f34640ce47

tech-stack:
  added: []
  patterns:
    - Defer raw input value extraction until tag and type semantics are known.
    - Derive admin library scan scope from a sorted repository-relative wildcard.

key-files:
  created:
    - .planning/phases/268-close-stale-brand-references-and-copy-scanner-gaps/268-02-01-red.json
    - .planning/phases/268-close-stale-brand-references-and-copy-scanner-gaps/268-02-02-red.json
  modified:
    - test/support/brand/copy_scan.ex
    - test/sigra/brand/copy_contract_test.exs
    - .planning/todos/completed/2026-11-13-residual-brandbook-pointers.md

key-decisions:
  - "Scan input values only for a missing type or the explicit text, search, email, tel, url, button, submit, and reset types; reject dynamic and other control types."
  - "Use the complete lib/sigra/admin/**/*.ex wildcard; keep raw lib/sigra/error.ex excluded because inventory extraction is limited to safe_message/1."
  - "Keep the three current brand references and reviewed copy fixtures byte-identical, and correct only the stale completion record."

patterns-established:
  - "HEEx tag parsing: defer input values until the type is known so attribute order cannot change visibility rules."
  - "Source coverage: compare scanner files against an independently computed sorted wildcard rather than a pinned count."

requirements-completed: [BCOPY-02, BCOPY-03, BCOPY-04]
coverage:
  - id: D1
    description: Readable raw-input values are scanned, while control types and non-input value attributes remain excluded.
    requirement: BCOPY-02
    verification:
      - kind: unit
        ref: "test/sigra/brand/copy_contract_test.exs#readable raw input values are copy independent of attribute order"
        status: pass
      - kind: unit
        ref: "test/sigra/brand/copy_contract_test.exs#non-readable input types do not expose their value as copy"
        status: pass
      - kind: unit
        ref: "test/sigra/brand/copy_contract_test.exs#non-input values stay excluded while their visible text remains copy"
        status: pass
    human_judgment: false
  - id: D2
    description: The admin scanner covers every library admin Elixir source and excludes raw Sigra.Error.
    requirement: BCOPY-02
    verification:
      - kind: unit
        ref: "test/sigra/brand/copy_contract_test.exs#the admin scope covers every library admin file and the shipped admin templates"
        status: pass
      - kind: unit
        ref: "test/sigra/brand/copy_contract_test.exs#real scan of scope :admin hits equal the committed baseline exactly (no new, no stale)"
        status: pass
    human_judgment: false
  - id: D3
    description: Existing enumeration-claim boundaries remain enforced.
    requirement: BCOPY-03
    verification:
      - kind: unit
        ref: "MIX_ENV=test mix test test/sigra/brand/claims_docs_test.exs"
        status: pass
    human_judgment: false
  - id: D4
    description: Reviewed library inventory remains byte-for-byte equal to source extraction.
    requirement: BCOPY-04
    verification:
      - kind: unit
        ref: "MIX_ENV=test mix test test/sigra/brand/copy_inventory_test.exs"
        status: pass
      - kind: other
        ref: "git diff --exit-code HEAD -- test/fixtures/brand/copy-baseline.json test/fixtures/brand/copy-inventory/library.tsv"
        status: pass
    human_judgment: false
  - id: D5
    description: The completed TODO records current canonical references without claiming legacy brandbook retirement.
    verification:
      - kind: other
        ref: "Phase 268 Task 3 canonical-source assertions and immutable-file diff"
        status: pass
    human_judgment: false

duration: 17min
completed: 2026-11-21
status: complete
---

# Phase 268 Plan 02: Visible Inputs and Complete Admin Source Summary

**CopyScan now recognizes readable raw-input values, discovers every library admin Elixir source, and records the current canonical brand references without changing reviewed fixtures.**

## Performance

- **Duration:** 17 min
- **Started:** 2026-11-21T03:27:03Z
- **Completed:** 2026-11-21T03:44:26Z
- **Tasks:** 3
- **Files modified:** Scanner, contract tests, completed TODO record (the stale pending copy was removed), and two red-evidence records; post-review hardening added focused controls in the same two code/test files.

## Accomplishments

- Added order-independent recognition of literal and expression `value` attributes on raw inputs. Missing and unknown static types follow HTML's Text default; known hidden, password, checkbox, radio, file, image, color, range, date/time, and number states remain excluded, as do unresolved dynamic types.
- Replaced the nine-file admin list with the sorted `lib/sigra/admin/**/*.ex` source set. The scope includes `lib/sigra/admin/audit/presenter.ex`, excludes raw `lib/sigra/error.ex`, and retains shipped admin templates.
- Corrected the completed TODO with the current three-file source evidence. The guides, panel source, copy baseline, and library inventory fixtures remain byte-identical.
- Preserved the OAuth, upgrade-template, enumeration-claim, attribute, baseline, and inventory controls.
- Closed review-discovered parser edges: comments inside calls, static HEEx type expressions, function heads and captures, grouped/concatenated/static-sigil message strings, and variable-qualified captures. The final independent code review is clean.

## Task Commits

1. **Task 1: Carry one readable input value through the existing copy rules**
   - `845b48126` — planted positive and negative input-value tests with accepted RED evidence.
   - `bbcac63b3` — type-aware input value extraction.
2. **Task 2: Replace the nine-file admin pin with complete library discovery**
   - `ba536d3aa` — exact wildcard parity and presenter/Error boundary tests with accepted RED evidence.
   - `f26dd16e8` — wildcard-based admin source discovery and scope documentation.
3. **Task 3: Correct the completed brand-pointer narrative and run the phase gate**
   - `6464c2c25` — update the completion record from checked source evidence.

## Files Created/Modified

- `test/support/brand/copy_scan.ex` — input type allowlist, deferred raw value extraction, and complete admin source discovery.
- `test/sigra/brand/copy_contract_test.exs` — positive/negative input controls and exact admin source-set coverage.
- `.planning/todos/completed/2026-11-13-residual-brandbook-pointers.md` — current canonical-source findings and explicit legacy-tree boundary.
- `268-02-01-red.json`, `268-02-02-red.json` — machine-checked TDD evidence for both behavior gaps.

## Decisions Made

- Readable values are admitted only for raw `input` elements with no type, a known readable type, or an unknown static type that follows HTML's invalid-value Text default. Known non-text controls, duplicate and unresolved dynamic types, and non-input `value` attributes remain excluded.
- The admin scan follows every `lib/sigra/admin/**/*.ex` source. Raw `Sigra.Error` stays excluded because its library inventory uses a narrower AST extraction boundary.
- All three named brand references were already current, so the phase changed only the stale completed TODO. It did not retire or modify the legacy `brandbook/` tree.
- Direct one-word message extraction accepts only invoked, statically known message strings (including grouping, `<>` concatenation, and non-interpolated `~s`/`~S`); function heads, captures, variables and dynamic/interpolated values do not gain the exception.

## Verification

Cheap diff, source-scope, and formatter checks ran before the focused contracts. The final focused gate passed:

```text
MIX_ENV=test mix format --check-formatted test/support/brand/copy_scan.ex test/sigra/brand/copy_contract_test.exs
MIX_ENV=test mix test test/sigra/brand/copy_contract_test.exs test/sigra/brand/copy_inventory_test.exs test/sigra/brand/claims_docs_test.exs
178 tests, 0 failures
```

The three live references passed the 3/3 canonical-file checks and Kiln/type assertions. The guide and panel files plus `copy-baseline.json` and `test/fixtures/brand/copy-inventory/library.tsv` had no diff. No full repository suite, `act`, hosted CI, public issue, PR mutation, merge, release, publication, tag, or repository-setting action was part of this plan.

## TDD RED Evidence

- Task 1's target assertion failed because all nine readable raw-input variants produced no copy hits. Standard ExUnit output confirmed one assertion failure and 84 excluded siblings; the TAP report passed the GSD classifier as `RED_EVIDENCE_OK`. The target passed after implementation. See `268-02-01-red.json`.
- Task 2's target assertion failed because the scanner returned its existing nine-file set while the independent wildcard found 24 admin sources. Standard ExUnit output confirmed the planned set-equality failure and 84 excluded siblings; the TAP report passed the GSD classifier as `RED_EVIDENCE_OK`. The target passed after implementation. See `268-02-02-red.json`.
- The existing temporary formatter at `/private/tmp/sigra-tap-formatter.exs` emitted supported TAP from actual ExUnit events. Standard ExUnit output was separately inspected to confirm both target assertions failed for the intended reasons. No dependency or tracked formatter was added.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] Removed a stray terminator caught by formatting**
- **Found during:** Task 1 (Carry one readable input value through the existing copy rules)
- **Issue:** The first formatter preflight found an unmatched `end` in the initial scanner edit.
- **Fix:** Removed the extra terminator before running GREEN tests.
- **Files modified:** `test/support/brand/copy_scan.ex`
- **Verification:** Formatting, the targeted input test, and the full copy-contract suite passed.
- **Committed in:** `bbcac63b3` (part of the implementation commit)

---

**Total deviations:** 1 auto-fixed (1 Rule 1 bug)
**Impact on plan:** The syntax issue was caught by the cheap preflight and fixed within the planned scanner change; no scope changed.

## Post-Review Hardening

Independent reviews found additional edge cases after the planned tests passed. Each finding was reproduced, fixed with planted controls, and checked in a subsequent review. Commits: `617d28ea5`, `09040deb3`, `9f5418904`, `04873eebd`, `46f77d64a`, `e0893e0fd`, `10dfa4577`, `f11a07cb9`, and `e6379ab89`. See `268-REVIEW-FIX.md` for the finding-to-fix mapping and `268-REVIEW.md` for the final clean review.

The invalid input-type clarification follows the [HTML Standard](https://html.spec.whatwg.org/multipage/input.html#attr-input-type), which sets both missing and invalid `type` values to the Text state. The focused formatter, diff, copy, inventory, and claim checks passed locally.

## User Setup Required

None.

## Next Phase Readiness

Both plans in Phase 268 are complete. The phase is ready for goal-backward verification; no user action is needed.

---
*Phase: 268-close-stale-brand-references-and-copy-scanner-gaps*
*Completed: 2026-11-21*
