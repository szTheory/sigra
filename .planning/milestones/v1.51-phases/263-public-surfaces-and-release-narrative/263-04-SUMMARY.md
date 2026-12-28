---
phase: 263-public-surfaces-and-release-narrative
plan: "04"
subsystem: docs
tags: [upgrade-guide, vocabulary, release-notes, brand]

# Dependency graph
requires:
  - phase: 261-tokens-type-logo-favicon-and-contrast
    provides: Reviewed old-to-new token value table.
  - phase: 262-words-and-layout
    provides: Exact generated-auth msgid rename table.
provides:
  - v1.51 adopter upgrade guidance with ownership lanes and exact generated message and token changes.
  - Vocabulary-aligned primary introduction guides with explicit lexicon-scan coverage.
affects: [public-documentation, release-narrative, adopter-upgrades]

# Actuals use chars/4 over the realized text diff. Includes the plan's requirement status update.
actuals:
  tokens: 5645
  tasks: 2
  commits: 2
plan_head_before: f8c2fc293bcca4b6fbb18f334f1acb3e2cc5c429
plan_head_after: 9edd2c5bc91bb080a9e590c6f951abe65fbd4cf0

# Tech tracking
tech-stack:
  added: []
  patterns:
    - Contract-test public migration tables by required headings, row counts, and representative exact values.
    - Pin the three primary guide paths in the existing lexicon scan contract.

key-files:
  created:
    - guides/introduction/upgrading-to-v1.51.md
  modified:
    - guides/introduction/first-hour.md
    - guides/introduction/getting-started.md
    - guides/introduction/installation.md
    - test/sigra/brand/policy_docs_test.exs
    - test/sigra/brand/copy_contract_test.exs
    - test/fixtures/brand/copy-baseline.json
    - .planning/REQUIREMENTS.md

key-decisions:
  - "Reproduced all 10 generated msgid rows and 44 token rows from their reviewed phase tables, checking exact cell equality before tests."
  - "Changed prose to sign-in/sign-out and generated-code vocabulary while keeping route paths, code spans, and existing link destinations intact."
  - "Used CopyContractTest for explicit primary-guide lexicon coverage because VocabularyDocsTest covers the admin glossary rather than the intro-guide source list."

requirements-completed: [BREL-01, BPUB-06]

coverage:
  - id: D1
    description: "The v1.51 guide documents ownership actions and the exact generated msgid and admin-token migrations."
    requirement: BREL-01
    verification:
      - kind: other
        ref: "Exact table-cell comparison against 262-MSGID-RENAME-TABLE.md and 261-TOKEN-MIGRATION.md; 10 msgid rows and 44 token rows matched."
        status: pass
      - kind: unit
        ref: "HEX_HOME=/private/tmp/sigra-phase262-hex-home mix test test/sigra/brand/policy_docs_test.exs — 20 tests passed."
        status: pass
    human_judgment: false
  - id: D2
    description: "The first-hour, getting-started, and installation guides use approved vocabulary without changing documented runnable identifiers or routes."
    requirement: BPUB-06
    verification:
      - kind: other
        ref: "Code-span set and existing Markdown link-destination comparisons; Sigra pin check and git diff --check."
        status: pass
      - kind: unit
        ref: "HEX_HOME=/private/tmp/sigra-phase262-hex-home mix test test/sigra/brand/vocabulary_docs_test.exs test/sigra/brand/install_snippet_test.exs test/sigra/brand/copy_contract_test.exs — 115 tests passed."
        status: pass
    human_judgment: false

# Metrics
duration: 14min
completed: 2026-11-17
status: complete
---

# Phase 263 Plan 04: Upgrade guidance and primary-path vocabulary

**v1.51 adopter guide with exact message and token migrations, plus vocabulary-aligned introduction guides**

## Performance

- **Duration:** 14 min
- **Started:** 2026-11-17T19:13:25Z
- **Completed:** 2026-11-17T19:27:12Z
- **Tasks:** 2
- **Files modified:** 8

## Accomplishments

- Added an upgrade guide covering the library-owned, generated, and host-owned lanes, with all 10 Phase 262 msgid changes and all 44 Phase 261 token rows.
- Contract-tested the guide's section order, ownership lanes, table headings, row counts, and representative migration values.
- Updated the first-hour, getting-started, and installation prose to use the approved sign-in/sign-out and generated-code vocabulary.
- Explicitly included all three primary guides in the lexicon source-list contract and removed the single stale baseline hit caused by the wording correction.
- Marked BREL-01 and BPUB-06 complete in REQUIREMENTS.md.

## Task Commits

Each task was committed atomically:

1. **Task 1: Write and contract-test the complete v1.51 adopter upgrade guide** — `b1aa30094` (docs)
2. **Task 2: Align the primary installation path with approved vocabulary** — `9edd2c5bc` (docs)

## Files Created/Modified

- `guides/introduction/upgrading-to-v1.51.md` — adopter ownership guidance and exact generated message/token changes.
- `guides/introduction/first-hour.md` — approved sign-in wording and v1.51 upgrade link.
- `guides/introduction/getting-started.md` — approved sign-in/sign-out and generated-code wording.
- `guides/introduction/installation.md` — approved vocabulary while preserving commands and identifiers.
- `test/sigra/brand/policy_docs_test.exs` — ordered sections and migration table contract.
- `test/sigra/brand/copy_contract_test.exs` — explicit primary-guide lexicon source-list checks.
- `test/fixtures/brand/copy-baseline.json` — removed one obsolete entry after the copy was corrected.
- `.planning/REQUIREMENTS.md` — completed BREL-01 and BPUB-06.

## Decisions Made

- Copied every migration row's old/new values from the reviewed Phase 261 and 262 tables; kept `kept`, `inherited`, `none`, and `n/a` semantics explicit for adopters.
- Preserved every existing inline code span and link destination in the primary guides; the only added destination is the new v1.51 guide.
- Added the guide path contract to CopyContractTest, which owns the lexicon scanner's source-list checks. VocabularyDocsTest is specifically the admin-glossary reconciliation contract and does not scan introduction guides.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 3 - Blocking] Point primary-guide vocabulary coverage at the actual lexicon contract**
- **Found during:** Task 2 (Align the primary installation path with approved vocabulary)
- **Issue:** The plan listed `vocabulary_docs_test.exs` for the primary-guide source list, but that test covers the admin glossary; the live lexicon scanner is guarded by `copy_contract_test.exs`.
- **Fix:** Added explicit membership assertions for the three primary guide paths to CopyContractTest. Replacing one existing disfavored “managed” phrase with “configured” made its exact lexicon baseline entry stale, so removed only that entry while keeping the baseline shrink-only.
- **Files modified:** `test/sigra/brand/copy_contract_test.exs`, `test/fixtures/brand/copy-baseline.json`, `guides/introduction/installation.md`
- **Verification:** The planned vocabulary and install-pin tests plus CopyContractTest passed (115 tests); JSON parsing and `git diff --check` passed.
- **Committed in:** `9edd2c5bc` (part of Task 2 commit)

---

**Total deviations:** 1 auto-fixed (Rule 3 - Blocking)
**Impact on plan:** The test now exercises the actual lexicon scanner contract, and the only baseline update removes a hit that no longer exists. No runtime or identifier changes.

## Issues Encountered

- The first CopyContractTest run correctly rejected the old baseline line after the wording correction. Removed exactly that stale line and reran the focused contracts successfully.

## User Setup Required

None — no external service configuration required.

## Next Phase Readiness

The adopter guide and primary-path copy are ready for plan 263-06's source retirement and final package/docs gates. No routes, function names, configuration keys, or auth behavior changed.

## Self-Check: PASSED

- Summary file exists at the requested path.
- Task commits `b1aa30094` and `9edd2c5bc` are ancestors of the current branch head.
- `git diff --check HEAD` passes.

---
*Phase: 263-public-surfaces-and-release-narrative*
*Completed: 2026-11-17*
