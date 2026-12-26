---
phase: 277-authority-consolidation
plan: 04
subsystem: docs-and-copy-authority
tags: [glossary, coverage-rule, lang-01, lang-03, copy-scan, exunit, phase-gate]

# Dependency graph
requires:
  - phase: 277-authority-consolidation
    plan: 01
    provides: the untouched-tree pre-existing-red record this plan's phase gate compares against
  - phase: 277-authority-consolidation
    plan: 02
    provides: the whole-document anchor registry, @min_document_anchors 18 and the published-text hygiene rules these new rows must not disturb
  - phase: 277-authority-consolidation
    plan: 03
    provides: the CopyScan-based admin drift guard and the copy fixes that added two rows to the copy-inventory drift
provides:
  - a written coverage boundary (## Coverage Rule) with a committed, machine-checked exclusion block
  - sixteen new Canonical Terms rows covering every domain noun the admin copy sweep measured
  - separate, self-contained rows for suspicious sign-in and sign-in report
  - Sigra.Admin.GlossaryCoverageTest, holding coverage and anti-staleness in both directions
  - the phase's closing gate with every remaining red named and its cause recorded
affects:
  - LANG-01, LANG-03 (closed)
  - any plan that owns the copy-inventory fixture rebless and the golden-fixture rebless (see deferred-items.md)

actuals:
  tokens: 5927
  tasks: 3
  commits: 2
  plan_head_before: c566157ebf924f3bf4744422cd8fa96f11a79900
  plan_head_after: 1390dc70d

tech-stack:
  added: []
  patterns:
    - "A boundary that makes a universal claim checkable is written in the authority document itself and asserted by a test, never left implicit"
    - "An exclusion list is committed in the document and held in two directions: the parsed block must equal the module attribute exactly, and every word in it must still occur in shipped copy"
    - "Both directions carry planted controls, so a green run cannot come from an assertion that never fires"

key-files:
  created:
    - test/sigra/admin/glossary_coverage_test.exs
  modified:
    - guides/reference/admin-glossary.md

key-decisions:
  - "The exclusion block carries sixteen words, not the planned seventeen: `back` appears only inside a @doc example, which CopyScan correctly skips, so no shipped admin surface displays it and the anti-staleness assertion forbids listing it"
  - "The block is parsed from the document and compared for exact equality with @excluded_words, then @excluded_words is checked against live copy — the pair makes a stale entry impossible without weakening either half"
  - "The two detection rows share no vocabulary: the report row never says 'new IP' or 'detected', so neither term can be read as a restatement of the other"
  - "Both detection rows take `editorial`, because REPORT-01..05 ship no surface yet and claiming a machine check would be the dishonest default the phase context forbids"
  - "New rows carry no path:line anchor: the anchor registry binds every anchor to its own row and holds a document floor of 18, so an unanchored row leaves both intact"

patterns-established:
  - "Coverage direction: @domain_nouns -> Canonical cells (a displayed noun has an entry)"
  - "Anti-staleness direction: exclusion block -> live CopyScan copy segments (an entry has a displayed word)"

requirements-completed: [LANG-01, LANG-03]

coverage:
  - id: D1
    description: "The boundary that defines 'every displayed noun' is written in the glossary and asserted, with the committed exclusion list beside it"
    requirement: LANG-01
    verification:
      - kind: unit
        ref: "test/sigra/admin/glossary_coverage_test.exs#the glossary carries the boundary and its closing sentence"
        status: pass
      - kind: unit
        ref: "test/sigra/admin/glossary_coverage_test.exs#parses to exactly the committed words"
        status: pass
    human_judgment: false
  - id: D2
    description: "Every domain noun the admin copy sweep measured as displayed resolves to a Canonical cell"
    requirement: LANG-01
    verification:
      - kind: unit
        ref: "test/sigra/admin/glossary_coverage_test.exs#each @domain_nouns entry appears in a Canonical cell"
        status: pass
      - kind: unit
        ref: "test/sigra/admin/glossary_coverage_test.exs#planted control: a noun that matches no cell is reported"
        status: pass
    human_judgment: false
  - id: D3
    description: "No excluded chrome word can stay on the list after the surfaces stop displaying it"
    requirement: LANG-01
    verification:
      - kind: unit
        ref: "test/sigra/admin/glossary_coverage_test.exs#every excluded word still appears in shipped admin copy"
        status: pass
      - kind: unit
        ref: "test/sigra/admin/glossary_coverage_test.exs#planted control: a word that appears in no copy segment is reported"
        status: pass
    human_judgment: false
  - id: D4
    description: "suspicious sign-in (a system detection event) and sign-in report (a user's assertion) are separate entries with separate predicates"
    requirement: LANG-03
    verification:
      - kind: unit
        ref: "test/sigra/admin/glossary_coverage_test.exs#suspicious sign-in and sign-in report each head a row with its own predicate"
        status: pass
      - kind: unit
        ref: "test/sigra/admin/glossary_coverage_test.exs#the sign-in report row does not define itself as detection"
        status: pass
    human_judgment: false
  - id: D5
    description: "The shipped 'Suspicious sign-in detected' label is pinned and no admin surface claims a sign-in report that does not ship"
    requirement: LANG-03
    verification:
      - kind: unit
        ref: "test/sigra/admin/glossary_coverage_test.exs#the shipped suspicious sign-in label is pinned"
        status: pass
      - kind: unit
        ref: "test/sigra/admin/glossary_coverage_test.exs#no admin surface claims a sign-in report"
        status: pass
    human_judgment: false
  - id: D6
    description: "The phase gate is green for everything this phase owns, and every remaining failure is a recorded pre-existing red with its cause"
    requirement: LANG-01
    verification:
      - kind: integration
        ref: "MIX_ENV=test mix test --exclude scaffold vs 277-01-baseline-red.txt (set membership: 0 new, 5 recorded entries now pass)"
        status: pass
      - kind: integration
        ref: "(cd test/example && MIX_ENV=test mix test) — 290 tests, 0 failures, 198 excluded"
        status: pass
    human_judgment: false

duration: 8min
completed: 2026-12-22
status: complete
---

# Phase 277 Plan 04: The glossary's term set now covers the nouns the admin displays, and the two detection terms stand apart

**The boundary that makes "every displayed noun resolves to a glossary entry" checkable is now written in the glossary itself, with a committed exclusion block held in both directions by a test — and `suspicious sign-in` and `sign-in report` are separate rows, each standing on its own predicate.**

## Performance

- **Duration:** 8 min
- **Started:** 2026-12-22T06:39:45Z
- **Completed:** 2026-12-22T06:47:59Z
- **Tasks:** 3
- **Files modified:** 1 (+1 created)
- **Diff:** 333 insertions, 2 deletions across the two plan files

## Accomplishments

- **The boundary is written, not implied.** A new `## Coverage Rule` section states which nouns need an entry — a product entity, a lifecycle state, an operator action, or a concept the operator must tell apart from a sibling — and closes with the asserted sentence "Interface chrome is out of scope." Without that boundary, LANG-01 as a universal claim could never be verified.
- **The exclusion list is committed and cannot rot.** `### Excluded chrome words` holds a fenced block of the sixteen chrome words the sweep measured, and `Sigra.Admin.GlossaryCoverageTest` holds it in two directions: the parsed block must equal `@excluded_words` exactly, and every word in `@excluded_words` must still occur as a whole word in a `CopyScan.copy_segments/3` segment across `CopyScan.files_for(:admin)`. Deleting one row from the block turns the suite red (measured below).
- **Sixteen new Canonical Terms rows** — `device` in Task 1 plus fifteen in Task 2: `actor`, `event`, `outcome`, `activity` / `last activity`, `audit history`, `IP address`, `user health`, `MFA`, `impersonation`, `branding`, `logo`, `palette`, `theme`, `suspicious sign-in`, `sign-in report`. Two existing cells were amended to name the nouns the surfaces display: the `lock / unlock` row now reads "(the condition is a **lockout**)", and the `Deletion scheduled` reconciliation row now carries "(the state is a **scheduled deletion**)".
- **The two detection terms cannot be conflated.** `suspicious sign-in` is Sigra's own detection event — a sign-in from an IP address the user has not used before, emitted by `lib/sigra/suspicious_login.ex`, shown as "Suspicious sign-in detected". `sign-in report` is a user's assertion that a specific sign-in was not theirs, made in response to the alert email Sigra sends when it flags an unusual sign-in. The report row contains neither "new IP" nor "detected"; neither row mentions the other.
- **The shipped label is pinned and the missing surface is proven absent.** The test asserts `lib/sigra/admin/audit/presenter.ex:48` is exactly `defp action_label("security.suspicious_login"), do: "Suspicious sign-in detected"`, and that no admin copy segment says "sign-in report" — a surface claiming a report that REPORT-01..05 have not shipped would be a defect.
- **The phase gate is green for everything this phase owns.** 31 failures remain in `mix test --exclude scaffold`, all of them in `277-01-baseline-red.txt`; five recorded entries now pass because Plans 02 and 03 fixed them.

## The coverage sweep (throwaway tool, not committed)

Written under `/tmp`, run with `MIX_ENV=test mix run --no-start`, then discarded. Measured at HEAD `c566157eb`:

- `CopyScan.files_for(:admin)` → **40 files**
- `CopyScan.copy_segments/3` → **524 copy segments**
- tokens after tokenising on non-letters, lowercasing and dropping a function-word/interface-verb stoplist → **323 distinct tokens**

The noun list this produced is the one the plan carried, with one correction: **`back` is absent from admin copy at this HEAD.** It appears only inside the `page_back/1` `@doc` example in `lib/sigra/admin/components.ex` (lines 519–527), which `CopyScan` correctly skips because documentation is not copy. No shipped admin surface passes a `label` to `page_back/1` — the only caller is the demo design gallery, which is host-owned. The exclusion block therefore carries sixteen words, not seventeen; see Deviation 1.

Nouns the sweep also confirmed absent, and which the test deliberately does not require: `network`, `known device`, `backup codes`, `magic link`, `your app`, `role`, `permission`, `sign out` (as a phrase), `sign-in report`.

## Task Commits

Each task that changed files was committed atomically:

1. **Task 1: One excluded chrome word and one domain noun, proved end to end** — `6c4c79b79` (feat)
2. **Task 2: Fill the entry gaps and define the two detection terms separately** — `1390dc70d` (feat)
3. **Task 3: Close the phase — run every gate and record the pre-existing reds** — no file change (see below)

**Task 3 produced no commit by design.** The plan defines it as a verification task: "This task adds no new behaviour; if a gate fails for a reason this phase caused, fix it here." Every gate passed without a fix, so there was nothing to stage. Its artifact is this SUMMARY and the gate table below, which land in the plan-metadata docs commit that follows.

**Plan metadata:** the docs commit that follows this SUMMARY.

## Files Created/Modified

- `guides/reference/admin-glossary.md` — new `## Coverage Rule` and `### Excluded chrome words` sections between the Canonical Terms rules and the brand-book reconciliation; sixteen new Canonical Terms rows; the `lock / unlock` and `Deletion scheduled` Canonical cells amended. No anchor added, so the registry count and the document floor are unchanged.
- `test/sigra/admin/glossary_coverage_test.exs` — new `Sigra.Admin.GlossaryCoverageTest`, 10 tests: rule text and block placement, exact block parse, noun-to-cell coverage, anti-staleness against live copy, the two planted controls, the four LANG-03 assertions.

## Decisions Made

- **`back` is not on the exclusion list.** The plan's measurement said all seventeen chrome words were present; the sweep says `back` is not. Listing it would violate the plan's own prohibition ("Never add a noun to the exclusion list that the admin surfaces no longer display") and would make the anti-staleness assertion unsatisfiable. Sixteen measured words are committed instead.
- **The parse test and the staleness test are separate and must both hold.** A block that drifts from `@excluded_words` fails the first; a word in `@excluded_words` that no surface displays fails the second. Neither assertion alone would catch both failure modes.
- **The report row avoids the detection row's vocabulary entirely.** Rather than asserting only that the two cells differ, the report cell is also checked for "new IP" and "detected", so a future edit cannot quietly redefine a user's claim as a system observation.
- **No `path:line` anchor on any new row.** Plan 02's registry requires every anchored row to be registered and holds a document floor of 18 anchors; an unanchored row satisfies both. Where a row needed to name a file it names the path with no line suffix.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] The exclusion block carries sixteen words, not seventeen**

- **Found during:** Task 1 (the sweep)
- **Issue:** The plan's context section stated that all seventeen chrome words were "measured present", `back` among them, and Task 1 asked the block to contain exactly those seventeen. The sweep shows `back` appears in no `CopyScan.copy_segments/3` segment: its only occurrence in the admin lane is inside the `page_back/1` `@doc` example at `lib/sigra/admin/components.ex:519-527`, and documentation is not copy. The only shipped caller of `page_back/1` is the demo design gallery, outside Sigra's admin lane.
- **Fix:** The block carries the sixteen words that are actually displayed (`page`, `search`, `clear`, `open`, `showing`, `total`, `name`, `email`, `type`, `filter`, `quick filters`, `more filters`, `export`, `CSV`, `prefix`, `occurred`), and the test file records in a comment why `back` is absent. Including it would have made the anti-staleness assertion impossible to satisfy while keeping the prohibition that forbids listing a word the surfaces no longer display.
- **Files modified:** `guides/reference/admin-glossary.md`, `test/sigra/admin/glossary_coverage_test.exs`
- **Verification:** `excluded_words(glossary()) == @excluded_words` passes for the sixteen; `stale_words/2` returns `[]` for them; the deliberate-failure control below proves the parse assertion fires.
- **Committed in:** `6c4c79b79`

**2. [Rule 1 - Bug] The `sign-in report` term had to be a quoted literal for the gate to see it**

- **Found during:** Task 2 (acceptance greps)
- **Issue:** The plan's acceptance criterion greps `test/sigra/admin/glossary_coverage_test.exs` for the literal `"sign-in report"` (with the quotes adjacent). The first draft named the term only as `"**sign-in report**"`, so the grep returned 0 while the behaviour was correct.
- **Fix:** The two term names became module attributes — `@detection_term "suspicious sign-in"` and `@report_term "sign-in report"` — and `row_for/2` builds the `**term**` prefix itself. The literal now appears once and the tests read better.
- **Files modified:** `test/sigra/admin/glossary_coverage_test.exs`
- **Verification:** `grep -c '"sign-in report"' test/sigra/admin/glossary_coverage_test.exs` → 1; the four LANG-03 tests pass.
- **Committed in:** `1390dc70d`

---

**Total deviations:** 2 auto-fixed (2 bugs)
**Impact on plan:** No scope change. Deviation 1 corrects a measured premise in the plan's context section and keeps the plan's own prohibition intact; deviation 2 is a naming change in the test so the plan's own acceptance grep can see the term.

## Issues Encountered

- **`back` is the one plan measurement that did not reproduce.** Recorded above rather than papered over. The remaining sixteen words and all thirty-one domain nouns reproduced as the plan stated.
- **The copy-inventory drift grew again, and the gate did not flag it.** Plan 03's two copy fixes added two rows to `test/fixtures/brand/copy-inventory/library.tsv`'s pre-existing 42-row staleness. Because the phase gate compares *test names* by set membership and `Sigra.Brand.CopyInventoryTest`'s four tests were already red in the baseline, the comparison reports **zero new failures** — the growth changes a failure's row count, not its identity. The fixture is not repaired here: regenerating it would sweep in 44 rows across files this phase does not touch, and the test itself asks for a hand-reviewed diff. Logged in `deferred-items.md`.
- **The plan's `golden_diff_test` expectation changed shape.** The plan said its failures include a local `phx_new` archive version mismatch. Run separately, the file reports **2 tests, 2 failures**, and neither mentions the archive: both are golden-fixture drift (the committed fixture predates the current generated tree — expected 48955 bytes vs actual 58544, first mismatch at offset 47 where the fixture lacks the sudo email-link function). Pre-existing, and reblessing is out of this phase's boundary; `mix sigra.fixture.rebless_golden` was not run, per the plan.

## Verification

Every gate, its exact command and its result:

| # | Gate | Result |
|---|---|---|
| 1 | `MIX_ENV=test mix format --check-formatted` | exit 0 |
| 2 | `MIX_ENV=test mix test test/sigra/brand/vocabulary_docs_test.exs test/sigra/admin/glossary_test.exs test/sigra/admin/glossary_coverage_test.exs` | 52 tests, **0 failures** |
| 3 | `MIX_ENV=test mix test test/sigra/brand/copy_contract_test.exs` | 86 tests, **1 failure** — the recorded pre-existing `:generated` scope baseline |
| 4 | `(cd test/example && MIX_ENV=test mix test)` | **290 tests, 0 failures** (198 excluded) |
| 5 | `docker compose -f scripts/uat/docker-compose.yml build web` | exit 0 — image `uat-web` built |
| 6 | `MIX_ENV=test mix test --exclude scaffold` | 33 doctests, 3 properties, **3683 tests, 31 failures**, 12 skipped (28 excluded) |
| 7 | `MIX_ENV=test mix test test/sigra/install/golden_diff_test.exs` (separate run; the module carries `@moduletag :scaffold`, so gate 6 excludes it) | 2 tests, **2 failures** — pre-existing golden-fixture drift |

Gate 4's test count is 290, not the 278 the plan recorded: Plan 02 added 12 tests to `test/example/test/storybook_flows_contract_test.exs`. The gate is about failures, and it reports zero.

### Gate 6: the pre-existing-red set, by set membership

The allowed set is `.planning/phases/277-authority-consolidation/277-01-baseline-red.txt`, captured on the untouched tree before any phase edit (36 failing tests, then the summary line). This run's headers were extracted the same way (`grep -E '^[[:space:]]+[0-9]+\) test'` on the tee'd output, `sed -E 's/^[[:space:]]+[0-9]+\) //'`, sorted) and compared with `comm`:

- **Failures present in this run and absent from the recorded file: none.** No regression.
- **Recorded entries that now pass: 5** — the four `Sigra.Brand.VocabularyDocsTest` anchor tests (Plan 02) and the `Sigra.Brand.CopyContractTest` `:admin` scope baseline (Plan 03). Expected, and not a gate failure.

The 31 remaining failures, by module, with cause:

| Module | Count | Cause |
|---|---|---|
| `Sigra.Brand.CatalogTest` | 15 | One shared cause: `** (KeyError) key :list_error not found` at `lib/sigra/admin/live/users_index_live.ex:101` — `test/support/brand/catalog.ex:680-703` (`users_index_assigns/3`) never supplies `:list_error` while the LiveView renders `list_error={@list_error}`. Cited from Plan 03's verification; not re-diagnosed. |
| `Sigra.Brand.CopyInventoryTest` | 4 | Committed inventory drift: the library lane is 44 rows stale (whole files never inventoried, plus Plan 03's two copy fixes), the generated and raw-auth lanes no longer equal their extractions. Needs a hand-reviewed rebless. |
| `Sigra.Brand.FrozenSurfaceTest` | 2 | Frozen-surface ratchet: `css_classes_sg` lost entries against its baseline, and the gettext-msgid rename table it reads from the planning tree is absent. |
| `Sigra.Brand.CopyContractTest` | 1 | `:generated` scope: `priv/templates/sigra.install/core/settings_live.ex` copy changed (Phase 275) without its baseline entry; needs a golden-fixture rebless. |
| `Sigra.Install.AssetParityTest` | 1 | `test/example/assets/js/passkey_hooks.js` diverged from the installer template (offset 536; 5659 vs 5693 bytes). |
| `Sigra.Install.CssUndefinedClassesTest` | 1 | A class emitted by library or installer markup has no shipped selector. |
| `Sigra.Install.TemplatesLayoutTest` | 1 | Core template count is not the pinned 52. |
| `Sigra.Install.IsolationTest` | 1 | `priv/templates/sigra.install/core/*` count is not the pinned 52. |
| `Sigra.Install.GeneratedImpersonationParityTest` | 1 | Generated settings copy no longer propagates the current scope as the test expects. |
| `Sigra.Install.OldAdminCssCompatibilityTest` | 1 | The 1.7.1 stylesheet's status and session content overlap check fails. |
| `Sigra.Templates.GeneratorEmissionAuditTest` | 1 | `<%= web_module %>.Router` in the organizations template is not covered by any feature `files/1` path. |
| `Sigra.Planning.Phase235Fast01SourceCompleteContractTest` | 1 | Immutable digest drift: `CONTRIBUTING.md`. |
| `Sigra.Planning.Phase236AuditUrlOwnershipTest` | 1 | The audit submit button's source changed; the PNG baselines and the Playwright spec click it by role, so it must not. |

Separately, `golden_diff_test.exs` (excluded from gate 6 by its module tag) fails on golden-fixture drift, as recorded above. It is an environment/fixture red, not a code red.

### Deliberate-failure control (T-277-17)

Both outcomes measured:

1. **Red with a row removed.** The `prefix` line was deleted from the `### Excluded chrome words` block. The suite failed, naming the count:
   `assert excluded_words(glossary()) == @excluded_words` → left 15 words, right 16 (the missing `prefix`) — `10 tests, 1 failure`.
2. **Green after restoring.** The file was restored from the pre-control copy; `git diff` on it is empty and the suite returns `10 tests, 0 failures`.

### Local-only browser lane (carried from Plan 01)

The Storybook review spec (`test/example/priv/playwright/storybook/review.spec.ts`) passed locally — `review support flow` and `review suspected compromise`, 2 passed on port 4390 — and is **not in CI**: no workflow under `.github/` references `SIGRA_STORYBOOK`. That lane is evidence for FLOW-01..03, not for this plan, and is recorded here so the phase summary does not imply hosted coverage it does not have.

## Known Stubs

None. No placeholder copy, no unwired data source, no TODO/FIXME introduced by this plan. Every new glossary row states a rule; none defers to a future edit.

## Threat Flags

None. No new network endpoint, auth path, file-access pattern or trust-boundary schema change. T-277-14 through T-277-18 are mitigated as designed — the coverage rule and exclusion list are in the document with both directions machine-checked (14, 17), the two detection rows are separate and the shipped label is pinned (15), both rows honestly take `editorial` (16), and the phase gate compared against the captured baseline file rather than a remembered list (18). T-277-SC is not applicable: no package was installed.

## User Setup Required

None — no external service configuration required.

## Next Phase Readiness

- **LANG-01 is closed.** The glossary is the single authority for operator-facing domain language, its term set covers every measured displayed noun, and the boundary is written and machine-checked in both directions.
- **LANG-03 is closed.** The two detection terms are separate, self-contained rows; the shipped "Suspicious sign-in detected" label is pinned; no surface claims a report that has not shipped.
- **Two fixture jobs remain, both logged in `deferred-items.md`:** the `copy-inventory` rebless (44 rows, hand-reviewed) and the `golden_diff` fixture rebless. Until the first lands, `CopyInventoryTest`'s library-lane reds will keep growing with every admin copy fix; neither is caused by this phase and neither belongs to its boundary.
- **The CatalogTest `:list_error` cluster** stays the largest pre-existing red (15 tests, one cause) and is unrelated to this phase.

---

*Phase: 277-authority-consolidation*
*Completed: 2026-12-22*

## Self-Check: PASSED

- `guides/reference/admin-glossary.md` exists and carries `## Coverage Rule`, `### Excluded chrome words`, the sentence "Interface chrome is out of scope.", sixteen new Canonical Terms rows, and both amended cells.
- `test/sigra/admin/glossary_coverage_test.exs` exists and defines `Sigra.Admin.GlossaryCoverageTest` (10 tests, 0 failures).
- Both task commits (`6c4c79b79`, `1390dc70d`) are ancestors of HEAD.
- Measured commit count between the plan ledger base and HEAD: **2**.
- `.planning/STATE.md` and `.planning/ROADMAP.md` were not touched by this plan.
