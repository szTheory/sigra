---
phase: 277-authority-consolidation
plan: 01
subsystem: storybook-catalog-and-docs-authority
tags: [flow-authority, compile-time-parsing, storybook, documentation]
requires: []
provides:
  - "ExampleWeb.Storybook.FlowParser"
  - "ExampleWeb.Storybook.Flows"
  - "## Operator Flows section with seven flow blocks"
affects:
  - "test/example Storybook catalog"
  - "UAT Docker image build"
  - "example CI cache keys"
tech-stack:
  added: []
  patterns:
    - "@external_resource + module-attribute compile-time parse"
    - "separate parser module (attribute cannot call a same-module function)"
key-files:
  created:
    - .planning/phases/277-authority-consolidation/277-01-baseline-red.txt
    - test/example/lib/example_web/storybook/flow_parser.ex
    - test/example/lib/example_web/storybook/flows.ex
    - test/example/test/storybook_flows_contract_test.exs
  modified:
    - guides/reference/admin-persona-jtbd-rubric.md
    - test/example/lib/example_web/storybook/user_flows/support_investigations/sign_in_investigation.story.exs
    - test/example/lib/example_web/storybook/user_flows/support_investigations/suspected_compromise.story.exs
    - test/example/lib/example_web/storybook/user_flows/support_investigations/blocked_sign_in.story.exs
    - test/example/lib/example_web/storybook/user_flows/support_investigations/no_matching_account.story.exs
    - test/example/lib/example_web/storybook/user_flows/support_investigations/organization_access.story.exs
    - test/example/lib/example_web/storybook/user_flows/support_investigations/reproduce_user_issue.story.exs
    - test/example/lib/example_web/storybook/user_flows/support_investigations/scheduled_deletion.story.exs
    - test/example/priv/playwright/storybook/review.spec.ts
    - .planning/notes/sigra-support-investigation-flows.md
    - scripts/uat/Dockerfile.example
    - .github/workflows/ci.yml
decisions:
  - "Parser lives in a separate module; Flows owns @rubric/@external_resource and the public surface"
  - "Flow maps keyed by flow-id atom; each flow's id kept as the string for literal assertions"
  - "Draft flows derive instructions (not titles); anti-restatement is kind-aware"
metrics:
  duration: "~10m"
  completed: "2026-12-22T06:24:55Z"
  tasks: 3
  files: 16
  commits: 3
  plan_head_before: "335d7f2fee89b80df3ee0bc1893ce454da4a6e6e"
  plan_head_after: "d7f99264bfb41c937a7c8df23b65f8c7fe6e6eb5"
actuals:
  tokens: 14107
  tasks: 3
  commits: 3
status: complete
---

# Phase 277 Plan 01: Operator Flow Authority Summary

**One-liner:** The admin persona-JTBD rubric now owns all seven operator flows as machine-readable `flow` blocks, and the Storybook catalog derives its steps from that document at compile time — no story restates a flow.

## What Was Built

- **`guides/reference/admin-persona-jtbd-rubric.md`** — new `## Operator Flows` section between Lens Definitions and Verdict Scale, carrying seven ```` ```flow ```` blocks (`flow-support-investigator`, `flow-suspected-compromise`, `flow-blocked-sign-in`, `flow-org-admin`, `flow-reproduce-user-issue`, `flow-no-matching-account`, `flow-scheduled-deletion`). Each block is `key: value` headers plus `step: id | title | screen | instruction` rows, with `{email}` as the only placeholder. `flow-platform-admin` stays a lens-table ledger label with no block (the catalog has no platform-admin flow story).
- **`test/example/lib/example_web/storybook/flow_parser.ex`** — `ExampleWeb.Storybook.FlowParser.parse!/2`, a line-oriented state machine (not a regex) that raises `ArgumentError` naming the rubric path and the block's opening line on every malformed shape: no blocks, unterminated block, missing/unknown/duplicate header key, unknown lens, zero steps, wrong field count, empty field, embedded ` | `, bad id grammar, duplicate step id, duplicate flow id.
- **`test/example/lib/example_web/storybook/flows.ex`** — `ExampleWeb.Storybook.Flows` owns `@rubric` + `@external_resource @rubric` and reads `FlowParser.parse!(@rubric)` from a module attribute. Public surface: `flows/0`, `steps/1`, `step_ids/1`, `step_titles/1`, `step_instructions/1`, `pointer/1`, `bind/2`.
- **Seven stories** — the two built flows (`sign_in_investigation`, `suspected_compromise`) render full step maps from `Flows.steps/1` with a step→presentation attribute; the five draft flows render `Flows.step_instructions/1` through the unchanged `FlowDraft`. Every `doc/0` is a one-line `Flows.pointer/1`.
- **`test/example/test/storybook_flows_contract_test.exs`** — 12 tests: ordered step ids per flow, the exact seven flow ids, non-empty titles/screens, one-line pointers, `bind/2` behavior, kind-aware anti-restatement (titles for built flows, instructions for draft flows), byte-stable draft instructions, curly-apostrophe pins, the index's seven entries, the planning note restating no step title, and the rubric carrying no `.planning` or home-path literal.
- **`.planning/notes/sigra-support-investigation-flows.md`** — reduced to a pointer plus a built/draft status list; no flow steps.
- **`scripts/uat/Dockerfile.example`** — one `COPY guides/reference/admin-persona-jtbd-rubric.md /app/guides/reference/` before `RUN mix compile`, with a comment.
- **`.github/workflows/ci.yml`** — the rubric added to both example cache keys (`example_unit` test scope and `http_smoke` dev scope).
- **`.planning/phases/277-authority-consolidation/277-01-baseline-red.txt`** — the complete pre-existing-red record captured before any edit: 36 failure headers + the summary line `33 doctests, 3 properties, 3660 tests, 36 failures, 12 skipped (28 excluded)`.

## Decisions Made

- **Parser is a separate module.** An Elixir module attribute cannot call a function defined in the same module; `FlowParser` compiles first from the compile-time dependency, and `Flows` keeps `@rubric`/`@external_resource` and its public surface.
- **`lens` stored as an atom**, flow map keyed by flow-id atom (`:flow_support_investigator`), each flow's `id` kept as the string (`"flow-support-investigator"`) so the contract test can assert the literal ids.
- **Draft flows derive instructions, not titles.** `FlowDraft` prints the instruction; the anti-restatement assertion is kind-aware so a draft story is not failed by a title that legitimately appears inside an instruction.

## Deviations from Plan

### Auto-fixed / clarified issues

**1. [Rule 2 - Verification method] Deliberate-failure control**
- **Found during:** Task 3 verification
- **Issue:** The plan's `<verification>` says "temporarily delete one step row … confirm it raises naming the rubric path." Deleting a whole step row does **not** raise: the rubric is the authority, so a deleted row is a legitimate (if mistaken) authority edit, and the parser correctly returns a shorter flow. The compile succeeds; the contract test is what catches the drift (`step_ids` mismatch).
- **Fix:** Ran the control both ways and recorded reality. Control A (delete `step: audit | …`) compiled green — proving whole-row deletion is a contract-test concern, not a compile concern. Control B (remove a required `title:` header → genuinely malformed block) failed the compile exactly as T-277-01 requires: `** (ArgumentError) flow block at …/admin-persona-jtbd-rubric.md:73 is missing the title key`; restoring the header returned the build green.
- **Files modified:** none committed (rubric restored byte-identical; `git diff` empty).

**2. [Rule 3 - Environment] Browser lane ran on port 4390, not 4389**
- **Found during:** Local browser-lane run
- **Issue:** Port 4389 was already held by a pre-existing `beam.smp` process I did not start. The dev endpoint port is compile-time-validated, so a plain re-boot on a new port aborted with `validate_compile_env`.
- **Fix:** Wiped `test/example/_build/dev/lib/example` and recompiled at `PORT=4390` (the documented fix for the frozen-port mismatch), booted, and ran the two greps. Both passed: `2 passed (13.3s)`. Stopped my server by PID afterward; the pre-existing 4389 process was left untouched.
- **Files modified:** none committed.

## Verification Evidence

- Pre-existing-red baseline captured **before** any edit: 36 headers + summary line (matches the plan's measured `33 doctests, 3 properties, 3660 tests, 36 failures`).
- Contract test: `12 tests, 0 failures`.
- Full example suite: `290 tests, 0 failures (198 excluded)`.
- Compile-order proof: `(cd test/example && MIX_ENV=test mix compile --force)` → `Compiling 90 files (.ex)`, exit 0, no `undefined function`.
- Deliberate-failure control: malformed block fails compile naming the rubric path:73; restore green.
- Recompile-on-edit proof: a real rubric content edit then plain `mix compile` prints `Compiling 1 file (.ex)` — `@external_resource` is live (`touch` not used).
- UAT image: `docker compose -f scripts/uat/docker-compose.yml build web` → exit 0, `Image uat-web Built`.
- Browser lane: `review support flow` and `review suspected compromise` → `2 passed`; the rendered page carries the pointer text and the unchanged step titles.
- `mix format --check-formatted` clean on all new/edited Elixir files.

## Known Stubs

None.

## Self-Check: PASSED

- All 16 plan files exist / are modified as intended.
- Three task commits present: `16785c901`, `63ef97ee4`, `d7f99264b`.
- Rubric restored byte-identical after the verification controls (`git diff` empty).
- STATE.md and ROADMAP.md untouched by this executor.
