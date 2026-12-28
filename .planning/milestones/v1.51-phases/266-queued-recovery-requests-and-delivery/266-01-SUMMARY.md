---
phase: "266"
plan: "01"
subsystem: auth
tags: [recovery, oban, ecto, plug-crypto, postgres, retry-safety]

requires: []
provides:
  - Lookup-free encrypted recovery request admission with bounded, account-independent results.
  - Transactional issuance, audit, and encrypted checkpointing with stable delivery retries.
  - Example host handler and adapter coverage for reset redemption, dispatch failure, and SSO guidance.
affects: [recovery-requests, auth, phase-267]

actuals:
  tokens: 13809
  tasks: 2
  commits: 3
plan_head_before: 4eef99424e8fe1ca37f281a346633f98da7c8b20
plan_head_after: 7b97721ae41350f699c2acd3bc73d56703ccccd5
commits: 3

tech-stack:
  added: []
  patterns:
    - "Host-owned durable dispatch with encrypted, host-bound request envelopes."
    - "Serialize worker issuance and encrypted outcome checkpoint in one Repo transaction."
    - "Redeliver from the checkpointed descriptor and suppress stale or consumed tokens."

key-files:
  created:
    - lib/sigra/recovery.ex
    - lib/sigra/workers/recovery_request.ex
    - test/sigra/recovery_test.exs
    - test/example/test/example/accounts/recovery_test.exs
  modified:
    - lib/sigra/auth.ex
    - test/example/lib/example/accounts.ex

key-decisions:
  - "Keep Oban optional and allow a host-supplied durable dispatcher to implement the same callback contract."
  - "Use a finite envelope age that permits queue retries, then revalidate mailbox, token freshness, and current enterprise policy before delivery."
  - "Keep existing synchronous Auth APIs and return shapes while sharing issuance builders with the durable worker."

patterns-established:
  - "Do account lookup and token preparation only inside the dispatcher's transaction-local callback."
  - "Checkpoint encrypted delivery data before commit; retries reuse it instead of issuing a second token."

requirements-completed: []
coverage:
  - id: D1
    description: "A persisted Example reset request produces a redeemable signed reset link after worker execution."
    verification:
      - kind: integration
        ref: "MIX_ENV=test mix test --include example_app test/example/accounts/recovery_test.exs — persisted reset request test"
        status: pass
    human_judgment: false
  - id: D2
    description: "Recovery admission encrypts the address and follows the same dispatcher path for known and unknown addresses without account lookup."
    verification:
      - kind: unit
        ref: "MIX_ENV=test mix test test/sigra/recovery_test.exs — known/unknown address and pre-checkpoint invalid-envelope tests"
        status: pass
    human_judgment: false
  - id: D3
    description: "Checkpoint failures roll back token and audit writes; delivery retries reuse the original token and do not recreate redeemed tokens."
    verification:
      - kind: integration
        ref: "MIX_ENV=test mix test --include example_app test/example/accounts/recovery_test.exs — rollback and retry tests"
        status: pass
    human_judgment: false
  - id: D4
    description: "A host database adapter works without a running Oban process, and SSO-only policy retains enterprise reset guidance."
    verification:
      - kind: integration
        ref: "MIX_ENV=test mix test --include example_app test/example/accounts/recovery_test.exs — adapter and SSO guidance tests"
        status: pass
    human_judgment: false

duration: 21min
completed: 2026-11-20
status: complete
---

# Phase 266 Plan 01: Durable Recovery Requests Summary

**Encrypted queue admission and transactional worker checkpoints now deliver redeemable reset links with stable retries while preserving account-independent responses.**

## Performance

- **Duration:** 21 minutes
- **Started:** 2026-11-20T10:22:29-05:00
- **Completed:** 2026-11-20T10:43:37-05:00
- **Tasks:** 2
- **Files modified:** 6

## Accomplishments

- Added bounded, lookup-free recovery admission that encrypts the normalized address and stores no destination or bearer token in the initial job arguments.
- Added durable worker processing that checkpoints token issuance, audit, and encrypted delivery data atomically; retries reuse the checkpoint and suppress stale, expired, or consumed links.
- Proved the default Oban path and an independent host database dispatcher, including rollback, dispatch failures, unknown accounts, mailbox changes, and enterprise SSO guidance.
- Preserved synchronous `Sigra.Auth` contracts and verified the reset token can be redeemed through the normal Example API.

## Task Commits

1. **Task 1: Deliver and redeem a reset link from a durable request** - `be6b636f2` (`feat`)
2. **Task 2: Prove retry, limiter, and dispatch failure behavior** - `1e8532908` (`test`, TDD RED), `7b97721ae` (`feat`)

## Files Created/Modified

- `lib/sigra/recovery.ex` - encrypted request envelope, durable dispatch contract, and worker processing boundary.
- `lib/sigra/workers/recovery_request.ex` - optional Oban adapter and transactional checkpoint handling.
- `lib/sigra/auth.ex` - shared issuance builder and transaction-local preparation while retaining synchronous API behavior.
- `test/example/lib/example/accounts.ex` - Example queue configuration, recovery handler, freshness checks, and the preserved SSO guidance email path.
- `test/sigra/recovery_test.exs` - limiter, fixed dispatch error, encrypted envelope, expiry, and pre-lookup rejection contracts.
- `test/example/test/example/accounts/recovery_test.exs` - persisted reset redemption, adapter, rollback, retry, stale mailbox, unknown account, and SSO guidance tests.

## Decisions Made

- Oban remains optional; the host callback contract supports a durable adapter without loading Oban.
- A finite envelope age accommodates queue retries, while the worker revalidates current account state and policy before delivery.
- Delivery is at least once across provider-acceptance crashes; token issuance and audit are committed once per stable job identity.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] Corrected reset-token digest representation**
- **Found during:** Task 1 redemption test.
- **Issue:** The stored reset-token digest was based on raw random bytes, while the generated verification path hashes the URL-safe encoded token.
- **Fix:** Shared issuance now stores the digest representation consumed by the existing reset-token verifier.
- **Files modified:** `lib/sigra/auth.ex`.
- **Verification:** The persisted-worker test extracts the email link and successfully redeems it through `Accounts.get_user_by_reset_password_token/1`.
- **Committed in:** `be6b636f2`.

**2. [Rule 1 - Bug] Preserved SSO reset guidance in the worker path**
- **Found during:** Task 2 contract review.
- **Issue:** The first worker implementation treated policy-denied resets as silent no-mail, dropping the established organization sign-in guidance.
- **Fix:** The internal preparation result carries policy denial to the Example handler, which checkpoints the existing guidance email and revalidates the mailbox and current policy before sending.
- **Files modified:** `lib/sigra/auth.ex`, `test/example/lib/example/accounts.ex`, and the recovery integration test.
- **Verification:** The focused integration test confirms the existing organization route and email subject are delivered without issuing a reset token.
- **Committed in:** `7b97721ae`.

**Total deviations:** 2 auto-fixed issues. Both fixes close behavior explicitly required by the plan; no new dependency or endpoint was introduced.

## Issues Encountered

- The first cheap Example compile found an Elixir variable-scope error in the policy guidance builder. Replaced the conditional binding with a map-pattern match; both warning-as-error compiles then passed.
- The root auth test file emits an existing unused-default-argument warning, outside the modified files; it does not fail the focused suite.

## Verification

- `git diff --check HEAD` — passed.
- `MIX_ENV=test mix format --check-formatted lib/sigra/auth.ex lib/sigra/recovery.ex lib/sigra/workers/recovery_request.ex test/sigra/recovery_test.exs test/example/lib/example/accounts.ex test/example/test/example/accounts/recovery_test.exs` — passed.
- `MIX_ENV=test mix compile --warnings-as-errors` in the source checkout — passed.
- `MIX_ENV=test mix compile --warnings-as-errors` in `test/example` — passed.
- `MIX_ENV=test mix test test/sigra/recovery_test.exs test/sigra/auth_test.exs test/sigra/auth_plain_map_regression_test.exs` — 87 passed, 0 failed.
- `MIX_ENV=test mix test --include example_app test/example/accounts/recovery_test.exs` in `test/example` — 7 passed, 0 failed.

## User Setup Required

None. The Example host uses the existing test Postgres/Oban schema; no package or external service was added.

## Next Phase Readiness

Plan 01 is complete. The next phase can move public reset and magic-link routes onto the durable request path. Provider delivery remains at least once if a provider accepts an email and the worker crashes before recording success.

## Self-Check: PASSED

- Summary artifact exists at the requested planning path.
- Task commits `be6b636f2`, `1e8532908`, and `7b97721ae` are ancestors of the source checkout HEAD.

---
*Phase: 266*
*Completed: 2026-11-20*
