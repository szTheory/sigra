---
phase: 263-public-surfaces-and-release-narrative
plan: "01"
subsystem: docs
tags: [exdoc, hex, branding, typography, package-assets]

# Dependency graph
requires:
  - phase: 261-tokens-type-logo-favicon-and-contrast
    provides: Pinned brand assets and the contrast calculation helper.
  - phase: 262-words-and-layout
    provides: Approved public copy and Phase 263 decisions.
provides:
  - Packaged, theme-aware ExDoc favicon and stylesheet assets with copied WOFF2 fonts.
  - Approved Hex package description and canonical package links.
affects: [263-06, hexdocs, package-metadata]

# Actuals use chars/4 over the realized text diff; binary font payloads are excluded by git diff.
actuals:
  tokens: 4006
  tasks: 3
  commits: 3
plan_head_before: e8f23eac4407767cdacecb33115c91a1580b4f59
plan_head_after: b2a6dd2771e70121fa014d51d5a55286c9edb22d

# Tech tracking
tech-stack:
  added: []
  patterns:
    - Package ExDoc assets beneath the existing docs/ inclusion boundary and expose them through ExDoc assets mappings.
    - Keep authored docs CSS as an extension of pinned brand CSS and calculate its contrast from the copied file.

key-files:
  created:
    - docs/assets/brand/favicon.svg
    - docs/assets/brand/sigra-exdoc.css
    - docs/assets/fonts/fonts.css
    - docs/assets/fonts/sans.woff2
    - docs/assets/fonts/mono.woff2
    - test/sigra/brand/package_metadata_test.exs
  modified:
    - mix.exs
    - test/sigra/brand/vendored_assets_test.exs

key-decisions:
  - "Keep the existing Mermaid head markup and route the copied stylesheet through its HTML head hook."
  - "Keep the package.files boundary unchanged and source docs assets from the included docs/ tree."
  - "Use the exact approved Hex description and preserve the canonical Changelog, Documentation, and GitHub links."

requirements-completed: [BPUB-02, BPUB-03]
coverage:
  - id: D1
    description: "ExDoc serves the theme-aware favicon and copied stylesheet from packaged docs assets while retaining the Mermaid hook and package boundary."
    requirement: BPUB-02
    verification:
      - kind: other
        ref: "Task 1 static path, copy parity, and package.files checks"
        status: pass
      - kind: unit
        ref: "test/sigra/brand/vendored_assets_test.exs — packaged ExDoc asset path contract"
        status: pass
    human_judgment: false
  - id: D2
    description: "Copied WOFF2 assets and ExDoc CSS implement the approved light, dark, and system typography, code colors, and visible focus contrast."
    requirement: BPUB-02
    verification:
      - kind: unit
        ref: "HEX_HOME=/private/tmp/sigra-phase262-hex-home mix test test/sigra/brand/vendored_assets_test.exs"
        status: pass
      - kind: other
        ref: "Source/copy cmp checks for fonts.css, sans.woff2, mono.woff2, and favicon.svg"
        status: pass
    human_judgment: false
  - id: D3
    description: "Hex package metadata uses the approved description and canonical links without changing the files boundary."
    requirement: BPUB-03
    verification:
      - kind: unit
        ref: "HEX_HOME=/private/tmp/sigra-phase262-hex-home mix test test/sigra/brand/package_metadata_test.exs"
        status: pass
      - kind: other
        ref: "Task 3 static description and package.files comparison"
        status: pass
    human_judgment: false

# Metrics
duration: 9min
completed: 2026-11-17
status: complete
---

# Phase 263 Plan 01: ExDoc Assets and Package Metadata Summary

**Packaged theme-aware ExDoc branding and approved Hex metadata through the existing docs boundary**

## Performance

- **Duration:** 9 min
- **Started:** 2026-11-17T18:30:24Z
- **Completed:** 2026-11-17T18:39:55Z
- **Tasks:** 3
- **Files modified:** 8

## Accomplishments

- Routed the copied SVG favicon and stylesheet through ExDoc while retaining the Mermaid HTML head block and both `assets` mappings.
- Packaged the copied font CSS and WOFF2 files, and added CSS contracts for light/dark/system colors, typography, syntax tokens, and focus contrast.
- Set the approved Hex description and pinned the canonical changelog, documentation, and GitHub links.

## Task Commits

1. **Task 1: Trace copied ExDoc CSS and favicon through the configured asset path** - `310eac818` (feat)
2. **Task 2: Apply approved docs typography and copy its web fonts** - `58d399eb7` (feat)
3. **Task 3: Set the approved Hex description and verify package links** - `b2a6dd277` (feat)

## Files Created/Modified

- `mix.exs` - ExDoc paths and approved package description; package links and files remain canonical.
- `docs/assets/brand/favicon.svg` - Theme-aware packaged favicon copied from `brand/`.
- `docs/assets/brand/sigra-exdoc.css` - Brand code colors plus theme-aware docs typography, page surfaces, links, and focus treatment.
- `docs/assets/fonts/fonts.css`, `sans.woff2`, and `mono.woff2` - Packaged web font definitions and font files copied from `brand/`.
- `test/sigra/brand/vendored_assets_test.exs` - Source/copy, ExDoc route, style-value, and contrast contracts.
- `test/sigra/brand/package_metadata_test.exs` - Approved description, canonical links, and package-files contract.

## Decisions Made

- Kept ExDoc's existing Mermaid hook and added the stylesheet link alongside it.
- Preserved the `package.files` expression and placed package assets beneath `docs/`.
- Used only the approved one-line Hex description and canonical link destinations.

## Deviations from Plan

None - plan executed as written.

## Issues Encountered

The first asset-contract runs exposed mistakes in the new CSS selector reader and selector occurrence indexes. The helper and assertions were corrected; the focused asset/style test then passed.

## User Setup Required

None - no external service configuration required.

## Next Phase Readiness

The ExDoc asset route and package metadata contracts are ready for the later generated-doc and unpacked-package checks in plan 263-06. No build or package inspection was run here, as the phase plan assigns those checks to that later gate.

---
*Phase: 263-public-surfaces-and-release-narrative*
*Completed: 2026-11-17*

## Self-Check: PASSED

- Summary file exists at the requested phase path.
- Task commits `310eac818`, `58d399eb7`, and `b2a6dd277` exist in the current branch history.
