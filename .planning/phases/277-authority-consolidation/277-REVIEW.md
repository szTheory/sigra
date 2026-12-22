---
phase: 277-authority-consolidation
reviewed: 2026-12-22T14:11:25Z
depth: standard
files_reviewed: 21
files_reviewed_list:
  - guides/reference/admin-glossary.md
  - guides/reference/admin-persona-jtbd-rubric.md
  - lib/sigra/admin/live/branding_live.ex
  - lib/sigra/admin/live/users_index_live.ex
  - test/fixtures/brand/copy-baseline.json
  - test/sigra/admin/glossary_test.exs
  - test/sigra/admin/glossary_coverage_test.exs
  - test/sigra/brand/vocabulary_docs_test.exs
  - test/example/lib/example_web/storybook/flow_parser.ex
  - test/example/lib/example_web/storybook/flows.ex
  - test/example/lib/example_web/storybook/user_flows/support_investigations/suspected_compromise.story.exs
  - test/example/lib/example_web/storybook/user_flows/support_investigations/sign_in_investigation.story.exs
  - test/example/lib/example_web/storybook/user_flows/support_investigations/blocked_sign_in.story.exs
  - test/example/lib/example_web/storybook/user_flows/support_investigations/no_matching_account.story.exs
  - test/example/lib/example_web/storybook/user_flows/support_investigations/organization_access.story.exs
  - test/example/lib/example_web/storybook/user_flows/support_investigations/reproduce_user_issue.story.exs
  - test/example/lib/example_web/storybook/user_flows/support_investigations/scheduled_deletion.story.exs
  - test/example/test/storybook_flows_contract_test.exs
  - test/example/priv/playwright/storybook/review.spec.ts
  - scripts/uat/Dockerfile.example
  - .github/workflows/ci.yml
findings:
  critical: 1
  warning: 7
  info: 7
  total: 15
  necessity: 0
status: issues_found
---

# Phase 277: Code Review Report

**Reviewed:** 2026-12-22T14:11:25Z
**Depth:** standard
**Files Reviewed:** 21
**Status:** issues_found

## Summary

No structural pre-pass was provided; all findings below are from direct review of the listed files plus the modules they call (`test/support/brand/copy_scan.ex`, `test/sigra/brand/copy_contract_test.exs`, `lib/sigra/admin/components.ex`, `lib/sigra/admin/scope_switcher.ex`, `test/example/lib/example_web/storybook/flow_draft.ex`).

I ran the phase's guards rather than trusting them: `test/sigra/admin/glossary_test.exs`, `test/sigra/admin/glossary_coverage_test.exs` and `test/sigra/brand/vocabulary_docs_test.exs` (52 tests, 0 failures), `test/sigra/brand/copy_contract_test.exs` (86 tests, 1 failure — the `:generated` scope, pre-existing and captured in `277-01-baseline-red.txt`), and `test/example/test/storybook_flows_contract_test.exs` (12 tests, 0 failures). I also drove `FlowParser.parse!/2` directly with malformed in-memory rubrics.

Verified correct and not reported: CRLF line endings parse; duplicate header keys raise; a zero-step block raises; trailing blank step lines are tolerated; a missing closing fence *fails* the build (but with the wrong exception — see CR-01); the `@carve_outs` match is exact file + trimmed whole segment, not substring; the `@rubric` path resolves to the repo root and, under `scripts/uat/Dockerfile.example`'s `WORKDIR /app/test/example`, to the `/app/guides/reference/` copy the Dockerfile creates; both example CI cache keys hash the rubric and nothing else in `ci.yml` changed; the `review.spec.ts` pointer assertion matches `Flows.pointer/1`.

The material risks are in the compile-time parser (one broken error path, two silently accepted malformed shapes), in the coverage guard's ability to be satisfied by the reconciliation table, in the new account/suspended guard's narrower file scope, and in a direct contradiction between the two "single authority" documents.

## Critical Issues

### CR-01: Unterminated flow block crashes with `Protocol.UndefinedError`, not the promised `ArgumentError`

**File:** `test/example/lib/example_web/storybook/flow_parser.ex:58-60`
**Issue:** `collect_blocks/4`'s state argument is the tuple `{open_line, lines}`, but the "never closed" clause interpolates it directly:

```elixir
defp collect_blocks([], path, _acc, open_line) do
  raise ArgumentError, "flow block opened at #{path}:#{open_line} is never closed"
end
```

Every reachable call with a non-`nil` state has `open_line == {number, lines}`, so `#{open_line}` raises `Protocol.UndefinedError: protocol String.Chars not implemented for Tuple` instead of the module's documented `ArgumentError` naming the rubric path and opening line. I confirmed this by parsing a rubric with the closing fence removed. The module doc (lines 9-14) and the phase's stated contract ("every malformed shape raises `ArgumentError` at compile time naming the rubric path and the block's opening line") are both false for this shape. There is also no parser unit test, so the contract is unguarded.

**Fix:**
```elixir
defp collect_blocks([], path, _acc, {open_line, _lines}) do
  raise ArgumentError, "flow block opened at #{path}:#{open_line} is never closed"
end
```
Add a direct parser test (none exists today): `assert_raise ArgumentError, ~r/never closed/, fn -> FlowParser.parse!("```flow\nid: flow-a\n", "RUBRIC") end`.

## Warnings

### WR-01: Whitespace-only `title` / `entry` header values are silently accepted

**File:** `test/example/lib/example_web/storybook/flow_parser.ex:139-158` (and `build_flow!/2` at 116-123)
**Issue:** `parse_headers/3` trims `key` and `value` but never rejects an empty value. `build_flow!/2` checks that `id`, `lens`, `entry` and `title` keys are present, but only `id` (regex) and `lens` (whitelist) reject emptiness. I confirmed that `title:   ` and `entry:   ` parse to `title: ""` / `entry: ""` without error. Step rows do check empty fields (`parse_step!/3` lines 189-192), so the header path is the inconsistent one. The phase brief explicitly lists "whitespace-only fields" as a shape that must raise.

**Fix:**
```elixir
[key, value] ->
  key = String.trim(key)
  value = String.trim(value)

  if value == "" do
    raise ArgumentError,
          "flow header #{key} at #{path}:#{open_line} has an empty value"
  end
```

### WR-02: A bare `|` in a step instruction is accepted; only `" | "` is rejected

**File:** `test/example/lib/example_web/storybook/flow_parser.ex:180,194-197`
**Issue:** Fields are split with `String.split(rest, "|", parts: 4)`, so a fourth separator and anything after it stay in the instruction field. The only guard is `String.contains?(instruction, " | ")`. I confirmed `step: one | One | Screen | Do|it.` parses with `instruction: "Do|it."`, which then renders verbatim in the catalog (`<p>{step.description}</p>`). A trailing pipe (`... | Do it.|`) is likewise accepted. The contract says an instruction containing the `|` separator raises.

**Fix:** Do not cap the split; then the existing field-count check catches any pipe:
```elixir
fields = String.split(rest, "|")
if length(fields) != 4 do
  raise ArgumentError,
        "step row at #{path}:#{open_line} has #{length(fields)} fields, expected 4: #{inspect(line)}"
end
```
(The dedicated `" | "` check can then be dropped, or kept for a clearer message.)

### WR-03: A `flow` fence inside another fenced block is parsed as authority; a mistyped fence is silently skipped

**File:** `test/example/lib/example_web/storybook/flow_parser.ex:62-68`
**Issue:** `collect_blocks/4` tracks only whether it is inside a `flow` block. It has no notion of any other Markdown fence, so a documentation example such as:

````markdown
```text
```flow
id: flow-a
lens: platform_admin
entry: /admin
title: A

step: one | One | Screen | Do it.
```
```
````

is accepted as a real flow (I confirmed this). Conversely, an opening fence written as ` ```flow ignored ` or ` ````flow ` is silently skipped; if the rubric still contains other blocks, that flow disappears from the catalog with no error (the seven-flow contract test would catch it in CI, but the parser itself is silent). The stated contract is that malformed shapes fail the build rather than being silently accepted.

**Fix:** Track the enclosing fence: only recognise ```` ```flow ```` when not already inside a non-flow fenced block, and reject a `flow` opening inside another fence. Also reject a fence line that starts with ```` ```flow ```` but is not exactly ```` ```flow ```` (e.g. raise on ```` ```flow<something> ````) so a typo fails loudly.

### WR-04: The coverage guard is satisfied by the brand-book reconciliation table, so `passkey` is "covered" by a row that says the glossary has no row for it

**File:** `test/sigra/admin/glossary_coverage_test.exs:213-226`; `guides/reference/admin-glossary.md:109`
**Issue:** `body_rows/1` collects every four-column table body row in the whole document, and `canonical_cells/1` takes the first cell of each. That includes the "Brand book v2.0 reconciliation" table as well as the Canonical Terms table. `@domain_nouns` includes `"passkey"`, and the only first cell containing it is the reconciliation row `| **passkey** | ... |`, whose own Context rule says "because the glossary has no row for this term". So the coverage direction reports passkey as covered while the document says no canonical row exists for it. The test's moduledoc claims each noun "appears in a Canonical cell"; it does not. Every other `@domain_nouns` entry resolves to a real Canonical Terms row.

**Fix:** Restrict the coverage direction to the Canonical Terms section, e.g. slice from `\n## Canonical Terms\n` to the next `\n## ` before computing `canonical_cells/1`. Then either add a real `**passkey**` row to Canonical Terms or remove `"passkey"` from `@domain_nouns` (the reconciliation section already records the ruling).

### WR-05: The new `account` / `Suspended` guard covers 11 of 27 admin source files and no generated admin template

**File:** `test/sigra/admin/glossary_test.exs:54-66,249-253`; `test/support/brand/copy_scan.ex:97-109`
**Issue:** `@in_scope_files` lists the 8 admin LiveViews, `components.ex`, `scope_switcher.ex` and `audit/presenter.ex` (11 files). The library has 27 `.ex` files under `lib/sigra/admin/` (e.g. `users/detail.ex`, `organizations/detail.ex`, `organization_directory.ex`, `audit/explorer.ex`), and `CopyScan.files_for(:admin)` also scans `priv/templates/sigra.install/admin/**`. The copy contract covers those for the older terms, but `CopyScan.banned_terms(:admin)` does **not** include `account` or `suspended` (`copy_scan.ex:97-109`; the brand book's "account (as a person)" avoid entry is skipped because it carries a parenthetical). So a `Suspended` or person-noun `account` string added to any of the 16 unscanned library files, or to the generated admin shell, is caught by neither guard — despite the glossary's universal claim that "no Suspended copy may appear on a shipped surface" and the `suspend` row's Enforcement naming `glossary_test.exs`. There is no current violation (I grepped), so this is a guard-coverage gap, not a live copy defect.

**Fix:** Either add the two terms to `CopyScan.banned_terms(:admin)` (with a baseline entry for the one `Suspended` specimen, or an explicit carve-out), or extend `@in_scope_files` to every `lib/sigra/admin/**/*.ex` plus `priv/templates/sigra.install/admin/**`. If the narrower scope is deliberate, correct the comment's "Generated auth forms and emails ... never scanned" wording (admin templates are not auth forms/emails) and soften the glossary's universal claim.

### WR-06: The rubric (now the rendered source of catalog copy) violates the glossary's `account` and `revoke`/`end` rules

**File:** `guides/reference/admin-persona-jtbd-rubric.md:79-81,96-99,114,148,164`; rendered at `test/example/lib/example_web/storybook/user_flows/support_investigations/sign_in_investigation.story.exs:33` and `suspected_compromise.story.exs:34`
**Issue:** Phase 277 makes the rubric the single authority for flow steps and the glossary the single authority for domain language, but the two authorities disagree in text that the catalog now renders verbatim:
- `account` as a person-noun: "Confirm the matching account", "Inspect Alice's account", "Check the account status", "support activity on the account", "confirm the account", "if the whole account looks compromised", "Confirm Alice's account", and the flow title "No matching account" (rendered as the folder entry "No Matching Account" in `_support_investigations.index.exs`). The glossary bans `account` as a person-noun except the "account takeover" idiom (`admin-glossary.md:13,55`).
- Session termination as `end`/`ends`: "Choose one device to end, or end every device", "Confirm the sessions that will end", "Every active session for Alice ends immediately". The glossary's `revoke` row bans `end`/`ended` for sessions and says the term is "revoke" or "sign out" (`admin-glossary.md:21`).

The glossary's own carve-out says the demo app's *own* wording is outside Sigra's copy lane (`admin-glossary.md:86`), but this text is Sigra-authored rubric content rendered by the catalog, not demo copy. Either the rubric must be aligned, or the glossary must explicitly carve the rubric/catalog out.

**Fix:** Align the rendered rubric instructions: "Confirm the matching user", "Inspect Alice's user record", "Check the user's status", "support activity on the user's record", "if the whole user record looks compromised", "Confirm Alice's user record"; "Choose one device to revoke, or revoke every session"; "Confirm the sessions that will be revoked"; "Every active session for Alice is revoked immediately". Renaming the flow title "No matching account" is a route/index-label change, so either rename it consistently (rubric + index + spec) or record the exception in the glossary.

### WR-07: `forbidden_citations/1` only catches the literal "Plan 259" and "ADR 0", so new planning citations pass

**File:** `test/sigra/brand/vocabulary_docs_test.exs:312-314`
**Issue:** The helper is `~r/Plan 259|\.planning|ADR 0/`. Phase 277 widened its application from the reconciliation section to the whole document (the test at lines 819-841), but the regex still matches only plan 259 and ADR 0xx. A citation such as "Plan 277-04" or "ADR 12" in the published glossary would pass, so the guard cannot enforce its stated "no planning citation" property. The planted control only exercises "Plan 259" and "ADR 005".

**Fix:**
```elixir
~r/Plan \d+|\.planning|ADR \d+/
```
and extend the planted control to assert "Plan 277" and "ADR 12" are flagged.

## Info

### IN-01: The `@external_resource` ordering comment is not load-bearing

**File:** `test/example/lib/example_web/storybook/flows.ex:10-17`
**Issue:** The comment says `@external_resource` is "Declared BEFORE the read below so the compiler records the dependency". The compiler records the module's external resources from the accumulated attributes at the end of compilation; declaring it before or after `@flows` does not change whether the module is marked stale when the rubric changes. The ordering is harmless, but the stated causal claim is wrong and will mislead the next editor.

**Fix:** Reword to state that `@external_resource` records the dependency and that its position is conventional, not required; or drop the ordering claim.

### IN-02: The `action="..."` regression test does not exercise the attribute path

**File:** `test/sigra/admin/glossary_test.exs:89-97`
**Issue:** The planted input is a bare line `~s'<.button action="Review logins">Go</.button>'`, which `CopyScan` scans in code mode. It captures `"Review logins"` as an ordinary string literal, not as a copy attribute. The test would still pass if `action` were removed from `@copy_attrs`. The actual attribute coverage lives in `copy_contract_test.exs:410-414`.

**Fix:** Wrap the input in a real `~H""" ... """` block (as the contract test does) so the tag-attribute path is exercised, or retitle the test to say it proves string-literal scanning.

### IN-03: The glossary bans `log-in` and plural `accounts`, but neither guard scans for them

**File:** `guides/reference/admin-glossary.md:13,18`; `test/sigra/admin/glossary_test.exs:225-255`; `test/support/brand/copy_scan.ex:97-109`
**Issue:** The `sign-in` row bans `log-in`, and the `user` row bans `account` as a person-noun; the `account` pattern is `\baccount\b(?!\s+takeover)`, which does not match `accounts`, and no pattern matches `log-in`. No current occurrence exists in the scanned files, but the documented bans are not enforced.

**Fix:** Add `{"\\blog-in\\b", "sign-in", "log-in"}` and change the account pattern to `\baccounts?\b(?!\s+takeover)` (or record both as editorial in the Enforcement column).

### IN-04: The `Suspended` carve-out exempts every exact `Suspended` segment in `components.ex`, not just the one specimen

**File:** `test/sigra/admin/glossary_test.exs:68-71,188-195`
**Issue:** `violations_for/2` rejects a segment when `segment in permitted`, so any segment whose trimmed value is exactly `"Suspended"` in `components.ex` is exempt, regardless of where it came from. The ADR 005 test proves the specimen still exists but does not prove it is the only occurrence; a second `Suspended` string added to `components.ex` would be invisible. The glossary says the carve-out is "exactly that one segment in that one file".

**Fix:** Assert the count: `assert Enum.count(segments_of("lib/sigra/admin/components.ex"), &(&1 == "Suspended")) == 1`, or key the carve-out on a narrower unit than the whole file.

### IN-05: `CopyScan`'s copy heuristic misses lowercase single-word literals outside `put_flash`/`dgettext`, which weakens the new `account` guard

**File:** `test/support/brand/copy_scan.ex:809-825,1009-1015`
**Issue:** `copy_literal?/1` treats a one-word lowercase literal as copy only at a direct `put_flash`/`dgettext` message position. A visible label supplied as `"account"` in an `attr ... default:` or an assign is therefore not a copy segment, so the glossary guard's `\baccount\b` pattern cannot see it. The move from the old line scanner to `CopyScan` is a net improvement (it removes the HEEx false positives), but it narrows exactly the lowercase-single-word case that `account` represents. This is latent — no current occurrence.

**Fix:** If the guard must cover that shape, extend `CopyScan` to treat lowercase single-word literals in label/attr/default positions as copy, or add a targeted test documenting the accepted limitation.

### IN-06: The example contract test depends on a `.planning/` note, so archiving planning artifacts breaks a code test

**File:** `test/example/test/storybook_flows_contract_test.exs:7,155-162`
**Issue:** `@note_path` points at `.planning/notes/sigra-support-investigation-flows.md` and `File.read!/1` raises if it is moved. `.planning/` is excluded from code review and is a target of cleanup/archival workflows, so a repository-maintenance step can turn a code test red for a non-code reason. The note is tracked today.

**Fix:** Move the durable "which flows are built vs draft" record under `guides/` (or into the rubric/storybook index), or drop the note assertion and keep the catalog↔rubric checks.

### IN-07: The committed `:generated` copy baseline is stale; `copy_contract_test.exs` is red at HEAD (pre-existing)

**File:** `test/fixtures/brand/copy-baseline.json:22`; `priv/templates/sigra.install/core/settings_live.ex:159`
**Issue:** The baseline still records `"You signed in with a social provider. Set a password to enable email login."`, while the template now says `"You signed in without a password. Verify your email to set one for email login."`. Running `test/sigra/brand/copy_contract_test.exs` gives 1 failure in the `:generated` scope (new hit + stale entry). This predates the phase — both the template and the old baseline entry are unchanged from the diff base, and `277-01-baseline-red.txt` records the failure — but the phase edited this baseline file and fixed the `:admin` half, leaving the `:generated` half red.

**Fix:** Prefer fixing the copy (`"email sign-in"`) and deleting the stale entry, or update the entry in a reviewed commit if the legacy wording is intentionally accepted; record the decision so the next phase does not re-triage it.

---

_Reviewed: 2026-12-22T14:11:25Z_
_Reviewer: Claude (gsd-code-reviewer)_
_Depth: standard_
