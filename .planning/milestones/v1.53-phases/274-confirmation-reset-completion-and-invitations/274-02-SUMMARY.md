---
phase: 274-confirmation-reset-completion-and-invitations
plan: "02"
subsystem: auth
tags: [password-reset, phoenix, liveview, ecto, postgres, generated-host]

requires:
  - phase: 274-01
    provides: Generated confirmation token-page header pipeline and shared Core route conventions.
provides:
  - Atomic signed-token password reset with exact-token claiming, rollback, and generated Ecto session revocation.
  - Generated LiveView and controller reset completion with neutral recovery and normal sign-in.
  - Mode-aware generated reset probe wiring for LiveView and controller Core installs.
affects: [274-04, generated-auth, password-reset]

commits: 5
plan_head_before: d5055a47641eebd193d0cb5d1a68b75fc3aaa094
plan_head_after: 21a898ffa6b6c41ec8ce84cc05636f30b7960aae

actuals:
  tokens: 11685.75
  tasks: 2
  commits: 4

tech-stack:
  added: []
  patterns:
    - Lock the user row before claiming a reset token so concurrent redemptions use one lock order.
    - Revoke generated Ecto sessions in the reset transaction and broadcast disconnects after commit.

key-files:
  created: []
  modified:
    - lib/sigra/auth.ex
    - lib/sigra/install/features/core.ex
    - priv/templates/sigra.install/core/auth.ex
    - priv/templates/sigra.install/core/reset_password_controller.ex
    - priv/templates/sigra.install/core/reset_password_html.ex
    - priv/templates/sigra.install/core/reset_password_live.ex
    - scripts/ci/generated-reset-password-probe.exs
    - scripts/ci/install-smoke.sh
    - test/sigra/auth/reset_completion_atomicity_test.exs
    - test/sigra/auth_test.exs
    - test/sigra/install/features/core_test.exs
    - test/sigra/install/generated_confirmation_ci_contract_test.exs
    - test/sigra/install/generator_reset_test.exs
    - test/sigra/install/generator_wiring_test.exs

key-decisions:
  - Lock the current user before checking and consuming the exact signed reset row, including when two different reset links are outstanding.
  - Revoke generated Ecto sessions in the password transaction and broadcast LiveView disconnects only after commit.
  - Keep reset request routes and token-bearing routes separate while applying no-referrer headers and preserving anonymous-only access.
  - Require a normal sign-in after reset; do not create a replacement session from either completion page.

patterns-established:
  - A changeset failure rolls back the exact-token claim so the same signed link can be corrected and resubmitted.
  - Invalid, expired, or consumed reset links share a neutral recovery page with the existing request-new-reset destination.

requirements-completed: [AUTHUI-07]
coverage:
  - id: D1
    description: Signed reset redemption is single-use, correctable on validation failure, and revokes generated sessions only on success.
    requirement: AUTHUI-07
    verification:
      - kind: integration
        ref: test/sigra/auth/reset_completion_atomicity_test.exs#PostgreSQL reset completion contracts
        status: pass
      - kind: unit
        ref: test/sigra/auth_test.exs#reset_password/4
        status: pass
    human_judgment: false
  - id: D2
    description: Generated LiveView and controller reset pages preserve correction, show neutral recovery, and direct successful reset to ordinary sign-in.
    requirement: AUTHUI-07
    verification:
      - kind: unit
        ref: test/sigra/install/generator_reset_test.exs#reset completion contracts
        status: pass
      - kind: unit
        ref: test/sigra/install/features/core_test.exs#reset request and token routes keep their header pipeline in both modes
        status: pass
      - kind: unit
        ref: test/sigra/install/generated_confirmation_ci_contract_test.exs#mode-aware generated reset probe
        status: pass
      - kind: other
        ref: bash -n scripts/ci/install-smoke.sh and EEx probe parsing for live/controller modes
        status: pass
    human_judgment: false

duration: 42min
completed: 2026-11-25
status: complete
---

# Phase 274 Plan 02: Confirmation, Reset Completion, and Invitations Summary

**Signed password resets now claim one exact token transactionally, revoke generated sessions on success, and return both generated UI modes to normal sign-in.**

## Performance

- **Duration:** 42 minutes
- **Started:** 2026-11-25T22:52:41Z
- **Completed:** 2026-11-25T23:34:46Z
- **Tasks:** 2
- **Files modified:** 15

## Accomplishments

- Made reset completion reject missing credentials, recheck the signed token inside the transaction, serialize same-user resets with a user-row lock, and claim the exact reset-token row before changing the password.
- Kept the token and account state intact after a password changeset error, allowing a corrected submission with the same link. Successful completion removes outstanding user tokens and generated Ecto sessions, then broadcasts disconnects after commit.
- Changed generated LiveView and controller completion to submit the signed token and redirect to ordinary sign-in with shared success feedback. Invalid, expired, and consumed links now lead to neutral recovery with the existing request-new-reset action.
- Split reset request routes from token routes, applied the no-referrer pipeline to credential-bearing routes in both Core modes, and wired the generated reset probe to the selected mode.

## Verification

- Task 1 RED evidence was accepted by `gsd_run check tdd-red-evidence`; its green auth and PostgreSQL contract run passed all 83 tests.
- Task 2 RED evidence was accepted by `gsd_run check tdd-red-evidence`; its green generated-template, Core-route, and CI-contract run passed all 59 tests.
- The generated auth wiring suite passed 42 tests. `mix format --check-formatted`, `git diff --check HEAD`, and `bash -n scripts/ci/install-smoke.sh` passed.
- Rendered reset probes parsed as Elixir for both `live` and `controller` Core modes.
- The full installed-host smoke is intentionally owned by Plan 274-04, which verifies routed and persisted-state behavior.

## Task Commits

1. **Task 1: Complete a signed reset through LiveView with an atomic claim** — `f9cb3b3a8` (test), `ee6120799` (fix).
2. **Task 2: Complete a controller reset with accurate feedback and wire the mode-aware probe** — `17968d0dc` (test), `21a898ffa` (fix).
3. **Follow-up: Preserve the signed reset form's native POST fallback** — `1e82058d1` (fix and generated-template contract).

## Files Created/Modified

- `lib/sigra/auth.ex` — revalidates and consumes the signed reset token in the password transaction; revokes generated Ecto sessions atomically.
- `priv/templates/sigra.install/core/auth.ex` — passes generated session and PubSub configuration and rejects empty lookup tokens.
- `priv/templates/sigra.install/core/reset_password_live.ex` — submits the original token and returns to sign-in without automatic login.
- `priv/templates/sigra.install/core/reset_password_controller.ex` and `reset_password_html.ex` — preserve correction state and render neutral recovery.
- `priv/templates/sigra.install/core/session_controller.ex` — preserves the former reset form action as a working signed-token fallback for browsers without the LiveView client.
- `lib/sigra/install/features/core.ex` — emits distinct request/token route scopes with the no-referrer pipeline.
- `scripts/ci/generated-reset-password-probe.exs` and `scripts/ci/install-smoke.sh` — select and render the matching LiveView or controller probe.
- `test/sigra/auth/reset_completion_atomicity_test.exs` and `test/sigra/auth_test.exs` — cover invalid credentials, rollback, single-use races, and session revocation.
- `test/sigra/install/features/core_test.exs`, `generator_reset_test.exs`, `generator_wiring_test.exs`, and `generated_confirmation_ci_contract_test.exs` — pin generated behavior and mode-aware route/probe wiring.

## Decisions Made

- Rechecked signature, age, purpose, and exact token row inside the transaction after locking the current user. This keeps same-user lock ordering stable and makes token consumption atomic with the password update.
- Used the existing Ecto session-store operations in the reset transaction when the generated store shares the Repo; deferred disconnect broadcasts until the transaction returned successfully.
- Preserved the existing anonymous-only reset behavior while placing token routes behind the shared no-referrer header pipeline.

## Deviations from Plan

### Necessary contract coverage

- Added generated-template contract assertions and extended `generated-reset-password-probe.exs` to cover controller Core mode. The probe was part of the plan's `read_first` context but was omitted from the task's declared file list; without the controller branch, the selected no-live smoke path would not exercise reset completion. Both rendered probe variants were parsed, and the static route/template contracts passed. The actual installed-host run remains in Plan 274-04.

**Total deviations:** 1 necessary coverage extension. **Impact:** no product scope expansion; it makes the specified controller-mode probe runnable.

## Issues Encountered

- PostgreSQL reset tests initially held row locks through the outer SQL Sandbox transaction during fixture cleanup. Running the reset calls on explicit unboxed connections made the tests exercise committed transaction behavior and allowed scoped cleanup.
- Raw EEx templates cannot be passed directly to `mix format`; Elixir source/test files were formatted, and generated probe variants were validated after EEx rendering.

## Post-plan Compatibility Correction

- The frozen route-helper ratchet found that moving LiveView reset completion to the signed-token event removed `/users/log_in?_action=password_reset`. That action was also the form's native POST fallback, so the route was restored with a controller handler that uses the same signed-token reset API and still requires ordinary sign-in.
- The LiveView form now submits its signed token in the fallback request and removes it before calling the reset API from the LiveView event. The correction and regression contract are committed in `1e82058d138e560a5a233be4679ca835b781b979`.
- Formatting and `git diff --check` passed. The reset generator, passkeys-off generator, and installer promotion checks passed 28 tests. The frozen-surface suite confirmed the route-helper category passes; its two remaining failures are unrelated existing admin CSS removals and the missing historical Phase 262 rename table.

## User Setup Required

None - no external service configuration required.

## Next Phase Readiness

Plan 274-04 can now verify the installed-host controller and LiveView reset journeys, persisted token/session state, and normal sign-in. No user action is needed for this plan.

---
*Phase: 274-confirmation-reset-completion-and-invitations*
*Completed: 2026-11-25*

## Self-Check: PASSED

The summary exists and all four task commits are ancestors of the current plan head.
