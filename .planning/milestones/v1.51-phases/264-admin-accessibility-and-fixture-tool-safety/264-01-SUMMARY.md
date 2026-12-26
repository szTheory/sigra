---
phase: "264"
plan: "01"
subsystem: testing
tags: [elixir, mix-task, argv-validation, fixture]
requires: []
provides:
  - "Read-only help and strict argument validation for the fixture rebless task"
affects: [fixture-tool-safety, phase-264-validation]
actuals:
  tokens: 1258
  tasks: 2
  commits: 4
plan_head_before: a2c463f836ba10d7c98d07ca7d96344b423208a7
plan_head_after: 51695bd1dbe0e79c151adb066b6c7eeaeb916b44
tech-stack:
  added: []
  patterns: ["Validate complete CLI argv before task-controlled lifecycle work"]
key-files:
  created: [test/sigra/install/fixture_rebless_golden_test.exs]
  modified: [lib/mix/tasks/sigra.fixture.rebless_golden.ex]
key-decisions:
  - "Use a lifecycle callback seam to prove help and invalid arguments return before fixture setup or writes."
  - "Resolve the two supported execution modes as :write and :check only after strict validation."
patterns-established:
  - "CLI contract tests inject the lifecycle boundary so early exits are deterministic and side-effect free."
requirements-completed: []
coverage:
  - id: D1
    description: "Help prints concise usage and exits before task lifecycle work; invalid switches, positionals, and help combinations fail before lifecycle work."
    verification:
      - kind: unit
        ref: "test/sigra/install/fixture_rebless_golden_test.exs"
        status: pass
      - kind: other
        ref: "MIX_ENV=test mix sigra.fixture.rebless_golden --help"
        status: pass
    human_judgment: false
  - id: D2
    description: "No arguments and --check resolve to the existing write and read-only comparison modes."
    verification:
      - kind: unit
        ref: "test/sigra/install/fixture_rebless_golden_test.exs"
        status: pass
    human_judgment: false
duration: 4min
completed: 2026-11-19
status: complete
---

# Phase 264 Plan 01 Summary

**The fixture rebless task now handles help and rejects unsupported arguments before changing the Mix environment or entering the fixture writer lifecycle.**

## Performance

- **Duration:** 4 minutes
- **Started:** 2026-11-19T13:34:11Z
- **Completed:** 2026-11-19T13:38:38Z
- **Tasks:** 2
- **Files modified:** 2

## Accomplishments

- Added concise `--help` output that returns without invoking the fixture lifecycle.
- Rejects unknown switches, unexpected positional arguments, and combined help input before lifecycle work.
- Preserves explicit `:write` and `:check` mode selection; the writer itself was not run in this plan.

## TDD Evidence

### Task 1: Trace `--help` to usage without entering the writer lifecycle

- **RED:** `MIX_ENV=test mix test test/sigra/install/fixture_rebless_golden_test.exs` failed on the planned assertion that the task had an explicit read-only help branch. The failure was the target assertion, not compilation or test discovery.
- **GREEN:** Added the help branch and a `run_with_lifecycle/2` seam; tests verify that it prints usage and does not invoke the callback. `MIX_ENV=test mix sigra.fixture.rebless_golden --help` also printed usage successfully.
- **Refactor:** None.

### Task 2: Reject invalid argv and preserve both valid invocations

- **RED:** The focused test failed on the intended assertions: invalid invocations raised no error, and no-argument mode returned the old boolean instead of the documented `:write` mode. The target tests executed; no setup or writer failure occurred.
- **GREEN:** Strict parsing now checks invalid options, positional arguments, and combinations before invoking the lifecycle, and selects only `:write` or `:check` for supported calls.
- **Refactor:** None.

## Task Commits

1. **Task 1 RED:** `d3f57eba4` — test early fixture task help handling
2. **Task 1 GREEN:** `1260ffc86` — add read-only fixture task help
3. **Task 2 RED:** `05dcfbf5f` — cover strict fixture task arguments
4. **Task 2 GREEN:** `51695bd1d` — validate fixture task arguments early

## Files Created/Modified

- `lib/mix/tasks/sigra.fixture.rebless_golden.ex` — early usage path and strict argument/mode validation.
- `test/sigra/install/fixture_rebless_golden_test.exs` — help ordering, invalid argv, and supported mode contracts.

## Decisions Made

- Used an injectable lifecycle boundary so tests can prove early returns without invoking fixture setup or writing files.
- Kept the valid writer and `--check` behavior behind explicit parsed modes; actual writer and comparison runs remain for the later validation plan after stylesheet changes.

## Deviations from Plan

None - plan executed as written.

## Issues Encountered

- The first shell attempt to capture the invalid CLI exit code used zsh's read-only `status` variable. Re-ran the same check with a task-specific variable; invalid input returned nonzero with the expected usage text.

## User Setup Required

None - no external service configuration required.

## Next Phase Readiness

Plan 264-01 is ready for downstream work. No-argument writer and `--check` fixture generation were deliberately not invoked here.

## Self-Check: PASSED

- SUMMARY, task source, and focused test files exist.
- All four task commits are ancestors of the current plan head.
- The measured task commit count is 4, matching `actuals.commits`.
- No stub markers were found in the files modified by this plan.

