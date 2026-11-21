# Phase 263: Public Surfaces and Release Narrative - Research

**Researched:** 2026-11-17  
**Domain:** Elixir library documentation, Hex package boundary, public copy and release notes  
**Confidence:** HIGH for project contracts; MEDIUM for generated ExDoc markup pending the phase build

<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions

#### Identity and public wording
- **D-01:** Use `brand/` as the identity source. The README lockup uses a `<picture>` element with absolute GitHub asset URLs pinned to the immutable Phase 262 merge SHA `8ab038970c64a11a0eec3cd688b791ac31695209`, with the light SVG as the `<img>` fallback. Keep the tagline and descriptor as text outside the logo: “Phoenix auth you own and can still update.” and “Production-minded authentication for Phoenix 1.8+”. Name the demo Tasklane.
- **D-02:** Use approved descriptions in `brand/BRAND.md`, the existing claims register in ADR 006, and the exact confirmed logo-use statement there. Do not add trademark, clearance, implied-endorsement, or unregistered enumeration-safety claims. Public enumeration statements must stay within the specific dimensions and surfaces listed in the register.
- **D-03:** The pin migration applies to Sigra dependency snippets. Set all such pins in README, guides, docs and templates to `~> 1.7.1` together and update the existing equality/shape contract test in the same change. Do not rewrite unrelated Phoenix, Elixir, or companion-package requirements. Hex currently lists 1.7.1 as the newest non-retired release; 1.20.0 is retired and 1.7.2 is not published. Prove resolution of `~> 1.7.1` in a scratch project in remote PR CI; do not run local `mix deps.get`.

#### HexDocs and package boundary
- **D-04:** Keep ExDoc at the locked 0.40.3 behavior. Retain the existing Mermaid head hook and extend the current ExDoc configuration for the favicon and light/dark stylesheet. Do not set a single `logo:` value for a two-theme lockup. Verify both theme rules in the generated docs.
- **D-05:** Preserve `mix.exs` `package.files` exactly. It includes `docs/` but excludes the vendored `brand/` tree and `guides/`; place package-required copies of the favicon, stylesheet, logo and refreshed screenshots under an already included path, then expose them through ExDoc `assets:`. Keep font TTFs and the source brand book out of the Hex tarball. Check source-to-copy identity and actual unpacked contents before the docs build.
- **D-06:** Retire `brandbook/` only after every live reference, asset consumer and guard points to the current `brand/` source or packaged docs assets. Retarget `scripts/brand/axe-brandbook.mjs` to the active identity page and preserve its accessibility check. Do not edit the pinned `brand/` tree.

#### Adopter guidance and announcement
- **D-07:** The upgrade guide includes ownership lanes, the exact msgid rename table, and the token value table. Update primary-path guides with the approved vocabulary, while keeping frozen identifiers and behavior unchanged. Do not hand-edit `CHANGELOG.md`'s `Unreleased` section or add a `!`/BREAKING footer.
- **D-08:** Write the announcement after the README, guide, docs build and package inspection are complete. Store it as a draft only, use approved descriptions and registered claims, and omit a trademark symbol. A repository social-card reference and a manual GitHub social-preview step may be recorded; do not change GitHub settings.
- **D-09:** No push, PR creation, merge, release, tag, package publication, Hex retirement, or announcement publication is authorized by this phase context. Prepare a complete local result and request fresh approval at the remote-write boundary.

### the agent's Discretion

No discretion section is present in `263-CONTEXT.md`.

### Deferred Ideas (OUT OF SCOPE)

- Publishing the package, retiring the stray 1.20.0 release, changing the Hex landing page, setting GitHub social-preview metadata, creating a git tag, or sending the announcement requires separate explicit approval.
- Timing, lockout, rate-limit and passkey account-enumeration behavior remain security work; this phase only narrows published descriptions to evidence already registered.
- Do not broaden the scope into unrelated CI cleanup, historical planning-file privacy remediation, or old brand-review findings outside the three folded reference/moduledoc todos above.
</user_constraints>

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|------------------|
| BPUB-01 | README header (`<picture>` with light `<img>` fallback), tagline, descriptor; demo name Vaultr → Tasklane; absolute asset URLs pinned to a tag/SHA; lexicon lint passes. | Reuse approved snippet, exact text, immutable Phase 262 SHA, and vocabulary test. |
| BPUB-02 | ExDoc: favicon, corrected stylesheet through the head hook (light and dark), **no typemark `logo:`**; keep pinned mermaid head block; rewrite the pinned favicon contract test once; verified in a real `mix docs --warnings-as-errors` build. | Extend current docs options/hook; check built assets, selectors, and both themes. |
| BPUB-03 | Hex package `description`/links use approved text; `files:` unchanged; `mix hex.build --unpack` shows no `brand/` and no TTFs. | Preserve the literal package file list and inspect the actual unpack. |
| BPUB-04 | Brand assets and refreshed screenshots through ExDoc `assets:`; social card referenced (GitHub social preview is a manual operator step); `brandbook/` retired last (retarget `axe-brandbook.mjs`). | Copy assets under included `docs/`, prove byte parity, then retire old tree after all references/guards move. |
| BPUB-05 | README/guide `~>` pins bumped to the latest published minor in one commit with the contract test (verify 1.7.1 vs 1.7.2 first). | Change only Sigra requirements; reuse equality/shape test; resolve in remote scratch project. |
| BPUB-06 | Vocabulary pass on primary-path guides. | Apply existing brand vocabulary contract to changed public prose. |
| BREL-01 | Upgrade guide: lane table, msgid rename table, token value table; conventional-commit scopes so release-please writes the changelog; nothing hand-added under CHANGELOG "Unreleased". | Reuse adoption tables and preserve release-please ownership. |
| BREL-02 | Announcement **draft only**, written last; approved descriptions only; passes the lexicon lint; no trademark symbol. Publishing needs explicit owner approval. | Write last; validate with existing vocabulary and claim contracts. |
</phase_requirements>

## Summary

Phase 263 integrates existing brand assets and contracts into public package surfaces; it does not change runtime authentication behavior. The project already has suitable source assets, copy/claim contracts, an install-pin contract, an ExDoc head hook, and hosted docs/package gates, so plans should extend these rather than add a generator, package, or general-purpose pipeline. `[VERIFIED: .planning/ROADMAP.md:33-36]` — verbatim: “Net-new dependencies: none.” `[VERIFIED: mix.exs:221-225]` — verbatim: `favicon: "brandbook/favicon.svg",` / `assets: %{"guides/assets" => "assets"},` / `before_closing_head_tag: &before_closing_head_tag/1,`.

**Primary recommendation:** Run cheap wiring, byte-parity, list-invariance, pin, vocabulary, claim and privacy checks first; inspect the unpacked package next; run and inspect the ExDoc build after package checks; author the announcement last. Keep dependency resolution in remote PR CI and do not run local `mix deps.get` or `mix ci`. Prefix any Mix command with `HEX_HOME=/private/tmp/sigra-phase262-hex-home`. `[CITED: https://hex.pm/docs/publish]` `[CITED: https://hex.pm/blog/hex-v26-released]`

## Architectural Responsibility Map

| Capability | Primary Tier | Secondary Tier | Rationale |
|------------|-------------|----------------|-----------|
| README identity and adopter entry point | CDN / Static | — | GitHub renders the committed Markdown and immutable image URLs. |
| HexDocs favicon, CSS and screenshots | CDN / Static | Build / package | ExDoc emits static docs; package assets must be included as its build inputs. |
| Package contents and metadata | Build / package | Hex registry | Mix metadata and selected paths determine release archive contents. |
| Upgrade guide and release narrative | CDN / Static | Release tooling | Maintainers author guidance; conventional-commit scopes feed release-please. |
| Public security claims and privacy checks | Documentation contract | CI | Tests bound prose; this phase does not own auth behavior. |

## Standard Stack

### Core

| Library / tool | Version | Purpose | Why Standard |
|----------------|---------|---------|--------------|
| ExDoc | `0.40.3` | Generate docs and expose assets | Already locked; no upgrade is in scope. `[VERIFIED: mix.lock:23]` — verbatim: `"ex_doc": {:hex, :ex_doc, "0.40.3"`. |
| Hex / Mix package tasks | Existing project toolchain | Build and inspect package archive | Official Hex guidance defines `:files` as inclusion paths and recommends unpack inspection. `[CITED: https://hex.pm/docs/publish]` `[CITED: https://hex.pm/blog/hex-v26-released]` |

### Supporting

| Asset / contract | Purpose | Use |
|------------------|---------|-----|
| `brand/assets/readme/header-snippet.html` | Approved README lockup | Reuse structure; set only the locked immutable URLs. |
| `brand/assets/docs/sigra-exdoc.css` | Docs code colors and themes | Starting stylesheet; generated markup matching is unverified until build. |
| `brand/assets/icon/` and `brand/assets/social/sigra-social-card-1280x640.png` | Favicon, logo, social card | Copy required assets under `docs/`, keeping bytes equal to source. |
| `test/sigra/brand/` contracts | Pin, claims, vocabulary, copy, and source-copy guardrails | Extend existing ownership points. |

**New dependencies:** none. Package legitimacy audit is not applicable. `[VERIFIED: .planning/ROADMAP.md:33-36]` — verbatim: “Net-new dependencies: none.”

## Architecture Patterns

### System Architecture Diagram

```mermaid
flowchart LR
  Brand["Pinned brand/ source"] -->|copy and approved text| Public["README, guides, moduledocs, draft"]
  Brand -->|byte-identical copies| Docs["Included docs/ assets"]
  Mix["mix.exs docs options and package.files"] --> ExDoc["ExDoc 0.40.3"]
  Docs --> ExDoc
  ExDoc --> HexDocs["Generated static docs/assets"]
  Mix --> HexBuild["mix hex.build --unpack"]
  Docs --> HexBuild
  Claims["ADR 006 and existing tests"] --> Public
  Public --> Cheap["Cheap contract/privacy checks"]
  Cheap --> HexBuild
  HexBuild --> ExDoc
  ExDoc --> Inspect["Inspect generated output/themes"]
  Inspect --> Draft["Write announcement last"]
```

### Recommended Project Structure

```text
README.md                                  # public entry point
docs/                                      # package-included docs assets
guides/introduction/upgrading-to-v1.51.md  # ownership and migration tables
brand/                                     # pinned read-only source
test/sigra/brand/                          # existing copy, pin and claim contracts
```

`docs/` is already included; the current configured list is exactly `[VERIFIED: mix.exs:195]` — `files: ~w(lib priv docs .formatter.exs mix.exs README.md LICENSE CHANGELOG.md)`. Keep that line unchanged.

### Pattern 1: Extend the existing ExDoc asset hook

**What:** Map package-local assets with ExDoc `assets:` and link the copied stylesheet from the existing HTML head hook. Keep the hook format-aware and preserve the Mermaid markup. Keep a single favicon path and do not configure a single logo for the theme-dependent identity. `[CITED: https://hex.pm/packages/ex_doc/0.40.3/files/README.md]` `[CITED: https://hex.pm/packages/ex_doc/0.40.3/files/lib/ex_doc.ex?fallback=default]`

**Example (schematic; merge into existing config):**

```elixir
docs: [
  assets: %{"docs" => "assets"},
  favicon: "docs/<theme-aware-favicon>.svg",
  before_closing_head_tag: &before_closing_head_tag/1
]
```

`<theme-aware-favicon>` is a placeholder: choose the actual file from `brand/assets/icon/`; do not paste a placeholder into `mix.exs`. Configure its URL to match the `assets:` mapping. ExDoc documents the head callback as HTML inserted before `</head>` and supports the favicon option. `[CITED: https://hex.pm/packages/ex_doc/0.40.3/files/README.md]` `[CITED: https://hex.pm/packages/ex_doc/0.40.3/files/lib/ex_doc/cli.ex?fallback=default]`

### Pattern 2: Assert the unpacked package boundary

Keep `package.files` byte-for-byte unchanged, put copies beneath included `docs/`, verify each copy against `brand/`, then inspect the real unpack for required assets, absent `brand/`, and absent `.ttf`. Hex defines `:files` as the package include list and recommends unpack inspection. `[VERIFIED: mix.exs:195]` — verbatim: `files: ~w(lib priv docs .formatter.exs mix.exs README.md LICENSE CHANGELOG.md)`. `[CITED: https://hex.pm/docs/publish]` `[CITED: https://hex.pm/blog/hex-v26-released]`

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| Docs asset pipeline | A generator or new Mix task | Pinned sources, byte-parity assertions, existing ExDoc `assets:` | Scope requires copying/verification only. |
| Vocabulary and claims guard | A parallel lexicon/claim registry | Existing vocabulary, claims and public-surface tests | Existing contracts own accepted terms and bounded statements. |
| Package boundary proof | Repo-path heuristics | `mix hex.build --unpack` plus assertions on extracted files | Actual archive contents are the release boundary. |
| Theme implementation | Custom theme engine / single logo option | Existing stylesheet and ExDoc head hook | Directly fits locked ExDoc configuration and assets. |

**Key insight:** Check each boundary independently: source assets → package copies → generated docs → public copy. A source file can be correct while its copy is missing or its claim exceeds registered evidence.

## Common Pitfalls

### Pitfall 1: Docs assets are present locally but absent from the package

**What goes wrong:** The favicon or CSS works from the repository yet is missing or incorrectly linked after package generation. **Why:** ExDoc asset mapping and Hex package inclusion are separate boundaries. **Avoid:** Copy to included `docs/`, check byte parity, inspect unpack, then verify emitted HTML URLs. `[CITED: https://hex.pm/packages/ex_doc/0.40.3/files/README.md]` `[CITED: https://hex.pm/docs/publish]`

### Pitfall 2: CSS selectors are assumed to match generated ExDoc output

The stylesheet explicitly says it has not been checked against a real ExDoc build. `[VERIFIED: brand/assets/docs/sigra-exdoc.css:1]` — verbatim: `NOT verified inside a real ExDoc build: it was written from ExDoc's token class names.` Inspect generated code-block markup, token classes, and computed colors in explicit light/dark modes; cover system preference as well. `[CITED: https://github.com/elixir-lang/ex_doc/tree/v0.40.3/assets/css/custom-props]`

### Pitfall 3: Public wording expands beyond evidence

Avoid broad enumeration-safety, trademark, clearance or endorsement language. The context locks: `[VERIFIED: .planning/phases/263-public-surfaces-and-release-narrative/263-CONTEXT.md]` — D-02: “Public enumeration statements must stay within the specific dimensions and surfaces listed in the register.” Reuse ADR 006 and the existing claims test; do not modify runtime auth behavior to support new prose.

### Pitfall 4: Pin sweep changes unrelated requirements

Restrict the pin migration to Sigra requirements and the existing pin contract. The context says: `[VERIFIED: .planning/phases/263-public-surfaces-and-release-narrative/263-CONTEXT.md]` — D-03: “Do not rewrite unrelated Phoenix, Elixir, or companion-package requirements.” Resolver proof is remote-only.

### Pitfall 5: `brandbook/` is removed before all consumers move

The current ExDoc config still names `brandbook/favicon.svg`. `[VERIFIED: mix.exs:221]` — verbatim: `favicon: "brandbook/favicon.svg",`. Move configuration, guide references, axe checker and guards first; retarget the checker; then remove the retired tree. Never edit pinned `brand/` files.

### Pitfall 6: Long builds precede cheap checks

Run diff, path, package-list invariance, copy parity, pin equality, lexicon, claims and privacy checks before unpack/docs builds. The context explicitly requires this order: “Check `git diff --check`, copy-to-source asset parity, file-list invariance, Sigra-pin equality, lexicon, privacy, and claims before running `mix docs --warnings-as-errors` or `mix hex.build --unpack`.” `[VERIFIED: .planning/phases/263-public-surfaces-and-release-narrative/263-CONTEXT.md]`

## Code Examples

ExDoc 0.40.3 documents the head hook as literal HTML placed before `</head>` and the favicon as one image path copied to generated assets. Keep the current Mermaid CSS/script and add the stylesheet link; retain the existing EPUB behavior. `[CITED: https://hex.pm/packages/ex_doc/0.40.3/files/README.md]` `[CITED: https://hex.pm/packages/ex_doc/0.40.3/files/lib/ex_doc.ex?fallback=default]`

```elixir
defp before_closing_head_tag(:html) do
  # Keep existing Mermaid markup; add the link using the configured asset URL.
end

defp before_closing_head_tag(:epub), do: ""
```

The final check is an unpacked archive, not an assumption based on repository paths:

```sh
HEX_HOME=/private/tmp/sigra-phase262-hex-home mix hex.build --unpack --output /private/tmp/sigra-phase262-hex-inspect
```

Hex guidance identifies `:files` as the selection list and points maintainers to unpack inspection. `[CITED: https://hex.pm/docs/publish]` `[CITED: https://hex.pm/blog/hex-v26-released]`

## Validation Architecture

### Test Framework

| Property | Value |
|----------|-------|
| Framework | ExUnit; no new framework |
| Config file | `test/test_helper.exs`; focused brand contracts in `test/sigra/brand/` |
| Quick run command | `HEX_HOME=/private/tmp/sigra-phase262-hex-home mix test test/sigra/brand/install_snippet_test.exs test/sigra/brand/vendored_assets_test.exs test/sigra/brand/claims_docs_test.exs test/sigra/brand/vocabulary_docs_test.exs` |
| Full suite command | Not `mix ci` in this phase; use affected focused tests and required docs/package gates only. |

### Phase Requirements → Test Map

| Req ID | Behavior | Test Type | Automated Command | File Exists? |
|--------|----------|-----------|-------------------|-------------|
| BPUB-01 | README header, SHA-pinned URLs, demo name, lexicon and pin equality | contract | `HEX_HOME=/private/tmp/sigra-phase262-hex-home mix test test/sigra/brand/vocabulary_docs_test.exs test/sigra/brand/install_snippet_test.exs` | Existing tests; add header assertions if absent. |
| BPUB-02 | Favicon, no `logo:`, preserved Mermaid hook, light/dark docs output | contract + build inspection | `HEX_HOME=/private/tmp/sigra-phase262-hex-home mix test test/sigra/brand/vendored_assets_test.exs`; `HEX_HOME=/private/tmp/sigra-phase262-hex-home mix docs --warnings-as-errors` | Asset contract exists; verify generated output explicitly. |
| BPUB-03 | Description/links, unchanged file list, no `brand/` or `.ttf` in archive | package inspection | `HEX_HOME=/private/tmp/sigra-phase262-hex-home mix hex.build --unpack --output /private/tmp/sigra-phase262-hex-inspect` | Hosted unpack gate exists; assert required/forbidden paths. |
| BPUB-04 | Copy parity, screenshots, social-card reference, pointer cleanup | contract | `HEX_HOME=/private/tmp/sigra-phase262-hex-home mix test test/sigra/brand/vendored_assets_test.exs test/sigra/brand/instruction_pointers_test.exs` | Existing tests; update for copied files and moved source. |
| BPUB-05 | Sigra pins equal and three-segment; active resolution | contract + remote integration | `HEX_HOME=/private/tmp/sigra-phase262-hex-home mix test test/sigra/brand/install_snippet_test.exs` | Existing test; no local `mix deps.get`; scratch proof only in PR CI. |
| BPUB-06 | Approved vocabulary in changed primary guides | contract | `HEX_HOME=/private/tmp/sigra-phase262-hex-home mix test test/sigra/brand/vocabulary_docs_test.exs` | Yes |
| BREL-01 | Upgrade lane/msgid/token tables and generated changelog boundary | docs contract | `HEX_HOME=/private/tmp/sigra-phase262-hex-home mix test test/sigra/brand/policy_docs_test.exs` plus diff check | Verify test exists before plan; add focused guide assertion if absent. |
| BREL-02 | Draft is last, lexicon/claims pass, no trademark symbol | docs contract | `HEX_HOME=/private/tmp/sigra-phase262-hex-home mix test test/sigra/brand/vocabulary_docs_test.exs test/sigra/brand/claims_docs_test.exs` | Existing tests; include draft in checked inputs if needed. |

### Sampling Rate

- After each copy/pointer slice: run the smallest affected contract test with the required `HEX_HOME` prefix.
- Before long work: run `git diff --check`, path and file-list checks, asset parity, pin equality, lexicon/claims and privacy checks.
- Phase gate: unpack/inspect package first, then run `mix docs --warnings-as-errors` and inspect built HTML/assets in both themes. Resolver scratch proof runs only in remote PR CI.

### Wave 0 Gaps

Core pin, vocabulary, claims and asset contract tests already exist. Confirm if workflow scripts assert the required archive asset set and generated CSS/theme selectors; if not, encode these as scoped phase assertions without creating a general test framework.

## Security Domain

Static docs/package work only; no auth, session, access-control, input-validation-code or cryptographic changes. The security-relevant controls are claim bounds, accurate moduledocs and the scoped privacy scan. The locked boundary says: `[VERIFIED: .planning/phases/263-public-surfaces-and-release-narrative/263-CONTEXT.md]` — D-02: “Do not add trademark, clearance, implied-endorsement, or unregistered enumeration-safety claims.”

| ASVS category | Applies | Standard control |
|---------------|---------|-----------------|
| V2 Authentication | No runtime change | Keep public claims within registered evidence. |
| V3 Session Management | No runtime change | Preserve behavior; no new session claim. |
| V4 Access Control | No runtime change | No control change in this docs phase. |
| V5 Input Validation | Authored prose only | Existing lexicon and claims contracts. |
| V6 Cryptography | No runtime change | No crypto changes or claims. |

## Environment Availability

| Dependency | Required By | Available | Version | Fallback |
|------------|-------------|-----------|---------|----------|
| Elixir/Mix | Focused tests, ExDoc and Hex package task | Present in supplied toolchain/worktree; verify before execution | Project `.tool-versions` | None for required build gates |
| Cached dependencies | Tests and docs | `deps/` and `_build/` exist in supplied worktree | ExDoc locked `0.40.3` | If cache incomplete, use remote CI; do not resolve dependencies locally |
| Hex registry pin resolution | Resolve Sigra `~> 1.7.1` | Remote service | Context records official status as checked 2026-11-17 | Scratch project only in remote PR CI |

Do not install packages, resolve dependencies, run local `mix deps.get`, or run `mix ci`. Prefix any Mix command with `HEX_HOME=/private/tmp/sigra-phase262-hex-home`. `[VERIFIED: .planning/phases/263-public-surfaces-and-release-narrative/263-CONTEXT.md]` — D-03 explicitly says “do not run local `mix deps.get`.”

## Sources

### Primary

- [ExDoc 0.40.3 README](https://hex.pm/packages/ex_doc/0.40.3/files/README.md) — head hook and asset example.
- [ExDoc 0.40.3 API source](https://hex.pm/packages/ex_doc/0.40.3/files/lib/ex_doc.ex?fallback=default) — docs options including favicon and head hook.
- [ExDoc 0.40.3 CLI source](https://hex.pm/packages/ex_doc/0.40.3/files/lib/ex_doc/cli.ex?fallback=default) — favicon path and output behavior.
- [ExDoc 0.40.3 theme variables](https://github.com/elixir-lang/ex_doc/tree/v0.40.3/assets/css/custom-props) — pinned theme source; generated output still needs confirmation.
- Lookup note: the browser fetch for the version-pinned GitHub theme directory was blocked by GitHub/robots/cache behavior. ExDoc 0.40.3’s package README/API sources were accessible via Hex; the theme directory is retained as the official reference from phase context, and exact selector/theme behavior stays an explicit build-time verification item.
- [Hex publishing guide](https://hex.pm/docs/publish) — package metadata and `:files` boundary.
- [Hex 2.6 release notes](https://hex.pm/blog/hex-v26-released) — unpack guidance and package artifact inspection.
- [Sigra package page](https://hex.pm/packages/sigra) and [1.7.1 release API](https://hex.pm/api/packages/sigra/releases/1.7.1) — dated pin-status evidence carried from phase context.

### In-repo

- `.planning/phases/263-public-surfaces-and-release-narrative/263-CONTEXT.md`, `.planning/ROADMAP.md`, `.planning/REQUIREMENTS.md` — scope and requirement constraints.
- `.planning/decisions/005-brand-adoption-compatibility-policy.md` and `.planning/decisions/006-name-clearance-search-log-and-claims-register.md` — adoption policy and claims authority.
- `mix.exs`, `mix.lock`, `brand/assets/docs/sigra-exdoc.css`, `brand/assets/readme/header-snippet.html`, `test/sigra/brand/` — actual configuration, pinned assets and tests.

## Assumptions Log

| # | Claim | Section | Risk if Wrong |
|---|-------|---------|---------------|
| A1 | GitHub renders the `<picture>` and immutable image URLs as expected after merge. | README | Header art may fail on the hosted README; context treats this as post-publish observation, not a gate. |
| A2 | Generated light/dark theme markers and Makeup classes match stylesheet selectors. | ExDoc | Colors may not apply; resolve through the required generated-output inspection. |
| A3 | Focused brand tests are inexpensive enough for per-slice checks. | Validation | Run only the smallest changed contract if setup is costly. |

## Open Questions

1. **Does generated ExDoc markup match all selectors and explicit theme states?** Source CSS and docs hooks establish the integration shape, but generated output is unverified. Inspect markup and computed colors after the required build; do not mark CSS verified before that.
2. **Do existing hosted checks assert required assets, absent package paths and theme selectors?** The docs and unpack gates exist, but coverage of the new exact assets needs inspection during planning. Add only missing scoped assertions.

## State of the Art

| Old Approach | Current Approach | When Changed | Impact |
|--------------|------------------|--------------|--------|
| Infer package contents from tracked files | Inspect output using `mix hex.build --unpack` | Hex 2.6 release guidance, 2026-10 | Check the built artifact itself; package filtering rules have evolved. `[CITED: https://hex.pm/blog/hex-v26-released]` |
| Use a single typemark logo for theme-dependent identity | Use one favicon and custom stylesheet hook | Locked by Phase 263 | Theme colors belong in the stylesheet; preserve existing ExDoc docs options. `[CITED: https://hex.pm/packages/ex_doc/0.40.3/files/lib/ex_doc.ex?fallback=default]` |

**Deprecated/outdated:** No dependency upgrade is recommended. Remove old `brandbook/` references only after all live consumers and guards move.

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH — project lock/config and official docs agree.
- Architecture: HIGH — static package/docs flow is explicit; rendered CSS behavior needs the phase build.
- Pitfalls: MEDIUM — archive inspection is documented; actual selector/theme matching remains to verify.

**Research date:** 2026-11-17  
**Valid until:** 2026-12-17 for stable ExDoc/package patterns; check registry pin status again in remote PR CI.
