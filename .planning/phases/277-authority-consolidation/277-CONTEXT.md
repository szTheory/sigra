# Phase 277: Authority Consolidation - Context

**Gathered:** 2026-12-21
**Status:** Ready for planning

<domain>
## Phase Boundary

Make `guides/reference/admin-glossary.md` the single authority for operator-facing domain language and `guides/reference/admin-persona-jtbd-rubric.md` the single authority for operator jobs and flows, then bring the shipped admin surfaces and the Storybook catalog into line with them. Documentation and catalog alignment work — no product behaviour changes.

Out of scope: the drift check that fails the build on an undefined term (LANG-05, deferred to v2); any change to admin UI layout, components, or copy beyond the vocabulary corrections these documents authorise.

</domain>

<decisions>
## Implementation Decisions

### Flow authority
- The rubric owns each operator flow as a **machine-readable block** in the document. A small module parses that block at compile time and exposes the flow steps; the catalog story renders its step list from that module, and its `doc/0` becomes a one-line pointer to the rubric section instead of restating the flow narrative — **Reversibility:** costly — this changes the shape of a reference document and the compile contract of a shipped catalog story; undoing it means rewriting both and re-running the catalog baselines.
- Compile-time parsing must declare `@external_resource` on the rubric path so editing the rubric recompiles the module rather than serving a stale flow.
- The support-investigation planning note (`.planning/notes/sigra-support-investigation-flows.md`) stops carrying flow definitions and becomes a pointer to the rubric.

### Glossary authority
- Every noun a shipped admin surface displays resolves to a glossary entry. Coverage is determined by a **scripted sweep** of the admin surfaces' visible strings, not a hand pass, so the result is reproducible and re-runnable.
- Every glossary code anchor is a `path:line` reference and must resolve against the current tree. A test resolves each anchor so rot is caught mechanically rather than discovered by a reader.
- `suspicious sign-in` and `sign-in report` are added as **separate entries with separate definitions**: the first is Sigra's own detection event (a new IP compared against the user's known session IPs), the second is a user's assertion that a sign-in was not theirs. No shipped surface may use one to mean the other.
- The existing `Enforcement` column convention is preserved: `glossary_test.exs` where the term is machine-checkable, `editorial` where it is not. New entries pick the column honestly rather than defaulting to `editorial`.

### Decided autonomously
- [Glossary] Q: "Hand sweep or scripted sweep for term coverage?" → Selected: "Scripted sweep" — reversible; the script is a throwaway tool, not a shipped dependency.
- [Glossary] Q: "How to stop the anchors rotting again?" → Selected: "Add a test that resolves every anchor" — one test file, no runtime contract.
- [Flows] Q: "Where does the planning note's content go?" → Selected: "Point it at the rubric" — deleting duplicated prose is reversible from git history.

### Claude's Discretion
None — every question was answered by the owner or decided autonomously.

</decisions>

<code_context>
## Existing Code Insights

### Reusable Assets
- `guides/reference/admin-glossary.md` — a Canonical Terms table (`Canonical | Banned synonyms | Context rule | Enforcement`), a boundary rule for user vs member, a security idiom exception, a brand-book reconciliation section, a Voice Rubric, and Exemplars. 24 `path:line` code anchors already present.
- `test/sigra/admin/glossary_test.exs` — the existing enforcement mechanism the `glossary_test.exs` column refers to.
- `guides/reference/admin-persona-jtbd-rubric.md` — a JTBD *evaluation* rubric (lenses, verdict scale, three verdict questions, adversarial framing, output schema, platform admin lens). It has **no flow catalogue today**, which is what FLOW-01 requires it to absorb.
- `test/example/lib/example_web/storybook/user_flows/support_investigations/` — eight story files; `suspected_compromise.story.exs` shows the pattern: flow prose in `doc/0` plus a step list built in `mount/2` from `Tasklane.preview_case/1`.

### Established Patterns
- Catalog stories are `PhoenixStorybook.Story, :example` modules with `doc/0`, `mount/2`, and a HEEx `render/1`.
- `Tasklane` (`test/example/lib/example_web/storybook/tasklane.ex`) already centralises preview fixtures, so a `Tasklane.Flows`-style module fits the existing shape.
- Vocabulary corrections update the glossary first, then sweep the surfaces that are now inconsistent (project convention in `CLAUDE.md`).

### Integration Points
- `.planning/notes/sigra-support-investigation-flows.md` — the third duplication site.
- The catalog stories under `test/example/lib/example_web/storybook/user_flows/`.
- Shipped admin LiveViews under `lib/sigra/admin/live/` and components in `lib/sigra/admin/components.ex`.

</code_context>

<specifics>
## Specific Ideas

- FLOW-01 names `flow-support-investigator` as the flow the rubric must absorb — it currently exists only in the catalog.
- The 24 anchors are `path:line` form, so any line shift invalidates them; the resolution test is what makes LANG-02 durable rather than a one-time cleanup.
- The grill recorded that several anchors were already stale, so the first run of the resolution test should be expected to fail and that failure list is the work.

</specifics>

<deferred>
## Deferred Ideas

- LANG-05, the build-failing drift check for undefined terms — tracked in v2 requirements.
- Any admin UI layout or component change beyond vocabulary corrections.

</deferred>
