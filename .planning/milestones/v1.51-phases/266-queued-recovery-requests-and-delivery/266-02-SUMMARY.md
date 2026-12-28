---
phase: "266"
plan: "02"
subsystem: auth
tags: [recovery, magic-link, MFA, Phoenix, Ecto, Oban]

requires:
  - phase: "266-01"
    provides: Encrypted durable recovery admission and transactional delivery checkpointing.
provides:
  - Queue-only generated and Example public recovery endpoints with generic responses.
  - Atomic, policy-aware, single-use magic-link redemption with MFA handoff.
  - Generated host dispatcher setup guidance and rendered-template contracts.
affects: [recovery, authentication, magic-link, MFA, generated-hosts]

actuals:
  tokens: 17044.75
  tasks: 3
  commits: 4
plan_head_before: 7b97721ae41350f699c2acd3bc73d56703ccccd5
plan_head_after: e0e722bcd337bff9acc331290d9c54d2e53119ff
commits: 4

tech-stack:
  added: []
  patterns:
    - Public recovery handlers admit durable work before account lookup and never fall back to synchronous delivery.
    - Magic-link authorization, current-mailbox check, expiry check, and token consumption share one locked transaction.

key-files:
  created: []
  modified:
    - lib/sigra/auth.ex
    - lib/sigra/install/features/core.ex
    - lib/sigra/mfa.ex
    - lib/sigra/recovery.ex
    - priv/templates/sigra.install/core/auth.ex
    - priv/templates/sigra.install/core/session_controller.ex
    - priv/templates/sigra.install/core/reset_password_controller.ex
    - priv/templates/sigra.install/core/reset_password_live.ex
    - test/example/lib/example/accounts.ex
    - test/example/lib/example_web/controllers/session_controller.ex
    - test/example/lib/example_web/controllers/reset_password_controller.ex
    - test/example/lib/example_web/live/reset_password_live.ex
    - test/example/test/example/accounts/recovery_test.exs
    - test/example/test/example_web/controllers/session_controller_test.exs
    - test/example/test/example_web/enumeration_parity_test.exs
    - test/example/test/example_web/live/reset_password_live_test.exs
    - test/sigra/auth_test.exs
    - test/sigra/install/features/core_post_instructions_test.exs
    - test/sigra/install/generator_wiring_test.exs
    - test/sigra/recovery_test.exs

key-decisions:
  - Keep public recovery queue-only; unavailable dispatch returns a generic service error with no synchronous fallback.
  - Return the same acknowledgment for accepted, malformed, and rate-limited requests, including reset requests.
  - Keep authorization optional for existing low-level Auth callers; generated and Example hosts supply current mailbox and sign-in policy checks.
  - Reuse the existing MFA-pending session and challenge route after magic-link redemption.

patterns-established:
  - Public recovery response behavior is independent of whether an address belongs to an account.
  - A magic link is consumed only after its current mailbox, expiry, enablement, and host authorization are checked under the transaction lock.

requirements-completed: []
coverage:
  - id: D1
    description: Magic-link issuance and redemption enforce current mailbox and SSO policy, one-time consumption, and enrolled MFA.
    verification:
      - kind: integration
        ref: "MIX_ENV=test mix test --include example_app test/example/accounts/recovery_test.exs test/example_web/controllers/session_controller_test.exs"
        status: pass
      - kind: unit
        ref: "MIX_ENV=test mix test test/sigra/auth_test.exs test/sigra/recovery_test.exs"
        status: pass
    human_judgment: false
  - id: D2
    description: Generated session and both reset handlers use queue-only ingress and render with supported installer feature combinations.
    verification:
      - kind: integration
        ref: "MIX_ENV=test mix test test/sigra/install/generator_wiring_test.exs test/sigra/install/features/core_post_instructions_test.exs test/sigra/install/features/core_test.exs"
        status: pass
    human_judgment: false
  - id: D3
    description: Example reset and magic-link endpoints share generic acceptance and dispatch-failure behavior for known and unknown addresses.
    verification:
      - kind: integration
        ref: "MIX_ENV=test mix test --include example_app test/example/accounts/recovery_test.exs test/example_web/controllers/session_controller_test.exs test/example_web/live/reset_password_live_test.exs test/example_web/enumeration_parity_test.exs"
        status: pass
    human_judgment: false

duration: 48min
completed: 2026-11-20
status: complete
---

# Phase 266 Plan 02: Queued Recovery Requests Summary

**Generated and Example recovery routes now enqueue requests consistently, while magic links are redeemed once against the account's current mailbox and sign-in policy.**

## Performance

- **Duration:** 48 minutes
- **Started:** 2026-11-20T10:43:37-05:00
- **Completed:** 2026-11-20T11:31:30-05:00
- **Tasks:** 3
- **Files modified:** 20

## Accomplishments

- Made magic-link lookup, expiry, mailbox comparison, optional host authorization, token consumption, and confirmation atomic. Existing callers that omit the authorization hook remain compatible.
- Routed generated sign-in and reset requests through the configured durable dispatcher, added current SSO and magic-link enablement checks, and reused the existing MFA challenge flow.
- Matched Example reset controller, LiveView, and sign-in behavior to the generated host: accepted, malformed, and throttled requests share the acknowledgment; unavailable dispatch returns the same generic service error without synchronous fallback.
- Added installer instructions for the built-in `:sigra_recovery` dispatcher and the host-supplied durable dispatcher option.

## Task Commits

1. **Task 1 RED: magic-link policy regression tests** - `682694c5c` (`test`)
2. **Task 1 GREEN: policy-aware atomic redemption** - `89311f774` (`fix`)
3. **Task 2: generated durable recovery wiring** - `5246ff83e` (`feat`)
4. **Task 3: Example reset response parity** - `e0e722bcd` (`test`)

## TDD Execution

- **RED:** The target regressions for a changed SSO requirement and a changed mailbox were run before implementation. Both failed on the missing redemption checks in the normal ExUnit output; the parent reviewed the assertion failures as valid RED evidence.
- **GREEN:** Commit `89311f774` added the locked policy and mailbox checks and made the regressions pass in the focused Auth/recovery tests.
- **REFACTOR:** No separate refactor commit was needed.

## Files Modified

- `lib/sigra/auth.ex` - atomic policy-aware magic-link verification and issuance guard.
- `lib/sigra/recovery.ex` - distinguishes invalid requests from unavailable durable dispatch.
- `lib/sigra/mfa.ex` - optional user credential schema support for host MFA detection.
- `lib/sigra/install/features/core.ex` and `priv/templates/sigra.install/core/` - generated dispatcher configuration, worker callbacks, and queue-only routes.
- `test/example/lib/example/` and `test/example/test/example/` - Example recovery handlers and deterministic delivery, redemption, MFA, and response tests.
- `test/sigra/` - Auth, recovery, generator rendering, and installer instruction contracts.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 2 - Missing critical configuration] Passed the user credential schema into MFA enrollment checks**
- **Found during:** Task 1
- **Issue:** The new MFA handoff needed to identify enrolled users using the host's configured credential schema; the generic helper did not receive that schema.
- **Fix:** Added an optional schema argument while preserving existing `enabled?/2` callers, and wired the generated and Example host helpers to pass their credential schema.
- **Files modified:** `lib/sigra/mfa.ex`, generated and Example auth/session modules.
- **Verification:** Focused MFA, Auth, generator, and Example session tests passed.
- **Committed in:** `89311f774` and `5246ff83e`.

**2. [Rule 1 - Input classification] Kept invalid requests distinct from dispatcher failures**
- **Found during:** Task 3 contract review
- **Issue:** Missing or malformed addresses could otherwise be reported as a dispatcher outage instead of receiving the generic acknowledgment.
- **Fix:** Return an invalid-request result for malformed input and map it with accepted and rate-limited requests to the public acknowledgment.
- **Files modified:** `lib/sigra/recovery.ex`, Example and generated handlers, associated tests.
- **Verification:** Generator contract and 72 focused Example recovery/session/reset tests passed.
- **Committed in:** `89311f774`, `5246ff83e`, and `e0e722bcd`.

**Total deviations:** 2 correctness fixes. Both preserve the approved generic-response and MFA contracts without adding dependencies or endpoints.

## Issues Encountered

- A broad formatter preflight attempted to parse the EEx auth template as standalone Elixir and rejected its `<%= ... %>` module declaration. The formatter was rerun on ordinary Elixir files; generated template syntax and feature combinations were then verified by the generator wiring suite.
- No unresolved test failures or implementation blockers remain.

## Verification

- `git diff --check 7b97721ae..HEAD` — passed.
- `MIX_ENV=test mix format --check-formatted` on all changed ordinary Elixir source and test files — passed.
- `MIX_ENV=test mix test test/sigra/install/generator_wiring_test.exs test/sigra/install/features/core_post_instructions_test.exs test/sigra/install/features/core_test.exs` — 86 passed, 0 failed.
- `MIX_ENV=test mix test --include example_app test/example/accounts/recovery_test.exs test/example_web/controllers/session_controller_test.exs test/example_web/live/reset_password_live_test.exs test/example_web/enumeration_parity_test.exs` — 72 passed, 0 failed.
- Earlier focused root Auth/recovery and Example MFA/recovery tests passed; the plan's test outputs are recorded in the task history.
- No hosted CI was dispatched as part of this plan.

## User Setup Required

Generated hosts must use the existing Oban instance under `:sigra_recovery` or provide a host-supplied durable dispatcher before public recovery requests can be delivered. No new package is required.

## Next Phase Readiness

Plan 02 is complete. Plan 03 can reconcile existing reset probes and independently verify generated delivery while relying on the queue-only routes and policy-aware magic-link contract established here.

## Self-Check: PASSED

- Summary artifact exists at the requested planning path.
- Task commits `682694c5c`, `89311f774`, `5246ff83e`, and `e0e722bcd` are ancestors of source checkout `HEAD`.

---
*Phase: 266*
*Completed: 2026-11-20*
