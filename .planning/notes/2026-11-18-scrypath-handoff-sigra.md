---
date: "2026-11-18 19:30"
promoted: false
---

# Scrypath handoff verification for Sigra

Source under review: `/tmp/scrypath-handoff-sigra.md`, dated 2026-11-18. I checked claims against this repository's code, planning history, lockfiles and the linked primary advisory records. Evidence grades: **V** reproduced locally, **R** read in repository files/history, **W** verified against primary web sources, **U** not independently verifiable here.

## Confirmed

1. **Sigra already has token parity guards; the claimed missing check is stale for this project.** **Source:** Scrypath handoff, 2026-11-18 (shared token-parity lesson). **Grade:** R. **Verification result:** the migration table is checked against the shipped stylesheet across light `:root`, system-dark, explicit Light and explicit Dark; the test checks table coverage, cited `brand/tokens.json` values and planted drift cases. The separate parity test checks the four CSS placements. See `test/sigra/brand/token_migration_test.exs`, `test/sigra/brand/token_parity_test.exs`, and Phase 261-03/261-11 summaries. This is a scoped migration contract, not a universal assertion that every brand-book token must be emitted as CSS.

2. **Optional macros must guard missing compile-time dependencies in the macro body.** **Source:** Scrypath handoff, 2026-11-18 (optional storybook route footgun). **Grade:** V. **Verification result:** on local Elixir 1.19.5 / OTP 28, `use`, `import` and `require` of a missing module failed even inside `if false`, an inactive `Mix.env()` branch, a never-called function and a module-body `Code.ensure_loaded?/1` branch. A macro that checks `Code.ensure_loaded?/1` before returning quoted code and returns `quote(do: nil)` when absent compiled successfully. Sigra has no `phoenix_storybook` dependency or route today; this is a verified trigger rule for a future optional macro integration, not a current defect.

3. **The gallery has no denied or revoked catalog previews, although denial behavior is tested.** **Source:** Scrypath handoff, 2026-11-18 (Sigra-specific gallery observation). **Grade:** R. **Verification result:** `DesignGalleryLive` and `DesignGalleryCatalogTest` enumerate nine `catalog-*` cards for sign-in, auth error, two emails and five status words; none shows a denied or revoked state. `ExampleWeb.AdminShellTest` does test the rendered access-denied response. This confirms a visual catalog coverage gap, not a broken denial flow.

4. **The committed dependency locks contain advisory-affected versions; applicability differs by package.** **Source:** Scrypath handoff, 2026-11-18 (secondary advisory note); EEF CVE records linked below. **Grade:** W + R. **Verification result:** root `mix.lock` pins Ecto 3.14.2 and Plug 1.20.3; `test/example/mix.lock` pins Ecto 3.13.5 and Plug 1.19.1. EEF CVE-2026-118391 affects Ecto before 3.14.3 when request-controlled JSON paths or `splice/1` lists enter queries; I found no `json_extract_path` or `splice/1` usage in Sigra/library-example sources, so that advisory's exploit precondition is not established here. EEF CVE-2026-120287 affects Plug before 1.20.4 when an endpoint uses multipart parsing; the example endpoint registers `:multipart`. These lockfiles are not published in the Hex tarball, so this confirms a repository/example dependency exposure, not the exact versions selected by downstream adopters. Follow-up: `2026-11-18-resolve-ecto-plug-advisory-locks.md`.

5. **The Cloak advisories are real, but the generated default is not the vulnerable cipher path.** **Source:** Scrypath handoff, 2026-11-18; EEF CVE records and Hex package changelog. **Grade:** W + R. **Verification result:** Sigra requires `cloak_ecto ~> 1.3`; the root lock contains `cloak_ecto 1.3.0` and `cloak 1.1.4`. EEF CVE-2026-95105 concerns unauthenticated AES-CTR ciphertext; EEF CVE-2026-94206 concerns the PBKDF2 field's iteration-count bug. Sigra's generated vault uses AES-GCM, and no `Cloak.Ecto.PBKDF2` call exists in the inspected Sigra sources. Hex currently lists a separately named `cloaked_ecto` fork with a PBKDF2 fix and no AES-CTR cipher; its drop-in and stored-data migration compatibility are unproven. Follow-up: `2026-11-18-review-cloak-crypto-advisories.md`.

   Primary sources: [EEF CVE-2026-118391](https://cna.erlef.org/cves/CVE-2026-118391.html), [EEF CVE-2026-120287](https://cna.erlef.org/cves/CVE-2026-120287.html), [EEF CVE-2026-95105](https://cna.erlef.org/cves/CVE-2026-95105.html), [EEF CVE-2026-94206](https://cna.erlef.org/cves/CVE-2026-94206.html), and the [cloaked_ecto 1.3.1 changelog](https://hex.pm/packages/cloaked_ecto/1.3.1/files/CHANGELOG.md).

6. **Sigra already records the process-budget lesson locally.** **Source:** Scrypath handoff, 2026-11-18 (shared verification-budget advice); Sigra's v1.50 closeout note and v1.51 brand research summary. **Grade:** R. **Verification result:** the project already records the evidence-machinery overgrowth, a process budget, and a rule to change prerequisites after repeated failed attempts. Keep using those local criteria; do not import the handoff's cross-project percentages as Sigra measurements.

## Hypothesis to test

1. **A typed decision API could help consumers render blocked states in catalogs.** **Source:** Scrypath handoff, 2026-11-18 (Sigra-specific consumer suggestion). **Grade:** U for the sibling use case; R for the local analogy. **Verification result:** `Sigra.Admin.Scope.resolve/3` already returns typed `:unauthenticated`, `:forbidden` and `:not_found` reasons, but it resolves admin resource scope and does not establish a general decision API for the sibling's seven actions. Revisit only when an in-repo consumer story demonstrates the needed shape.

2. **Denied/revoked catalog states may be useful in a future UI verification matrix.** **Source:** Scrypath handoff, 2026-11-18. **Grade:** R for their absence; U for their value. **Verification result:** the gap is real, but the current catalog's nine-card scope does not declare these cases. Add them only if a phase needs visual acceptance for those states.

3. **Scrypath Ops' exact dependency failure remains a sibling-repo claim.** **Source:** Scrypath handoff, 2026-11-18. **Grade:** U. **Verification result:** Sigra's hard `cloak_ecto` requirement is confirmed above; the sibling's Mix constraint, CI gate, and release-blocking consequence are not established from this repository. Do not treat them as Sigra release requirements without checking that repository.

## Rejected / not carried forward

1. **"Sigra has no token parity check" — contradicted.** The Phase 261 table and four-placement CSS tests are present and mutation-controlled. Source: handoff, 2026-11-18; grade R.

2. **Phoenix Storybook advisories and `__render_component__` requirements — not applicable to the current implementation.** Sigra uses its dev-only `DesignGalleryLive`; no `phoenix_storybook` dependency or route exists. Recheck only if the integration changes. Source: handoff, 2026-11-18; grade R.

3. **The Playwright 1.60 / Ubuntu 26.04 failure is not a current Sigra finding.** The repository pins Playwright 1.59.1, while several workflows use `ubuntu-latest`; the specific Playwright 1.60 failure therefore does not describe the current pin. The runner-image claim itself was not independently checked. Source: handoff, 2026-11-18; grade R for the local pin, U for the runner image detail.

4. **The copy-scanner rewrite proposal is not a new backlog item.** The repository already tracks scanner scope and blind spots with probes in `2026-11-14-brand-harness-review-deferred-findings.md`; the handoff's tokenizer suggestion has not been independently measured as the best fix. Source: handoff, 2026-11-18; grade R.

5. **Cross-project action-pin and workflow-permission observations are not Sigra facts.** They were reported from other repositories and were not needed to establish a Sigra-specific brand/UI takeaway. Sigra's own process lessons remain the source of truth. Source: handoff, 2026-11-18; grade U for transfer to Sigra.
