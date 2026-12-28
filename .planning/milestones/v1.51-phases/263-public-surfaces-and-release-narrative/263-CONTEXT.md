# Phase 263: Public Surfaces and Release Narrative - Context

**Gathered:** 2026-11-17 (assumptions mode)
**Status:** Ready for planning

<domain>
## Phase Boundary

Update the README, HexDocs inputs and package contents to present the approved Sigra identity accurately; provide an adopter upgrade guide; and write an announcement as a local draft last. Follow the eight Phase 263 requirements and success criteria in `.planning/ROADMAP.md`. This phase does not publish a release, create a tag, retire a Hex release, change runtime auth behavior, or send the announcement.
</domain>

<decisions>
## Implementation Decisions

### Identity and public wording
- **D-01:** Use `brand/` as the identity source. The README lockup uses a `<picture>` element with absolute GitHub asset URLs pinned to the immutable Phase 262 merge SHA `8ab038970c64a11a0eec3cd688b791ac31695209`, with the light SVG as the `<img>` fallback. Keep the tagline and descriptor as text outside the logo: “Phoenix auth you own and can still update.” and “Production-minded authentication for Phoenix 1.8+”. Name the demo Tasklane.
- **D-02:** Use approved descriptions in `brand/BRAND.md`, the existing claims register in ADR 006, and the exact confirmed logo-use statement there. Do not add trademark, clearance, implied-endorsement, or unregistered enumeration-safety claims. Public enumeration statements must stay within the specific dimensions and surfaces listed in the register.
- **D-03:** The pin migration applies to Sigra dependency snippets. Set all such pins in README, guides, docs and templates to `~> 1.7.1` together and update the existing equality/shape contract test in the same change. Do not rewrite unrelated Phoenix, Elixir, or companion-package requirements. Hex currently lists 1.7.1 as the newest non-retired release; 1.20.0 is retired and 1.7.2 is not published. Prove resolution of `~> 1.7.1` in a scratch project in remote PR CI; do not run local `mix deps.get`.

### HexDocs and package boundary
- **D-04:** Keep ExDoc at the locked 0.40.3 behavior. Retain the existing Mermaid head hook and extend the current ExDoc configuration for the favicon and light/dark stylesheet. Do not set a single `logo:` value for a two-theme lockup. Verify both theme rules in the generated docs.
- **D-05:** Preserve `mix.exs` `package.files` exactly. It includes `docs/` but excludes the vendored `brand/` tree and `guides/`; place package-required copies of the favicon, stylesheet, logo and refreshed screenshots under an already included path, then expose them through ExDoc `assets:`. Keep font TTFs and the source brand book out of the Hex tarball. Check source-to-copy identity and actual unpacked contents before the docs build.
- **D-06:** Retire `brandbook/` only after every live reference, asset consumer and guard points to the current `brand/` source or packaged docs asset. Retarget `scripts/brand/axe-brandbook.mjs` to the active identity page and preserve its accessibility check. Do not edit the pinned `brand/` tree.

### Adopter guidance and announcement
- **D-07:** The upgrade guide includes ownership lanes, the exact msgid rename table, and the token value table. Update primary-path guides with the approved vocabulary, while keeping frozen identifiers and behavior unchanged. Do not hand-edit `CHANGELOG.md`'s `Unreleased` section or add a `!`/BREAKING footer.
- **D-08:** Write the announcement after the README, guide, docs build and package inspection are complete. Store it as a draft only, use approved descriptions and registered claims, and omit a trademark symbol. A repository social-card reference and a manual GitHub social-preview step may be recorded; do not change GitHub settings.
- **D-09:** No push, PR creation, merge, release, tag, package publication, Hex retirement, or announcement publication is authorized by this phase context. Prepare a complete local result and request fresh approval at the remote-write boundary.

### Folded Todos
- Fold `2026-11-13-lib-moduledoc-enumeration-overclaims.md`: HexDocs publishes these moduledocs, so correct the prose only, preserve function behavior and typespecs, keep each statement within the claims register, and update the associated registry blocker/todo. Do not change auth logic.
- Fold `2026-11-13-residual-brandbook-pointers.md`: fix the in-scope guide and panel-lens references before removing `brandbook/`.
- Fold `2026-11-13-example-agents-md-retired-brand-pointer.md`: update the example agent note to point to the current `brand/` source and token policy before retiring the old identity language.
</decisions>

<canonical_refs>
## Canonical References

**Downstream agents MUST read these before planning or implementing.**

- `.planning/ROADMAP.md` — Phase 263 requirements, success criteria, and scope
- `.planning/REQUIREMENTS.md` — BPUB-01..06 and BREL-01..02
- `.planning/STATE.md` — current milestone decisions and delivery boundaries
- `.planning/decisions/005-brand-adoption-compatibility-policy.md` — confirmed compatibility and identity decisions, especially #11 and #14
- `.planning/decisions/006-name-clearance-search-log-and-claims-register.md` — approved descriptions, logo-use statement, and bounded public claims
- `brand/BRAND.md` and `brand/brand.json` — canonical vocabulary, tagline, descriptor, and identity rules
- `brand/assets/readme/header-snippet.html` — README picture, tagline, and descriptor structure
- `brand/assets/docs/sigra-exdoc.css` — authored ExDoc theme stylesheet
- `brand/assets/icon/` and `brand/assets/social/sigra-social-card-1280x640.png` — source identity assets
- `mix.exs` — package `files:` boundary, ExDoc extras/assets/favicon, and existing head hook
- `README.md` and `guides/reference/brand-compatibility.md` — public entry point and adoption contract
- `test/sigra/brand/install_snippet_test.exs` — existing Sigra pin shape/equality contract
- `test/sigra/brand/claims_docs_test.exs`, `test/sigra/brand/name_clearance_test.exs`, and `test/fixtures/brand/public-surfaces.json` — public-claim contracts and registry
- `.planning/todos/pending/2026-11-13-lib-moduledoc-enumeration-overclaims.md` — folded published-docs overclaim work
- `.planning/todos/pending/2026-11-13-residual-brandbook-pointers.md` and `.planning/todos/pending/2026-11-13-example-agents-md-retired-brand-pointer.md` — folded stale-source references
- `.github/workflows/ci.yml` and `.github/workflows/hex-publish.yml` — remote CI docs/package gates; scratch dependency proof belongs in CI
- `.planning/phases/261-tokens-type-logo-favicon-and-contrast/261-CONTEXT.md` and `.planning/phases/262-words-and-layout/262-CONTEXT.md` — prior locked brand decisions

**External references checked on 2026-11-17:**
- Hex package and version page: https://hex.pm/packages/sigra and https://hex.pm/packages/sigra/1.7.1
- Hex release API: https://hex.pm/api/packages/sigra/releases/1.7.1 and https://hex.pm/api/packages/sigra/releases/1.20.0
- ExDoc 0.40.3 options: https://hexdocs.pm/ex_doc/0.40.3/ExDoc.html#generate/4-options and https://hexdocs.pm/ex_doc/0.40.3/Mix.Tasks.Docs.html
- ExDoc theme variables: https://github.com/elixir-lang/ex_doc/tree/v0.40.3/assets/css/custom-props
</canonical_refs>

<code_context>
## Existing Code Insights

### Reusable Assets
- `brand/assets/readme/header-snippet.html` is the intended README structure; use it with immutable absolute URLs rather than inventing another lockup.
- `brand/assets/docs/sigra-exdoc.css` is the starting stylesheet. `brand/assets/icon/` contains SVG/PNG favicon variants, and `guides/assets/` currently holds generated showcase screenshots.
- `test/sigra/brand/install_snippet_test.exs` already scans public Sigra pins and tests equality; change its expected pin once rather than adding a second contract.
- Existing claims and vocabulary tests provide the guardrails for README, guide and moduledoc edits.

### Established Patterns
- The source brand tree is SHA-pinned and must remain unchanged. Public text uses its confirmed tagline, descriptor, descriptions and vocabulary.
- ExDoc currently has one `favicon`, `assets: %{"guides/assets" => "assets"}`, and `before_closing_head_tag/1` containing the Mermaid CSS and pinned script. Preserve the script and extend the existing hook/configuration.
- `mix.exs` package files include `docs/` but omit `brand/` and `guides/`; package assets therefore need to exist inside an included directory, and the `files:` list stays identical.
- `mix.lock` pins ExDoc 0.40.3. Official ExDoc docs describe a single favicon path and `assets` mappings; theme selection is represented by `body.dark` in the generated stylesheet.
- Docs and Hex unpack checks already run in hosted workflows. Run cheap path, pin, lexicon, claims, and package-boundary checks before long docs/package jobs. The scratch dependency resolver proof must run only in hosted PR CI.

### Integration Points
- README asset URLs must remain valid after this branch merges; the selected base SHA is already on `main`.
- The docs asset copies need both an ExDoc mapping and package inclusion. Test the unpacked archive, not only a repository-local `mix docs` build.
- Removing `brandbook/` requires updating the favicon reference, guide and script links, and pointer tests before deletion.
- Claims edits connect the published prose to the public-surfaces registry; close its `lib-moduledoc-claims` blocker only when the prose and contract agree.
</code_context>

<specifics>
## Specific Ideas

- Keep the light SVG as the `<img>` fallback in the README `<picture>` element; use the dark SVG as the `prefers-color-scheme: dark` source.
- Use a temporary scratch project in remote CI to assert that `~> 1.7.1` resolves to a non-retired version without changing project dependencies or `mix.lock`.
- Check `git diff --check`, copy-to-source asset parity, file-list invariance, Sigra-pin equality, lexicon, privacy, and claims before running `mix docs --warnings-as-errors` or `mix hex.build --unpack`.
- Keep the announcement as the final authored artifact after the technical public surfaces pass.
</specifics>

<deferred>
## Deferred Ideas

- Publishing the package, retiring the stray 1.20.0 release, changing the Hex landing page, setting GitHub social-preview metadata, creating a git tag, or sending the announcement requires separate explicit approval.
- Timing, lockout, rate-limit and passkey account-enumeration behavior remain security work; this phase only narrows published descriptions to evidence already registered.
- Do not broaden the scope into unrelated CI cleanup, historical planning-file privacy remediation, or old brand-review findings outside the three folded reference/moduledoc todos above.
</deferred>
