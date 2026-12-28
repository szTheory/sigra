---
phase: 274-confirmation-reset-completion-and-invitations
plan: "01"
subsystem: auth
tags: [confirmation, phoenix, liveview, generated-host, rate-limiter]

requires: []
provides:
  - Owner-bound confirmation-link redemption in generated LiveView and controller modes
  - Grouped confirmation-code retry with optional host-configured limiting
affects: [274-02, 274-04, 274-06, generated-auth]

commits: 6
plan_head_before: 67b36873fed18dbe686b38d6994667c744218fc5
plan_head_after: 426c8ac53df73b7a674a5a0aafd8d84ccd84bcd1

actuals:
  tokens: 11735
  tasks: 3
  commits: 6

tech-stack:
  added: []
  patterns:
    - Keep generated confirmation claims bound to the current account scope
    - Keep link GETs read-only and require a CSRF-protected explicit action
key-files:
  created: []
  modified:
    - lib/sigra/auth.ex
    - lib/sigra/install/features/core.ex
    - priv/templates/sigra.install/core/auth.ex
    - priv/templates/sigra.install/core/confirmation_controller.ex
    - priv/templates/sigra.install/core/confirmation_html.ex
    - priv/templates/sigra.install/core/confirmation_live.ex
    - scripts/ci/generated-confirmation-probe.exs
    - scripts/ci/install-smoke.sh
    - test/sigra/install/features/core_test.exs
    - test/sigra/install/generated_confirmation_ci_contract_test.exs
key-decisions:
  - Keep confirmation-link GET rendering-only; confirm through explicit owner-scoped POST.
  - Normalize copied codes by removing ASCII spaces only, then require six ASCII digits.
  - Apply code attempt limits only when the host configures a rate limiter.
patterns-established:
  - Generated-host tests exercise installed routes and persisted state rather than controller functions directly.
  - Runtime confirmation settings take precedence over legacy settings, matching existing generated config behavior.
requirements-completed: [AUTHUI-07]
coverage:
  - id: D1
    description: Confirmation links leave state unchanged on GET and confirm only the matching signed-in owner in both generated modes.
    requirement: AUTHUI-07
    verification:
      - kind: integration
        ref: scripts/ci/install-smoke.sh (live mode; generated confirmation probe)
        status: pass
      - kind: integration
        ref: scripts/ci/install-smoke.sh (controller mode; generated confirmation probe)
        status: pass
    human_judgment: false
  - id: D2
    description: Generated controller GET and POST routes preserve rejected credentials and session state, while matching redemption persists confirmation.
    requirement: AUTHUI-07
    verification:
      - kind: integration
        ref: test/generated_confirmation_probe_test.exs#controller routes keep GET read-only and redeem only for the matching session
        status: pass
    human_judgment: false
  - id: D3
    description: Both generated code-entry paths accept exact emailed groups after a wrong attempt, reject malformed values safely, and forward configured limiter settings.
    requirement: AUTHUI-07
    verification:
      - kind: unit
        ref: test/sigra/install/generated_confirmation_ci_contract_test.exs
        status: pass
      - kind: integration
        ref: test/generated_confirmation_probe_test.exs#controller code entry accepts mailed groups and rejects malformed values
        status: pass
      - kind: integration
        ref: test/generated_confirmation_probe_test.exs#controller code verifier forwards configured optional limiter settings
        status: pass
    human_judgment: false

duration: 90min
completed: 2026-11-25
status: complete
---

# Phase 274 Plan 01: Confirmation, Reset Completion, and Invitations Summary

**Generated confirmation links now redeem only for the signed-in owner, and both generated Core modes accept emailed code groups with optional host-configured limits.**

## Performance

- **Duration:** 90 minutes
- **Started:** 2026-11-25T20:56:05Z (phase execution-start record)
- **Completed:** 2026-11-25T22:25:44Z
- **Tasks:** 3
- **Files modified:** 10

## Accomplishments

- Added expected-owner validation to the confirmation claim while keeping the existing `Sigra.Auth.confirm_user/3` callers compatible. Generated LiveView confirmation now submits an explicit owner-scoped action.
- Made generated confirmation-link GET requests read-only and added a CSRF-protected controller POST. Anonymous and mismatched sessions retain the credential and cannot change the account or create a session.
- Centralized generated code normalization, kept copied email groups intact in the form, returned associated retry feedback for invalid input, and forwarded optional host limiter, attempt, and window configuration.
- Replaced direct controller probes with fresh generated-host requests and persisted-state assertions for both Core modes.

## Verification

- `git diff --check` and `bash -n scripts/ci/install-smoke.sh` passed.
- `mix format --check-formatted lib/sigra/install/features/core.ex test/sigra/install/core_test.exs test/sigra/install/generated_confirmation_ci_contract_test.exs test/sigra/install/generator_wiring_test.exs` passed.
- Focused project suite passed: 77 tests, 0 failures.
- Fresh controller-only install smoke passed: 4 tests, 0 failures, including wrong-code retry, grouped email value, malformed values, and limiter forwarding.
- Fresh full LiveView install smoke passed: 12 tests, 0 failures, including owner mismatch, anonymous recovery, persisted confirmation, session preservation, and replay protection.

## Task Commits

Each task followed red/green commits:

1. **Task 1: Confirm the signed-in owner through a generated LiveView link** — `abf2a29f6` (test), `9d84ace08` (feat).
2. **Task 2: Render and redeem controller confirmation through the emitted router** — `9927641a8` (test), `02e16e3fd` (feat).
3. **Task 3: Accept the emailed code in both modes and honor the host limiter** — `2ce55bd0d` (test), `426c8ac53` (feat).

## Files Created/Modified

- `lib/sigra/auth.ex` — supports expected-owner validation inside the confirmation claim transaction.
- `lib/sigra/install/features/core.ex` — emits the token-page referrer policy pipeline and generated route wiring.
- `priv/templates/sigra.install/core/auth.ex` — exposes owner-bound link confirmation and normalized, optionally limited code verification.
- `priv/templates/sigra.install/core/confirmation_controller.ex` — separates render-only GET, link redemption, and retryable code submission.
- `priv/templates/sigra.install/core/confirmation_html.ex` — renders explicit actions, usable recovery states, and validation feedback.
- `priv/templates/sigra.install/core/confirmation_live.ex` — adds the scoped confirmation action and corresponding recovery paths.
- `scripts/ci/generated-confirmation-probe.exs` — verifies actual generated routes, account state, retries, and limiter behavior.
- `scripts/ci/install-smoke.sh` — supports a focused controller-only generated-host smoke while keeping full LiveView smoke as default.
- `test/sigra/install/features/core_test.exs` — pins generated Core route and security-pipeline behavior.
- `test/sigra/install/generated_confirmation_ci_contract_test.exs` — pins probe, template, and smoke-script contracts.

## Decisions Made

- Kept link confirmation behind an explicit POST so opening an emailed URL never mutates account state.
- Derived the target account only from the current server-side user scope; browser parameters cannot choose a confirmation target.
- Removed client-side code length and digit constraints so the complete mailed value can be pasted; the server accepts only six ASCII digits after removing ASCII spaces.
- Left code limiting disabled when the host does not supply a limiter, while forwarding configured positive attempt and millisecond window values when present.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 3 - Blocking issue] Renamed the generated link renderer to avoid the imported Phoenix component.**
- **Found during:** Task 2 generated-host compile.
- **Issue:** A local `link/1` renderer conflicted with `Phoenix.Component.link/1` in generated HTML code.
- **Fix:** Renamed the local renderer to `confirmation_link/1`.
- **Files modified:** `priv/templates/sigra.install/core/confirmation_html.ex`.
- **Verification:** Fresh controller-mode generated host compiled and passed its route probe.
- **Committed in:** `02e16e3fd`.

**2. [Rule 1 - Bug] Corrected the limiter probe's OTP application config key.**
- **Found during:** Task 3 RED/GREEN verification.
- **Issue:** The generated test changed config under the module-name atom, while generated Accounts reads config under the OTP application-name atom.
- **Fix:** Passed the rendered application atom into the probe and used it for config setup and restoration.
- **Files modified:** `scripts/ci/generated-confirmation-probe.exs`, `scripts/ci/install-smoke.sh`, `test/sigra/install/generated_confirmation_ci_contract_test.exs`.
- **Verification:** The actual controller probe received `sigra:confirm_code:<user-id>`, 7 attempts, and a 42,000 ms window.
- **Committed in:** `426c8ac53`.

**3. [Rule 3 - Blocking issue] Capped the disposable generated-host test pool.**
- **Found during:** Task 2 controller smoke setup.
- **Issue:** The generated test host's default pool opened more connections than the local PostgreSQL limit allowed.
- **Fix:** Capped the disposable test pool at five connections; this affects only the smoke host.
- **Files modified:** `scripts/ci/install-smoke.sh`.
- **Verification:** Both fresh controller-only and full LiveView install smokes completed successfully.
- **Committed in:** `02e16e3fd`.

**Total deviations:** 3 auto-fixed (2 Rule 3, 1 Rule 1). All were limited to generated confirmation wiring or its smoke harness.

## Issues Encountered

The controller-only host omits LiveView routes by design, so unrelated generated `~p` references produce known compile warnings. The smoke keeps those warnings visible, fails on compile errors, and passed. No external setup or credentials were required.

## User Setup Required

None.

## Next Phase Readiness

Plan 274-02 can proceed. Both generated confirmation modes now have passing persisted-state evidence, and grouped-code behavior is covered in a fresh controller host.

## Self-Check: PASSED

The summary exists, all six task commits are ancestors of the current branch, and the persisted plan ledger measures six task commits from `plan_head_before` through `plan_head_after`.

---
*Phase: 274-confirmation-reset-completion-and-invitations*
*Completed: 2026-11-25*
