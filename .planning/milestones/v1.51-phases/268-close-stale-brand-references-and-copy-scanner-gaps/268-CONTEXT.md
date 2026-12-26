# Phase 268: Close stale brand references and copy scanner gaps - Context

**Gathered:** 2026-11-20 (assumptions mode)
**Status:** Ready for planning

<domain>
## Phase Boundary

Resolve the remaining v1.51 audit items for an outdated completed-TODO record and the Phase 259 copy-contract coverage gaps that still exist in the current source. Confirm the three named reference/panel files remain aligned with the v2 brand in `brand/`; update their source only if a cheap current-source check finds a real discrepancy. Close only verified gaps in the test-only copy scanner/inventory and enumeration-claim contract. Do not retire or alter the pinned legacy `brandbook/` tree, change shipped authentication behavior, or absorb unrelated TODOs.

</domain>

<decisions>
## Implementation Decisions

### Brand references
- **D-01:** Verify `guides/reference/admin-graphic-design-lens.md`, `guides/reference/admin-fractal-scorecard.md`, and `scripts/panel/lenses.mjs` with a cheap source check. They already cite `brand/BRAND.md` / `brand/tokens.json` and use the current Kiln and type rules. Leave these files unchanged if that remains true; make only a minimal factual correction if the check exposes drift, while preserving the panel prompt/schema behavior.
- **D-02:** Reconcile `.planning/todos/completed/2026-11-13-residual-brandbook-pointers.md`: it is marked completed while its body says the three references remain deferred. Update the record to say the live sources were confirmed current and name the verification evidence; do not imply this phase retired the old `brandbook/` tree.

### Copy scanner and claim contract
- **D-03:** Re-check every deferred finding against the current branch before implementing. Existing controls already cover concatenated string literals, OAuth generator templates, common unqualified enumeration claims, and `aria-description` / `data-confirm` / `phx-disable-with` attributes. Keep those protections and their tests; do not duplicate them merely because the 2026-11-14 review note predates those fixes.
- **D-04:** Investigate and close only residual gaps confirmed in current code, including HTML-entity normalization, direct single-word `put_flash`/`dgettext` copy, the visible `value` attribute case, and the mismatch between the nine-file `CopyScan` admin list and the broader library inventory. Decide each case from actual user-visible semantics, with planted positive and negative controls. For input types, known non-text states stay excluded; an unknown static type follows the HTML Standard's invalid-value default (Text), while unresolved dynamic type expressions remain fail-closed. A direct-message exception applies to invoked calls, not function definitions or captures. If a form is intentionally out of scope, document the exact boundary and keep the exclusion testable.
- **D-05:** Keep `priv/templates/sigra.gen.oauth/` in generated-copy scanning. Keep `priv/templates/sigra.upgrade/` out only while its generated files remain migration code with no user-facing copy forms, and preserve the existing assertion that detects such forms if that changes.
- **D-06:** Preserve reviewed, shrink-only copy baselines and inventory review. Any newly covered source may grow a baseline only with an explicit, reviewed diff; do not weaken baseline governance or add CI jobs/CODEOWNERS in this phase.

### Verification and delivery
- **D-07:** Run low-cost checks first: diff/format and source-scope checks, then focused scanner/claims contracts and baseline/inventory parity, then any broader phase gate required by the plan. Fix preflight failures before starting a long suite. Do not claim `act` coverage unless it reproduces a distinct required job without duplicating stronger local or hosted evidence.
- **D-08:** Keep PR #384 open and unmerged. This phase does not authorize a merge, release, tag, publication, repository-setting change, or a public OpenGSD issue; the work can be planned, implemented, and verified locally.

### the agent's Discretion
- Helper names, parser structure, exact planted fixture wording, and plan ordering, provided the scanner remains narrow about non-copy identifiers/paths and any baseline expansion is reviewable.
</decisions>

<specifics>
## Specific Ideas

- The current brand source is `brand/BRAND.md` plus `brand/tokens.json`; the v2 identity uses Kiln (`#C2410C` light / `#F08A55` dark) and Instrument Sans for Sigra-owned text.
- Avoid redoing scanner work that already landed. The plan should first establish a cheap source/test inventory of which deferred findings are already closed and which still reproduce.
- The `todo.match-phase 268` matcher returns many generic unrelated results; only the brand-pointer record and the brand-harness review findings are directly in scope.
</specifics>

<canonical_refs>
## Canonical References

**Downstream agents MUST read these before planning or implementing.**

### Brand identity and reference scope
- `brand/BRAND.md` — current identity, voice, color, typography, and guidance rules.
- `brand/tokens.json` — canonical structured token values.
- `.planning/phases/262-words-and-layout/262-CONTEXT.md` §HexDocs and package boundary — prior boundary for the legacy `brandbook/` tree and its consumers.
- `.planning/phases/263-public-surfaces-and-release-narrative/263-CONTEXT.md` §HexDocs and package boundary — source/package and delivery limits already applied in the milestone.
- `.planning/todos/completed/2026-11-13-residual-brandbook-pointers.md` — the three remaining references and the currently inconsistent completion record.

### Copy-contract implementation and deferred findings
- `.planning/todos/pending/2026-11-14-brand-harness-review-deferred-findings.md` — original findings and re-review evidence; verify each against current code before acting.
- `test/support/brand/copy_scan.ex` — bounded lexicon, admin, and generated-copy scanner.
- `test/support/brand/copy_inventory.ex` — ownership-lane inventory and documented extraction boundaries.
- `test/sigra/brand/copy_contract_test.exs` — scanner controls and committed copy-baseline contract.
- `test/sigra/brand/claims_docs_test.exs` — bounded public enumeration-claim recognizer and planted controls.
- `test/fixtures/brand/copy-baseline.json` and `test/fixtures/brand/copy-inventory/` — reviewable baselines; preserve their shrink-only/regeneration rules.
- `.planning/phases/267-ci-integrity-and-iteration-efficiency/267-CONTEXT.md` §Validation and delivery — cheap-preflight ordering and evidence-based CI policy.
</canonical_refs>

<code_context>
## Existing Code Insights

### Reusable Assets
- `Sigra.Test.Brand.CopyScan` parses Elixir/HEEx copy forms and compares findings against a committed shrink-only baseline.
- `Sigra.Test.Brand.CopyInventory` emits reviewed per-lane TSV catalogs; its generated lane already includes OAuth generator templates, and its library lane covers a wider admin surface than `CopyScan` currently pins.
- `claims_docs_test.exs` already has planted examples for common block/prevent/proof claims and a neutral threat-description control.

### Established Patterns
- Test-only brand contracts use positive and negative planted controls and reject baseline growth unless it is explicitly reviewed.
- `CopyScan` intentionally excludes identifiers, routes, comments, and developer docs; a broader scan must preserve these exclusions.
- Several old review findings are already implemented (joined literal handling, OAuth scope, claim probes, and many copy attributes), so current source and tests outrank stale TODO wording.

### Integration Points
- The three guide/panel files already consume the canonical brand book and tokens; the stale completion record is the only known brand-reference artifact that needs editing.
- Scanner scope connects to `copy-baseline.json`; inventory changes connect to generated/library TSV files and regeneration tests.
- The copy and claims contracts are part of the existing test suite; do not create a separate CI lane for them.
</code_context>

<deferred>
## Deferred Ideas

- Retiring or modifying the vendored `brandbook/` tree and any unrelated ExDoc/favicon behavior — already governed by prior phases and outside these three active references.
- Browser-side JavaScript copy extraction and full raw-literal classification beyond the documented inventory lanes — broader inventory work unless the current scope mismatch proves this is required to close a concrete gap.
- Baseline-tampering CI policy, CODEOWNERS, new workflow jobs, cache/concurrency changes, unrelated TODO matcher results, runtime authentication changes, and public upstream issue filing.

</deferred>

---

*Phase: 268-close-stale-brand-references-and-copy-scanner-gaps*
*Context gathered: 2026-11-20*
