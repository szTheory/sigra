---
phase: "277"
slug: "authority-consolidation"
review: "277-REVIEW.md"
dispositioned: "2026-12-22"
open: 2
fixed: 6
deferred: 2
rejected: 2
---

# Phase 277 — Review Disposition

One row per finding from `277-REVIEW.md`. A triaged finding is distinguishable here from a forgotten one.

| Finding | Severity | Summary | Disposition | Evidence |
|---------|----------|---------|-------------|----------|
| CR-01 | critical | The unterminated-block clause interpolated the state tuple instead of destructuring it, so an unterminated flow block raised `Protocol.UndefinedError` rather than the documented `ArgumentError` naming the rubric path and line | **fixed** | `7633cf6ff`. Probe: `flow block opened at PROBE:1 is never closed` as `ArgumentError`. |
| WR-01 | warning | Whitespace-only `title:`/`entry:` header values were accepted, so a bare `title:` rendered an empty heading | **fixed** | `7633cf6ff`. Probe: `flow key title at PROBE:1 has an empty value`. |
| WR-02 | warning | `String.split(…, parts: 4)` let a bare `\|` survive in the instruction; only `" \| "` was rejected | **fixed** | `7633cf6ff`. Probe: `step instruction at PROBE:1 contains \`\|\``. |
| WR-04 | warning | `canonical_cells/1` included the brand-book reconciliation table, so `passkey` was "covered" by the row saying the glossary has no row for it | **fixed** | `7633cf6ff` scopes the scan to the Canonical Terms section and adds real rows for `passkey` and `scheduled deletion`. The fix immediately exposed both as genuinely uncovered — which is the point. |
| WR-07 | warning | `forbidden_citations` matched only the literals `Plan 259` / `ADR 0`; a `Plan 277-04` or `ADR 12` citation passed | **fixed** | `7633cf6ff` widens to `Plan \d+` / `ADR \d+`. The planted control caught the first, over-short `\d` attempt. |
| WR-03 | warning | A `flow` fence nested inside another fenced block is parsed as authority, and a mistyped fence (```` ```flow ignored ````, four backticks) is silently skipped when other blocks exist | **deferred — open** | The parser's contract is "malformed raises", and these two shapes are malformed but silently accepted or skipped. Fixing needs fence-state tracking, which is a parser redesign rather than a patch; the rubric currently has no nested or mistyped fence, so nothing is wrong today. Filed as a todo. |
| WR-05 | warning | The `account`/`Suspended` ban covers 11 of 27 `lib/sigra/admin/**` files and no generated admin template; `CopyScan.banned_terms(:admin)` lacks both terms | **deferred — open** | Widening the scan to all 27 files plus templates is a scope decision with its own violation sweep, not a fix. The phase's plan scoped the guard to 11 files deliberately. Filed as a todo. |
| WR-06 | warning | The rubric — now rendered verbatim by the catalog via `Flows.bind/2` — uses `account` as a person-noun and `end`/`ends` for session termination, both banned by the glossary. The two "single authority" documents disagree | **deferred — open** | Real and ironic: the phase made both documents authoritative without reconciling their vocabularies. Rewriting the rubric's prose cascades into rendered catalog copy and needs its own copy review. Filed as a todo; the `end`/`ended` rewrite is already assigned to Phase 279. |
| IN-01 | info | The `@external_resource` ordering comment is not load-bearing | **rejected — no action** | The ordering is still correct and harmless; the comment overstates its necessity. Cosmetic. |
| IN-02 | info | The `action="..."` regression test exercises a plain string literal, not the attribute path | **rejected — no action** | The test still proves the copy-extraction path; the attribute form is covered by the `CopyScan` unit behaviour. |
| IN-03 | info | `log-in` and plural `accounts` are documented bans but unenforced | **deferred — open** | Folded into the WR-05 todo (guard scope). |
| IN-04 | info | The `Suspended` carve-out exempts any exact segment in `components.ex`, not only the one specimen | **rejected — no action** | The carve-out is keyed on file + exact trimmed segment; `components.ex` contains exactly one such segment, and a second one would be a genuine violation the glossary rules on. Narrowing further would need a line number, which is the rot this phase removed. |
| IN-05 | info | `CopyScan` misses lowercase single-word literals outside `put_flash`/`dgettext` | **deferred — open** | Folded into the WR-05 todo (guard scope). |
| IN-06 | info | The example contract test depends on a `.planning/` note | **rejected — no action** | Intentional: FLOW-02's requirement is that the planning note stop restating the flows, so the test must read it to prove that. |
| IN-07 | info | The committed `:generated` copy baseline is stale at HEAD | **deferred — known** | Pre-existing, captured in `277-01-baseline-red.txt`, left red by the phase's baseline edit. Needs a golden rebless that would sweep unrelated reconciliation drift; already logged in the phase's `deferred-items.md`. |

## Notes

- The reviewer independently verified as correct: CRLF parsing, duplicate-header rejection, zero-step rejection, trailing-blank tolerance, exact file+whole-segment carve-out matching, the `@rubric` path in both repo and Docker image, both example CI cache keys hashing the rubric with no other workflow change, the Dockerfile COPY placement, and the new `review.spec.ts` pointer assertion.
- After the fixes: 52 tests / 0 failures across the three glossary suites, `copy_contract` at its one pre-existing failure, example storybook contract 12/0, full example suite 290/0.
- **Correction (found by the phase verifier).** An earlier version of this note claimed `mix format --check-formatted` was clean in both projects. That was false: the check had been piped through `tail`, so `$?` reported `tail`'s status, not the formatter's. `glossary_coverage_test.exs` — edited by the WR-04 fix in this same commit series — was genuinely unformatted and was the only unformatted file in the root project. Fixed in the follow-up commit; root `mix format --check-formatted` now exits 0.
- `test/example`'s `mix format --check-formatted` still fails, on `design_gallery_live.ex`. That is **pre-existing**: it fails identically at the phase base `5e9ba02cf`, and no phase-277 commit touches the file.
