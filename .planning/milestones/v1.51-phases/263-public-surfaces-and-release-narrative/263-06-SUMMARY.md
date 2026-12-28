---
phase: 263-public-surfaces-and-release-narrative
plan: "06"
subsystem: docs
tags: [brand, accessibility, exdoc, hex-package, privacy]
requires:
  - phase: 263-01
    provides: Packaged brand assets and ExDoc theme wiring
  - phase: 263-02
    provides: Pinned v2 brand source and copy contracts
provides:
  - Current brand references across guides, panel data, example instructions, scripts, and contracts
  - Retired legacy brandbook source tree
  - Runtime-derived public-diff privacy gate
  - Verified Hex archive and warnings-as-errors ExDoc output
affects: [phase-263, release-readiness, brand-documentation]
actuals:
  tokens: 121045
  tasks: 3
  commits: 4
  plan_head_before: c4e2e0a24778f188008a67cd19e23bfcad27a441
  plan_head_after: da3f8d1557234a40dd8d687706a72f8d8fa83699
tech-stack:
  added: []
  patterns:
    - Runtime-derived privacy checks that report rule names without leaking matched values
    - Verify archive contents before running the longer documentation build
key-files:
  created:
    - scripts/brand/check-public-diff-privacy.pl
  modified:
    - scripts/brand/axe-brandbook.mjs
    - test/sigra/brand/instruction_pointers_test.exs
    - test/sigra/architecture_guides_contract_test.exs
    - guides/introduction/getting-started.md
    - .planning/phases/263-public-surfaces-and-release-narrative/263-06-PLAN.md
  deleted:
    - brandbook/**
key-decisions:
  - "Retargeted active consumers before deleting the legacy identity tree; the pinned brand/ source remains unchanged."
  - "Kept the package.files expression byte-for-byte unchanged and inspected the unpacked archive before building docs."
requirements-completed: [BPUB-02, BPUB-03, BPUB-04]
coverage:
  - id: D1
    description: Active instructions, guides, scripts, and architecture contracts point to current identity assets.
    requirement: BPUB-02
    verification:
      - kind: unit
        ref: test/sigra/brand/instruction_pointers_test.exs and test/sigra/architecture_guides_contract_test.exs
        status: pass
    human_judgment: false
  - id: D2
    description: Legacy identity assets are removed and public diff scanning detects private values without printing them.
    requirement: BPUB-03
    verification:
      - kind: other
        ref: perl scripts/brand/check-public-diff-privacy.pl 8ab038970c64a11a0eec3cd688b791ac31695209
        status: pass
      - kind: unit
        ref: test/sigra/brand/source_pin_test.exs planted metadata and privacy controls
        status: pass
    human_judgment: false
  - id: D3
    description: Hex archive boundaries and generated ExDoc brand assets and theme rules are verified.
    requirement: BPUB-04
    verification:
      - kind: other
        ref: HEX_HOME=... mix hex.build --unpack plus archive content assertions
        status: pass
      - kind: other
        ref: HEX_HOME=... mix docs --warnings-as-errors plus generated asset/theme/Makeup assertions
        status: pass
    human_judgment: false
duration: 20min
completed: 2026-11-17
status: complete
---

# Phase 263 Plan 06: Public Surface Retirement Summary

**Current brand consumers now resolve to `brand/`, the legacy tree is removed, and both the Hex archive and generated ExDoc theme have passed their boundary checks.**

## Performance

- **Duration:** About 20 minutes
- **Tasks:** 3
- **Files modified:** 108, including the deleted legacy asset tree

## Accomplishments

- Retargeted the live design references, example agent guidance, accessibility checker, architecture favicon contract, and residual-reference guard.
- Removed the 94-file `brandbook/` tree after its consumers had been retargeted.
- Added a standard-library Perl privacy gate that derives runtime values, exercises positive controls, allows `.test` email fixtures, and never prints matched values.
- Confirmed the package file list is unchanged, source/copy parity holds, all focused brand contracts pass, the unpacked Hex archive contains required assets without `brand/` or TrueType files, and ExDoc builds without warnings.

## Task Commits

1. **Task 1: Retarget live design and panel references** - `ca156f3d2`
2. **Task 2: Retarget accessibility and example instruction contracts** - `fc56ff729`
3. **Task 2 follow-up: Update remaining live brand consumers** - `4e3626fa5`
4. **Task 3: Retire legacy identity tree and add privacy gate** - `da3f8d155`

## Decisions Made

- Kept `brand/` and its pin untouched; only active consumers were migrated.
- Kept generated `doc/llms.txt` out of the change after restoring the build-produced modification.
- Used `rg --no-ignore` for generated-doc Makeup checks because ExDoc output is ignored by default.

## Deviations from Plan

### Auto-fixed Issues

**1. Updated additional active consumers found by a complete reference scan**
- **Found during:** Task 2
- **Issue:** The architecture favicon contract and wordmark script comment still referenced the deleted source path.
- **Fix:** Pointed the contract at `docs/assets/brand/favicon.svg`, updated the comment, extended the live-consumer guard, and amended the plan inventory.
- **Files modified:** `test/sigra/architecture_guides_contract_test.exs`, `scripts/brand/outline-wordmark.mjs`, `test/sigra/brand/instruction_pointers_test.exs`, `263-06-PLAN.md`
- **Verification:** Focused architecture and pointer contracts passed (24 tests).
- **Committed in:** `4e3626fa5`

**2. Replaced non-test email examples caught by the privacy gate**
- **Found during:** Task 3
- **Issue:** The new gate correctly rejected public documentation examples using non-`.test` email addresses.
- **Fix:** Changed the three sample addresses in the getting-started guide to `.test` fixtures.
- **Files modified:** `guides/introduction/getting-started.md`
- **Verification:** Privacy gate and focused brand contracts passed.
- **Committed in:** `da3f8d155`

**3. Scoped the configured git-name detector away from public URL path segments**
- **Found during:** Task 3
- **Issue:** The configured name matched the public repository owner inside URLs, creating false positives.
- **Fix:** Required separators around the configured name that exclude URL/path punctuation; the planted detector control remains passing.
- **Files modified:** `scripts/brand/check-public-diff-privacy.pl`
- **Verification:** Perl syntax check and privacy gate passed.
- **Committed in:** `da3f8d155`

**4. Corrected generated-doc checks to search ignored ExDoc output**
- **Found during:** Task 3
- **Issue:** Default ripgrep ignored the generated `doc/` tree, so the initial Makeup assertions did not inspect emitted HTML.
- **Fix:** Updated the plan command to use `rg --no-ignore` for generated markup and keyword checks.
- **Files modified:** `263-06-PLAN.md`
- **Verification:** Both Makeup markup and keyword token assertions passed against generated HTML.
- **Committed in:** `da3f8d155`

**Total deviations:** 4 auto-fixed.
**Impact on plan:** Each adjustment closed a real consumer, privacy, or verification gap within the approved scope.

## Issues Encountered

- The first direct `mix docs` verification regenerated tracked `doc/llms.txt`; that generated file was restored to HEAD after the build. The generated asset output remained ignored. The temporary package inspection directory was removed after docs checks.
- The focused contract set passed: 223 tests, 0 failures. The docs build passed with `--warnings-as-errors`.

## User Setup Required

None.

## Next Phase Readiness

Plan 06 is complete. The milestone orchestrator can continue with the remaining Phase 263 work; no package publication or external action was performed.

---
*Phase: 263-public-surfaces-and-release-narrative*
*Completed: 2026-11-17*

## Self-Check: PASSED

- All four plan commits are present in history.
- The summary file exists at the path specified by `263-06-PLAN.md`.
- `brandbook/` is absent and the package inspection output was cleaned.
