---
phase: 259-compatibility-policy-pinned-source-and-copy-contract
verified: 2026-11-21T07:17:46Z
status: passed
score: 9/9 must-haves verified
covered_files:
  - .gitattributes
  - .planning/decisions/005-brand-adoption-compatibility-policy.md
  - .planning/decisions/006-name-clearance-search-log-and-claims-register.md
  - .planning/phases/259-compatibility-policy-pinned-source-and-copy-contract/259-01-PLAN.md
  - .planning/phases/259-compatibility-policy-pinned-source-and-copy-contract/259-01-SUMMARY.md
  - .planning/phases/259-compatibility-policy-pinned-source-and-copy-contract/259-02-PLAN.md
  - .planning/phases/259-compatibility-policy-pinned-source-and-copy-contract/259-02-SUMMARY.md
  - .planning/phases/259-compatibility-policy-pinned-source-and-copy-contract/259-03-PLAN.md
  - .planning/phases/259-compatibility-policy-pinned-source-and-copy-contract/259-03-SUMMARY.md
  - .planning/phases/259-compatibility-policy-pinned-source-and-copy-contract/259-04-PLAN.md
  - .planning/phases/259-compatibility-policy-pinned-source-and-copy-contract/259-04-SUMMARY.md
  - .planning/phases/259-compatibility-policy-pinned-source-and-copy-contract/259-05-PLAN.md
  - .planning/phases/259-compatibility-policy-pinned-source-and-copy-contract/259-05-SUMMARY.md
  - .planning/phases/259-compatibility-policy-pinned-source-and-copy-contract/259-06-PLAN.md
  - .planning/phases/259-compatibility-policy-pinned-source-and-copy-contract/259-06-SUMMARY.md
  - .planning/phases/259-compatibility-policy-pinned-source-and-copy-contract/259-07-PLAN.md
  - .planning/phases/259-compatibility-policy-pinned-source-and-copy-contract/259-07-SUMMARY.md
  - .planning/phases/259-compatibility-policy-pinned-source-and-copy-contract/259-08-PLAN.md
  - .planning/phases/259-compatibility-policy-pinned-source-and-copy-contract/259-08-SUMMARY.md
  - .planning/phases/259-compatibility-policy-pinned-source-and-copy-contract/259-09-PLAN.md
  - .planning/phases/259-compatibility-policy-pinned-source-and-copy-contract/259-09-SUMMARY.md
  - .planning/phases/259-compatibility-policy-pinned-source-and-copy-contract/259-10-PLAN.md
  - .planning/phases/259-compatibility-policy-pinned-source-and-copy-contract/259-10-SUMMARY.md
  - .planning/phases/259-compatibility-policy-pinned-source-and-copy-contract/259-11-PLAN.md
  - .planning/phases/259-compatibility-policy-pinned-source-and-copy-contract/259-11-SUMMARY.md
  - .planning/phases/259-compatibility-policy-pinned-source-and-copy-contract/259-12-PLAN.md
  - .planning/phases/259-compatibility-policy-pinned-source-and-copy-contract/259-12-SUMMARY.md
  - .planning/phases/259-compatibility-policy-pinned-source-and-copy-contract/259-13-PLAN.md
  - .planning/phases/259-compatibility-policy-pinned-source-and-copy-contract/259-13-SUMMARY.md
  - .planning/phases/259-compatibility-policy-pinned-source-and-copy-contract/259-14-PLAN.md
  - .planning/phases/259-compatibility-policy-pinned-source-and-copy-contract/259-14-SUMMARY.md
  - .planning/phases/259-compatibility-policy-pinned-source-and-copy-contract/259-15-PLAN.md
  - .planning/phases/259-compatibility-policy-pinned-source-and-copy-contract/259-15-SUMMARY.md
  - .planning/phases/259-compatibility-policy-pinned-source-and-copy-contract/259-16-PLAN.md
  - .planning/phases/259-compatibility-policy-pinned-source-and-copy-contract/259-16-SUMMARY.md
  - .planning/phases/259-compatibility-policy-pinned-source-and-copy-contract/259-17-PLAN.md
  - .planning/phases/259-compatibility-policy-pinned-source-and-copy-contract/259-17-SUMMARY.md
  - .planning/phases/259-compatibility-policy-pinned-source-and-copy-contract/259-18-PLAN.md
  - .planning/phases/259-compatibility-policy-pinned-source-and-copy-contract/259-18-SUMMARY.md
  - .planning/phases/259-compatibility-policy-pinned-source-and-copy-contract/deferred-items.md
  - .planning/todos/pending/2026-09-15-generated-confirm-routes-unreachable-both-session-states.md
  - .planning/todos/pending/2026-11-14-generated-reset-request-page-mount-and-user-struct-call.md
  - AGENTS.md
  - CLAUDE.md
  - README.md
  - brand.sha256
  - guides/flows/login-and-logout.md
  - guides/flows/password-reset.md
  - guides/flows/registration.md
  - guides/introduction/architecture.md
  - guides/introduction/code-walkthrough.md
  - guides/introduction/contract.md
  - guides/introduction/demo-showcase.md
  - guides/introduction/getting-started.md
  - guides/recipes/testing.md
  - guides/reference/admin-design-contract.md
  - guides/reference/admin-glossary.md
  - guides/reference/admin-ui-principles.md
  - guides/reference/brand-compatibility.md
  - test/example/README.md
  - test/example/lib/example_web/live/confirmation_live.ex
  - test/example/lib/example_web/live/reset_password_live.ex
  - test/example/lib/example_web/router.ex
  - test/example/priv/playwright/helpers/adminFlows.ts
  - test/example/priv/playwright/helpers/loginSubmit.ts
  - test/example/priv/playwright/tests/demo-showcase.spec.ts
  - test/example/priv/playwright/tests/ga-uat-shift-left.spec.ts
  - test/example/priv/playwright/tests/golden-path.spec.ts
  - test/example/priv/playwright/tests/organizations.spec.ts
  - test/example/priv/playwright/tests/passkey-options.spec.ts
  - test/example/test/example_web/enumeration_parity_test.exs
  - test/example/test/example_web/live/confirmation_live_test.exs
  - test/example/test/example_web/live/reset_password_live_test.exs
  - test/example/test/example_web/login_submit_selector_test.exs
  - test/fixtures/brand/copy-baseline.json
  - test/fixtures/brand/copy-inventory/generated.tsv
  - test/fixtures/brand/copy-inventory/host.tsv
  - test/fixtures/brand/copy-inventory/library.tsv
  - test/fixtures/brand/frozen-surface.json
  - test/fixtures/brand/legacy-profiles.json
  - test/fixtures/brand/public-surfaces.json
  - test/sigra/brand/claims_docs_test.exs
  - test/sigra/brand/copy_contract_test.exs
  - test/sigra/brand/copy_inventory_test.exs
  - test/sigra/brand/frozen_surface_test.exs
  - test/sigra/brand/install_snippet_test.exs
  - test/sigra/brand/instruction_pointers_test.exs
  - test/sigra/brand/legacy_profiles_test.exs
  - test/sigra/brand/name_clearance_test.exs
  - test/sigra/brand/policy_docs_test.exs
  - test/sigra/brand/regen_guard_test.exs
  - test/sigra/brand/source_pin_test.exs
  - test/sigra/brand/vocabulary_docs_test.exs
  - test/support/brand/copy_inventory.ex
  - test/support/brand/copy_scan.ex
  - test/support/brand/regen_guard.ex
covered_digest: "v4:sha256:dd54bae2bd53870d00fb45207ed96ceb867d76e16ed6d4679b76d994cad56e09"
behavior_unverified: 0
overrides_applied: 0
decision_coverage:
  honored: 0
  total: 0
  not_honored: []
---

# Phase 259: Compatibility Policy, Pinned Source and Copy Contract Verification Report

**Phase Goal:** A maintainer can state, and a test enforces, exactly what the rebrand may and may not change: the policy is written, the brand book is pinned in-repo, and the copy and enumeration-safety contracts are under test before any visible change is made.
**Verified:** 2026-11-21T07:17:46Z
**Status:** passed
**Re-verification:** Initial-mode refresh. The prior report had no `gaps:` section, so I established must-haves again from the roadmap and all 18 plans. Its covered-input fingerprint was stale and has been recomputed over the same 96-path set.

## Verification basis

I read all 18 PLAN and 18 SUMMARY files, the current roadmap success criteria, and all 14 Phase 259 requirement entries. I treated the five roadmap criteria as the contract and used plan must-haves to add detail. GSD artifact checks passed for all 59 declared plan artifacts. Some key-link queries could not resolve dynamic file globs or semantic document relationships; I traced those connections manually below.

Current-tree checks run for this verification:

- `source tmp/db.env && MIX_ENV=test mix test test/sigra/brand` — 718 tests, 0 failures.
- `source tmp/db.env && MIX_ENV=test mix test test/sigra/brand/claims_docs_test.exs` — 55 tests, 0 failures.
- `cd test/example && source ../../tmp/db.env && MIX_ENV=test mix test --include example_app test/example_web/enumeration_parity_test.exs` — 38 tests, 0 failures.
- `shasum -a 256 -c brand.sha256` — all 72 manifest entries checked successfully.
- The source pin test in the brand suite also scanned the current vendored tree and its privacy-control cases.

Full root-library and example-app suite results supplied with the verification request were 3,445 tests with 0 failures and 12 skips, and 443 tests with 0 failures, respectively. The supplied `mix ci` evidence reports its format, CSS/token guards, and dependency-off lane passing. Its first nested sandbox test attempt could not spawn two unrelated Phase 235 tests; the same test leg passed outside the host sandbox. I did not dispatch GitHub actions or alter a PR.

For the zero-shipped-bytes criterion, the phase base-to-completion range `aeda7273d..ea295b572` has no diff under `lib/`, `priv/`, `brandbook/`, `brand/`, `.github/`, or `scripts/`. The current HEAD has later Phase 261 changes under `priv/`, `.github/`, and `scripts/`; those postdate Phase 259 and are outside that phase range.

## Goal Achievement

### Observable Truths

| # | Truth | Status | Evidence |
|---|---|---|---|
| 1 | The ADR, contract section, and compatibility guide record frozen and add-only lists, ownership lanes, a surface map with owners, the decisions, and an upgrade-note skeleton. | ✓ VERIFIED | ADR 005 and the guide contain the policy tables and decision records; `contract.md` points to the guide. `policy_docs_test.exs` checks the required headings, decision rows/status dates, owner cells, upgrade-note steps, and contract placement. The later owner confirmation and SC-4 reading are recorded in the ADR and covered by the current docs tests. |
| 2 | The consumed brand-book subset is pinned in `brand/`; drift, privacy, and byte-exact vendoring are tested, and Phase 259 ships no visible bytes. | ✓ VERIFIED | `brand.sha256` validates 72 files; `.gitattributes` contains `brand/** -text linguist-vendored`; `source_pin_test.exs` hashes every file and scans binary metadata with planted controls. The phase base-to-completion diff is empty for shipped and vendored paths. |
| 3 | The frozen-surface ratchet only grows and legacy Branding profile output stays byte-identical. | ✓ VERIFIED | `frozen-surface.json` has the 11 named categories. `frozen_surface_test.exs` checks baseline-subset-of-current, non-vacuity, and extend-only regeneration. `legacy_profiles_test.exs` compares committed outputs for defaults, partial, and explicit profiles. Both are included in the passing brand suite. |
| 4a | Vocabulary rulings, per-lane copy inventory, banned-term and lexicon drift rules are under test. | ✓ VERIFIED | `admin-glossary.md` contains the term rulings and source anchors; `vocabulary_docs_test.exs` resolves anchors. The three committed TSV inventories are compared to fresh extraction; `copy_contract_test.exs` checks new and stale hits against the shrink-only baseline and derives the avoid lexicon from pinned `brand.json`. |
| 4b | Install snippets use the same three-segment dependency requirement across the documented scan roots. | ✓ VERIFIED | `install_snippet_test.exs` scans README, guides, docs, and templates, checks shape/equality and non-vacuity, and includes planted malformed and mismatched controls. |
| 4c | Text-based “Log in” submit locators use the test-only `loginSubmit` helper. | ✓ VERIFIED | The helper is imported and used by the listed specs and `adminFlows`; `login_submit_selector_test.exs` reads the selector from the helper and checks one matching example-host element plus planted controls. The 11 discovered call sites from the plans are replaced. No visible UI or generated template was changed for this selector work. |
| 4d | Enumeration boundaries and known divergences are explicit; a leak on a parity surface makes the test identify exactly that surface. | ✓ VERIFIED | `public-surfaces.json` declares 13 rows with parity, known-divergence, by-design, and not-proven states. The parity harness pins required dimensions and named-surface classes, performs real example-host requests, and tests the one-row leak control. The current module run passed 38 tests. Generated-host defects and known registration/passkey/timing/rate-limit gaps remain explicitly recorded rather than claimed safe. |
| 4e | Published docs and tests do not claim broader enumeration protection than the tested contract. | ✓ VERIFIED | README and flow-guide scope text bounds comparisons to the example host and one attempt, names uncovered areas, and does not claim generated-host safety. `claims_docs_test.exs` checks bounded claim units, retired phrases, README scope, and the reset-guide argument shape; 55 tests passed. Review warning WR-03 is documented below as a limit of the generic argument scanner, not a present false claim. |
| 5 | Name-clearance posture and claims register are recorded without a trademark claim; instruction pointers were changed after approval; privacy and process boundaries hold. | ✓ VERIFIED | ADR 006 is titled “search log, not clearance,” names `crosswake_sigra`, records logo-use/clear-space decisions, and disclaims a trademark claim. `name_clearance_test.exs` cross-checks register rows and registry states. The pointer tests and current AGENTS/CLAUDE/admin guide text point to `brand/`; ADR decision 12 records the 2026-11-13 approval. The phase completion diff has no `.github/` or `scripts/` changes; source-pin and supplied security-audit evidence cover privacy (60/60 threats closed, 0 open). |

**Score:** 9/9 truths verified (0 present-but-behavior-unverified).

The parity truth depends on runtime response comparison and is exercised by the named example-host test. No state transition or cleanup invariant is left without a test. No human verification items remain for this foundation and contract phase.

### Declared scope boundaries

The parity claim is limited to the example host. Generated reset and confirmation behavior, registration and passkey divergences, rate limits, and timing are represented by explicit registry states, notes, and follow-up todos. These are declared boundaries of this phase, not failed must-haves.

## Required Artifacts

| Artifact group | Expected | Status | Details |
|---|---|---|---|
| Policy and guide records | ADR 005, ADR 006, `contract.md`, `brand-compatibility.md`, glossary | ✓ VERIFIED | Present and substantive; current tests check policy structure and claims-register alignment. |
| Pinned source and privacy checks | `brand/`, `brand.sha256`, `.gitattributes`, `source_pin_test.exs` | ✓ VERIFIED | 72/72 manifest entries; one drift-test module; privacy scan covers binary metadata. |
| Copy and surface contracts | Copy inventories, frozen-surface and legacy-profile fixtures, public-surface registry | ✓ VERIFIED | Fixtures are populated and compared to fresh extraction or real behavior by the linked tests. |
| Requirement-linked test modules | Brand tests, parity tests, selector helper/test, example reset/confirmation suites | ✓ VERIFIED | GSD artifact query: 59/59 artifacts across all 18 plans. Focused current runs: 718 brand, 55 claims-doc, and 38 parity tests, all green. |
| Deferred generated-host evidence | Reset and confirmation todos, `deferred-items.md` | ✓ VERIFIED | Paths exist and are asserted where registry rows name a todo. Their limitations are stated in the docs and registry. |

## Key Link Verification

| From | To | Via | Status | Details |
|---|---|---|---|---|
| `contract.md` | `brand-compatibility.md` | Backticked guide path and doc-contract test | WIRED | `policy_docs_test.exs` checks the section and guide reference. |
| `brand/` | `brand.sha256` | Tree hashing and diff | WIRED | `source_pin_test.exs` regenerates in memory and compares every path/hash; direct `shasum` check passed. |
| `brand/brand.json` | Copy scanner and vocabulary tests | JSON term extraction | WIRED | `CopyScan` and `vocabulary_docs_test` read the pinned source. |
| Library/generated sources | Copy inventories and frozen-surface fixtures | AST/regex extraction and exact comparison | WIRED | Inventory and ratchet tests read current files; writers are opt-in and did not alter the worktree. |
| `public-surfaces.json` | Enumeration parity harness and todo records | JSON decode, row-specific probes, todo existence checks | WIRED | The harness reads the fixture and exercises real requests. The reset and confirmation routes reach their LiveViews; current parity module passes. |
| `loginSubmit.ts` | Selector contract test and Playwright specs | Selector extraction, helper imports and calls | WIRED | Test reads the literal from the helper; `demo-showcase.spec.ts` imports and uses both exports. Static source tracing verified the other planned consumers. |
| Published claims | Registry-defined comparison limits | Claim-unit tests and manual comparison | WIRED | `claims_docs_test.exs` scans README/guides and pins the current bounds. The test uses explicit contract assertions rather than loading the registry as a runtime data source. |

The generic key-link query returned “target not referenced in source” for links that use path globs, helper imports, router macros, or prose-to-registry semantics. I traced these cases manually in the extractor tests, helper imports, router declarations, and claims tests above; none is an orphaned artifact.

## Data-Flow Trace (Level 4)

| Artifact | Data variable | Source | Produces real data | Status |
|---|---|---|---|---|
| Enumeration parity harness | Captured response dimensions | Example-host ConnTest/LiveView requests and follow-up responses | Yes | ✓ FLOWING |
| Reset parity probe | Reset-token result and redirect flash | Real account context and database state for existing/unknown email cases | Yes | ✓ FLOWING |
| Confirmation resend probe | Token-count result | Example-host handler and test database before/after request | Yes | ✓ FLOWING |
| Source pin and copy inventory | File bytes, extracted strings, hashes | Current `brand/`, library, templates, and docs | Yes | ✓ FLOWING |

No shipped renderer or API was added in this phase. The behavior-bearing evidence is in the real example-host tests, not a static response or mock.

## Behavioral Spot-Checks

| Behavior | Command | Result | Status |
|---|---|---|---|
| Brand policy, pin, copy, and ratchet contracts | `source tmp/db.env && MIX_ENV=test mix test test/sigra/brand` | 718 tests, 0 failures | ✓ PASS |
| Published claim contract | `source tmp/db.env && MIX_ENV=test mix test test/sigra/brand/claims_docs_test.exs` | 55 tests, 0 failures | ✓ PASS |
| Enumeration parity and positive control | `cd test/example && source ../../tmp/db.env && MIX_ENV=test mix test --include example_app test/example_web/enumeration_parity_test.exs` | 38 tests, 0 failures | ✓ PASS |
| Vendored brand pin | `shasum -a 256 -c brand.sha256` | 72 manifest entries checked | ✓ PASS |
| Phase zero-shipped-bytes boundary | `git diff --stat aeda7273d ea295b572 -- lib priv brandbook brand .github scripts` | Empty diff | ✓ PASS |
| Full root and example suites | Supplied run evidence | Root 3,445 tests, 0 failures/12 skips; example 443 tests, 0 failures | ✓ PASS (supplied evidence) |

## Probe Execution

SKIPPED: none of the 18 plans declares a `probe-*.sh`; this is a policy and test-contract phase, not a migration or tooling phase.

## Requirements Coverage

All 14 requirement IDs declared across the 18 plans match the 14 IDs mapped to Phase 259 in `REQUIREMENTS.md`. No orphaned phase requirement was found.

| Requirement | Source plan(s) | Description | Status | Evidence |
|---|---|---|---|---|
| BPOL-01 | 259-01 | Compatibility policy, lists, lanes, owner map, and SemVer treatment | ✓ SATISFIED | Truth 1 |
| BPOL-02 | 259-02, 259-11 | Pinned brand subset, drift/privacy test, byte-exact attributes | ✓ SATISFIED | Truth 2; 72 checks |
| BPOL-03 | 259-05 | Add-only public-surface ratchet and legacy outputs | ✓ SATISFIED | Truth 3 |
| BPOL-04 | 259-11 | Name-clearance search log and claims register | ✓ SATISFIED | Truth 5 |
| BPOL-05 | 259-01 | Recorded compatibility decisions | ✓ SATISFIED | Truth 1 |
| BPOL-06 | 259-09 | Approved instruction-file pointer update | ✓ SATISFIED | Truth 5 |
| BPOL-07 | 259-01 | Upgrade-note skeleton | ✓ SATISFIED | Truth 1 |
| BCOPY-01 | 259-12 | Reconciled vocabulary table | ✓ SATISFIED | Truth 4a |
| BCOPY-02 | 259-08 | Banned-term and lexicon drift contract | ✓ SATISFIED | Truth 4a |
| BCOPY-03 | 259-07, 259-13–259-18 | Public-surface registry and parity tests | ✓ SATISFIED | Truth 4d |
| BCOPY-04 | 259-06 | Reviewable copy inventories by ownership lane | ✓ SATISFIED | Truth 4a |
| BCOPY-05 | 259-04 | Equal three-segment install snippets | ✓ SATISFIED | Truth 4b |
| BCOPY-06 | 259-03 | Test-only login submit helper | ✓ SATISFIED | Truth 4c |
| BCOPY-07 | 259-10, 259-11, 259-17, 259-18 | Honest, bounded public claims | ✓ SATISFIED | Truth 4e; warning WR-03 below does not affect the current claimed coverage. |

### Decision Coverage

No phase CONTEXT.md exists, so the decision-coverage gate reports “nothing to check” (0/0).

## Test Quality Audit

| Test file/group | Linked requirement | Active | Skipped | Circular | Assertion level | Verdict |
|---|---|---:|---:|---:|---|---|
| `test/sigra/brand/policy_docs_test.exs` | BPOL-01, BPOL-05, BPOL-07 | Yes | No | No | Value and structural assertions with planted controls | PASS |
| `source_pin_test`, `frozen_surface_test`, `legacy_profiles_test` | BPOL-02, BPOL-03 | Yes | No | No | Hash/value equality, ratchet behavior, exact output | PASS |
| `copy_contract_test`, `copy_inventory_test`, `install_snippet_test`, `vocabulary_docs_test` | BCOPY-01, BCOPY-02, BCOPY-04, BCOPY-05 | Yes | No | No | Fresh extraction vs committed expected values and planted controls | PASS |
| `enumeration_parity_test.exs` and reset/confirmation regressions | BCOPY-03, BCOPY-07 | Yes | No | No | Multi-step request/response and state assertions | PASS |
| `claims_docs_test.exs` | BCOPY-07 | Yes | No | No | Exact current wording, bounded-scope checks, retired-phrase controls | PASS, with WR-03 scanner-coverage warning |
| Selector helper and `login_submit_selector_test.exs` | BCOPY-06 | Yes | No | No | Real example-host markup count and source assertion for generated markup | PASS |

No requirement-linked test is disabled. The fixture writers found in test support are opt-in; normal runs compare committed expected values and do not capture new expectations from the system under test. No circular test pattern was found.

## Anti-Patterns Found

| File | Line | Pattern | Severity | Impact |
|---|---:|---|---|---|
| `guides/flows/password-reset.md` and `guides/recipes/testing.md` | 85, 49 | Copyable snippets use `~p"/users/log-in"`, while the generated/example router declares `/users/log_in`. | ⚠️ Warning (review WR-02, open) | Real route-accuracy issue, but route spelling is outside the Phase 259 roadmap and plan must-haves. It does not alter the compatibility or enumeration claims verified here. |
| `test/sigra/brand/claims_docs_test.exs` | 284–292 | The broad reset-call scanner misses no-parentheses calls and bracket-access user expressions. | ⚠️ Warning (review WR-03, open) | The current password-reset guide’s exact argument assertion catches changes to that sample and it currently passes submitted email. The wider scanner could miss a differently written future guide sample; no current published false sample was found. |
| `test/example/test/example_web/enumeration_parity_test.exs` | 384–388, 904–910 | Review WR-01 says the missing-row control crashes. | ℹ️ Review finding not reproduced | The named missing-row control passes in the current 38-test run. `row = Map.get(...)` is a falsey filter when the row is absent, so the later `row["compare"]` expression is not evaluated. The review disposition remains open, but this is not a phase gap. |

No unreferenced `TBD`, `FIXME`, or `XXX` debt marker was found in the phase-relevant source. Grep substring matches such as `JTBD` and the `XXXX-XXXX` UI placeholder are ordinary content, not debt markers.

## Human Verification Required

N/A — this is a foundation and contract phase with no user-facing UI or live service behavior left untested. The request/response behavior is covered by named automated tests. No human-verification item remains.

## Gaps Summary

No roadmap or plan must-have failed. All 9 observable truths are verified, all 59 declared artifacts exist and pass the artifact checks, and the manually traced key links are wired. The two open review warnings are recorded above; neither contradicts a current Phase 259 must-have. No gap-closure plan is needed for this phase.

## Fingerprint

Recomputed with `gsd_run query verification.fingerprint` over the prior report’s exact 96 covered paths. The `covered_files` list and digest in this frontmatter are the verb’s result. The old fingerprint (`v4:sha256:f3048aa6c6337bd4c4e097a33998274ce00c15a508484926c2b901f53e376828`) was stale; this refresh records `v4:sha256:dd54bae2bd53870d00fb45207ed96ceb867d76e16ed6d4679b76d994cad56e09`.

---

_Verified: 2026-11-21T07:17:46Z_
_Verifier: gsd-verifier_
