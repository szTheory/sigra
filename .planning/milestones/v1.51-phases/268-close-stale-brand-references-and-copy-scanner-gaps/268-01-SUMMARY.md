---
phase: 268-close-stale-brand-references-and-copy-scanner-gaps
plan: "01"
subsystem: testing
tags: [elixir, exunit, copy-scanner, brand-contract]

requires:
  - phase: 259-compatibility-policy-pinned-source-and-copy-contract
    provides: Existing CopyScan extraction rules and shrink-only copy baseline.
provides:
  - Non-breaking-space entity normalization before copy matching.
  - Direct one-word message extraction for put_flash and dgettext.
  - Planted positive and negative controls for both scanner boundaries.
affects: [phase-268-02, brand-copy-scanner]

actuals:
  tokens: 1789
  tasks: 2
  commits: 4
commits: 4
plan_head_before: e9ab96f6aa91a7fcdf04ab05ca1055d3303fa5cc
plan_head_after: ad01dfcc7639b0c8435a9660998e865bd092eefe

tech-stack:
  added: []
  patterns:
    - Fixed case-insensitive entity normalization before whitespace collapse.
    - Direct-message-position exception layered over unchanged generic literal rules.

key-files:
  created:
    - .planning/phases/268-close-stale-brand-references-and-copy-scanner-gaps/268-01-01-red.json
    - .planning/phases/268-close-stale-brand-references-and-copy-scanner-gaps/268-01-02-red.json
  modified:
    - test/support/brand/copy_scan.ex
    - test/sigra/brand/copy_contract_test.exs

key-decisions:
  - "Normalize only the non-breaking-space named, decimal, and hexadecimal entity forms; leave unrelated entities unchanged."
  - "Admit a lowercase single-word literal only at direct put_flash message or dgettext msgid positions; keep generic copy_literal?/1 narrow."

patterns-established:
  - "Text normalization: translate a fixed set of rendered word separators before collapsing whitespace."
  - "Call-aware copy: inspect only the relevant top-level message argument and require a direct string literal."

requirements-completed: [BCOPY-02, BCOPY-04]
coverage:
  - id: D1
    description: Word-separator entities cannot hide banned phrases in strings, HEEx text, or visible attributes.
    requirement: BCOPY-02
    verification:
      - kind: unit
        ref: test/sigra/brand/copy_contract_test.exs#word-separator entities normalize before banned phrase matching
        status: pass
    human_judgment: false
  - id: D2
    description: Lowercase one-word messages are scanned only at direct put_flash and dgettext message positions.
    requirement: BCOPY-02
    verification:
      - kind: unit
        ref: test/sigra/brand/copy_contract_test.exs#direct lowercase one-word messages are scoped to their message arguments
        status: pass
    human_judgment: false

duration: 10min
completed: 2026-11-21
status: complete
---

# Phase 268 Plan 01: Lexical Copy Scanner Summary

**CopyScan now catches non-breaking-space entity separators and direct one-word auth messages without widening generic literal matching.**

## Performance

- **Duration:** 10 min
- **Started:** 2026-11-21T03:07:23Z
- **Completed:** 2026-11-21T03:17:15Z
- **Tasks:** 2
- **Files modified:** 2 source/test files; 2 red-evidence records

## Accomplishments

- Normalized `&nbsp;`, decimal non-breaking-space references, and case-insensitive hexadecimal variants before whitespace collapse. Unknown entities such as `&copy;` remain unchanged.
- Added direct-message extraction for `put_flash/2`, `put_flash/3`, and `dgettext/2-3`; assignments, unrelated calls, routes, and non-copy markup attributes remain excluded.
- Kept the existing joined-literal, OAuth, attribute, fail-closed, claims, and shrink-only baseline behavior passing.

## Task Commits

1. **Task 1: Carry one entity-separated phrase through extraction and rule matching**
   - `7942fc9f6` — planted entity tests
   - `709a326d1` — separator entity normalization
2. **Task 2: Recognize direct one-word put_flash and dgettext messages**
   - `52bc673f1` — direct-message boundary tests
   - `ad01dfcc7` — narrow call-aware extraction

## Files Created/Modified

- `test/support/brand/copy_scan.ex` — fixed entity normalization and direct-message argument extraction.
- `test/sigra/brand/copy_contract_test.exs` — positive and negative controls for entity separators and one-word messages.
- `268-01-01-red.json`, `268-01-02-red.json` — machine-checked TDD red evidence for both new tests.

## Decisions Made

- Used a fixed entity map rather than a general HTML decoder, preserving fail-closed source parsing and avoiding accidental interpretation of unrelated entities.
- Kept `copy_literal?/1` unchanged. The one-word exception applies only to direct message positions, with top-level call argument boundaries respected.

## Verification

Cheap diff and formatter checks passed before the focused contract run. The final focused command passed:

```text
MIX_ENV=test mix format --check-formatted test/support/brand/copy_scan.ex test/sigra/brand/copy_contract_test.exs
MIX_ENV=test mix test test/sigra/brand/copy_contract_test.exs
82 tests, 0 failures
```

The baseline and existing scanner controls are included in that contract suite. No full repository suite, CI run, public issue, PR action, merge, tag, or release was needed or performed.

## TDD RED Evidence

- Task 1 failed at the planned assertion: `Please log&nbsp;in now` returned no banned-term hit. The standard ExUnit run reported one failed test with 80 sibling tests excluded. The GSD classifier accepted the supported TAP report as `RED_EVIDENCE_OK`; see `268-01-01-red.json`.
- Task 2 failed at the planned direct `put_flash` assertion: the lowercase `login` message returned no hit. The standard ExUnit run reported one failed test with 81 sibling tests excluded. The GSD classifier accepted its TAP report as `RED_EVIDENCE_OK`; see `268-01-02-red.json`.
- ExUnit is not one of the GSD red-evidence parser's built-in formats, so a temporary formatter under `/private/tmp` emitted TAP from actual ExUnit test events. It added no dependency or tracked helper; standard ExUnit output was also inspected to confirm each failure was the intended assertion.

## Deviations from Plan

None — the implementation stayed within the two planned files. The temporary TAP formatter was only a test-report adapter for the required red-evidence check.

## Issues Encountered

- The formatter preflight caught a mismatched delimiter in the first parser draft before focused tests. It was corrected immediately, then the targeted test and the full copy-contract file passed.
- The first temporary TAP formatter draft counted ExUnit-excluded tests as failures. Its skip handling was corrected before recording either red result.

## User Setup Required

None.

## Next Phase Readiness

Plan 268-01 is complete. Plan 268-02 can now widen admin-source discovery and add the semantics-limited input-value boundary while retaining these controls.

## Self-Check: PASSED

- Both red-evidence JSON files exist, begin with valid TAP output, record one planned target failure, and include the semantic assessment.
- All four task commits are ancestors of the current branch head.
- Summary frontmatter parses and records two completed tasks and four task commits.

---
*Phase: 268-close-stale-brand-references-and-copy-scanner-gaps*
*Completed: 2026-11-21*
