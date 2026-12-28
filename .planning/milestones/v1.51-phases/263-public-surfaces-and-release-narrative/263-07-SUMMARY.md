---
phase: 263-public-surfaces-and-release-narrative
plan: "07"
subsystem: docs
tags: [release-notes, brand, claims, privacy]

# Dependency graph
requires:
  - phase: 263-public-surfaces-and-release-narrative
    provides: Approved README, upgrade guide, package assets, and verified ExDoc build.
provides:
  - Local v1.51 announcement draft checked against approved vocabulary, claims, and name rules.
  - Social-preview delivery handoff with a pinned asset URL and separately approved operator step.
affects: [release-narrative, social-preview]

# Actuals use chars/4 over the realized text diff; binary payloads are excluded.
actuals:
  tokens: 1406
  tasks: 1
  commits: 2
plan_head_before: 970380b2f20e4d5302ebe572271b2a003fa6bb9b
plan_head_after: 841562235c07319edc54c191949377c1ff5c22ce

# Tech tracking
tech-stack:
  added: []
  patterns:
    - Run existing vocabulary, public-claim, name-clearance, and privacy contracts over local announcement copy.
    - Keep social-preview configuration as a recorded operator handoff with explicit approval required.

key-files:
  created:
    - .planning/phases/263-public-surfaces-and-release-narrative/263-DELIVERY.md
    - docs/launch/v1.51/announcement.md
  modified:
    - scripts/brand/check-public-diff-privacy.pl
    - test/sigra/brand/vocabulary_docs_test.exs
    - test/sigra/brand/claims_docs_test.exs
    - test/sigra/brand/name_clearance_test.exs

key-decisions:
  - "Keep the social preview setting deferred until a separately approved release and operator action."
  - "Construct synthetic privacy-test email controls from fragments so the privacy helper does not match its own diff."

requirements-completed: [BPUB-04, BREL-02]

coverage:
  - id: D1
    description: "The local delivery note records the pinned social-card URL and deferred GitHub setting action."
    requirement: BPUB-04
    verification:
      - kind: other
        ref: "Delivery note path, exact URL, settings path, approval phrase, and diff checks"
        status: pass
    human_judgment: false
  - id: D2
    description: "The release announcement remains a local draft and passes existing brand vocabulary, claim, name, and privacy checks."
    requirement: BREL-02
    verification:
      - kind: unit
        ref: "test/sigra/brand/vocabulary_docs_test.exs, claims_docs_test.exs, name_clearance_test.exs"
        status: pass
      - kind: other
        ref: "perl scripts/brand/check-public-diff-privacy.pl 8ab038970c64a11a0eec3cd688b791ac31695209 --include docs/launch/v1.51/announcement.md"
        status: pass
    human_judgment: false

# Metrics
duration: 7min
completed: 2026-11-17
status: complete
---

# Phase 263 Plan 07: Local Release Announcement Summary

**Recorded the deferred social-preview handoff and created a locally marked v1.51 announcement draft as the final product artifact.**

## Performance

- **Duration:** 7 min
- **Started:** 2026-11-17T19:57:11Z
- **Completed:** 2026-11-17T20:04:35Z
- **Tasks:** 1
- **Files modified:** 6

## Accomplishments

- Added the pinned social-card URL and a GitHub Social preview operator step that requires separate approval.
- Wrote the announcement draft after the package and docs gates completed, linking to the upgrade guide and repository social card.
- Extended the existing vocabulary, unbounded-claim, and name-clearance contracts to scan the draft.
- Fixed the privacy helper’s synthetic email controls so the complete diff can pass its own non-test-email scan.

## Task Commits

1. **Task 1: Record the delivery handoff and write the local announcement draft** - `841562235` (docs)

### Auto-fix commit

- `9e59bb77b`: Construct synthetic privacy email controls from fragments to prevent self-matching.

## Files Created/Modified

- `.planning/phases/263-public-surfaces-and-release-narrative/263-DELIVERY.md` - Pinned social-card URL and deferred operator instructions.
- `docs/launch/v1.51/announcement.md` - Local-only release announcement draft.
- `scripts/brand/check-public-diff-privacy.pl` - Non-self-matching planted email controls.
- `test/sigra/brand/vocabulary_docs_test.exs` - Runs the existing lexicon scanner against the announcement.
- `test/sigra/brand/claims_docs_test.exs` - Includes the announcement in the unbounded-claim sweep.
- `test/sigra/brand/name_clearance_test.exs` - Requires local-draft labeling and rejects trademark/owner claims in the announcement.

## Decisions Made

- GitHub Social preview metadata remains a future operator step after separate release approval.
- The announcement uses the approved short product description, links to the adopter upgrade guide and repository social card, and is explicitly marked as a local draft.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] Removed self-matching email literals from the privacy helper**

- **Found during:** Task 1, dynamic privacy-gate verification.
- **Issue:** The helper’s positive-control email literals were themselves added lines matching the non-test-email rule.
- **Fix:** Constructed synthetic addresses from string fragments while preserving the same positive and `.test` exception controls.
- **Files modified:** `scripts/brand/check-public-diff-privacy.pl`.
- **Verification:** Perl syntax check, self-controls, full privacy scan after commits, and all focused text contracts passed.
- **Committed in:** `9e59bb77b`.

**Total deviations:** 1 auto-fixed (1 bug).
**Impact on plan:** Required for the privacy gate to validate the complete diff without flagging its own test control. No product-scope expansion.

## Issues Encountered

- The first privacy-gate run failed on the helper’s planted email controls. The helper was corrected, and the gate passed against the complete product diff, commit messages, and included announcement.

## User Setup Required

None. No GitHub setting or external service was changed.

## Next Phase Readiness

- The announcement and social-preview handoff are ready for local review.
- Publishing the announcement, setting repository social-preview metadata, or any release action still requires separate explicit approval.

---
*Phase: 263-public-surfaces-and-release-narrative*
*Completed: 2026-11-17*

## Self-Check: PASSED

- Delivery note and announcement files exist at the planned paths.
- Task commit `841562235` and privacy-helper fix commit `9e59bb77b` are ancestors of the current branch head.
- The recorded plan head range contains two commits, matching `git rev-list --count`.
