---
phase: "263"
slug: "public-surfaces-and-release-narrative"
status: approved
shadcn_initialized: false
preset: none
created: "2026-11-17"
---

# Phase 263 — UI Design Contract

> Visual and interaction contract for public README and HexDocs surfaces. Identity values and assets are governed by `brand/`; this spec applies them to this phase's published documentation inputs.

---

## Design System

| Property | Value |
|----------|-------|
| Tool | none — static Markdown and ExDoc; no application component system |
| Preset | not applicable |
| Component library | none |
| Icon library | none; use the approved logo and favicon assets only |
| Font | Instrument Sans for reading text and headings; Red Hat Mono for code; system fallbacks are `system-ui, sans-serif` and `ui-monospace, monospace` |

The canonical source is `brand/BRAND.md`, `brand/brand.json`, and `brand/tokens.json` (locked by Phase 263 context D-01, D-04, D-05). Keep the source brand tree unchanged. Preserve ExDoc's navigation, controls, and document structure while applying the approved identity, typography, favicon, and complete light/dark palette to its page, sidebar, search, settings, tabs, and reading surfaces.

---

## Spacing Scale

Declared values (multiples of 4):

| Token | Value | Usage |
|-------|-------|-------|
| xs | 4px | Tight inline gaps |
| sm | 8px | Compact text and code spacing |
| md | 16px | Default body rhythm |
| lg | 24px | Content block separation |
| xl | 32px | Section separation |
| 2xl | 48px | Major page section breaks |
| 3xl | 64px | Page-level separation |

Exceptions: Preserve ExDoc's responsive layout and spacing; do not add competing docs chrome. The theme-specific README lockup is its single visible page heading at the approved 260px width; keep ExDoc's text title only in page metadata and navigation.

---

## Typography

Use exactly these three sizes and two weights on phase-owned docs typography. Use Instrument Sans for prose and headings, Red Hat Mono for code, with the system fallbacks listed above.

| Role | Size | Weight | Line Height |
|------|------|--------|-------------|
| Body / descriptor | 16px | Regular (400) | 1.55 (25px) |
| Code | 13px | Regular (400) | 1.5 (20px) |
| Heading | 28px | Bold (700) | 1.2 (34px) |

For longer titles or announcement headings, allow normal wrapping and use the 28px heading treatment; do not introduce a fourth size. This phase does not add a large display treatment to README or HexDocs.

---

## Color

The 60/30/10 split guides authored identity areas. GitHub keeps its own chrome; ExDoc's shell uses the same approved tokens as its article so its navigation and controls do not fall back to ExDoc's unrelated blue palette. Use token values from `brand/tokens.json`.

| Role | Value | Usage |
|------|-------|-------|
| Dominant (60%), light | Paper `#F7F3EE` | Light theme page background |
| Dominant (60%), dark | Char `#17120F` | Dark theme page background |
| Secondary (30%), light | White `#FFFFFF`, Soot `#1F1A17` | Content surfaces and primary text |
| Secondary (30%), dark | Char Surface `#221B17`, Chalk `#F3EEE8` | Content surfaces and primary text |
| Accent (10%), light | Kiln `#C2410C`; Kiln Deep `#9A3412` | Kiln only for the logo square; Kiln Deep for links and keyboard focus |
| Accent (10%), dark | Kiln Bright `#F08A55` | Logo square, links, and keyboard focus |
| Code ground and text, light | `#EFE8DE` / `#1F1A17` | ExDoc fenced code background and default token text |
| Code ground and text, dark | `#120E0C` / `#F3EEE8` | ExDoc fenced code background and default token text |
| Destructive | none | This phase adds no destructive controls |

Accent reserved for: the logo square in the theme-matched lockup, links, and visible keyboard focus. Do not use the logo square as a bullet or pattern. Use Kiln Deep for light-theme text links and Kiln Bright for dark-theme links; do not use Kiln small text on light backgrounds. Dividing lines must not be the sole indication of control boundaries.

Code token colors are fixed by `brand/tokens.json`: comments `#6B6057` / `#A99C91`, keywords `#9A3412` / `#F4A27C`, strings `#2C5F9E` / `#7FB0E8`, and atoms/numbers `#1F6A8A` / `#6FC0E0` (light / dark). They apply to ExDoc syntax tokens only; inline code remains uncolored by the custom code stylesheet.

---

## Copywriting Contract

| Element | Copy |
|---------|------|
| Primary CTA | `Install Sigra` — link to the existing installation guide and show the approved dependency/installer path |
| Empty state heading | Not applicable: README and reference docs are static content, with no empty collection or form state |
| Empty state body | Not applicable: no data-dependent surface in this phase |
| Error state | Not applicable: no phase-owned submit or data-loading interaction; preserve useful authored fallback text for broken images through meaningful `alt` text |
| Destructive confirmation | None: this phase adds no destructive action |

Identity copy is exact and remains outside the logo: tagline `Phoenix auth you own and can still update.` (sentence case, with period); descriptor `Production-minded authentication for Phoenix 1.8+`. Place the tagline immediately after the README lockup as its own bold line, then the descriptor on the next line. In all surfaces, do not add either line inside, over, or as part of the typemark. Use `Sigra` in prose and `sigra` only for the logo, package, and commands. Call the demo `Tasklane`.

README visual hierarchy: the approved lockup is the primary visual anchor, followed by the tagline, descriptor, and `Install Sigra` action; ordinary explanatory content follows. Do not add hero art, a frame, or decorative chrome around the lockup.

---

## UI Considerations

Applicable state considerations resolved: 2 covered, 1 backstop, 5 dismissed as not applicable to static README/HexDocs content.

| Category | Element(s) | Status | Resolution / Reason |
|----------|------------|--------|---------------------|
| populated | static README and docs content | ✅ covered | Render the complete authored article and preserve headings, lists, links, tables, and fenced code through Markdown/ExDoc conversion. |
| long-text | headings, prose, links, code examples | ✅ covered | Long headings and prose wrap without clipping; long URLs and inline code remain reachable; fenced code uses ExDoc's horizontal overflow behavior. |
| overflow | ExDoc navigation, long code blocks | 🧪 backstop | Generated docs must remain readable at narrow viewport widths; fenced code may scroll horizontally without widening or clipping the page. Verify the generated docs layout in the required real ExDoc build. |
| empty | static content | dismissed | No collection, form, or data-dependent surface can be empty; empty-state UI is not applicable. |
| loading | static content and assets | dismissed | No phase-owned asynchronous data or interaction is introduced; ExDoc/browser asset loading retains the existing behavior. |
| error | static content and assets | dismissed | No phase-owned request or submission exists; README logo fallback is the light `<img>` source with `alt="Sigra"`. |
| partial | static content | dismissed | Content is authored as complete static documents; no partial records or progressive entry state exists. |
| zero-one-many | static content | dismissed | There is no repeating data collection whose rendering varies by item count. |

---

## Acceptance Criteria

### README lockup and copy

- The README starts with one theme-aware `<picture>` lockup: a dark SVG source selected by `prefers-color-scheme` and a light SVG fallback, displayed at 260px with `alt="Sigra"`. It is the single visible title; do not add a separate text `# Sigra` heading above or below it. ExDoc exposes the picture as a heading and keeps the project name in page metadata and navigation. GitHub sanitizes the custom heading role but retains the image's meaningful alternative text.
- Both image URLs are absolute GitHub URLs pinned to immutable Phase 262 merge SHA `8ab038970c64a11a0eec3cd688b791ac31695209`. The generated ExDoc page also renders one visible logo heading, constrained to 260px maximum width.
- The tagline and descriptor appear as separate plain-text lines immediately after the one logo heading, in that order and with exact punctuation/capitalization. Neither is embedded in the logo artwork.
- The demo is named Tasklane. README examples use Sigra vocabulary and approved claims; the lexicon and claims contracts pass.
- The social card is referenced in repository documentation. GitHub social-preview metadata is an operator follow-up, not a release gate or UI change in this phase.

### ExDoc light/dark identity and code

- ExDoc has no `logo:` typemark option. It uses the theme-aware favicon SVG from the packaged docs assets and renders without a broken favicon reference.
- The custom ExDoc stylesheets are served through the existing head hook. The brand stylesheet remains byte-identical to its pinned source; a project-owned shell layer applies the palette to ExDoc's sidebar, search, settings, tabs, controls, and article in light and dark modes using ExDoc's selected theme state.
- The visible code background, default code text, comments, keywords, strings, and atoms/numbers use the light/dark pairs listed in the Color section. Inline code keeps its syntax color while its surface follows the brand code ground.
- Keep the existing pinned Mermaid script/head block intact while adding the stylesheet. The generated docs build completes with `mix docs --warnings-as-errors` and its output is inspected in both ExDoc light and dark modes.
- When custom fonts are copied for docs, use the brand's web WOFF2 assets and CSS with system fallbacks; do not include TTF font files in the Hex package. Body and heading hierarchy follows the Typography table.
- All small text/link pairs meet the brand's 4.5:1 contrast target, and visible focus meets the brand's 3:1 non-text target against the page surface. Color is never the only means of conveying meaning. The README lockup uses the correct theme drawing rather than an inverted or recolored asset.

### Assets and unchanged package boundary

- Package-required favicon, stylesheet, logo, and refreshed screenshots are copied under an already included path; ExDoc `assets:` exposes the intended docs assets.
- Asset copies match their `brand/` source files byte-for-byte where copied. The source `brand/` tree is not edited.
- `mix.exs` `package.files` remains byte-for-byte unchanged. An unpacked Hex package contains no `brand/` source tree and no `.ttf` files; package assets resolve from included paths.
- `brandbook/` is removed only after live references, asset consumers, and guards point to the active brand source or packaged docs assets; the accessibility guard targets the active identity page.

### Public wording and release boundary

- The upgrade guide includes ownership lanes, the exact message-ID rename table, and token-value table. Primary-path guides use approved vocabulary and Sigra dependency examples use `~> 1.7.1` per the locked phase decision.
- Public descriptions stay within the approved brand copy and claims register. No trademark or unregistered-enumeration-safety claim is introduced.
- The announcement is the last authored artifact, remains a local draft, passes lexicon and claims checks, and contains no trademark symbol. No release, tag, push, merge, package publication, Hex retirement, or announcement publication is part of this contract.

---

## Registry Safety

Not applicable: no component registry or third-party UI blocks are used.

---

## Checker Sign-Off

- [x] Dimension 1 Copywriting: PASS
- [x] Dimension 2 Visuals: PASS — README visual hierarchy is explicit.
- [x] Dimension 3 Color: PASS
- [x] Dimension 4 Typography: PASS
- [x] Dimension 5 Spacing: PASS
- [x] Dimension 6 Registry Safety: PASS
- [x] Dimension 7 Inventory Provenance: PASS — Tool is none; no component inventory applies

**Approval:** APPROVED — 7/7 dimensions passed on 2026-11-17; the UI consideration probe resolved 8/8 applicable states (2 explicit, 1 backstop, 5 dismissed with reasons).
