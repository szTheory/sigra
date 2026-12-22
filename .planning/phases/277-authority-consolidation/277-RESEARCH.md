# Phase 277: Authority Consolidation - Research

**Researched:** 2026-12-22
**Domain:** Elixir compile-time parsing of a Markdown authority document; documentation-anchor rot detection; HEEx copy extraction and enforcement
**Confidence:** HIGH (every claim below is read from this tree or from the Elixir docs; the few inferences are tagged `[ASSUMED]` and listed in the Assumptions Log)

<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions

**Flow authority**

- The rubric owns each operator flow as a **machine-readable block** in the document. A small module parses that block at compile time and exposes the flow steps; the catalog story renders its step list from that module, and its `doc/0` becomes a one-line pointer to the rubric section instead of restating the flow narrative — **Reversibility:** costly — this changes the shape of a reference document and the compile contract of a shipped catalog story; undoing it means rewriting both and re-running the catalog baselines.
- Compile-time parsing must declare `@external_resource` on the rubric path so editing the rubric recompiles the module rather than serving a stale flow.
- The support-investigation planning note (`.planning/notes/sigra-support-investigation-flows.md`) stops carrying flow definitions and becomes a pointer to the rubric.

**Glossary authority**

- Every noun a shipped admin surface displays resolves to a glossary entry. Coverage is determined by a **scripted sweep** of the admin surfaces' visible strings, not a hand pass, so the result is reproducible and re-runnable.
- Every glossary code anchor is a `path:line` reference and must resolve against the current tree. A test resolves each anchor so rot is caught mechanically rather than discovered by a reader.
- `suspicious sign-in` and `sign-in report` are added as **separate entries with separate definitions**: the first is Sigra's own detection event (a new IP compared against the user's known session IPs), the second is a user's assertion that a sign-in was not theirs. No shipped surface may use one to mean the other.
- The existing `Enforcement` column convention is preserved: `glossary_test.exs` where the term is machine-checkable, `editorial` where it is not. New entries pick the column honestly rather than defaulting to `editorial`.

**Decided autonomously**

- [Glossary] Q: "Hand sweep or scripted sweep for term coverage?" → Selected: "Scripted sweep" — reversible; the script is a throwaway tool, not a shipped dependency.
- [Glossary] Q: "How to stop the anchors rotting again?" → Selected: "Add a test that resolves every anchor" — one test file, no runtime contract.
- [Flows] Q: "Where does the planning note's content go?" → Selected: "Point it at the rubric" — deleting duplicated prose is reversible from git history.

### Claude's Discretion

None — every question was answered by the owner or decided autonomously.

### Deferred Ideas (OUT OF SCOPE)

- LANG-05, the build-failing drift check for undefined terms — tracked in v2 requirements.
- Any admin UI layout or component change beyond vocabulary corrections.

</user_constraints>

## Summary

The phase is a documentation-and-catalog alignment job with exactly one piece of novel machinery: a module that parses the rubric at compile time. Everything else already has a proven mechanism in this repo — an anchor-resolution test that is *already red on this tree*, a HEEx copy scanner (`Sigra.Test.Brand.CopyScan`) that CI already runs, and a catalog contract-test pattern. The plan's job is to extend those, not invent them.

Three findings change the shape of the work:

1. **The anchor rot is already proven by a failing test, not by the grill's memory.** `test/sigra/brand/vocabulary_docs_test.exs` fails 4 of 27 tests on this tree right now. It names six stale anchors, and one of them (`lib/sigra/admin/live/user_show_live.ex:394`) points past the end of a 386-line file. The document carries **15 full-path anchors and 1 short-form anchor — 16 references, not the 24 the grill recorded**; **9 of the 16 need repair** (§D).
2. **The compile-time read breaks one build that exists today.** `scripts/uat/Dockerfile.example` copies `mix.exs`, `config`, `lib`, `priv` and `test/example` into the image and nothing else. A module under `test/example/lib` that reads `../../../../../guides/...` at compile time fails that image build. The fix is one `COPY` line, but the plan must carry it.
3. **`review.spec.ts` hard-codes the very prose FLOW-03 removes.** `test/example/priv/playwright/storybook/review.spec.ts` asserts both flows' step titles, step ids, and the `doc/0` sentence text. Making `doc/0` a one-line pointer fails that spec at lines 103–104. The spec is local-only (not in CI), so the plan must schedule its run explicitly rather than expect CI to catch the break.

**Primary recommendation:** Put the parser in a plain (ungated) module at `test/example/lib/example_web/storybook/flows.ex`, using the repo's own `@external_resource` + module-attribute pattern; carry each flow as one ` ```flow ` fenced block of `key: value` headers plus `step: id | title | screen | instruction` rows with `{placeholder}` substitution for fixture data; verify it with a real ExUnit test in `test/example/test/` (CI runs the example suite), and verify the glossary work by generalising the anchor assertions that already exist and already fail.

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|------------------|
| LANG-01 | Glossary is the single source of truth for operator-facing domain language and its term set covers every noun the admin surfaces display | §E: the sweep method, the actual extractor to reuse (`CopyScan.copy_segments/3`), the candidate counts (171 visible strings / 195 tokens across 9 files), and the 20-ish domain nouns with no entry today |
| LANG-02 | Every glossary term's code anchor resolves; the stale anchors from the grill are corrected | §D: exact inventory (16 references), the 9 stale ones with their corrected targets, the anchor convention, and the assertion shape that catches drift |
| LANG-03 | "suspicious sign-in" and "sign-in report" are defined as distinct terms | §F: both confirmed absent from the glossary today; the shipped label `"Suspicious sign-in detected"` and its source are located |
| LANG-04 | Shipped admin surfaces use glossary terms verbatim, no synonyms left behind | §F: the full violation list with file:line, plus the three enforcement-scope gaps that let them through |
| FLOW-01 | The rubric is the source of truth for jobs and flows and absorbs the flows that exist only in the catalog | §B (block format) + §C (what the rubric must absorb: 2 built flows with real steps, 5 draft outlines) |
| FLOW-02 | The three-way duplication (rubric / catalog stories / planning note) collapses to one authority | §C: every file that must change, named |
| FLOW-03 | The catalog derives its flows from the rubric rather than restating them | §A (parser) + §C (which story functions currently hold the literals) + §G (the `review.spec.ts` assertions that must move) |

</phase_requirements>

## Architectural Responsibility Map

| Capability | Primary Tier | Secondary Tier | Rationale |
|---|---|---|---|
| Own the operator flow catalogue | Reference document (`guides/reference/admin-persona-jtbd-rubric.md`) | — | FLOW-01 names the rubric the source of truth; the document is the only editable authority |
| Parse the flow blocks | Build step (compile time, `test/example` project) | — | The locked decision puts parsing at compile time so a stale flow cannot be served; `@external_resource` is the staleness contract |
| Render flow steps in the catalog | Browser / dev-time catalog (PhoenixStorybook `.story.exs`, `only: :dev`) | — | Stories are loaded at runtime by the package; they own presentation, not flow definition |
| Map steps to previews | Catalog fixture module (`ExampleWeb.Storybook.Tasklane`) | — | Story route / preview id / iframe height are presentation facts, already centralised there |
| Own operator-facing domain language | Reference document (`guides/reference/admin-glossary.md`) | — | LANG-01; the glossary is a doc, its enforcement is a test |
| Enforce glossary terms in shipped copy | Test tier (`CopyScan` + `glossary_test.exs`) | — | Already shipped and CI-run; LANG-04 is a term-list and scope extension, not new code |
| Resolve glossary code anchors | Test tier (`vocabulary_docs_test.exs` machinery) | — | The mechanism exists, is mutation-checked, and already fails on the real drift |
| Display the vocabulary | Library tier (`lib/sigra/admin/**`) | Generated templates (`priv/templates/sigra.install/admin/**`) | The words live in the shipped LiveViews, components, and the generated shell |

## A. Compile-time parse mechanics

### A.1 The in-repo pattern to copy

This repo already does exactly this, twice. The library version is the one to follow:

```elixir
  @external_resource Path.join([
                       __DIR__,
                       "..",
                       "..",
                       "..",
                       "priv",
                       "data",
                       "common_passwords.txt"
                     ])

  @passwords @external_resource
             |> File.read!()
             |> String.split("\n", trim: true)
             |> MapSet.new()
```
[VERIFIED: lib/sigra/password_policy/common_passwords.ex:20-33 — `@external_resource` set, then read through the attribute, then parsed in the same module-attribute chain]

The test-tier precedent also proves the `@external_resource @some_attribute` form (an attribute reading another attribute) works:

```elixir
  @root Path.expand("../../..", __DIR__)
  @brand_json Path.join(@root, "brand/brand.json")
  ...
  @external_resource @brand_json
```
[VERIFIED: test/sigra/brand/contrast_pairs_test.exs:31-40]

### A.2 What `@external_resource` actually guarantees

Elixir's module documentation says the attribute "Specifies an external resource for the current module", that it "allows the module to annotate which external resources have been used", and that tools use the annotation to "ensure the module is recompiled in case any of the external resources change" — including the case where the file does not yet exist, "causing the module to be recompiled as soon as the file is added". Critically for us: the path is "interpreted as relative to the folder containing the project's mix.exs" [CITED: elixir.hexdocs.pm/Module.html].

**Consequence:** a relative `@external_resource` path is resolved against the *compiling project's* root — which for this module is `test/example`, not the repo root. A relative path would therefore have to be `"../guides/..."`, which silently means "one level above the example app" and is exactly the kind of implicit coupling that breaks when the example moves. Use an absolute path derived from `__DIR__`; `Path.expand/2` normalises the `..` segments so the value is also printable in an assertion.

### A.3 Where the module lives and the exact path expression

Put it at `test/example/lib/example_web/storybook/flows.ex`. `__DIR__` for that file is `<repo>/test/example/lib/example_web/storybook`; five `..` segments reach the repo root. This expression was computed and checked against the real tree:

```elixir
@rubric Path.expand("../../../../../guides/reference/admin-persona-jtbd-rubric.md", __DIR__)
```
[VERIFIED: `Path.expand` of that expression from `test/example/lib/example_web/storybook` resolves to `/Users/jon/projects/sigra/guides/reference/admin-persona-jtbd-rubric.md`, `os.path.isfile` → True]

`Mix.Project.project_file()` is not needed and would be wrong: it returns the path of the *compiling* project's `mix.exs`, which is `test/example/mix.exs`, so it would only help you walk up two levels with the same fragility. A configured root (`Application.compile_env`) is also unnecessary and would add a config surface for a value the filesystem already determines.

**Do not gate the module behind `Application.compile_env(:example, :storybook_review, false)`.** The precedent splits two ways: `flow_draft.ex` is a plain ungated module, while `tasklane.ex` is wrapped in `if Application.compile_env(:example, :storybook_review, false) do` [VERIFIED: test/example/lib/example_web/storybook/tasklane.ex:1] and the flag is set from `storybook_review = System.get_env("SIGRA_STORYBOOK") == "1"` in dev config only [VERIFIED: test/example/config/dev.exs:33]. A gated module does not exist under `MIX_ENV=test`, so it cannot be unit-tested by the example suite that CI runs. The parser has no PhoenixStorybook dependency, so it compiles cleanly in every env.

### A.4 Minimal working snippet shape

```elixir
defmodule ExampleWeb.Storybook.Flows do
  @moduledoc false

  # The rubric is the flow authority (FLOW-01). Absolute path: @external_resource
  # resolves relative paths against this project's mix.exs, not the repo root.
  @rubric Path.expand("../../../../../guides/reference/admin-persona-jtbd-rubric.md", __DIR__)

  # Declared before the read below: the compiler records the dependency and
  # recompiles this module when the rubric changes.
  @external_resource @rubric

  @flows @rubric |> File.read!() |> parse!(@rubric)

  @doc "Every flow block in the rubric, keyed by flow id."
  def flows, do: @flows

  @doc "The ordered steps of one flow, with `{placeholder}` tokens intact."
  def steps(flow_id), do: Map.fetch!(@flows, flow_id).steps

  @doc "The step ids of one flow, in order."
  def step_ids(flow_id), do: flow_id |> steps() |> Enum.map(& &1.id)

  # ... parse!/2 is a private function defined in this module; see §B.3
end
```

Attribute order matters for intent: `@external_resource` is placed **before** the read so the dependency is unconditional. (Strictly, Elixir records the attribute whenever it is evaluated during compilation, and the read happens in the same pass; placing it first is the documented idiom and survives a later edit that moves the read into a function.)

### A.5 Environment behaviour, shipping, and what breaks

| Question | Answer |
|---|---|
| `MIX_ENV=test` vs `dev` | No difference for the path: `__DIR__` is an absolute compile-time constant. Both envs compile `test/example/lib`. The module must not reference `PhoenixStorybook` (that dep is `only: :dev`), which it does not need to. |
| Does this ship? | No. `mix.exs` package files are `~w(lib priv docs .formatter.exs mix.exs README.md LICENSE CHANGELOG.md)` [VERIFIED: mix.exs:194] — neither `guides/` nor `test/example/` is packaged, so `mix hex.build` never sees this module and adopters never receive it. |
| Do the install templates ship it? | No. `grep -rli storybook priv/templates/` returns nothing [VERIFIED: no matches]. The catalog is `test/example` only. |
| HexDocs | Unaffected: ExDoc reads `guides/` from the repo at docs-build time, and a ` ```flow ` fence renders as a plain code block. |
| **UAT Docker image** | **Breaks.** `scripts/uat/Dockerfile.example` copies `mix.exs mix.lock`, `config`, `lib`, `priv`, `test/example/mix.exs`, `test/example/mix.lock`, `test/example/config`, then `COPY test/example ./` and `RUN mix compile` [VERIFIED: scripts/uat/Dockerfile.example, layers 3 and 4]. `guides/` is never copied, so the compile-time `File.read!` raises inside the image build. **The plan must add `COPY guides/reference/admin-persona-jtbd-rubric.md /app/guides/reference/` before `RUN mix compile`** (build context is the repo root; `WORKDIR` is `/app/test/example`, so `/app` is the repo root and the five-`..` path resolves). |
| Root `mix ci` | Does not compile `test/example` at all; the example has its own CI jobs (`mix compile --warnings-as-errors` in dev, `MIX_ENV=test mix test`). A parse failure surfaces in the example job, not in `mix ci` — the plan's gate must include the example job, not only `MIX_ENV=test mix ci`. |

## B. Machine-readable block format in Markdown

### B.1 The shape

One fenced block per flow, fenced with the info string `flow`, containing `key: value` header lines, one blank line, then one `step:` row per step. Fields are separated by ` | `:

````markdown
### flow-support-investigator — Support investigation

The support investigator's full journey, from a reported sign-in problem to a
verified outcome. The catalog renders these steps in order.

```flow
id: flow-support-investigator
lens: support_investigator
entry: /admin/users/:id
title: Support investigation

step: find-user | Find the user in Users | Users search | Search Users for {email}. Confirm the matching account and its Acme membership before opening the record.
step: account-detail | Inspect the account | User detail | Check the account status, security settings, and active sessions for clues about the sign-in problem.
step: audit | Review the audit history | User audit | Look for the last successful sign-in and any recent support activity on the account.
step: return-search | Return to the same Users search | Users search | Go back to Users. The email is still in the search field.
```
````

Why this shape rather than the alternatives:

- **Fenced, not a Markdown table.** The rubric already contains six tables (lens table, verdict scale, two column-prohibition sections, roll-up format). A table-based flow format would force the parser to disambiguate *which* table it is looking at by heading text or a marker column — a heuristic that breaks the moment someone adds a table. A fence is an unambiguous boundary.
- **Renders acceptably.** GitHub and ExDoc both render an unknown info string as a plain code block, so the reader sees aligned, monospace, pipe-separated rows — legible without a parser.
- **Survives `mix format` and markdown tooling.** Fenced content is not reformatted by anything in this repo.
- **`{placeholder}` for fixture data.** The current catalog descriptions interpolate demo data (`Search for #{projection.subject.email}`, `Alice's email names 203.0.113.47`). The rubric must own the instruction without owning Alice's email, so the authority carries `{email}` and the catalog binds it. `review.spec.ts` asserts the *rendered* value (`Search for alice@demo.tasklane.test`), so binding must reproduce today's text exactly.

Fields per step: `id`, `title`, `screen`, `instruction`. Deliberately **not** in the rubric: the story route, preview id, and iframe height. Those are catalog presentation facts and already live in `Tasklane`'s `@story_paths` map; keying them by step id keeps the authority clean.

### B.2 What the catalog keeps

| Fact | Owner | Why |
|---|---|---|
| Which steps, in what order | Rubric | FLOW-01/03 |
| Step id, title, screen name, operator instruction | Rubric | The flow *is* these |
| Fixture values substituted into `{placeholders}` | Catalog (`Tasklane` projection) | Demo data, not domain authority |
| Story route, preview id, iframe height | Catalog (`Tasklane` `@story_paths` + a step→preview map) | Presentation |
| Flow `doc/0` | One-line pointer to the rubric section | Locked decision |

### B.3 Parse strategy

A line-oriented state machine, not a regex over the whole file:

1. `File.read!` → `String.split(text, "\n")` → walk with `Enum.with_index(1)`.
2. Look for a line whose trimmed content is exactly `"```flow"`. Record that line number.
3. Accumulate until a line whose trimmed content is `"```"`. EOF first → raise naming the opening line.
4. Inside the block: split on the first blank line into header lines and step rows.
5. Header: `String.split(line, ":", parts: 2)`, trim both. Unknown key → raise. Required: `id`, `lens`, `entry`, `title`.
6. Step row: must start with `"step:"`; strip it; `String.split(rest, "|", parts: 4)`; require exactly 4 non-empty fields after trim; any field containing `|` is impossible after `parts: 4` but a field containing a second `|` in the instruction is silently absorbed — so assert the instruction does not contain `" | "` and raise if it does.
7. Validate: at least one block; at least one step per block; flow ids unique and matching `~r/^flow-[a-z0-9-]+$/`; step ids unique within a flow and matching `~r/^[a-z0-9]+(-[a-z0-9]+)*$/`; `lens` in the three rubric lens keys.

**Why a state machine over `Regex.scan(~r/```flow\n(.*?)```/ms)`:** the regex cannot report *where* the block started, and an unterminated block silently yields no match instead of an error — which is precisely the "silently produce an empty list" failure CONTEXT forbids.

### B.4 Malformed-block behaviour

Every one of these raises `ArgumentError` at compile time, naming the rubric path, the block's opening line number, and the reason:

- no ` ```flow ` block found at all → `"no flow blocks found in <path>"`
- unterminated block → `"flow block opened at <path>:<line> is never closed"`
- missing required header key → `"flow block at <path>:<line> is missing the id key"`
- zero step rows → `"flow <id> at <path>:<line> has no steps"`
- duplicate flow id or duplicate step id → names both line numbers
- wrong field count → `"step row at <path>:<line> has N fields, expected 4"`
- unknown header key → `"unknown flow key <k> at <path>:<line>"`

A compile-time raise is the loud failure: `mix compile` fails, the example CI job fails, and no story can render an empty step list. The `mount/2` fallback in the current stories (`{:error, _} -> []`) must **not** be extended to the parse result — the parse either produced steps at compile time or the build failed.

## C. The three duplication sites — exact current state

### C.1 `guides/reference/admin-persona-jtbd-rubric.md`

**No flow catalogue today.** The document has: a disambiguation table, a lens definitions table, a verdict scale, three verdict questions, adversarial framing, an output schema (YAML frontmatter + Markdown body), a column-4 integer prohibition, a roll-up index format, and cross-references. It names the three flow *cells* (`flow-platform-admin`, `flow-support-investigator`, `flow-org-admin`) as ledger cells in the lens table [VERIFIED: guides/reference/admin-persona-jtbd-rubric.md:50-52] and again in the cross-references [VERIFIED: :311-318], but it never defines what any flow's steps are.

Work: add one new H2 section (suggested: `## Operator Flows`) between `## Lens Definitions` and `## Verdict Scale`, containing one ` ```flow ` block per flow, plus a sentence per flow saying what it is in prose. The three `flow-*` ids already named in the lens table must be the block ids, so the ledger cross-reference keeps resolving.

### C.2 The catalog stories

Eight files under `test/example/lib/example_web/storybook/user_flows/support_investigations/`:

| File | Flow prose | Step list | Form |
|---|---|---|---|
| `sign_in_investigation.story.exs` | `doc/0` one sentence (mentions "global admin access") | 4 steps in private `investigation_steps/1` | full maps: `id`, `title`, `description` (with `#{projection.subject.email}`), `story`, `screen`, `preview`, `height` |
| `suspected_compromise.story.exs` | `doc/0` one sentence | 5 steps in private `compromise_steps/1` | same full-map shape |
| `blocked_sign_in.story.exs` | `doc/0` one sentence | 4 strings | `FlowDraft.render(assigns, [ ... ])` |
| `no_matching_account.story.exs` | `doc/0` one sentence | 3 strings | `FlowDraft.render` |
| `organization_access.story.exs` | `doc/0` one sentence | 4 strings | `FlowDraft.render` |
| `reproduce_user_issue.story.exs` | `doc/0` one sentence | 5 strings | `FlowDraft.render` |
| `scheduled_deletion.story.exs` | `doc/0` one sentence | 3 strings | `FlowDraft.render` |
| `_support_investigations.index.exs` | — | — | display names + ordering only; **no change** |

[VERIFIED: all eight files read in full this session]

The exact pattern of `suspected_compromise.story.exs`, which FLOW-03 replaces:

```elixir
  @impl true
  def doc,
    do:
      "Alice forwards a New Sign-In Detected email for a sign-in she doesn't recognize. A platform support operator with global admin access confirms the account, compares the audit history with the report, scopes the response, and verifies the sessions that remain."

  @impl true
  def mount(_params, _session, socket) do
    steps =
      case Tasklane.preview_case(:alice) do
        {:ok, preview} -> compromise_steps(preview.projection)
        {:error, _reason} -> []
      end

    {:ok, Phoenix.Component.assign(socket, :steps, steps)}
  end
```
[VERIFIED: test/example/lib/example_web/storybook/user_flows/support_investigations/suspected_compromise.story.exs:8-22]

`mount/2` keeps its shape — the case still resolves the projection and still fails soft on fixture unavailability — but `compromise_steps/1` becomes `Flows.steps(:flow_support_investigator)` bound to the projection. `doc/0` becomes one line pointing at the rubric section.

### C.3 `.planning/notes/sigra-support-investigation-flows.md`

A 17-line note whose core is a six-row table of "Job to be done" prose with Storybook coverage plans and links, plus a closing paragraph [VERIFIED: the file read in full]. It carries flow definitions for six flows, of which two are built and four are draft outlines.

Work: reduce to a pointer — a short note saying the flows are defined in the rubric (path + the `## Operator Flows` anchor) and that the note records only which of them are built. Every "Job to be done" sentence that states a flow's shape moves into the rubric.

### C.4 The complete change list

| File | Change |
|---|---|
| `guides/reference/admin-persona-jtbd-rubric.md` | Add `## Operator Flows` with ` ```flow ` blocks for `flow-support-investigator` and `flow-platform-admin`, plus blocks for the five draft flows if FLOW-01 is read to cover them |
| `test/example/lib/example_web/storybook/flows.ex` | **New.** Compile-time parser + `flows/0`, `steps/1`, `step_ids/1` |
| `test/example/lib/example_web/storybook/user_flows/support_investigations/suspected_compromise.story.exs` | Delete `compromise_steps/1`; assign from `Flows.steps/1`; `doc/0` → pointer |
| `.../sign_in_investigation.story.exs` | Delete `investigation_steps/1`; assign from `Flows.steps/1`; `doc/0` → pointer |
| `.../blocked_sign_in.story.exs` | Replace the literal step list with `Flows.step_titles/1`; `doc/0` → pointer |
| `.../no_matching_account.story.exs` | same |
| `.../organization_access.story.exs` | same |
| `.../reproduce_user_issue.story.exs` | same |
| `.../scheduled_deletion.story.exs` | same |
| `test/example/lib/example_web/storybook/flow_draft.ex` | Optional: accept the flow id instead of a list, so draft callers cannot restate titles |
| `.planning/notes/sigra-support-investigation-flows.md` | Reduce to a pointer |
| `test/example/priv/playwright/storybook/review.spec.ts` | Step titles/ids and the `doc/0` text assertions at :97-118 and :231-249 must move to the rubric-derived expectations; the `getByText(/Alice from Acme Corp reports she can’t sign in/)` and `'A support operator with global admin access'` assertions at :103-104 break outright |
| `scripts/uat/Dockerfile.example` | Add the `guides/` COPY before `RUN mix compile` |
| `test/example/test/` | **New** contract test (§Validation Architecture) |

## D. Glossary anchor resolution

### D.1 Actual inventory — 16 references, not 24

The document carries **15 full-path anchors and 1 short-form anchor**. There are **zero** `path:line-line` ranges. The grill's "24" is not reproducible by any anchor-shaped pattern in the file; the plan should work from the 16.

### D.2 The anchor convention

`path:line`, single line, full repo path, backticked. The regex already used by the test is
`~r{(?<![A-Za-z0-9_/.\-])((?:test/example/lib|lib)/[A-Za-z0-9_/]+\.exs?):(\d+)}` [VERIFIED: test/sigra/brand/vocabulary_docs_test.exs:156-158]. Note the lookbehind: it deliberately refuses to match the tail of a longer path. There is one short-form anchor (`user_show_live.ex:394` in Exemplars item 4) which the same test's `short_anchors/1` treats as uncheckable and which must be converted.

### D.3 The stale anchors, with corrected targets

Each row quotes the current target line verbatim.

| Glossary line | Anchor today | Line content today | Status | Correct target |
|---|---|---|---|---|
| 50 | `test/example/lib/example_web/controllers/session_html.ex:62` | `<h1 class="vt-auth__title">Log in to Tasklane</h1>` | OK | — |
| 56 | `lib/sigra/lockout.ex:8` | `configurable duration and auto-unlocks when the duration expires.` | OK | — |
| 56 | `lib/sigra/admin/live/user_show_live.ex:394` | **past EOF** (file is 386 lines by `wc -l`) | **STALE** | `lib/sigra/admin/live/user_show_live.ex:359` (`{:risk, "Locked — review active sessions with Manage sessions."}`) |
| 56 | `lib/sigra/admin/live/user_show_live.ex:343` | `|> Enum.filter(&match?(%DateTime{}, &1))` | **STALE** | `lib/sigra/admin/components.ex:1473` (`defp status_label(:locked), do: "Locked"`) — the pill label's source; the call site is `user_show_live.ex:50` (`<.status_mark`) |
| 57 | `lib/sigra/admin/live/user_show_live.ex:344` | `|> case do` | **STALE** | `lib/sigra/admin/components.ex:1474` (`defp status_label(:deleting), do: "Deletion scheduled"`) — the string no longer exists anywhere in `user_show_live.ex` |
| 57 | `lib/sigra/admin/live/user_show_live.ex:345` | `[] -> activity_value(nil)` | **STALE** | `lib/sigra/admin/components.ex:1475` (`defp status_label(:deleted), do: "Deleted"`) |
| 58 | `lib/sigra/admin/live/user_show_live.ex:340` | `defp last_activity(sessions) when is_list(sessions) do` | **STALE** | `lib/sigra/admin/components.ex:1471` (`"Active"`) and `:1472` (`"Unconfirmed"`) |
| 58 | `lib/sigra/admin/live/index_live.ex:96` | `label="Active users"` | OK | — |
| 67 | `test/example/lib/example/demo/personas.ex:60` | `display_name: "Admin (operator)",` | OK | — |
| 68 | `lib/sigra/admin/live/index_live.ex:49` | `<.notice_link href="/admin/users?needs_review=true">Review users</.notice_link>` | OK | — |
| 68 | `lib/sigra/admin/live/index_live.ex:72` | `action="Review users"` | OK | — |
| 68 | `lib/sigra/admin/live/index_live.ex:51` | `No users need review.` | OK | — |
| 69 | `lib/sigra/admin/components.ex:532` | `~H"""` | **STALE** | `lib/sigra/admin/components.ex:625` (`<.notice_link href="/admin/users?needs_review=true">Review users</.notice_link>`) |
| 142 (Exemplars 1) | `lib/sigra/admin/live/user_sessions_live.ex:88` | *(blank line)* | **STALE** | `lib/sigra/admin/live/user_sessions_live.ex:84` (`|> put_flash(:info, "Session revoked.")}`) |
| 148 (Exemplars 2) | `lib/sigra/admin/live/user_sessions_live.ex:96` | `end` | **STALE** | `lib/sigra/admin/live/user_sessions_live.ex:92` (`|> put_flash(:info, "All active sessions revoked.")}`) |
| 160 (Exemplars 4) | `user_show_live.ex:394` | short form, uncheckable | **STALE** | `lib/sigra/admin/live/user_show_live.ex:359` |

[VERIFIED: every line above printed from the working tree this session; counts and line numbers computed by script]

**9 of 16 need repair; 7 resolve.** The two Exemplars anchors (142, 148) are outside the section the current test checks, so they are rot the existing guard cannot see.

### D.4 The assertion shape that actually catches rot

A bare `path:line` check that only asserts "file exists and line is in range" passes by accident: after a 6-line insertion, `user_show_live.ex:340` still names a real line — it just names the wrong one. Every stale anchor in §D.3 except `:394` is in range and would pass a range-only test.

The shape that catches rot is **file exists + line in range + the line holds a registered term for that file**, i.e. generalise the mechanism the existing test already implements and mutation-checks:

```elixir
  defp unverified_anchors(text, pairs) do
    for {file, line} = anchor <- anchors(text),
        not Enum.any?(pairs, fn {term, pair_file} ->
          pair_file == file and line in term_lines(file, term)
        end),
        do: anchor
  end
```
[VERIFIED: test/sigra/brand/vocabulary_docs_test.exs:202-208]

The plan's LANG-02 test should be that function applied to the **whole document** instead of only the `## Brand book v2.0 reconciliation` slice, with a `@anchor_pairs`-style registered-term map extended to cover every anchor in §D.3 (today it covers 13 pairs and only within one section). Keep the existing planted controls; they are what make the check trustworthy:

- a drifted anchor is reported (`:567-585`)
- a line past EOF and a missing file are both reported (`:492-503`)
- the short-name form is reported (`:542-551`)

One extension the plan should add: the current `@anchor_pairs` check requires "an anchor to *a* line holding *some* registered term for that file", which lets a row cite a sibling's line. The existing test already notices this and adds `each cited term sits on a line the section actually cites` (`:587-603`). For the whole-document version, bind each anchor to its own row's term so a row cannot borrow a sibling's line — the strictest form that still passes on a correct tree.

### D.5 Evidence that the mechanism works — it is red today

`mix test test/sigra/brand/vocabulary_docs_test.exs` on this tree: **27 tests, 4 failures**:

- `every anchor names a file that exists and a line inside it` → `[{"lib/sigra/admin/live/user_show_live.ex", 394, :line_out_of_range}]`
- `every anchor in the section sits on a line that holds a registered term` → `[{"...user_show_live.ex", 394}, {... 343}, {... 344}, {... 345}, {... 340}, {"lib/sigra/admin/components.ex", 532}]`
- `each cited term sits on a line the section actually cites` → `no anchor ... contains "Locked"; the lines that do are [359]`
- the planted control for that pair fails because `user_show_live.ex no longer contains "Deletion scheduled"`

[VERIFIED: run in this session, 0.09s]

Two consequences for the plan: (a) the phase starts from a red test, so the plan must not treat that red as its own regression and must fix it rather than skip it; (b) `@anchor_pairs` includes `{"Deletion scheduled", "lib/sigra/admin/live/user_show_live.ex"}`, which is now factually impossible — that pair must be re-pointed to `components.ex` in the same change.

## E. Glossary coverage sweep

### E.1 The extractor to reuse

Do not write a regex approximation of HEEx copy. `Sigra.Test.Brand.CopyScan` already parses Elixir/HEEx into copy segments — it understands heredocs, `~H` templates, copy attributes, input values, comments, the auth-replica carve-out, and installer EEx tags — and CI already trusts it:

```elixir
  def copy_segments(scope, file, lines) when scope in @code_scopes do
    for segment when is_binary(segment) <- segment_items(scope, file, lines), do: segment
  end
```
[VERIFIED: test/support/brand/copy_scan.ex:316-319]

`CopyScan.files_for(:admin)` returns the full admin surface set: 27 files under `lib/sigra/admin/` (including `scope_switcher.ex`, the audit modules, and the presenters) plus 13 files under `priv/templates/sigra.install/admin/` [VERIFIED: enumerated this session]. Note this is **wider** than `glossary_test.exs`'s nine-file scope.

The throwaway sweep is then: `MIX_ENV=test mix run --no-start <script>` calling `CopyScan.copy_segments(:admin, rel, lines)` per file (test/support is on `elixirc_paths` for `:test` [VERIFIED: mix.exs:54]), tokenise the segments, subtract a committed ordinary-UI stoplist, and diff against the glossary's Canonical cells.

**Do not** try to call `copy_segments/3` one line at a time: a line that opens a heredoc raises `ArgumentError ... unterminated heredoc` [VERIFIED: reproduced this session on `lib/sigra/admin/live/audit_index_live.ex`]. Pass the whole file; if line numbers are wanted, locate each segment afterwards.

### E.2 What the sweep finds

My approximation over the nine files the glossary test scopes (43 `~H` templates, 171 distinct visible strings) yielded 195 distinct tokens after stopwords. The domain-noun candidates with **no glossary entry today**:

| Group | Terms displayed on a shipped surface with no glossary row |
|---|---|
| Audit surface | `actor`, `outcome`, `event`, `activity` / `last activity`, `audit history`, `occurred` |
| Filter surface | `filter(s)`, `quick filters`, `more filters`, `preset` (code name for Failures/Impersonation), `prefix` (Action prefix), `export`, `CSV` |
| Session surface | `IP address` / `address`, `device` (has 6 incidental mentions, no row), `network`, `known device`, `trust` |
| Directory surface | `health` (User health), `MFA`, `backup codes` (row exists in the reconciliation table only) |
| Branding surface | `branding`, `logo`, `palette`, `theme` / Light / Dark / System, `preview` (only `email preview`/`sign-in preview` are defined) |
| Scope surface | `scope` (global vs organization — collides with the `permission` row's ban on "scope in UI prose"), `Org ·` (banned, shipped, baselined) |
| Detection vocabulary | `suspicious sign-in`, `sign-in report` (LANG-03) |

[VERIFIED: extracted from the working tree this session; presence/absence cross-checked against the glossary text]

### E.3 The boundary LANG-01 needs

LANG-01 as written — "covers every noun the admin surfaces display" — is unbounded: the sweep also surfaces `page`, `search`, `clear`, `open`, `back`, `showing`, `total`, `name`, `email`, `type`. The plan must commit a boundary rule or the requirement can never be satisfied or verified. Recommended rule, stated in the glossary itself:

> **Coverage rule.** A glossary entry is required for a noun that names a product entity, a lifecycle state, an operator action, or a concept the operator must distinguish from a sibling (for example *suspicious sign-in* vs *sign-in report*). Ordinary interface chrome (navigation, form controls, table mechanics, counts) is out of scope. The excluded list is committed beside the rule so the boundary is reviewable, not implicit.

Then the sweep's exclusion set becomes a committed artifact and the test can hold both directions: every committed domain noun resolves to a glossary entry, and every committed noun still appears in at least one copy segment (so the list cannot go stale).

## F. LANG-03 and LANG-04

### F.1 LANG-03 — both terms confirmed absent

`grep -ci` for `suspicious sign-in`, `sign-in report`, `suspicious`, and `report` in `guides/reference/admin-glossary.md` returns **0** for all four [VERIFIED]. The shipped label exists and is reachable:

- `lib/sigra/admin/audit/presenter.ex:48` — `defp action_label("security.suspicious_login"), do: "Suspicious sign-in detected"` [VERIFIED]
- the detection primitive is `lib/sigra/suspicious_login.ex` (new IP/device, emits `[:sigra, :security, :suspicious_login]`) and the notification path is `lib/sigra/auth.ex:2310` (`maybe_deliver_suspicious_login_email`) [VERIFIED]

So the detection event already has a visible name; the *user assertion* has no name at all. Both rows go in the Canonical Terms table with the `Enforcement` column set honestly: `editorial` for both, because no shipped surface displays "sign-in report" today (REPORT-01..05 are v2), so there is nothing machine-checkable yet. That is the honest choice the CONTEXT decision asks for.

### F.2 LANG-04 — the violation list

Extracted with `CopyScan.copy_segments(:admin, ...)` over the full admin scope, matching the glossary's banned synonyms plus the terms the glossary rules out but no test enforces. Segments are quoted verbatim; line numbers are where the segment lives.

| File:line | Segment | Rule broken |
|---|---|---|
| `lib/sigra/admin/live/branding_live.ex:103` | `Tune the generated sign-in, account, invitation, and transactional email defaults without replacing the host-owned templates.` | `account` as a person-noun (banned); `host-owned` is documentation vocabulary on a shipped screen, where the book says "your app" |
| `lib/sigra/admin/live/users_index_live.ex:134` | `Account health, lockouts, and scheduled deletions will appear here once there are users in this directory.` | `account` as a person-noun (banned); also `lockouts` / `scheduled deletions` are undefined domain nouns (LANG-01) |
| `lib/sigra/admin/live/user_show_live.ex` (impersonation confirm) | `End impersonation before starting another session.` | `end` for terminating a session; canonical is `revoke` / `sign out` |
| `lib/sigra/admin/live/user_sessions_live.ex` (revoke-all confirm) | `All active sessions for … across devices will end immediately. … must sign in again.` | `end` for terminating sessions |
| `priv/templates/sigra.install/admin/components/admin_shell.ex` | `End impersonation` | `end` for terminating a session (generated shell — same copy lane) |
| `priv/templates/sigra.install/admin/impersonation_controller.ex` | `End the current impersonation session before starting another one.` / `Impersonation ended.` | `end` / `ended` for termination |
| `lib/sigra/admin/components.ex:1476` (+ `:1350`, `:1428`) | `defp status_label(:suspended), do: "Suspended"` | The glossary states no `Suspended` copy may appear on a shipped surface: "Sigra has no suspend control and no Suspended state … so no Suspended copy may appear on a shipped surface" [VERIFIED: admin-glossary.md:55] |
| `lib/sigra/admin/scope_switcher.ex:267-268` and the generated `admin_shell.ex` | `"Org · " <> name` | `org` in visible copy (banned). This one is **already in the shrink-only baseline** as the only admin-scope entry: `{"file": "priv/templates/sigra.install/admin/components/admin_shell.ex", "kind": "banned_term", "line": "Org ·", "scope": "admin"}` [VERIFIED: test/fixtures/brand/copy-baseline.json] |
| `priv/templates/sigra.install/admin/mix_tasks/*.ex` | `Account email:`, `An account email is required. Pass --email EMAIL.`, `No account exists for …`, `Revoke an account's platform-admin access` | `account` as person-noun — but this is **mix task output**, developer-facing, not a shipped admin surface. Recommend explicitly excluding mix-task output from the admin copy lane rather than rewriting it |
| `lib/sigra/admin/authorizer.ex`, `scope_switcher.ex`, `users/detail.ex` | `admin scope cannot impersonate …`, `Admin scope`, `Unknown scope`, `Global scope` | `scope` is banned "in UI prose" by the `permission` row, yet `admin scope` is the product's own scope concept. This is a **glossary decision**, not a copy fix: either carve out `admin scope` / `Global scope` / organization scope, or rename |

### F.3 Three enforcement-scope gaps that let these through

1. **`glossary_test.exs` scans nine files.** `@in_scope_files` is the eight LiveViews plus `components.ex` [VERIFIED: test/sigra/admin/glossary_test.exs:21-31]. `scope_switcher.ex`, the audit modules, and the presenters are not scanned — yet `scope_switcher.ex` is exactly where `Org ·` is built.
2. **The term list is narrower than the glossary.** `banned_terms/0` covers log in/out, login, logins, org, teammates, collaborators, seat [VERIFIED: :304-329]. It does not cover `end`, `suspended`, `deleting`, or `account` (the comment explains `account` is deliberately excluded as too contextual).
3. **`CopyScan`'s admin scope is wider but its baseline hides one hit**, and `@generic_avoid` deliberately excludes `scope`, `delete`, `cancel`, `disable`, `group`, `target`, `subject`, `suspend`, `host`, `consumer` [VERIFIED: test/support/brand/copy_scan.ex:130-141].

**Ordering constraint the plan must respect:** adding `scope_switcher.ex` to `glossary_test.exs`'s scope turns the suite red on `Org ·` immediately, because that test has no baseline mechanism. So: fix the copy (or add the glossary carve-out and keep the baseline entry) **in the same change as** the scope extension, in that order. Likewise, removing the `Org ·` baseline entry is a hand edit to a shrink-only file and must land with the copy fix or the baseline test fails for the opposite reason.

**Ownership split with Phase 279 (CAT-05).** CAT-05 assigns the "end"→"revoke" sweep to Phase 279. To avoid two phases doing the same edit and to give 279 an authority to cite, 277 should: add `end` / `ended` to the `revoke` row's banned synonyms and record it as a known open violation, but **not** rewrite the four `end` sites. 279 then performs the sweep against a glossary that already forbids it.

## G. Risks

| Risk | Mechanism | Mitigation |
|---|---|---|
| **UAT Docker image build fails** | `scripts/uat/Dockerfile.example` never copies `guides/`; the compile-time `File.read!` raises | Add `COPY guides/reference/admin-persona-jtbd-rubric.md /app/guides/reference/` before `RUN mix compile`; prove with `docker compose -f scripts/uat/docker-compose.yml build web` |
| **`review.spec.ts` breaks on the `doc/0` change** | It asserts the doc sentence (`/Alice from Acme Corp reports she can’t sign in/`, `'A support operator with global admin access'`) and every step title and id | Update the spec in the same plan; run it locally (`SIGRA_EXAMPLE_URL=... npm --prefix test/example/priv/playwright test -- --config=storybook/playwright.config.ts --grep 'review support flow\|review suspected compromise'`). **It is not in CI** — no workflow references `SIGRA_STORYBOOK` or the storybook config [VERIFIED: grep over `.github/` returns nothing] |
| **Example CI cache serves a stale compiled flow module** | The example cache keys hash `test/example/lib/**/*.ex`, `lib/**/*.ex`, `mix.exs` — not `guides/` [VERIFIED: ci.yml:781 and :1231] | Correctness is *probably* preserved anyway: a fresh checkout stamps the rubric with the current time, which is newer than the restored `_build` artifacts, so Mix's external-resource staleness check recompiles the module `[ASSUMED — inference from mtime semantics, not observed]`. Add `guides/reference/admin-persona-jtbd-rubric.md` to both cache keys as cheap insurance and to keep intent visible |
| **Dev-server hot reload does not pick up a rubric edit** | `Phoenix.CodeReloader` watches project paths; the rubric is outside `test/example` | Document it: editing the rubric needs `mix compile` in `test/example` or a restart. The `@external_resource` contract covers `mix compile` / `mix test`, not the live reloader `[ASSUMED]` |
| **A markdown edit silently produces an empty step list** | Regex-based extraction, or a `mount/2` that falls back to `[]` | §B.4: every malformed case raises at compile time; do not extend the fixture-unavailable fallback to the parse result |
| **A copy edit drifts a Playwright baseline** | `admin-checkpoints` has `global-user-index`, `user-detail`, `user-sessions`, `global-overview`, `org-overview`, `user-audit`, `impersonation-banner`, `org-scoped-admin`; `admin-design` has `board-*` | Neither lane renders the empty-state paragraph or the branding header (the design gallery's empty-state board uses its own `"No users found"` copy) [VERIFIED: design_gallery_live.ex:259-266], so drift is unlikely — but run `scripts/ci/snapshot-canary-guard.sh` and, if anything drifts, recapture **in CI on ubuntu**, never locally on darwin |
| **Golden install fixture drifts** | The fixture tree contains the rendered generated admin shell (`test/fixtures/install_golden/tree/...`) | Any edit under `priv/templates/sigra.install/admin/**` requires the rebless. Use `mix sigra.fixture.rebless_golden` **with no arguments** — the task treats an unknown switch as the writer and will rewrite the fixture |
| **`mix format --check-formatted` fails** | Root `mix ci` starts with it, and `.formatter.exs` covers `test/example/{lib,config,test,priv}/**/*.{ex,exs}` [VERIFIED: .formatter.exs] | Format the new module and any new test; the rubric itself is Markdown and is not formatted |
| **`mix compile --warnings-as-errors` fails in the example** | Both example CI jobs compile strictly | Keep the parser free of unused aliases and of `PhoenixStorybook` references (the dep is `only: :dev`) |
| **Shrink-only baseline fights the fix** | `copy-baseline.json` fails on a stale entry as hard as on a new hit | Remove the `Org ·` entry by hand in the same reviewed commit as the copy decision |

## Standard Stack

No new dependencies. Everything this phase needs already exists in the tree.

### Core
| Tool | Version | Purpose | Why this one |
|---|---|---|---|
| Elixir / OTP | 1.19.5-otp-28 | `@external_resource`, compile-time module attributes | The pinned toolchain [VERIFIED: .tool-versions] |
| `Sigra.Test.Brand.CopyScan` | in-tree | HEEx/Elixir copy-segment extraction + banned-term scanning + shrink-only baseline | CI already runs it; hand-rolling a HEEx parser would reproduce ~1400 lines of proven work |
| `test/sigra/brand/vocabulary_docs_test.exs` machinery | in-tree | Anchor extraction, range check, registered-term verification, planted controls | Already mutation-checked and already red on the real drift |
| ExUnit (example project) | OTP-bundled | The flow contract test | The example suite runs in CI; the TAP `.exs` scripts do not |
| PhoenixStorybook | `== 1.5.0`, `only: :dev` | Loads `.story.exs` at runtime | Existing; the parser must not depend on it |

### Supporting
| Tool | Version | Purpose | When to use |
|---|---|---|---|
| Playwright | local, `test/example/priv/playwright` | `storybook/review.spec.ts` behavioural proof | After the story change; local-only lane |
| Docker | 29.5.2 | Prove the UAT image still builds | After adding the `guides/` COPY |

### Alternatives Considered
| Instead of | Could Use | Tradeoff |
|---|---|---|
| Fenced ` ```flow ` block | A Markdown table | Tables render nicer but the document already has six; the parser would need a disambiguation heuristic |
| Hand-rolled line splitter | `Regex.scan(~r/```flow(.*?)```/ms)` | The regex cannot report the opening line and cannot distinguish "no blocks" from "malformed block" |
| Compile-time parse | Runtime parse in `mount/2` | Contradicts the locked decision and turns a build error into a blank catalog page |
| A new copy scanner | `CopyScan` | Would lose heredoc handling, the carve-out, input-value rules, and the baseline |

**Installation:** none.

## Package Legitimacy Audit

**No packages are installed in this phase.** The work uses the existing toolchain and in-tree modules only. No `npm view` / `mix hex.info` verification applies.

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---|---|---|---|
| Extracting visible copy from HEEx | A regex over `lib/` | `CopyScan.copy_segments/3` | It already handles heredocs, `~H` templates, copy attributes, input values, the auth-replica carve-out, installer EEx tags, and multi-line joins |
| Detecting anchor rot | A new test file | Generalise `unverified_anchors/2` + `@anchor_pairs` | Mutation-checked, and it already catches the real drift |
| Markdown parsing in general | A CommonMark parser dep | A ` ```flow ` fence + a line state machine | The fence is a closed format; a general parser is a dependency for one block shape |
| Fixture projections | New fixture modules | `Tasklane.preview_case/1` / `mount_case/2` | Already centralises every fixture fact the flows need |
| Catalog contract testing | A browser test as the primary proof | An ExUnit test in `test/example/test/` | The browser lane is local-only; the example suite runs in CI |

**Key insight:** this repo has already paid for all three hard pieces — copy extraction, anchor verification, fixture projection. The only genuinely new code is ~100 lines of Markdown state machine.

## Common Pitfalls

### Pitfall 1: `@external_resource` with a relative path
**What goes wrong:** the module compiles from the wrong file, or fails only in the Docker image.
**Why:** Elixir resolves the path against the *compiling project's* `mix.exs` folder, which is `test/example`, not the repo root.
**How to avoid:** derive an absolute path from `__DIR__` and `Path.expand/2`.
**Warning sign:** it works locally (cwd happens to be the repo root) and fails in a container.

### Pitfall 2: declaring the resource after the read, or not at all
**What goes wrong:** editing the rubric leaves a stale compiled module; the catalog shows yesterday's flow.
**How to avoid:** `@external_resource @rubric` immediately before the attribute that reads it; add a source-text assertion so it cannot be deleted silently.

### Pitfall 3: a parse that fails soft
**What goes wrong:** a malformed block yields `[]`, `mount/2` hits its fixture-unavailable branch, and the catalog shows "Preview unavailable" for a documentation bug.
**How to avoid:** raise at compile time for every malformed case; keep the fixture-unavailable branch for fixture failures only.

### Pitfall 4: the storybook review spec is not in CI
**What goes wrong:** the `doc/0` change is merged with a red browser spec nobody ran.
**How to avoid:** schedule the spec run explicitly in the plan's verification step.

### Pitfall 5: `@generic_avoid` and `@in_scope_files` hide the violations you are fixing
**What goes wrong:** LANG-04's list looks clean under the existing guards.
**How to avoid:** extend both scopes, in the same change as the copy fix (see §F.3 ordering constraint).

### Pitfall 6: a bare `path:line` assertion passes after drift
**What goes wrong:** a range-only test goes green on nine stale anchors.
**How to avoid:** require the line to hold the row's registered term (§D.4).

### Pitfall 7: `mix sigra.fixture.rebless_golden --help` rewrites the fixture
**What goes wrong:** the task treats an unknown switch as the writer.
**How to avoid:** run it with no arguments, and only when a template actually changed.

## Code Examples

### Parsing one block (shape, not a full implementation)

```elixir
# Line state machine: the opening line number is the diagnostic.
defp parse!(text, path) do
  text
  |> String.split("\n")
  |> Enum.with_index(1)
  |> collect_blocks(path, [], nil)
  |> case do
    [] -> raise ArgumentError, "no flow blocks found in #{path}"
    blocks -> blocks |> Enum.map(&build_flow!(&1, path)) |> Map.new(&{&1.id, &1})
  end
end
```

### Binding fixture data into an instruction

```elixir
# The rubric owns the instruction; the catalog owns the values.
defp bind(instruction, %{email: email}), do: String.replace(instruction, "{email}", email)
```

### The contract assertions the plan should carry

```elixir
# 1. The rubric is the authority and parses.
assert ExampleWeb.Storybook.Flows.step_ids(:flow_support_investigator) ==
         ~w(find-user account-detail audit return-search)

# 2. The story does not restate it.
source = File.read!("test/example/lib/example_web/storybook/user_flows/support_investigations/suspected_compromise.story.exs")
refute source =~ "Find Alice and confirm the account"
assert source =~ "Flows.steps(:flow_support_investigator)"

# 3. doc/0 is a pointer, not a narrative.
assert length(String.split(Flows.__doc_for__(:flow_support_investigator), "\n")) == 1
```

## Validation Architecture

`workflow.nyquist_validation` is `true` [VERIFIED: .planning/config.json]. Every requirement below has a deterministic, automated check. No human UAT is required.

### Test Framework
| Property | Value |
|----------|-------|
| Framework | ExUnit (OTP 28 / Elixir 1.19.5); Playwright for the one browser lane |
| Config file | root: `test/test_helper.exs`; example: `test/example/test/test_helper.exs` |
| Quick run command | `MIX_ENV=test mix test test/sigra/brand/vocabulary_docs_test.exs test/sigra/admin/glossary_test.exs test/sigra/brand/copy_contract_test.exs` |
| Full suite command | `MIX_ENV=test mix ci` **and** `(cd test/example && MIX_ENV=test mix test)` |
| Example contract run | `(cd test/example && MIX_ENV=test mix test test/storybook_flows_contract_test.exs)` |
| Browser (local only) | `SIGRA_EXAMPLE_URL=http://127.0.0.1:4389 npm --prefix test/example/priv/playwright test -- --config=storybook/playwright.config.ts` |

### Phase Requirements → Test Map
| Req ID | Behavior | Test Type | Automated Command | File Exists? |
|---|---|---|---|---|
| LANG-01 | Every committed domain noun resolves to a glossary entry; every committed noun still appears in shipped copy | unit (two-directional list check) | `MIX_ENV=test mix test test/sigra/admin/glossary_coverage_test.exs` | ❌ Wave 0 |
| LANG-02 | Every anchor in the whole glossary names a real file, an in-range line, and that line holds the row's registered term; no short-form anchor | unit (extend existing machinery) | `MIX_ENV=test mix test test/sigra/brand/vocabulary_docs_test.exs` | ✅ (extend; **red today**) |
| LANG-03 | `suspicious sign-in` and `sign-in report` are two rows with distinct definitions and distinct predicates | unit (table-row + definition assertions) | `MIX_ENV=test mix test test/sigra/admin/glossary_test.exs` | ✅ (extend) |
| LANG-04 | No shipped admin surface uses a glossary-banned synonym; the admin scope includes `scope_switcher.ex`; the copy baseline has no admin entries | unit (scanner + shrink-only baseline) | `MIX_ENV=test mix test test/sigra/admin/glossary_test.exs test/sigra/brand/copy_contract_test.exs` | ✅ (extend) |
| FLOW-01 | The rubric parses to the named flows, with the expected ids/titles/order | unit (example suite) | `(cd test/example && MIX_ENV=test mix test test/storybook_flows_contract_test.exs)` | ❌ Wave 0 |
| FLOW-02 | The planning note carries no step list; no story source contains a step title literal | unit (source-text assertions) | same file as FLOW-01 | ❌ Wave 0 |
| FLOW-03 | Each built story assigns from `Flows` and its `doc/0` is one line naming the rubric | unit + browser | same file as FLOW-01; browser lane for the rendered text | ❌ Wave 0 |
| (compile contract) | `@external_resource` is declared on the rubric path and the path resolves | unit (source-text + `File.exists?`) | same file as FLOW-01 | ❌ Wave 0 |

### Sampling Rate
- **Per task commit:** the quick run command above (sub-second).
- **Per wave merge:** `MIX_ENV=test mix ci` **and** the example suite; plus `(cd test/example && mix compile --warnings-as-errors)` in dev.
- **Phase gate:** both full suites green, the UAT image builds, and the storybook review spec passes locally (it has no CI lane).
- **Baseline guard:** `scripts/ci/snapshot-canary-guard.sh` after any copy edit; recapture only in CI if it drifts.

### Wave 0 Gaps
- [ ] `test/sigra/admin/glossary_coverage_test.exs` — the committed domain-noun list and the two-directional check (LANG-01)
- [ ] `test/example/test/storybook_flows_contract_test.exs` — the parser, derivation, and pointer checks (FLOW-01/02/03)
- [ ] `test/example/lib/example_web/storybook/flows.ex` — the module under test
- [ ] Extend `test/sigra/brand/vocabulary_docs_test.exs` from one section to the whole document, and re-point the `"Deletion scheduled"` pair to `components.ex`
- [ ] Extend `test/sigra/admin/glossary_test.exs` `@in_scope_files` with `scope_switcher.ex` (after the copy fix) and `banned_terms/0` with the new terms
- [ ] Remove the `Org ·` entry from `test/fixtures/brand/copy-baseline.json` in the same change as its fix

**Note on a pre-existing red:** `vocabulary_docs_test.exs` fails 4/27 on this tree before the phase starts. The phase gate must treat those four as LANG-02's work, not as a pre-existing failure to be waived.

## Security Domain

`security_enforcement` is absent from `.planning/config.json`, so it is treated as enabled. This phase changes no authentication, authorization, session, or crypto behaviour.

### Applicable ASVS Categories
| ASVS Category | Applies | Standard Control |
|---------------|---------|-----------------|
| V2 Authentication | no | No auth code changes |
| V3 Session Management | no | No session code changes |
| V4 Access Control | no | No policy changes |
| V5 Input Validation | yes (build-time) | The flow-block parser is the only input surface: a hand-rolled validator that raises on every malformed shape, validates id grammars, and rejects unknown keys. It reads a repo-controlled file, so there is no untrusted-input path, but the validator must still fail closed |
| V6 Cryptography | no | No crypto |

### Known Threat Patterns for this stack
| Pattern | STRIDE | Standard Mitigation |
|---|---|---|
| A build that silently emits an empty authority | Tampering | Compile-time raise on every malformed shape (§B.4) |
| A stale compiled authority served as current | Tampering | `@external_resource` + the cache-key addition (§G) |
| Documentation claiming enforcement it does not have | Repudiation | The `Enforcement` column must name a real test path or `editorial`; the existing test already asserts the path exists |
| A baseline entry masking a real violation | Tampering | The shrink-only baseline fails on a stale entry as hard as on a new hit |

## Assumptions Log

| # | Claim | Section | Risk if Wrong |
|---|-------|---------|---------------|
| A1 | A restored `_build` cache cannot serve a stale flow module because a fresh checkout stamps the rubric newer than the restored artifacts | §G | Low — the cache-key addition makes it moot; without it, a rubric-only edit could ship a stale flow in one CI run |
| A2 | The dev-server code reloader will not notice a rubric edit | §G | Low — worst case a developer restarts unnecessarily |
| A3 | A new `test/example/test/*_test.exs` file is picked up by the example's `mix test` | Validation | Medium — if the example configures load filters that exclude it, the test silently never runs. Verify with a deliberately failing assertion on first run |
| A4 | The five draft flows (blocked sign-in, organization access, reproduce a user issue, no matching account, scheduled deletion) are in FLOW-01's scope | §C | Medium — if only the two built flows must move, the rubric gains two blocks instead of seven and the planning note shrinks less |
| A5 | Mix-task output (`priv/templates/sigra.install/admin/mix_tasks/*.ex`) is developer-facing and outside the admin copy lane | §F.2 | Low — if it is in scope, four more `account` rewrites join the list |
| A6 | `admin scope` / `Global scope` / `Org ·` are product nouns the glossary must rule on, not automatic violations | §F.2 | Medium — resolving them the other way means renaming a visible control, which is a UI change the phase boundary excludes |

## Open Questions (RESOLVED)

All three were settled before planning: the answers are locked in `277-CONTEXT.md` and implemented by
the four plans. The recommendation below is the one that was taken in every case; nothing here is
still open.

1. **How many flows must the rubric absorb?**
   - What we know: FLOW-01 names `flow-support-investigator` explicitly; the catalog has two built flows and five draft outlines; the rubric names three ledger cells.
   - What's unclear: whether the five drafts are "flows that currently exist only in the catalog" (they exist as prose outlines, not as steps).
   - Recommendation: absorb all seven. A draft outline is still a flow definition living in the catalog; absorbing them also lets `FlowDraft` render titles from one authority instead of six literal lists. If the owner wants the minimum, two blocks satisfy the literal requirement.
   - **RESOLVED:** absorb all seven — implemented by `277-01-PLAN.md` (seven ` ```flow ` blocks; `flow-platform-admin` stays a lens-table ledger label with no block, because the catalog has no platform-admin flow story).
2. **Does the glossary carve out `Org ·`, or does the scope pill change?**
   - What we know: the pill reads `Org · Acme Corp`; the glossary bans "org" in visible copy; the one admin-scope baseline entry is exactly this string.
   - What's unclear: whether the owner considers the compact scope pill an intentional exception.
   - Recommendation: carve it out explicitly in the glossary (a row for the scope pill's compact label) and drop the baseline entry, because renaming the pill is a UI change the phase boundary excludes. This is the only item in the LANG-04 list that changes a control's words rather than prose.
   - **RESOLVED:** carve out `Org ·` in the glossary as its own Canonical Terms row and re-point the baseline — implemented by `277-03-PLAN.md` Tasks 1–3; the pill's words do not change.
3. **Where does the domain-noun exclusion list live?**
   - What we know: LANG-01 needs a boundary; the sweep produces one.
   - What's unclear: whether the owner wants it in the glossary (reader-visible) or in the test (machine-only).
   - Recommendation: in the glossary as a short "coverage rule + excluded chrome words" paragraph, because the glossary is the authority and a reader needs to know the boundary exists.
   - **RESOLVED:** in the glossary, under `## Coverage Rule` / `### Excluded chrome words`, with the test asserting it both ways — implemented by `277-04-PLAN.md` Task 1.

## Environment Availability

| Dependency | Required By | Available | Version | Fallback |
|------------|------------|-----------|---------|----------|
| Elixir / OTP | everything | ✓ | 1.19.5-otp-28 | — |
| mix | all gates | ✓ | OTP 28 | — |
| PostgreSQL | `test/example` suite (the contract test lives there) | ✓ (CI) / local via `scripts/db/up.sh` | — | Run the contract test in CI if no local DB |
| Node / npx | the local storybook review spec | ✓ | v26.10.0 / 11.19.1 | Skip the browser lane; the ExUnit contract covers derivation |
| Docker | proving the UAT image still builds | ✓ | 29.5.2 | Not blocking; the risk is documented and the fix is one line |
| Playwright browsers | the storybook review spec | not probed | — | `npx playwright install chromium` |

**Missing dependencies with no fallback:** none.
**Missing dependencies with fallback:** Playwright browsers (the ExUnit contract test covers FLOW-01/02/03 derivation without a browser).

## Sources

### Primary (HIGH confidence)
- Working tree, read in this session: `guides/reference/admin-glossary.md`; `guides/reference/admin-persona-jtbd-rubric.md`; all eight `test/example/lib/example_web/storybook/user_flows/support_investigations/*`; `.planning/notes/sigra-support-investigation-flows.md`; `test/sigra/brand/vocabulary_docs_test.exs`; `test/sigra/admin/glossary_test.exs`; `test/support/brand/copy_scan.ex`; `test/fixtures/brand/copy-baseline.json`; `test/example/priv/playwright/storybook/review.spec.ts`; `test/example/priv/playwright/storybook/playwright.config.ts`; `test/example/test/storybook_{route,tasklane}_contract.exs`; `lib/sigra/password_policy/common_passwords.ex`; `test/sigra/brand/contrast_pairs_test.exs`; `mix.exs`; `.formatter.exs`; `test/example/mix.exs`; `test/example/config/dev.exs`; `.github/workflows/ci.yml`; `scripts/uat/Dockerfile.example`; `.planning/config.json`; `.planning/REQUIREMENTS.md`; `.planning/STATE.md`
- `mix test test/sigra/brand/vocabulary_docs_test.exs` executed this session → 27 tests, 4 failures
- Scripted anchor resolution and copy extraction executed this session (throwaway scripts under `/tmp`)

### Secondary (MEDIUM confidence)
- [CITED: elixir.hexdocs.pm/Module.html] — `@external_resource` semantics, including the "relative to the folder containing the project's mix.exs" rule and the recompilation guarantee

### Tertiary (LOW confidence)
- None used.

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH — no new packages; every mechanism is in-tree and was read.
- Architecture (compile-time parse): HIGH — two in-repo precedents plus the Elixir docs; the path arithmetic was computed against the real tree.
- Pitfalls: HIGH for the Docker, spec, baseline, and format risks (each verified in the tree); MEDIUM for the cache-key and live-reload reasoning (A1, A2).
- Coverage sweep numbers: MEDIUM — produced by an approximation over nine files; the `CopyScan`-based rerun will move the counts slightly.

**Research date:** 2026-12-22
**Valid until:** 30 days (the anchors and copy are the volatile part; re-run the anchor test rather than trusting this document's line numbers after any edit to `lib/sigra/admin/`)
