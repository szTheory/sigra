# Phase 268: Close stale brand references and copy scanner gaps - Research

**Researched:** 2026-11-20
**Domain:** In-repo Elixir test contracts and brand-reference records
**Confidence:** HIGH

<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions
- **D-01:** Verify the three named guide/panel files with a cheap current-source check. They already cite brand/BRAND.md / brand/tokens.json and use current Kiln/type rules; leave them unchanged if they remain current and make a minimal factual correction only if the check finds drift.
- **D-02:** Reconcile .planning/todos/completed/2026-11-13-residual-brandbook-pointers.md: its completed status conflicts with its body. Record that the sources were confirmed current and cite verification evidence; do not imply this phase retired the old brandbook/ tree.
- **D-03:** Re-check every deferred finding against the current branch before implementing. Existing controls already cover concatenated string literals, OAuth generator templates, common unqualified enumeration claims, and aria-description / data-confirm / phx-disable-with attributes. Keep those protections and their tests; do not duplicate them merely because the 2026-11-14 review note predates those fixes.
- **D-04:** Investigate and close only residual gaps confirmed in current code, including HTML-entity normalization, direct single-word put_flash/dgettext copy, the visible value attribute case, and the mismatch between the nine-file CopyScan admin list and the broader library inventory. Decide each case from actual user-visible semantics, with planted positive and negative controls. If a form is intentionally out of scope, document the exact boundary and keep the exclusion testable.
- **D-05:** Keep priv/templates/sigra.gen.oauth/ in generated-copy scanning. Keep priv/templates/sigra.upgrade/ out only while its generated files remain migration code with no user-facing copy forms, and preserve the existing assertion that detects such forms if that changes.
- **D-06:** Preserve reviewed, shrink-only copy baselines and inventory review. Any newly covered source may grow a baseline only with an explicit, reviewed diff; do not weaken baseline governance or add CI jobs/CODEOWNERS in this phase.
- **D-07:** Run low-cost checks first: diff/format and source-scope checks, then focused scanner/claims contracts and baseline/inventory parity, then any broader phase gate required by the plan. Fix preflight failures before starting a long suite. Do not claim act coverage unless it reproduces a distinct required job without duplicating stronger local or hosted evidence.
- **D-08:** Keep PR #384 open and unmerged. This phase does not authorize a merge, release, tag, publication, repository-setting change, or a public OpenGSD issue; the work can be planned, implemented, and verified locally.

### the agent's Discretion
- Helper names, parser structure, exact planted fixture wording, and plan ordering, provided the scanner remains narrow about non-copy identifiers/paths and any baseline expansion is reviewable.

### Deferred Ideas (OUT OF SCOPE)
- Retiring or modifying the vendored brandbook/ tree and any unrelated ExDoc/favicon behavior — already governed by prior phases and outside these three active references.
- Browser-side JavaScript copy extraction and full raw-literal classification beyond the documented inventory lanes — broader inventory work unless the current scope mismatch proves this is required to close a concrete gap.
- Baseline-tampering CI policy, CODEOWNERS, new workflow jobs, cache/concurrency changes, unrelated TODO matcher results, runtime authentication changes, and public upstream issue filing.
</user_constraints>

## Project Constraints (from AGENTS.md)

- Use cheap format/source checks before broader tests; preserve deterministic automated proof and do not waive evidence. [VERIFIED: AGENTS.md:18-28]
- Preserve sg-* conventions and Light/Dark/System behavior; no new CI workflow or unrelated scope expansion. [VERIFIED: AGENTS.md:11-16] [VERIFIED: 268-CONTEXT.md:24-28]

## Summary

The three live references are already current: both guides and the panel lens cite brand/BRAND.md and brand/tokens.json, use Kiln and the current type boundary, and retain Space Grotesk only as the Tasklane-host exception. The stale item is the completed todo body, which still says they cite brandbook/. Recheck with a three-file source grep; if it stays clean, update only the todo evidence and do not edit the already-correct sources. [VERIFIED: guides/reference/admin-graphic-design-lens.md:38-46] [VERIFIED: guides/reference/admin-graphic-design-lens.md:118-128] [VERIFIED: guides/reference/admin-fractal-scorecard.md:24-29] [VERIFIED: scripts/panel/lenses.mjs:92-106] [VERIFIED: scripts/panel/lenses.mjs:174-188] [VERIFIED: .planning/todos/completed/2026-11-13-residual-brandbook-pointers.md:15-25]

Historical fixes are present: literal concatenation, OAuth inclusion, the three named attributes, and common enumeration controls. Residual scanner gaps are entity-separated phrases, lower-case single-word direct messages, and semantically visible input values. The scanner's admin library list is only nine files while the inventory covers all admin Elixir sources; the inventory contains user-visible strings outside the pinned list. [VERIFIED: test/support/brand/copy_scan.ex:39-58] [VERIFIED: test/support/brand/copy_scan.ex:76-94] [VERIFIED: test/support/brand/copy_scan.ex:758-810] [VERIFIED: test/sigra/brand/copy_contract_test.exs:643-667] [VERIFIED: test/sigra/brand/claims_docs_test.exs:819-832] [VERIFIED: test/support/brand/copy_inventory.ex:75-76] [VERIFIED: test/support/brand/copy_inventory.ex:186-192] [VERIFIED: test/fixtures/brand/copy-inventory/library.tsv:20-25] [VERIFIED: test/fixtures/brand/copy-inventory/library.tsv:84] [VERIFIED: test/fixtures/brand/copy-inventory/library.tsv:156]

**Primary recommendation:** Extend the existing scanner with narrowly semantic controls, replace only its nine-file admin input list with lib/sigra/admin/**/*.ex, preserve all documented exclusions, and require a reviewed baseline diff if expansion exposes existing hits. [VERIFIED: test/support/brand/copy_scan.ex:21-29] [VERIFIED: test/support/brand/copy_inventory.ex:186-192]

### Browser input-type semantics addendum

The WHATWG HTML Standard says both the missing-value and invalid-value defaults for an `input` element's `type` attribute are the Text state. Therefore, known non-text control states must be excluded explicitly; an unknown static type renders as a text input and its literal value belongs in the visible-copy scan. A dynamic type expression whose value cannot be determined from source remains excluded. Source: [HTML Standard, input type attribute](https://html.spec.whatwg.org/multipage/input.html#attr-input-type).

## Architectural Responsibility Map

| Capability | Primary Tier | Secondary Tier | Rationale |
|---|---|---|---|
| Brand-reference truth | Static docs/panel | Completed todo | Sources are current; the record is stale. [VERIFIED: guides/reference/admin-graphic-design-lens.md:38-46] [VERIFIED: .planning/todos/completed/2026-11-13-residual-brandbook-pointers.md:15-25] |
| Banned-copy enforcement | Test support | Copy-contract test | Existing scanner reduces selected source to copy segments then checks a shrink-only baseline. [VERIFIED: test/support/brand/copy_scan.ex:1-29] [VERIFIED: test/sigra/brand/copy_contract_test.exs:923-966] |
| Broad ownership review | Test support | TSV fixtures | Inventory is a reviewed, broader catalog, not a general user-copy classifier. [VERIFIED: test/support/brand/copy_inventory.ex:20-40] |
| Enumeration claims | Docs contract | Published docs | The recognizer is test-only and already has positive and neutral controls. [VERIFIED: test/sigra/brand/claims_docs_test.exs:769-832] |

## Standard Stack

| Tool | Version | Use |
|---|---:|---|
| Elixir / Mix | 1.19.5 | Existing test harness and checks. [VERIFIED: local environment probe, 2026-11-20] |
| ExUnit | bundled | Existing scanner, inventory, and claim contracts. [VERIFIED: focused test run, 2026-11-20: 172 tests, 0 failures] |
| Sigra.Test.Brand.CopyScan | in-repo | Narrow copy matching; preserve its fail-closed parser behavior. [VERIFIED: test/support/brand/copy_scan.ex:60-62] |
| Sigra.Test.Brand.CopyInventory | in-repo | Broad deterministic ownership inventory. [VERIFIED: test/support/brand/copy_inventory.ex:30-40] |

No package is installed or recommended; a Package Legitimacy Audit is not applicable. [VERIFIED: 268-CONTEXT.md:9-28]

## Architecture Patterns

### Data Flow

    live docs/panel -> cheap three-file scope check -> completion-record evidence
    admin/generated source -> CopyScan semantic segments -> rules -> shrink-only baseline
    same sources -> CopyInventory reviewed catalog -> TSV parity
    published Markdown -> claim-unit recognizer -> focused contract

### Prescriptive implementation rules

1. Keep concatenation, OAuth, current attributes, and claim controls unchanged. [VERIFIED: test/support/brand/copy_scan.ex:235-239] [VERIFIED: test/support/brand/copy_scan.ex:758-801] [VERIFIED: test/sigra/brand/claims_docs_test.exs:819-832]
2. Normalize word-separator entities before matching. Normalize currently only collapses whitespace. [VERIFIED: test/support/brand/copy_scan.ex:343-348] [ASSUMED: use a small fixed separator map rather than a general entity decoder]
3. Recognize a lower-case one-word literal only at the direct message argument of put_flash or dgettext. Do not relax copy_literal?/1. [VERIFIED: test/support/brand/copy_scan.ex:804-815] [VERIFIED: test/support/brand/copy_inventory.ex:442-445]
4. Support value only where rendered as text. Add a displayed-input positive and hidden/control negative; current sources include visible labels and hidden values. [VERIFIED: lib/sigra/admin/live/users_index_live.ex:180-183] [VERIFIED: priv/templates/sigra.install/core/login_html.ex:65] [VERIFIED: priv/templates/sigra.install/admin/components/admin_shell.ex:358-359] [ASSUMED: exact input-type allow-list]
5. Broaden the admin scanner to lib/sigra/admin/**/*.ex; do not add lib/sigra/error.ex to :admin. The inventory admits error copy only via safe_message/1, which raw scanning cannot preserve. [VERIFIED: test/support/brand/copy_inventory.ex:75-76] [VERIFIED: test/support/brand/copy_inventory.ex:186-192] [VERIFIED: test/support/brand/copy_inventory.ex:404-416]
6. Keep OAuth in and upgrades out; preserve the existing assertion that upgrades contain no user-copy forms. [VERIFIED: test/sigra/brand/copy_contract_test.exs:835-866] [VERIFIED: test/sigra/brand/copy_inventory_test.exs:83-128]

## Don't Hand-Roll

| Problem | Do not build | Use instead |
|---|---|---|
| Source execution | Template/source evaluator | Existing non-evaluating scanner and inventory parser. [VERIFIED: test/support/brand/copy_scan.ex:60-62] [VERIFIED: test/support/brand/copy_inventory.ex:35-36] |
| General raw-string scanner | Repo-wide literal classification | Existing semantic scanner plus intentionally broader reviewed inventory. [VERIFIED: test/support/brand/copy_inventory.ex:20-24] |
| Full entity parser | New package or universal decoder | Fixed word-separator normalization with controls. [ASSUMED] |

## Common Pitfalls

- Do not use the stale completed todo as evidence that the three sources still need edits. [VERIFIED: .planning/todos/completed/2026-11-13-residual-brandbook-pointers.md:15-25]
- Do not make all lower-case literals or all value attributes copy. [VERIFIED: test/support/brand/copy_scan.ex:804-815] [VERIFIED: priv/templates/sigra.install/core/login_html.ex:65]
- Run the widened scanner before touching the baseline; new and stale entries already fail. [VERIFIED: test/sigra/brand/copy_contract_test.exs:879-966]

## Code Examples

Use the existing positive-and-negative planted-control style: approved attributes are individually proven while unrelated attributes are ignored; direct semantic additions must receive the same paired proof. [VERIFIED: test/sigra/brand/copy_contract_test.exs:643-667] Keep real source-list, baseline, and inventory parity assertions after the planted checks. [VERIFIED: test/sigra/brand/copy_contract_test.exs:817-966]

## State of the Art

| Prior finding | Current state |
|---|---|
| Joined string literals | Closed. [VERIFIED: test/support/brand/copy_scan.ex:758-801] |
| OAuth generated copy | Closed. [VERIFIED: test/support/brand/copy_scan.ex:235-239] [VERIFIED: test/support/brand/copy_inventory.ex:156-168] |
| aria-description, data-confirm, phx-disable-with | Closed. [VERIFIED: test/support/brand/copy_scan.ex:91-94] |
| Common enumeration claims | Closed. [VERIFIED: test/sigra/brand/claims_docs_test.exs:819-832] |
| Live retired-brand references | Closed in source; completion narrative remains stale. [VERIFIED: scripts/panel/lenses.mjs:103-106] [VERIFIED: .planning/todos/completed/2026-11-13-residual-brandbook-pointers.md:15-25] |

## Assumptions Log

| # | Claim | Risk if Wrong |
|---|---|---|
| A1 | Fixed separator-entity normalization is enough; no general entity decoder is needed. | A new entity spelling could evade matching. |
| A2 | Displayed value semantics should be an explicit input-type boundary. | A rare rendered control could be missed or a control token could be included. |

## Environment Availability

| Dependency | Available | Version |
|---|---|---|
| Elixir | yes | 1.19.5 / OTP 28. [VERIFIED: local environment probe, 2026-11-20] |
| Mix | yes | 1.19.5. [VERIFIED: local environment probe, 2026-11-20] |

## Validation Architecture

- Cheap preflight: git diff --check, exact source-scope checks, then mix format --check-formatted on support and contract files. Format passed during research. [VERIFIED: local check, 2026-11-20]
- Focused phase gate: mix test test/sigra/brand/copy_contract_test.exs test/sigra/brand/copy_inventory_test.exs test/sigra/brand/claims_docs_test.exs. Passed during research: 172 tests, 0 failures. [VERIFIED: focused test run, 2026-11-20]
- Wave 0 additions: planted entity/direct-message/visible-value controls; expanded-admin source-list control; focused brand-reference check before the todo evidence update. [VERIFIED: 268-CONTEXT.md:20-27]
- Regenerate a TSV or modify copy-baseline.json only after a reviewed diff; do not initialize an existing scope. [VERIFIED: test/support/brand/copy_scan.ex:21-29]

## Security Domain

No runtime authentication, session, authorization, or cryptography code changes are in scope. The applicable harness control is fail-closed parsing: malformed source raises rather than disappearing from inspection. [VERIFIED: 268-CONTEXT.md:9-10] [VERIFIED: test/support/brand/copy_scan.ex:60-62] The primary threat is a banned phrase hidden in an untested form; mitigate with planted positive and negative controls plus existing baseline parity. [VERIFIED: test/sigra/brand/copy_contract_test.exs:923-966]

## Sources

### Primary (HIGH confidence)

- [VERIFIED: test/support/brand/copy_scan.ex:31-62, 76-94, 235-239, 758-810, 1068-1126]
- [VERIFIED: test/support/brand/copy_inventory.ex:20-40, 75-76, 156-168, 186-192, 404-416]
- [VERIFIED: test/sigra/brand/copy_contract_test.exs:643-667, 817-966]
- [VERIFIED: test/sigra/brand/claims_docs_test.exs:769-832]
- [VERIFIED: guide/panel and completed-todo sources cited inline.]

### Secondary / Tertiary

None; this was source-only research.

## Metadata

**Confidence breakdown:** Standard stack HIGH; architecture HIGH; residual semantic-boundary details MEDIUM and recorded as A1-A2.
**Research date:** 2026-11-20
**Valid until:** 2026-12-20
