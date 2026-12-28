# Phase 277: Authority Consolidation - Discussion Log

> **Audit trail only.** Do not use as input to planning, research, or execution agents.
> Decisions are captured in CONTEXT.md — this log preserves the alternatives considered.

**Date:** 2026-12-21
**Phase:** 277-authority-consolidation
**Areas discussed:** Flow authority, Glossary authority

---

## Flow authority

| Option | Description | Selected |
|--------|-------------|----------|
| Rubric → compile-time parse | The rubric carries the flow as a machine-readable block; a module parses it at compile time with `@external_resource`; the catalog renders from it and its doc becomes a pointer. One place to correct, no drift possible. | ✓ |
| Rubric + equality test | Rubric owns the prose, catalog keeps its own literal list, a test asserts they match. Simplest, but the catalog still restates the steps. | |
| Elixir module owns it | Shared code module renders the catalog and the rubric quotes it. Single source in code, but inverts FLOW-01's stated authority. | |

**User's choice:** Follow the recommendation — rubric → compile-time parse.
**Notes:** Chosen because FLOW-01 makes the rubric the source of truth; a code module would make the document derive from code, which is backwards.

---

## Glossary authority

| Option | Description | Selected |
|--------|-------------|----------|
| Scripted sweep | Extract visible nouns from the shipped admin surfaces with a re-runnable script. | ✓ (auto) |
| Hand pass | Read every surface manually. | |
| Defer coverage | Ship the anchor fix only. | |

**User's choice:** Decided autonomously — a throwaway script is reversible and makes the coverage claim reproducible.

---

## Decided autonomously

[auto] [Glossary] — Q: "Hand sweep or scripted sweep for term coverage?" → Selected: "Scripted sweep" (reversible technical — decided autonomously: the script is a throwaway tool, not a shipped dependency)
[auto] [Glossary] — Q: "How to stop the anchors rotting again?" → Selected: "Add a test that resolves every anchor" (reversible technical — decided autonomously: one test file, no runtime contract)
[auto] [Flows] — Q: "Where does the planning note's content go?" → Selected: "Point it at the rubric" (reversible technical — decided autonomously: deleting duplicated prose is reversible from git history)

## Claude's Discretion

None — no question was delegated.

## Deferred Ideas

- LANG-05, the build-failing drift check for undefined terms (v2).
