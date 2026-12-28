---
phase: 277-authority-consolidation
plan: 03
subsystem: ui
tags: [admin, glossary, copy-contract, drift-guard, copy-scan, adr-005, phoenix-liveview]

# Dependency graph
requires:
  - phase: 277-authority-consolidation
    plan: 02
    provides: settled glossary anchors and the @required_terms list this plan's rulings must not disturb
provides:
  - a drift guard that scans eleven admin files through CopyScan.copy_segments/3
  - two carve-outs keyed on file plus exact trimmed segment, each documented in the glossary
  - a focused render test proving the ADR 005 catalog-only Suspended specimen is a live control
  - glossary rulings on scope, the compact Org · pill, end/ended for session termination, and Suspended
  - a re-pointed admin copy baseline that matches the tree exactly
affects:
  - 279 (owns the four session-termination "end" sites this plan records but does not rewrite)
  - any plan that owns the copy-inventory fixture rebless (see deferred-items.md)

actuals:
  tokens: 8300
  tasks: 3
  commits: 3
  plan_head_before: b0dd9ec1fdb4089d7dae2882b1857f49041d2bfb
  plan_head_after: 8652384929085e2cd8f24330f63cada6073adbd6

tech-stack:
  added: []
  patterns:
    - "Drift guard delegates copy extraction to the CI-authoritative scanner (CopyScan.copy_segments/3) instead of hand-rolling a line stripper"
    - "Carve-outs are a module attribute map keyed on file => permitted exact trimmed segments, so a carve-out cannot exempt another file or another string"
    - "A guard exemption is proved live: an accepted-value assertion plus a render assertion, never a source grep"

key-files:
  created:
    - .planning/phases/277-authority-consolidation/deferred-items.md
  modified:
    - test/sigra/admin/glossary_test.exs
    - guides/reference/admin-glossary.md
    - lib/sigra/admin/live/branding_live.ex
    - lib/sigra/admin/live/users_index_live.ex
    - test/fixtures/brand/copy-baseline.json

key-decisions:
  - "Scan via CopyScan.copy_segments/3 per file, never per line: a line that opens a heredoc raises, and a line scanner produces 13 false positives on HEEx expressions in scope_switcher.ex"
  - "Carve out the catalog-only Suspended specimen by file plus exact segment rather than deleting the clause: ADR 005 Decision 6 mandates it, and deleting it would turn an ADR control into a plan-caused FunctionClauseError"
  - "Phrase the glossary's Suspended ruling without the literal decision-record number: vocabulary_docs_test forbids planning citations in a published guide"
  - "Record the four open end/ended sites in the glossary without rewriting them: Phase 279 owns that sweep"
  - "Re-point the admin baseline (same string, new home) rather than re-initialize it: the fixture is shrink-only and the admin scope must match exactly"

patterns-established:
  - "Planted controls: every carve-out is paired with a test that plants the same word in another in-scope file (and another banned word in the carved file) and requires the guard to report it"
  - "Violation messages name the copy segment, not a line number, because one segment may span several lines"

requirements-completed: [LANG-04]

coverage:
  - id: D1
    description: "The admin drift guard scans eleven files through CopyScan.copy_segments/3, with heredocs, ~H bodies, copy attributes and the auth-replica carve-out handled by the shared scanner"
    requirement: LANG-04
    verification:
      - kind: unit
        ref: "test/sigra/admin/glossary_test.exs#no banned synonyms in admin chrome source files"
        status: pass
      - kind: unit
        ref: "test/sigra/admin/glossary_test.exs#an action=\"...\" value is copy, so a banned term inside it is scanned"
        status: pass
    human_judgment: false
  - id: D2
    description: "No shipped admin surface says 'account' as a person-noun or 'host-owned'; the guard enforces both"
    requirement: LANG-04
    verification:
      - kind: unit
        ref: "test/sigra/admin/glossary_test.exs#no banned synonyms in admin chrome source files"
        status: pass
      - kind: unit
        ref: "test/sigra/admin/glossary_test.exs#the account ban keeps the glossary's 'account takeover' security idiom"
        status: pass
      - kind: integration
        ref: "MIX_ENV=test mix test test/sigra/brand/copy_contract_test.exs (admin scope baseline matches)"
        status: pass
    human_judgment: false
  - id: D3
    description: "The ADR 005 catalog-only Suspended specimen is exempted by name and proved live: :suspended is still an accepted status_mark/1 value and still renders 'Suspended'"
    requirement: LANG-04
    verification:
      - kind: unit
        ref: "test/sigra/admin/glossary_test.exs#:suspended is still an accepted status_mark/1 value"
        status: pass
      - kind: unit
        ref: "test/sigra/admin/glossary_test.exs#status_mark/1 still renders the Suspended specimen"
        status: pass
      - kind: unit
        ref: "test/sigra/admin/glossary_test.exs#a Suspended segment in another in-scope file is a violation"
        status: pass
    human_judgment: false
  - id: D4
    description: "The admin copy baseline holds exactly the two live Org · hits in lib/sigra/admin/scope_switcher.ex, with no stale entry and no new baselined violation"
    requirement: LANG-04
    verification:
      - kind: unit
        ref: "test/sigra/brand/copy_contract_test.exs#real scan of scope :admin (admin chrome and admin templates) hits equal the committed baseline exactly (no new, no stale)"
        status: pass
      - kind: unit
        ref: "test/sigra/brand/copy_contract_test.exs#the baseline file is exactly what the renderer would write"
        status: pass
    human_judgment: false
  - id: D5
    description: "The glossary rules on 'scope' as the product's own noun and on the compact Org · pill, bans end/ended for session termination while recording the four open sites, and records that the catalog-only specimen is the only place 'Suspended' appears"
    requirement: LANG-04
    verification:
      - kind: unit
        ref: "test/sigra/brand/vocabulary_docs_test.exs (whole file: placement, markers, required terms, anchors, hygiene)"
        status: pass
    human_judgment: false

duration: 19min
completed: 2026-12-22
status: complete
---

# Phase 277 Plan 03: Admin copy to glossary terms, and a drift guard that actually covers the lane

**The admin lane now says what the glossary says, and the guard that keeps it that way scans through the CI-authoritative extractor over eleven files with two narrowly-carved, documented exceptions — one of which keeps ADR 005's catalog-only Suspended specimen alive and proved by a render test.**

## Performance

- **Duration:** 19 min
- **Started:** 2026-12-22T06:22:00Z
- **Completed:** 2026-12-22T06:41:00Z
- **Tasks:** 3
- **Files modified:** 5 (+1 created)

## Accomplishments

- The drift guard's hand-rolled line stripper is gone. `check_file/1` now reads a file and iterates `CopyScan.copy_segments(:admin, file, lines)`, the same extractor the brand copy contract runs in CI. That closes the blind spot the old scanner had: its `^\s*defp\s` pattern removed `defp scope_label(...), do: "Org · " <> name` before the term check ran, and it produced 13 false positives on HEEx expressions (`org={@org}`, `@org.name`) in the newly-scoped `scope_switcher.ex`.
- Scope widened from nine files to eleven: `lib/sigra/admin/scope_switcher.ex` and `lib/sigra/admin/audit/presenter.ex` joined, so the compact scope pill and the audit presenter are now inside the guard rather than outside it.
- Two carve-outs, each keyed on file plus the exact trimmed segment: `Org ·` in `scope_switcher.ex` and `Suspended` in `components.ex`. Both are written into the glossary with their reason, so neither is a silent exception.
- The `Suspended` carve-out exempts a live control, not a dead branch: a new focused test asserts `:suspended` is still in `status_mark/1`'s accepted `values` and that `render_component(&Components.status_mark/1, status: :suspended)` still renders the word `Suspended` with `data-status="suspended"`. `lib/sigra/admin/components.ex` is byte-for-byte unmodified.
- `banned_terms/0` grew by `suspended` and by `account` as a person-noun with a `(?!\s+takeover)` lookahead that keeps the glossary's documented security idiom honest.
- Two prose violations fixed: `branding_live.ex`'s workbench intro no longer says "account" or "host-owned" (it says "your app's templates" and keeps all four categories), and `users_index_live.ex`'s empty state now opens "User health", matching the section heading directly above it.
- Glossary gained a **scope** row and an **Org ·** row, `end, ended` on the `revoke` row with the four open sites recorded, and a `Suspended` context rule on both `suspend` rows — the Canonical Terms row is now machine-checked.
- The admin copy baseline was re-pointed, not re-initialized: two stale `admin_shell.ex` entries removed, two live `Org ·` entries added in `lib/sigra/admin/scope_switcher.ex`. The `:admin` scope now matches its baseline exactly.

## Task Commits

Each task was committed atomically:

1. **Task 1: One banned term, enforced end to end through the CI scanner** — `a609fe84e` (test)
2. **Task 2: Fix the prose copy and record the glossary rulings the fixes rest on** — `866dc0826` (feat)
3. **Task 3: Re-point the shrink-only baseline so the admin scope matches exactly** — `865238492` (chore)

**Plan metadata:** the docs commit that follows this SUMMARY.

## Files Created/Modified

- `test/sigra/admin/glossary_test.exs` — CopyScan-based `check_file/1`/`violations_for/2`, `@carve_outs`, extended `@in_scope_files`, extended `banned_terms/0`, planted-control tests, and the ADR 005 specimen proof. 2 tests became 9.
- `guides/reference/admin-glossary.md` — **scope** and **Org ·** rows; `end, ended` plus the open-site record on `revoke`; a `Suspended` context rule on both `suspend` rows; the Canonical Terms `suspend` row's Enforcement cell moved from `editorial` to `test/sigra/admin/glossary_test.exs`.
- `lib/sigra/admin/live/branding_live.ex` — workbench intro rewritten; markup unchanged.
- `lib/sigra/admin/live/users_index_live.ex` — "Account health" → "User health".
- `test/fixtures/brand/copy-baseline.json` — two stale `admin_shell.ex` entries removed, two `scope_switcher.ex` entries added.
- `.planning/phases/277-authority-consolidation/deferred-items.md` — created; logs the copy-inventory fixture drift this plan extends and the other pre-existing reds.

## Decisions Made

- **Segment, not line, in the violation message.** A copy segment may span several lines (hard-wrapped sentences, heredoc bodies), so a line number is not the unit the extractor works in. The message reads `file: <segment> — found '<match>' — use '<canonical>' instead (<description>)`.
- **Carve out the Suspended specimen rather than delete it.** ADR 005 Decision 6 mandates a catalog-only Suspended state; `status_for_user/2` returns only `:deleting`, `:deleted`, `:locked`, `:unconfirmed` or `:active`, so it can never reach a shipped surface. Deleting the clause would convert an ADR control into a plan-caused `FunctionClauseError`.
- **The glossary ruling names the policy, not the decision-record number.** See the deviation below.
- **Re-point the baseline, do not re-initialize it.** The same string moved from a generated template into the library component, and the glossary now rules the pill legitimate. Two entries in, two entries out; the fixture stays shrink-only.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 2 - Missing Critical] The glossary's Suspended ruling could not name "ADR 005 Decision 6"**
- **Found during:** Task 2 (glossary rulings)
- **Issue:** Task 2 step 4 asks the glossary to say the catalog-only specimen is "the catalog-only status-mark specimen ADR 005 Decision 6 mandates". `test/sigra/brand/vocabulary_docs_test.exs` runs `forbidden_citations/1` over the whole published guide and fails on the literal `ADR 0` (its regex is `Plan 259|\.planning|ADR 0`). Writing the plan's phrasing verbatim would have turned the Task 2 gate red.
- **Fix:** The ruling says "the catalog-only status-mark specimen the brand-adoption compatibility policy mandates" instead. The ruling's substance — no suspend control, no Suspended product state, `status_for_user/2` can never return `:suspended`, exactly one segment in exactly one file exempted — is unchanged, and the decision record is still cited by name on the plan side.
- **Files modified:** `guides/reference/admin-glossary.md`
- **Verification:** `MIX_ENV=test mix test test/sigra/brand/vocabulary_docs_test.exs` — 0 failures, including the hygiene test that plants `ADR 005` and requires it to be reported.
- **Committed in:** `866dc0826`

**2. [Rule 2 - Missing Critical] The revoke row records the four open sites without a phase number**
- **Found during:** Task 2 (glossary rulings)
- **Issue:** The plan asks the `revoke` row to record that "four shipped sites still say 'end' and are Phase 279's sweep". The glossary is a published guide; leaking an internal phase number into it is the same class of problem the hygiene test guards, even though the current regex does not match `Phase 279`.
- **Fix:** The row records the rule and the count, names the four sites by file, and says "a follow-up copy sweep owns them". The phase boundary itself is unchanged: nothing is rewritten here.
- **Files modified:** `guides/reference/admin-glossary.md`
- **Verification:** `grep -c 'end, ended'` on the glossary = 1; both suites green.
- **Committed in:** `866dc0826`

**3. [Rule 2 - Missing Critical] Added a permanent planted control for the account lookahead**
- **Found during:** Task 2 (banned-term addition)
- **Issue:** The `(?!\s+takeover)` lookahead is the only thing standing between the new `account` ban and a false positive on the glossary's own security idiom. Nothing tested it, so a later edit could drop it and the only signal would be a future false positive on legitimate copy.
- **Fix:** One test asserts `Account takeover attempt blocked.` is clean and `Account settings` is a violation.
- **Files modified:** `test/sigra/admin/glossary_test.exs`
- **Verification:** test green; both assertions in the same test.
- **Committed in:** `866dc0826`

---

**Total deviations:** 3 auto-fixed (3 missing critical)
**Impact on plan:** All three keep the plan's stated intent intact. Deviations 1 and 2 trade a decision-record/phase citation for wording the project's own published-text hygiene test permits; deviation 3 adds one test. No scope creep, no copy or UI change beyond the two the plan authorised.

## Issues Encountered

- **`gsd_run windows append` refused to write.** `.planning/WINDOWS.md` already had a rendered table that disagrees with its fenced JSON for row id 12 — a pre-existing condition, not caused here. The ledger is optional and the command's guidance is never to hand-edit the table, so nothing was forced; the same deviation is recorded in `deferred-items.md` instead.
- **`test/fixtures/brand/copy-inventory/library.tsv` drift grew by two rows.** That fixture was already 42 rows stale (whole files never inventoried), so `Sigra.Brand.CopyInventoryTest`'s library-lane tests are pre-existing reds recorded in `277-01-baseline-red.txt`. This plan's two copy fixes add two more rows to that drift. Regenerating the TSV would sweep in all 44 rows across files this plan does not touch, and the test itself asks for the diff to be reviewed by hand — so it is logged in `deferred-items.md` rather than done here.

## Verification

| Check | Result |
|---|---|
| `MIX_ENV=test mix test test/sigra/admin/glossary_test.exs test/sigra/brand/vocabulary_docs_test.exs` | 42 tests, **0 failures** |
| `MIX_ENV=test mix test test/sigra/brand/copy_contract_test.exs` | 86 tests, **1 failure** — the pre-existing `:generated` scope baseline only |
| `MIX_ENV=test mix format --check-formatted` | exit 0 |
| `git diff --stat <plan base> -- lib/sigra/admin/components.ex` | empty — `components.ex` unmodified |
| `.planning/STATE.md`, `.planning/ROADMAP.md` | untouched by this plan |

### Planted control (T-277-13)

Both outcomes measured and recorded:

1. **Red with the control planted.** A `<p class="sg-muted">Suspended</p>` segment was added to `lib/sigra/admin/live/users_index_live.ex` — an in-scope file other than `components.ex`. The drift guard failed with:
   `lib/sigra/admin/live/users_index_live.ex: Suspended — found 'Suspended' — use 'suspend (no shipped surface may say Suspended)' instead (Suspended (no product state))`
2. **Green after reverting.** `git checkout -- lib/sigra/admin/live/users_index_live.ex` restored the file (Task 2's copy fix was applied afterwards); the guard returned 0 failures, and `git diff` on that file and on `components.ex` was empty at the point of the control.

The narrowness is also pinned permanently, so it cannot rot: one test plants `Suspended` in `users_index_live.ex` and requires a violation, one plants `Login` in `components.ex` and requires a violation, and one requires the exact carved segments to be exempt in their own files.

## Known Stubs

None. No placeholder copy, no unwired data source, no TODO/FIXME introduced by this plan.

## Threat Flags

None. No new network endpoint, auth path, file-access pattern or trust-boundary schema change. The threat register's T-277-10 through T-277-13 are all mitigated above; T-277-SC is not applicable (no package installs).

## User Setup Required

None — no external service configuration required.

## Next Phase Readiness

- LANG-04 is closed: the shipped admin surfaces use glossary terms verbatim, and the guard covers the scope switcher, the audit presenter, and the two terms that were slipping through.
- Phase 279 (CAT-05) inherits the four `end`/`ended` session-termination sites, now recorded on the glossary's `revoke` row with the rule that will govern the rewrite.
- One follow-up worth scheduling: the `copy-inventory/library.tsv` rebless (44 rows, reviewed by hand). Until it lands, `CopyInventoryTest`'s library-lane reds will keep growing with every admin copy fix.

---
*Phase: 277-authority-consolidation*
*Completed: 2026-12-22*

## Self-Check: PASSED

All five plan files exist, `deferred-items.md` and this SUMMARY exist, and all three task commits (`a609fe84e`, `866dc0826`, `865238492`) are ancestors of HEAD.
