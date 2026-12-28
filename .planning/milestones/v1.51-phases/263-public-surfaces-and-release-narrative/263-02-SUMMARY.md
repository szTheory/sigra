---
phase: 263-public-surfaces-and-release-narrative
plan: "02"
subsystem: docs
tags: [exdoc, brand-assets, screenshots, vendored-assets]

# Dependency graph
requires:
  - phase: 261-tokens-type-logo-favicon-and-contrast
    provides: Approved, pinned identity artwork and assets.
  - phase: 263-public-surfaces-and-release-narrative
    provides: ExDoc package asset mapping and public README reference.
provides:
  - Byte-identical package-local copies of the approved light/dark lockups, social card, and four showcase screenshots.
  - Showcase and README links that resolve to the copied docs assets.
affects: [hexdocs, package-assets, public-docs]

# Actuals use chars/4 over the realized text diff; binary asset payloads are excluded.
actuals:
  tokens: 1259
  tasks: 3
  commits: 3
plan_head_before: cb3b46a6b696d3f9d9f9fd2533c9f22629750cfc
plan_head_after: 7091fbd841122d1e8f9d6d4fca9b0d19f06dcfe5

# Tech tracking
tech-stack:
  added: []
  patterns:
    - Keep copied brand and screenshot bytes identical to their tracked sources.
    - Point guide images at package-local assets and contract-test both reference and file presence.

key-files:
  created:
    - docs/assets/brand/sigra-lockup-light.svg
    - docs/assets/brand/sigra-lockup-dark.svg
    - docs/assets/brand/social-card-1280x640.png
    - docs/assets/screenshots/admin-user-detail-demo-showcase-chromium.png
    - docs/assets/screenshots/admin-user-list-demo-showcase-chromium.png
    - docs/assets/screenshots/audit-explorer-demo-showcase-chromium.png
    - docs/assets/screenshots/demo-credentials-demo-showcase-chromium.png
  modified:
    - README.md
    - guides/introduction/demo-showcase.md
    - test/sigra/brand/vendored_assets_test.exs

key-decisions:
  - "Use the plan's canonical social-card destination and align the previously committed README link to it."
  - "Copy tracked screenshots as-is; keep captions and alt text unchanged."

requirements-completed: [BPUB-04]
coverage:
  - id: D1
    description: "Approved theme lockups and social card are included under docs/assets/brand and byte-identical to their pinned sources."
    requirement: BPUB-04
    verification:
      - kind: other
        ref: "cmp checks for light lockup, dark lockup, and social card sources"
        status: pass
      - kind: unit
        ref: "test/sigra/brand/vendored_assets_test.exs — byte parity and README social-card reference"
        status: pass
    human_judgment: false
  - id: D2
    description: "All four showcase screenshots are copied beneath docs/assets and referenced from the guide at their packaged paths."
    requirement: BPUB-04
    verification:
      - kind: other
        ref: "cmp checks for all four tracked screenshots and guide-path checks"
        status: pass
      - kind: unit
        ref: "HEX_HOME=/private/tmp/sigra-phase262-hex-home mix test test/sigra/brand/vendored_assets_test.exs"
        status: pass
    human_judgment: false

# Metrics
duration: 5min
completed: 2026-11-17
status: complete
---

# Phase 263 Plan 02: Package-Local Brand and Showcase Assets Summary

**Packaged approved logos and the social card with byte-verified showcase screenshots for ExDoc.**

## Performance

- **Duration:** 5 min
- **Started:** 2026-11-17T19:06:58Z
- **Completed:** 2026-11-17T19:11:48Z
- **Tasks:** 3
- **Files modified:** 10

## Accomplishments

- Copied the approved light and dark lockups and social card beneath `docs/assets/brand/`.
- Copied all four tracked showcase screenshots beneath `docs/assets/screenshots/` and extended the source-to-copy parity table.
- Updated the showcase guide to reference the packaged screenshot paths, preserving its captions and alt text.
- Added checks that the README social-card link and all four guide screenshot references resolve to files in the package-local docs tree.

## Task Commits

1. **Task 1: Copy the approved lockups and social card into the ExDoc asset tree** - `e64feef55` (feat)
2. **Task 2: Copy all showcase screenshots into package-included docs assets** - `60d1bd0b0` (feat)
3. **Task 3: Point the showcase guide at the packaged screenshot copies** - `7091fbd84` (docs)

## Files Created/Modified

- `docs/assets/brand/sigra-lockup-light.svg` and `sigra-lockup-dark.svg` - approved, byte-identical theme lockups.
- `docs/assets/brand/social-card-1280x640.png` - approved, byte-identical social card.
- `docs/assets/screenshots/` - four package-local byte-identical copies of the tracked showcase screenshots.
- `README.md` - social-card reference aligned with the canonical copied filename.
- `guides/introduction/demo-showcase.md` - image URLs now use the ExDoc-mapped `assets/screenshots/` path.
- `test/sigra/brand/vendored_assets_test.exs` - source parity, social-card link, and screenshot destination contracts.

## Decisions Made

- Kept the planned canonical destination `social-card-1280x640.png`; updated the README reference because its earlier `sigra-social-card-1280x640.png` target did not match the planned destination.
- Reused the existing tracked showcase images. No screenshot regeneration or source asset editing was needed.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 3 - Blocking issue] Align README social-card link with the planned package filename**
- **Found during:** Task 1
- **Issue:** README already linked to `docs/assets/brand/sigra-social-card-1280x640.png`, while the plan's canonical asset destination is `docs/assets/brand/social-card-1280x640.png`; the existing link would remain broken after the planned copy.
- **Fix:** Updated the README link to the canonical package path and added a test asserting the reference and target file exist.
- **Files modified:** `README.md`, `test/sigra/brand/vendored_assets_test.exs`
- **Verification:** README reference test passed in the focused 41-test run.
- **Committed in:** `e64feef55`

**Total deviations:** 1 auto-fixed (blocking path mismatch)
**Impact on plan:** Necessary to keep the existing public README reference valid while using the approved plan artifact path; no scope change to identity or GitHub settings.

## Issues Encountered

The first path inspection exposed the README filename mismatch described above. The link and its contract were corrected before the final focused test.

## User Setup Required

None - no external service configuration required.

## Next Phase Readiness

The package-local copies and guide paths are ready for plan 263-06's privacy, archive, and generated-docs boundary checks. The Hex archive and docs build were not run here; plan 263-06 owns those checks after all public content is complete.

---
*Phase: 263-public-surfaces-and-release-narrative*
*Completed: 2026-11-17*

## Self-Check: PASSED

- Summary file and all seven copied assets exist.
- Task commits `e64feef55`, `60d1bd0b0`, and `7091fbd84` are ancestors of the current plan head.
