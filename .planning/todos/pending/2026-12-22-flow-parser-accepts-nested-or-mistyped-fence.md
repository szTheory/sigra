---
created: "2026-12-22"
source: phase-277-code-review
severity: warning
resolves_phase: ""
---

# The flow parser silently accepts a nested or mistyped fence

## What

`test/example/lib/example_web/storybook/flow_parser.ex` promises that **every malformed shape
raises `ArgumentError` at compile time naming the rubric path and the block's opening line**.
Two malformed shapes break that promise:

1. A ` ```flow ` fence nested inside another fenced block is parsed as authority — the
   collector tracks no fence state, so an example inside a documentation fence becomes a real
   flow.
2. A mistyped fence (```` ```flow ignored ````, or a four-backtick fence) is silently skipped
   when other well-formed blocks exist, so the flow it was meant to define simply disappears
   and the catalog renders without it.

Neither is present in the rubric today, so nothing is wrong at HEAD.

## Why it was not fixed in Phase 277

Both need fence-state tracking in `collect_blocks/4` — a parser redesign rather than a patch,
and one that must not disturb the seven blocks already parsing correctly.

## Fix

Track fence state (in-block / out-of-block, plus the fence length) so that:
- a fence opened while already inside a fence is ignored as literal content;
- a fence whose info string is not exactly `flow` raises rather than being skipped;
- a block opened but never closed still raises the CR-01 `ArgumentError` (already fixed).

Add parser unit tests for both shapes — the phase shipped none, which is why CR-01 survived
planning.

## Evidence

- `.planning/phases/277-authority-consolidation/277-REVIEW.md` — WR-03
