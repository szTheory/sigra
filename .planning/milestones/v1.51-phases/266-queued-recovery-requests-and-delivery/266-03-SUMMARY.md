---
phase: "266"
plan: "03"
subsystem: auth
tags: [recovery, phoenix, ecto, generated-host, golden-fixture]

requires:
  - phase: "266-02"
    provides: "Durable reset and magic-link request admission with encrypted envelopes and policy-aware delivery"
provides:
  - "Reference-host parity evidence that public reset and magic-link requests queue before account-specific work"
  - "A test-only Repo-backed dispatcher probe wired into the existing generated install smoke"
  - "Refreshed installer golden output for queued recovery configuration and generated endpoints"
affects: ["266-04", generated-install-smoke, recovery]

actuals:
  tokens: 10099
  tasks: 3
  commits: 3
commits: 3
plan_head_before: e0e722bcd337bff9acc331290d9c54d2e53119ff
plan_head_after: 64c2ee005ca1616b2bf229c8a4c2659dee77abd0

tech-stack:
  added: []
  patterns:
    - "Test-only durable dispatch uses the generated host Repo and encrypts its delivery checkpoint"
    - "Generated-host recovery coverage stays in the existing install-smoke job"

key-files:
  created: []
  modified:
    - test/example/test/example_web/enumeration_parity_test.exs
    - test/fixtures/brand/public-surfaces.json
    - scripts/ci/generated-reset-password-probe.exs
    - test/fixtures/install_golden/STDOUT.txt
    - test/fixtures/install_golden/tree/config/config.exs
    - test/fixtures/install_golden/tree/lib/sigra_install_golden_tmp/accounts.ex
    - test/fixtures/install_golden/tree/lib/sigra_install_golden_tmp_web/controllers/reset_password_controller.ex
    - test/fixtures/install_golden/tree/lib/sigra_install_golden_tmp_web/controllers/session_controller.ex
    - test/fixtures/install_golden/tree/lib/sigra_install_golden_tmp_web/live/reset_password_live.ex

key-decisions:
  - "Persist the generated-host probe's queue envelopes and encrypted checkpoints through the generated Repo without adding Oban or a distributable migration."
  - "Keep the fresh generated-host runtime check in the existing install-smoke job; Plan 04's required gate must run it before generated-host behavior is claimed as passed."
  - "Use the temporary Hex cache at /private/tmp/sigra-phase262-hex after the default cache rejected writes for ownership reasons."

requirements-completed: []
coverage:
  - id: D1
    description: "Reference-host tests prove reset and magic-link parity, no account-side effects before worker processing, and known-user delivery after processing."
    verification:
      - kind: integration
        ref: "test/example/test/example_web/enumeration_parity_test.exs; test/example_web/controllers/session_controller_test.exs; test/example_web/live/reset_password_live_test.exs (63 tests)"
        status: pass
    human_judgment: false
  - id: D2
    description: "The canonical generated install golden reflects the recovery dispatcher configuration and generated recovery handlers."
    verification:
      - kind: other
        ref: "HEX_HOME=/private/tmp/sigra-phase262-hex MIX_ENV=test mix sigra.fixture.rebless_golden --check"
        status: pass
    human_judgment: false
  - id: D3
    description: "A fresh host without Oban accepts and processes both recovery links through generated routes."
    verification:
      - kind: integration
        ref: "scripts/ci/install-smoke.sh → scripts/ci/generated-reset-password-probe.exs"
        status: unknown
    human_judgment: true
    rationale: "The probe is wired into the existing smoke but was not executed locally; Plan 04's required generated-host CI run must establish this evidence."

duration: "18min observed; initial task start was not captured"
completed: 2026-11-20
status: complete
---

# Phase 266 Plan 03: Recovery parity, generated-host probe, and installer golden Summary

**Reference-host recovery parity is covered, the existing generated install smoke now carries a durable no-Oban dispatcher probe, and the installer golden matches the updated templates.**

## Performance

- **Duration:** 18 minutes observed between the first and last task commits; earlier task time was not captured.
- **Started:** 2026-11-20 11:45:30 EST (first recorded task commit)
- **Completed:** 2026-11-20 12:03:54 EST
- **Tasks:** 3
- **Files modified:** 9

## Accomplishments

- Updated the reference-host parity probe to observe durable queue admission for reset and magic-link requests, nonempty SQL telemetry with no submitted address in query parameters, encrypted queue payloads, and no token, audit, or email side effects before processing. Updated the public-surface registry notes to describe the queue/worker split.
- Replaced the generated reset probe with a Repo-backed test dispatcher. It covers accepted and unavailable outcomes for known and unknown addresses, checks no pre-drain account effects, drains known and unknown requests deterministically, and exercises the delivered reset and magic-link URLs through the generated routes.
- Reblessed the installer golden once and verified it remains current. Six changed paths map to the generated Accounts, controller, LiveView, and configuration output; the additional `config/config.exs` path comes from the modified recovery configuration injection in `lib/sigra/install/features/core.ex`.

## Task Commits

1. **Task 1: Prove public recovery parity and worker effects separately** - `cdf596bcc` (`test`)
2. **Task 2: Verify generated-host delivery without adding Oban** - `7f57745af` (`test`)
3. **Task 3: Refresh and verify only affected golden output** - `64c2ee005` (`test`)

## Files Created/Modified

- `test/example/test/example_web/enumeration_parity_test.exs` - verifies queued reset and magic-link parity and pre-worker effects.
- `test/fixtures/brand/public-surfaces.json` - records the verified admission and worker behavior.
- `scripts/ci/generated-reset-password-probe.exs` - tests the host dispatcher, failure path, delivered links, and replay behavior in the existing generated-host smoke.
- `test/fixtures/install_golden/` - records the installer output matching the modified templates and recovery setup instructions.

## Decisions Made

- Kept the dispatcher fixture and queue table in test code, backed by the generated Repo; no dependency or shipped migration was added.
- Left actual fresh-host execution to Plan 04's required install-smoke gate, as directed by the plan sequence. This summary does not claim the generated-host probe has passed at runtime.

## Deviations from Plan

None. The existing install-smoke script already renders and executes `generated-reset-password-probe.exs`, so no change to `scripts/ci/install-smoke.sh` was required.

## Issues Encountered

- The first canonical golden rebless stopped before writing fixtures because the default `/Users/jon/.hex` cache rejected a package write (`not owner`). The repository remained unchanged. Reran the same canonical task with a writable Hex cache under `/private/tmp`; the rebless and follow-up `--check` passed.
- An initial attempt to compile the probe through `mix run` started ExUnit at VM shutdown and ran it against `test/example`, which intentionally has an Oban dependency. That environment-specific Oban assertion failed, and the run exposed a deprecated direct flash accessor; it was replaced with `Phoenix.Flash.get`. Per the parent instruction, the probe was not rerun against `test/example`. EEx rendering, Elixir formatting/parsing, shell syntax, and the plan's generator-wiring test passed afterward.

## Verification

- `cd test/example && MIX_ENV=test mix compile --warnings-as-errors` — passed.
- `cd test/example && MIX_ENV=test mix test --include example_app test/example_web/enumeration_parity_test.exs test/example_web/controllers/session_controller_test.exs test/example_web/live/reset_password_live_test.exs` — 63 passed, 0 failed.
- `cd test/example && MIX_ENV=test mix test --include example_app test/example_web/enumeration_parity_test.exs` — 40 passed, 0 failed after adding nonvacuous query-capture assertions.
- `MIX_ENV=test mix test test/sigra/install/generator_wiring_test.exs` — 41 passed, 0 failed.
- EEx-rendered the generated probe, then ran the Elixir formatter and parser — passed.
- `bash -n scripts/ci/install-smoke.sh` and `git diff --check` — passed.
- `HEX_HOME=/private/tmp/sigra-phase262-hex MIX_ENV=test mix sigra.fixture.rebless_golden --check` — passed.
- `mix archive` confirmed `phx_new-1.8.8` before the golden rebless.

## Next Phase Readiness

Plan 04 must run the existing generated install smoke in the required CI gate. That is the first fresh-host runtime evidence for the new no-Oban dispatcher probe. No hosted CI was triggered by Plan 03.

## Self-Check: PASSED

- Summary file exists at the planned phase path.
- All three task commits exist in the source repository and are measured in `plan_head_before` / `plan_head_after`.
- The generated-host runtime check is explicitly recorded as unknown, not passed.

---
*Phase: 266*
*Completed: 2026-11-20*
