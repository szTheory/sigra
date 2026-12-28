---
created: "2026-12-22"
source: phase-277-code-review
severity: warning
resolves_phase: ""
---

# The two "single authority" docs disagree with each other

## What

Phase 277 made `guides/reference/admin-persona-jtbd-rubric.md` the authority for operator
flows and `guides/reference/admin-glossary.md` the authority for domain language. But the
rubric's own prose — which the catalog now renders **verbatim** through `Flows.bind/2` — uses
terms the glossary bans:

- `account` as a person-noun (`admin-persona-jtbd-rubric.md:79-81, 96-99, 114`)
- `end` / `ends` for terminating a session (`:148, :164`), where the glossary rules `revoke`

So a shipped catalog surface now displays banned vocabulary sourced from the document that is
supposed to be authoritative.

## Why it is not a guard failure

`glossary_test.exs` scans `lib/sigra/admin/**` copy, not the rubric markdown, and the catalog
is not a shipped admin surface. The demo-host carve-out at `:86` may or may not cover
Sigra-authored rubric text — that ambiguity is part of the problem.

## Fix

Rewrite the rubric's `account` and `end`/`ends` usages to glossary terms (`user`, `revoke`),
then re-run the catalog contract test and the storybook review spec, since the rendered copy
changes. Decide explicitly whether the demo-host carve-out extends to Sigra-authored rubric
text, and record the answer in the glossary.

## Related

- `end`/`ended` in the four admin copy sites is already assigned to Phase 279.
- Guard-scope todo: [[2026-12-22-admin-banned-term-guard-covers-11-of-27-files]]

## Evidence

- `.planning/phases/277-authority-consolidation/277-REVIEW.md` — WR-06
