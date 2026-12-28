# Phase 263: Public Surfaces and Release Narrative - Pattern Map

**Mapped:** 2026-11-17
**Files analyzed:** 20 primary files/groups (plus generated package copies)
**Analogs found:** 17 / 20

## File Classification

| New/Modified File | Role | Data Flow | Closest Analog | Match Quality |
|-------------------|------|-----------|----------------|---------------|
| `README.md` | public documentation | request-response/static | `brand/assets/readme/header-snippet.html`; current `README.md` | exact structure / role-match copy |
| `mix.exs` | config | transform/build-package | existing `docs/` options and `package/0` | exact |
| `docs/assets/brand/*` (favicon, logos, CSS, fonts/screenshots as selected) | static assets | file-I/O | `brand/assets/**` sources | role-match; no package-copy analog |
| `guides/introduction/upgrading-to-v1.51.md` (or phase-selected upgrade-guide path) | documentation | static | `guides/reference/brand-compatibility.md`; `guides/introduction/upgrading-to-v1.0.md` | role-match |
| `guides/reference/brand-compatibility.md` | documentation | static | same file; `test/sigra/brand/policy_docs_test.exs` | exact |
| Primary-path guides with revised copy or Sigra pins (`guides/**/*.md`, `docs/**/*.md`, `priv/templates/**/*`) | documentation/templates | static / transform | `README.md`; `test/sigra/brand/install_snippet_test.exs`; `claims_docs_test.exs` | role-match |
| `lib/sigra/auth.ex`, `lib/sigra/error.ex`, `lib/sigra/lockout.ex` | library modules (moduledoc only) | request-response docs | `test/sigra/brand/claims_docs_test.exs`; current module docs | role-match |
| `test/fixtures/brand/public-surfaces.json` | test fixture / registry | transform | same JSON registry; `test/sigra/brand/name_clearance_test.exs` | exact |
| `test/sigra/brand/install_snippet_test.exs` | test | transform | same file | exact |
| `test/sigra/brand/vendored_assets_test.exs` | test | file-I/O | same file; `test/sigra/brand/logo_contract_test.exs` | exact |
| `test/sigra/brand/claims_docs_test.exs` | test | transform | same file | exact |
| `test/sigra/brand/name_clearance_test.exs` | test | transform | same file | exact |
| `test/sigra/brand/instruction_pointers_test.exs` | test | file-I/O | same file | exact |
| `scripts/brand/axe-brandbook.mjs` | utility / accessibility checker | request-response + process I/O | same file; `scripts/brand/critique-render.mjs` | role-match |
| `guides/reference/admin-graphic-design-lens.md`, `guides/reference/admin-fractal-scorecard.md` | documentation | static | same files; current `brand/BRAND.md` | exact |
| `scripts/panel/lenses.mjs` | utility / panel prompt data | transform | same file | exact |
| `test/example/AGENTS.md` and root `AGENTS.md` if needed | project instructions | static | root `AGENTS.md` | exact |
| `brandbook/**` | retired assets/docs | file-I/O/static | `brand/**` (approved replacement source) | no analog; remove only after consumers move |
| Local announcement draft (`docs/launch/<selected-release>/announcement.md`) | documentation | static | `docs/launch/v1.0/announcement.md` | role-match |

**Scope note:** CONTEXT folds three stale-pointer/moduledoc todos into this phase. Respect the live decisions: leave `brand/` unchanged; update the in-scope docs and panel-lens consumer before retiring `brandbook/`; keep the moduledoc edits prose-only and update the `lib-moduledoc-claims` registry blocker. `CHANGELOG.md`'s `Unreleased` section is release-tool owned and is not a target.

## Pattern Assignments

### `README.md` and public Markdown (documentation, static)

**Analogs:** `brand/assets/readme/header-snippet.html`, `guides/reference/brand-compatibility.md`, existing `README.md`.

The tracked HTML source gives the exact lockup hierarchy; replace only the relative asset paths with the immutable Phase 262 GitHub URLs, retaining text outside the image:

**Header structure** (`brand/assets/readme/header-snippet.html`, lines 2-8):

```html
<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/readme/sigra-header-dark.svg">
  <img src="assets/readme/sigra-header-light.svg" alt="sigra" width="260">
</picture>

<p><b>Phoenix auth you own and can still update.</b></p>
<p>Production-minded authentication for Phoenix 1.8+</p>
```

README currently has no lockup and still calls the demo Vaultr (`README.md:7,21`); preserve its existing install/navigation content while applying the approved tagline, descriptor, Tasklane name, and image URL pin from CONTEXT D-01. For copy/claims, follow `test/sigra/brand/claims_docs_test.exs` lines 13-28 and the exact scoped claim paragraph convention at lines 47-59. No auth behavior or unregistered claim should be inferred from prose.

### `mix.exs` (config, transform/build-package)

**Analog:** existing ExDoc and package configuration in `mix.exs`.

**Package boundary** (`mix.exs`, lines 187-196):

```elixir
defp package do
  [
    licenses: ["MIT"],
    links: %{
      "Changelog" => "#{@source_url}/blob/main/CHANGELOG.md",
      "Documentation" => "https://hexdocs.pm/sigra",
      "GitHub" => @source_url
    },
    files: ~w(lib priv docs .formatter.exs mix.exs README.md LICENSE CHANGELOG.md)
  ]
end
```

The literal `files:` value is a locked invariant. `docs/` is already included; `brand/` and `guides/` are not. Add package copies under `docs/` and map that included path in ExDoc `assets:` rather than expanding the package list.

**ExDoc options** (`mix.exs`, lines 217-225):

```elixir
main: "demo-showcase",
source_ref: "v#{@version}",
source_url: @source_url,
favicon: "brandbook/favicon.svg",
formatters: ["html", "markdown"],
assets: %{"guides/assets" => "assets"},
before_closing_head_tag: &before_closing_head_tag/1,
```

Current `before_closing_head_tag(:html)` is at `mix.exs:307-354`: it returns a literal `~S"""` block containing the Mermaid styling and pinned Mermaid 11.16.0 script; `:epub` and fallback return empty strings at lines 356-357. Preserve those format-specific clauses and the complete Mermaid block when adding the stylesheet link. Do not configure ExDoc `logo:` for theme-specific artwork. `assets:` source/target mapping must agree with CSS/favicon URLs.

### Package asset copies under `docs/` (static assets, file-I/O)

**Source:** `brand/assets/docs/sigra-exdoc.css`, `brand/assets/icon/`, `brand/assets/logo/`, `brand/assets/social/sigra-social-card-1280x640.png`, and the selected refreshed `guides/assets/` screenshots. There is no package-local copy analog; create byte-identical copies from the pinned brand source, using the existing `docs/` package boundary.

Use `test/sigra/brand/vendored_assets_test.exs` as the parity-contract pattern. Its lines 28-36 encode `{source, copy}` pairs, and lines 67-80 compare their hashes and tell maintainers to restore via `cp` instead of editing either side. Extend the same test/pair structure for package assets, ensuring TTFs and source-book files are absent. Existing authored CSS source lines 4-14 (`brand/assets/docs/sigra-exdoc.css`) defines light defaults, dark media values, `body.dark` values, syntax token selectors, and leaves inline prose code alone; adapt only if the agreed package copy requires the UI-SPEC font/docs rules, without changing `brand/`.

No analog exists for generated docs HTML. Planner should include checks that the actual Hex unpack contains required assets and excludes `brand/` and `.ttf`, then inspect real generated light/dark ExDoc output and selector matching.

### Upgrade guide and `guides/reference/brand-compatibility.md` (documentation, static)

**Analogs:** `guides/reference/brand-compatibility.md` and `test/sigra/brand/policy_docs_test.exs`.

The existing adoption guide already has ownership lanes and change policy (`brand-compatibility.md:45-51`, `81-95`), but its current upgrade notes are an empty/skeleton set. Reuse the table format and preserve the existing frozen/add-only ownership rules. The phase requires a concrete adopter guide with ownership lanes, exact msgid old/new names, and token old/new values; there is no finished document with all three tables, so use ADR 005 and the current `brand/` tokens as authoritative data.

`test/sigra/brand/policy_docs_test.exs` lines 4-6 names the ADR/reference guide/contract and lines 31-40 pins guide section headings; lines 211-226 shows the local pattern of asserting required ordered sections/steps. Extend that focused contract instead of introducing a new test framework. Do not hand-edit `CHANGELOG.md` `Unreleased` or add a breaking marker/footer.

### Pin sweep (`README.md`, guides, docs, templates) and `install_snippet_test.exs`

**Analog:** `test/sigra/brand/install_snippet_test.exs`.

Its lines 39-46 define the tuple matcher and exact three-segment shape; lines 57-68 enumerate README, all guide/docs Markdown, and `priv/templates/`; lines 154-168 assert a single shared value. Apply `~> 1.7.1` to Sigra dependency tuples throughout these scan roots and keep all unrelated dependency requirements unchanged. The existing test’s own explanatory moduledoc says the pin bump belongs elsewhere (`lines 14-18`), so update that stale comment and assertions consistently with the new decision. No local dependency resolution is part of the pattern.

### Moduledocs and public-surface registry (modules/fixture, request-response docs)

**Analogs:** current moduledocs in `lib/sigra/auth.ex`, `lib/sigra/error.ex`, `lib/sigra/lockout.ex`; `test/sigra/brand/claims_docs_test.exs`; `test/fixtures/brand/public-surfaces.json`.

Keep source edits to documentation only: preserve functions, return values, and typespecs. `claims_docs_test.exs` lines 13-28 documents the claim contract, and lines 47-59 provides scoped wording qualifiers. Use that test’s same-claim-unit rule (paragraph/table row/list item) when narrowing public wording. Registry entries have explicit `state`, `todo`, and `blocker` fields; update the `lib-moduledoc-claims` blocker only after the affected prose has been narrowed. `test/sigra/brand/name_clearance_test.exs` lines 26-47 shows the registry is decoded from the fixture and that claim status is derived from each row state; retain that alignment.

### Brandbook pointer cleanup and accessibility checker

**Analogs:** `scripts/brand/axe-brandbook.mjs` itself; `test/sigra/brand/instruction_pointers_test.exs`.

`instruction_pointers_test.exs` lines 12-39 centralizes the covered instruction files and retired/new pointer regexes; lines 64-103 assert nonempty content, absence of retired pointer, and presence of the active pointer. Extend this list/contract to `test/example/AGENTS.md` and any in-scope stale-source references. Preserve the checker’s launch/teardown/error lifecycle: it starts a short-lived Python static server (axe file lines 29-39), opens the target in headless Playwright and runs WCAG 2 A/AA axe (`lines 57-86`), then kills the server in `finally` (`lines 86-88`). Retarget directory, page, and reported page name to the current identity page under `brand/` while retaining the accessibility check.

Stale pointer consumer excerpts: `guides/reference/admin-graphic-design-lens.md:42-44,107,154,210,423,431`; `guides/reference/admin-fractal-scorecard.md:26`; `scripts/panel/lenses.mjs:88,106,123`; `guides/reference/admin-token-reference.md:148,222,236,273`. Replace outdated source citations with matching current-book references only where the cited principle/value still exists; do not mechanically preserve retired values or claims.

### Local announcement draft (documentation, static)

**Analog:** `docs/launch/v1.0/announcement.md` (beginning at lines 1-12; proof links and explicit non-goals at lines 29-50). Keep the document as a local draft, use registered claims and approved descriptions, link to the selected upgrade guide/social card, and author it last after package inspection and docs build. Do not publish it or set GitHub social-preview metadata.

## Shared Patterns

### Approved identity and wording

**Sources:** `brand/BRAND.md`, `brand/brand.json`, `brand/assets/readme/header-snippet.html`, ADR 006, and `test/sigra/brand/name_clearance_test.exs`.

Use the approved tagline/descriptor exactly; keep prose identity separate from the typemark. The name-clearance test’s `forbidden_wording/1` at lines 63-74 rejects clearance and trademark wording; treat ADR 006 plus the registry as the ceiling for public claims.

### Byte parity and source immutability

**Source:** `test/sigra/brand/vendored_assets_test.exs:28-36,67-80`.

For every copied package asset, store a source/copy pair and compare bytes/hashes. Never edit the pinned `brand/` source tree. Inspect archive outputs independently because source presence does not prove package inclusion.

### Docs claim and vocabulary guardrails

**Sources:** `test/sigra/brand/claims_docs_test.exs`, `test/sigra/brand/vocabulary_docs_test.exs`, `test/sigra/brand/name_clearance_test.exs`.

Extend existing contracts and their owned file lists when new public docs are added. Scope enumeration wording to the exact registered surface/dimensions; the claim test strips code/comments and checks each prose unit separately. Avoid adding registry allow-list exceptions to make copy pass.

### Package and ExDoc boundaries

**Source:** `mix.exs:187-196,217-225,307-357`.

Keep the package file list unchanged; package-required assets belong under included `docs/`. Preserve the head-hook format clauses and Mermaid markup, add CSS using the package asset mapping, and verify generated HTML/CSS and archive contents rather than inferring them from source paths.

## No Analog Found

| File / artifact | Role | Data Flow | Reason |
|-----------------|------|-----------|--------|
| New `docs/assets/brand/*` package copies | static asset | file-I/O | Existing brand assets are source inputs, not package-local ExDoc copies. Use the source/copy parity test pattern. |
| Phase upgrade guide with both exact rename and token value tables | documentation | static | Existing `brand-compatibility.md` supplies ownership and upgrade policy, but not completed change tables. Build from ADR 005 and source contracts. |
| Generated ExDoc output and unpacked tarball assertions | build artifact / test | transform | No committed generated output analog; inspect real build and unpack as phase research specifies. |

## Metadata

**Analog search scope:** `README.md`, `mix.exs`, `brand/`, `brandbook/`, `guides/`, `docs/`, `lib/sigra/`, `priv/templates/`, `scripts/brand/`, `scripts/panel/`, `test/sigra/brand/`, `test/fixtures/brand/`, `.github/workflows/`.
**Tracked-source verification:** All named existing analog paths were confirmed with `git ls-files`; no install/runtime mirror paths are referenced.
**Pattern extraction date:** 2026-11-17
