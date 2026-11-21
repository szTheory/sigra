# Phase 263: Public Surfaces and Release Narrative - Discussion Log (Assumptions Mode)

> **Audit trail only.** Do not use as input to planning, research, or execution agents.
> Decisions are captured in `263-CONTEXT.md`; this log preserves the evidence and resolutions.

**Date:** 2026-11-17
**Phase:** 263-Public-Surfaces-and-Release-Narrative
**Mode:** assumptions
**Areas analyzed:** dependency pin and claim bounds, README identity, ExDoc and package assets, brandbook retirement, upgrade guide and announcement, verification order

## Assumptions Presented

| Area | Assumption | Confidence | Evidence |
|---|---|---|---|
| Sigra install pin | Use `~> 1.7.1` for Sigra dependency examples; keep the existing three-segment equality contract and verify resolution in remote CI. | Confident | Confirmed ADR 005 decision #11; current Hex version listing and release API; `.planning/ROADMAP.md`; `test/sigra/brand/install_snippet_test.exs` |
| Public claims | Treat ADR 006's register and approved descriptions as the authority; make no trademark or clearance claim. | Confident | Owner-confirmed ADR 005 decision #14 and ADR 006; `brand/BRAND.md` |
| README identity | Use the brand book's `<picture>`, tagline and descriptor; pin absolute image URLs to an existing immutable merge SHA and name Tasklane. | Confident | `brand/assets/readme/header-snippet.html`; `brand/BRAND.md`; Phase 263 roadmap criteria; current `README.md` |
| ExDoc | Extend the current 0.40.3 configuration and Mermaid-preserving head hook for theme CSS and favicon, without a single `logo:` setting. | Confident | `mix.lock`; `mix.exs`; official ExDoc 0.40.3 docs and theme assets |
| Package assets | Keep `files:` unchanged; copy needed assets under an included path and map them through ExDoc; prove actual archive contents. | Confident | `mix.exs` includes `docs/`, omits `brand/` and `guides/`; Phase 263 success criteria |
| Brandbook removal | Update all live references and accessibility checks before removing `brandbook/`, without editing the pinned `brand/` source. | Likely | Phase 263 criterion; `2026-11-13-residual-brandbook-pointers.md`; `scripts/brand/axe-brandbook.mjs`; source pin contract |
| Published module docs | Correct overbroad enumeration prose now because HexDocs publishes these moduledocs; preserve behavior and typespecs. | Confident | Phase 263 goal; `2026-11-13-lib-moduledoc-enumeration-overclaims.md`; ADR 006 claims register |
| Release and announcement | Build a local draft only; no push, tag, release, Hex retirement/publication, GitHub setting change or public announcement without fresh authorization. | Confident | User's explicit boundary in this session; Phase 263 success criteria and ADR 005 decision #18 |
| Verification order | Run cheap static consistency checks before docs build and package inspection; run resolver proof remotely, not locally. | Confident | User's explicit efficiency preference; project instructions and phase success criteria |

## Corrections Made

No corrections were needed. The phase's material choices are covered by owner-confirmed ADR decisions or by the user's autonomous milestone authorization. The remaining external action is explicitly held for fresh approval.

## Reviewed Todos

- Folded `2026-11-13-lib-moduledoc-enumeration-overclaims.md`: HexDocs exposes the claims; rewrite prose only and keep it consistent with the claims register.
- Folded `2026-11-13-residual-brandbook-pointers.md`: the in-scope guides and panel lens must stop depending on the retired `brandbook/` tree.
- Folded `2026-11-13-example-agents-md-retired-brand-pointer.md`: the example agent note must describe the current identity and `brand/` source.
- Reviewed but not folded: duplicate-registration timing, lockout/rate-limit and passkey-option findings are runtime security changes outside this docs/release phase. The prose must accurately disclose bounded evidence without trying to fix those behaviors.
- Reviewed but not folded: unrelated CI, release automation and historical planning-file privacy TODOs. The phase will run its scoped privacy check without expanding into cleanup of old planning history.

## External Research

- **Hex version status (2026-11-17):** Hex lists `1.7.1`; its release page is the latest non-retired version. Hex's package page reports `1.20.0` retired with reason `invalid`; the release API reports 1.7.1 active and 1.7.2 absent. Sources: [Hex package](https://hex.pm/packages/sigra), [Hex 1.7.1](https://hex.pm/packages/sigra/1.7.1), [1.7.1 release API](https://hex.pm/api/packages/sigra/releases/1.7.1), [1.20.0 release API](https://hex.pm/api/packages/sigra/releases/1.20.0).
- **ExDoc behavior:** the lock pins ExDoc 0.40.3. Its options map assets into generated docs and accept one favicon path; light/dark styling uses ExDoc's `body.dark` theme marker. Preserve the existing Mermaid head hook. Sources: [ExDoc 0.40.3 options](https://hexdocs.pm/ex_doc/0.40.3/ExDoc.html#generate/4-options), [Mix.Tasks.Docs](https://hexdocs.pm/ex_doc/0.40.3/Mix.Tasks.Docs.html), [ExDoc 0.40.3 theme assets](https://github.com/elixir-lang/ex_doc/tree/v0.40.3/assets/css/custom-props).
