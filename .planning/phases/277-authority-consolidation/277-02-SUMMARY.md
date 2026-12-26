---
phase: 277-authority-consolidation
plan: 02
subsystem: documentation-authority
tags: [glossary, anchor-rot, planted-controls, documentation, exunit]
requires: []
provides:
  - "Whole-document anchor resolution for guides/reference/admin-glossary.md"
  - "@anchor_rows per-row term registry + row_anchor_violations/2"
  - "@min_document_anchors whole-document anchor floor"
affects:
  - "277-04 (adds a ## Coverage Rule section outside the reconciliation slice)"
  - "any later edit to guides/reference/admin-glossary.md"
tech-stack:
  added: []
  patterns:
    - "row-bound anchor registry: each glossary row registers the terms its own anchors may point at"
    - "planted control measured from the file at run time, so it survives legitimate line drift"
key-files:
  created: []
  modified:
    - guides/reference/admin-glossary.md
    - test/sigra/brand/vocabulary_docs_test.exs
key-decisions:
  - "Row binding implemented as a marker-substring registry rather than a table parser; the glossary is one line per row, so a line carrying an anchor identifies its own row"
  - "The borrow control derives its line from components.ex at run time instead of hard-coding 1471, so only real anchor drift turns it red"
requirements-completed: [LANG-02]
coverage:
  - id: D1
    description: "Every code anchor in the glossary names a real file, an in-range line, and a line holding the term its row cites"
    requirement: LANG-02
    verification:
      - kind: unit
        ref: "test/sigra/brand/vocabulary_docs_test.exs#every anchor names a file that exists and a line inside it"
        status: pass
      - kind: unit
        ref: "test/sigra/brand/vocabulary_docs_test.exs#every anchor in the document sits on a line that holds a registered term"
        status: pass
      - kind: unit
        ref: "test/sigra/brand/vocabulary_docs_test.exs#each cited term sits on a line the document actually cites"
        status: pass
    human_judgment: false
  - id: D2
    description: "A row cannot borrow a sibling row's line, and an anchored row with no registration is reported"
    requirement: LANG-02
    verification:
      - kind: unit
        ref: "test/sigra/brand/vocabulary_docs_test.exs#every anchor sits on a line holding a term its own row registers"
        status: pass
      - kind: unit
        ref: "test/sigra/brand/vocabulary_docs_test.exs#planted control: a row that cites a sibling row's line is reported as unbound"
        status: pass
      - kind: unit
        ref: "test/sigra/brand/vocabulary_docs_test.exs#planted control: an anchored line with no row registration is reported"
        status: pass
    human_judgment: false
  - id: D3
    description: "No short-name anchor anywhere in the document; the document holds at least 18 resolvable anchors; the planning-citation ban runs document-wide"
    requirement: LANG-02
    verification:
      - kind: unit
        ref: "test/sigra/brand/vocabulary_docs_test.exs#the document uses full repo paths, never the short-name form"
        status: pass
      - kind: unit
        ref: "test/sigra/brand/vocabulary_docs_test.exs#the document carries at least the minimum number of anchors"
        status: pass
      - kind: unit
        ref: "test/sigra/brand/vocabulary_docs_test.exs#the document cites no plan, planning path or decision record"
        status: pass
    human_judgment: false
metrics:
  duration: "~9m"
  completed: "2026-12-22T06:30:03Z"
  tasks: 3
  files: 2
  commits: 4
  plan_head_before: "c401ab3fa84564ddd96cb14afbca77aad4610ec2"
  plan_head_after: "73812b5a862afbdda06457a018a0c7056b6b6c08"
actuals:
  tokens: 6370
  tasks: 3
  commits: 4
status: complete
---

# Phase 277 Plan 02: Glossary Anchor Resolution Summary

**One-liner:** Every `path:line` anchor in the admin glossary now resolves against the tree — nine stale citations corrected — and the guard is durable: whole-document scope, a per-row term registry that forbids borrowing a sibling's line, a document anchor floor, and a document-wide short-form ban.

## Performance

- **Duration:** ~9 min
- **Started:** 2026-12-22T06:26:26Z
- **Completed:** 2026-12-22T06:30:03Z
- **Tasks:** 3
- **Files modified:** 2

## Accomplishments

- **Nine stale anchors corrected.** The lock copy now cites `user_show_live.ex:359`, the status pill cites its real source `components.ex:1473`, "Deletion scheduled"/"Deleted" cite `components.ex:1474`/`:1475`, the status words cite `components.ex:1471`/`:1472` plus `user_show_live.ex:362`, the component example cites `components.ex:625`, the two success flashes cite `user_sessions_live.ex:84`/`:92`, and Exemplars 4 uses the full path instead of the uncheckable short form. The document now carries 18 full-path anchors and zero short-form anchors.
- **One row's prose re-pointed, not weakened.** The `user status words` row claimed the detail page shows "Confirmed"/"Unconfirmed" pills; that copy no longer exists. The clause now quotes the shipped copy — "Email unconfirmed — the user cannot complete sign-in." — and cites `user_show_live.ex:362`, while the row's ruling (confirmation state is not account status) and the `Active is the status mark rather than a pill` sentence with `index_live.ex:96` are unchanged.
- **Anchor checks moved from one section to the whole document.** `bad_anchors/1`, `unverified_anchors/2`, `anchor_hits/3`, `short_anchors/1` and `forbidden_citations/1` now run over `glossary()`, so the Exemplars and any future section are covered. `@anchor_pairs` grew from 13 to 17 pairs covering every anchor; the two impossible `user_show_live.ex` pairs (`Deletion scheduled`, `Deleted`, `Confirmed`, `Unconfirmed`) were removed because those strings no longer live in that file.
- **New row-bound layer.** `@anchor_rows` registers, per glossary row, the terms that row's own anchors may point at; `row_anchor_violations/2` reports `{:unbound, line, file, anchor_line}` for an anchor its row does not register and `{:unregistered_row, line, anchors}` for an anchored line no marker matches. A separate assertion proves every registration still matches a row, so the registry cannot go stale.
- **Document floor and hygiene.** `@min_document_anchors 18` with a planted control; the reconciliation section keeps its own `@min_anchors 6` untouched. `@required_terms` gained `"Email unconfirmed"` and `"Manage sessions"` (and kept `"Suspended"`). The planning-citation check now runs document-wide, so the `## Coverage Rule` section Plan 04 adds is covered.
- **Test count rose, never fell:** 27 → 33 tests, 0 failures; no planted control was deleted or relaxed.

## Task Commits

1. **Task 1: Resolve every anchor in the whole document, and repair the nine that are stale** — `318e56bf3` (feat)
2. **Task 2: Bind each anchor to its own row so a row cannot borrow a sibling's line** — `a85a316eb` (feat)
3. **Task 3: Ban the short-name form document-wide and hold the anchor floor** — `19001fcad` (feat)
4. **Verification follow-up: measure the borrow control's line at run time** — `73812b5a8` (test)

## Files Created/Modified

- `guides/reference/admin-glossary.md` — nine anchor references corrected; the `user status words` clause rewritten to the copy that exists; Exemplars 4 converted to a full path.
- `test/sigra/brand/vocabulary_docs_test.exs` — whole-document anchor scope, `@anchor_pairs` extended to 17 pairs, new `@anchor_rows` + `row_anchor_violations/2` + `borrowed_line/3`, `@min_document_anchors 18`, document-wide short-form and planning-citation checks, `@required_terms` extended.

## Decisions Made

- **Row binding via marker substrings, not a table parser.** Each glossary row is a single Markdown line, so a line carrying an anchor identifies its own row by a distinctive substring; the registry stays a data attribute rather than new parsing machinery.
- **The borrow control measures its line from the file.** `borrowed_line("lib/sigra/admin/components.ex", "Active", "Deleted")` finds a line holding `Active` but not `Deleted` at run time. Hard-coding `1471` made the control fail on a *correct* mechanism whenever the file shifted — the exact rot this plan exists to eliminate.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] The planted borrow control was coupled to a hard-coded line number**
- **Found during:** Overall verification (the plan's own mutation check)
- **Issue:** The plan's mutation check (one blank line above `defp status_label(:active)`) correctly turned the row-bound test red with `{:unbound, 56/57/58, "lib/sigra/admin/components.ex", ...}`, but it also failed the *planted control*, which cited a fixed `components.ex:1471`. A legitimate edit above the status labels would therefore fail the control while the mechanism was fine, sending the next maintainer to edit the control instead of the anchor.
- **Fix:** Derive the borrowed line at run time via `borrowed_line/3` (a line holding row A's term and not row B's). Re-ran the mutation: the control now passes and exactly the three real anchor checks fail, naming the `components.ex` anchors as `:unbound`. Reverting the blank line returns the file to 33 tests, 0 failures.
- **Files modified:** `test/sigra/brand/vocabulary_docs_test.exs`
- **Verification:** mutation check run twice (before and after the fix); `git diff lib/` empty after revert.
- **Committed in:** `73812b5a8`

---

**Total deviations:** 1 auto-fixed (1 bug)
**Impact on plan:** No scope change. The control is stricter (it still reports `:unbound` for row B) and no longer produces a false red on unrelated edits.

## Issues Encountered

None. The plan's measured baseline (27 tests, 4 failures) reproduced exactly before any edit, and all four failures were this plan's work.

## Verification Evidence

- **Baseline (before any edit):** `MIX_ENV=test mix test test/sigra/brand/vocabulary_docs_test.exs` → **27 tests, 4 failures**, matching `277-01-baseline-red.txt` lines 1–4 (`:394` out of range; six anchors with no registered term; no anchor on the `Locked` line; the impossible `"Deletion scheduled"` pair).
- **After Task 1:** 27 tests, 0 failures (tracer gate re-run end-to-end: green).
- **After Task 2:** 31 tests, 0 failures.
- **After Task 3:** 33 tests, 0 failures.
- **Mutation check (one blank line above `defp status_label(:active)` in `components.ex`):** red, with `anchors its own row does not register: [{:unbound, 56, "lib/sigra/admin/components.ex", 1473}, {:unbound, 57, "lib/sigra/admin/components.ex", 1474}, {:unbound, 58, "lib/sigra/admin/components.ex", 1471}]`. Reverted → green.
- **Anchor inventory:** `grep -oE '(test/example/lib|lib)/[A-Za-z0-9_/]+\.exs?:[0-9]+' guides/reference/admin-glossary.md | wc -l` → **18**, every one a full repo path; the short-form scan returns nothing.
- **Stale-pattern greps:** `user_show_live.ex:394|343|344|345|340`, `components.ex:532`, `user_sessions_live.ex:88|96` → all **0** occurrences.
- **Planning citations in the published guide:** `grep -nE 'Plan 259|\.planning|ADR 0'` → **0**.
- **Format:** `MIX_ENV=test mix format --check-formatted test/sigra/brand/vocabulary_docs_test.exs` → exit 0 at each task boundary.
- **No home-path literal** in the plan diff (`git diff <plan_head_before>..HEAD | grep -nE '[/]Users/|[/]home/'` → empty).

## Known Stubs

None.

## Threat Surface

No new surface. The change is a documentation guard: no runtime code, no new dependency, no network or file-access path beyond the repo-relative files the test already read. T-277-06/07/08 mitigations are implemented as specified (registered-term requirement, whole-document scope, intact planted controls); T-277-09 holds because `forbidden_citations/1` now covers the whole published document.

## Next Phase Readiness

- LANG-02 is satisfied: every glossary anchor resolves, and a one-line drift turns the suite red.
- Plan 04's `## Coverage Rule` section will be inside the document-wide planning-citation and short-form checks automatically.
- STATE.md and ROADMAP.md were left untouched by this executor (orchestrator owns them).

## Self-Check: PASSED

- Both plan files exist and carry the intended changes.
- Four commits present: `318e56bf3`, `a85a316eb`, `19001fcad`, `73812b5a8`.
- `lib/sigra/admin/components.ex` is byte-identical to its pre-mutation state (`git diff lib/` empty).
- STATE.md and ROADMAP.md untouched by this executor.
