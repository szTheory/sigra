---
phase: 275-signed-in-security-and-browser-evidence
plan: "01"
subsystem: auth
tags: [phoenix-liveview, email-change, password-change, sessions, playwright]

requires:
  - phase: 272-generated-auth-inventory-and-sign-in
    provides: Generated auth routes, session APIs, and browser scenario ownership.
provides:
  - Signed-in email change with delivered confirmation and owner-bound redemption.
  - Settings mutations guarded by active session and impersonation state.
  - Current-password change proof with current-session preservation and other-session revocation.
affects: [phase-275, generated-auth, signed-in-security]

actuals:
  tokens: 10036
  tasks: 2
  commits: 2
  plan_head_before: 245b0c14f8a6f9588de0924e9992a0a048dc170e
  plan_head_after: e0069e315bef176d1f829a4cfc988c2f519149c8

tech-stack:
  added: []
  patterns:
    - Store-backed session revalidation before sensitive LiveView events.
    - Sanitized browser receipts from disposable generated Phoenix hosts.

key-files:
  created: []
  modified:
    - lib/sigra/install/features/core.ex
    - priv/templates/sigra.install/core/auth.ex
    - priv/templates/sigra.install/core/session_live.ex
    - priv/templates/sigra.install/core/settings_live.ex
    - scripts/ci/generated-public-auth-results.py
    - scripts/ci/generated-public-auth-smoke.sh
    - test/example/priv/playwright/tests/generated-public-auth.spec.ts
    - test/sigra/install/generated_confirmation_ci_contract_test.exs

key-decisions:
  - "Recheck the signed-in session against the session store for each sensitive settings event."
  - "Bind email confirmation to the currently authenticated user and reject impersonated mutations."
  - "Keep browser proof in the fresh-host runner and retain only sanitized scenario receipts."

patterns-established:
  - "Hash the session cookie token once, keep the hash in LiveView assigns, and use it to preserve the current session during credential rotation."
  - "Select current and non-current session rows by rendered identity rather than fixture-specific counts."

requirements-completed: [AUTHUI-08, PROOF-04]
coverage:
  - id: signed-in-email-change
    description: "Signed-in users can request, receive, and redeem an email change confirmation through a generated LiveView host."
    requirement: AUTHUI-08
    verification:
      - kind: integration
        ref: "mix test test/sigra/install/generated_confirmation_ci_contract_test.exs (9 tests)"
        status: pass
      - kind: automated_ui
        ref: "generated-public-auth-smoke.sh --core live --passkeys off --journey settings-email (1 scenario)"
        status: pass
    human_judgment: false
  - id: current-password-and-session-boundaries
    description: "Current-password proof, stale-session denial, and post-change sign-in are verified in a generated LiveView host."
    requirement: PROOF-04
    verification:
      - kind: unit
        ref: "mix test test/sigra/install/generated_confirmation_ci_contract_test.exs (9 tests)"
        status: pass
      - kind: automated_ui
        ref: "generated-public-auth-smoke.sh --core live --passkeys off --journey settings-password (1 scenario)"
        status: pass
    human_judgment: false

duration: 170min
completed: 2026-11-26
status: complete
---

# Phase 275 Plan 01: Signed-In Security and Browser Evidence Summary

**Generated account settings now deliver email changes, bind confirmation to the signed-in owner, and verify password rotation against active sessions.**

## Performance

- **Duration:** 2h 50m
- **Started:** 2026-11-27T01:22:53Z
- **Completed:** 2026-11-27T04:13:09Z
- **Tasks:** 2/2
- **Files modified:** 8

## Accomplishments

- Added a signed-in email change journey that uses the host mailer, confirms the email through a signed link, and checks that the persisted address changes only after confirmation.
- Added owner and impersonation checks for email confirmation and revalidated the current session before sensitive settings events.
- Added a generated-host password journey that rejects a wrong current password, denies an ended session without sending email, preserves the current session during password rotation, and verifies new-password sign-in and old-password rejection.

## Task Commits

1. **Task 1: Trace sign-in to account settings and pending email delivery** — `aacf8c33f` (`feat`)
2. **Task 2: Verify current-password change and identity-change restrictions** — `e0069e315` (`fix`)

## Files Created/Modified

- `lib/sigra/install/features/core.ex` — authenticated session-management LiveView route.
- `priv/templates/sigra.install/core/auth.ex` — session lookup, owner-bound email confirmation, impersonation guard, and password-change adapter.
- `priv/templates/sigra.install/core/session_live.ex` — forwards success flash through the shared auth page.
- `priv/templates/sigra.install/core/settings_live.ex` — email confirmation, active-session checks, and current-password change behavior.
- `scripts/ci/generated-public-auth-smoke.sh` and `scripts/ci/generated-public-auth-results.py` — focused password scenario selection and sanitized result validation.
- `test/example/priv/playwright/tests/generated-public-auth.spec.ts` — signed-in email and password/session browser journeys.
- `test/sigra/install/generated_confirmation_ci_contract_test.exs` — generated-template and browser-runner contract assertions.

## Decisions Made

- Sensitive account events verify the session hash against Sigra’s session store when the event runs, so a LiveView socket cannot rely on an earlier mount after its session has ended.
- Email confirmation checks the token owner against the signed-in user before applying the change.
- Password settings pass atom-keyed password fields and the two-argument changeset callback expected by the existing Sigra account API.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] Fixed settings navigation and authenticated session-route readiness**
- **Found during:** Task 1
- **Issue:** LiveView `navigate` links crossed session boundaries, and the session-management route did not install its authenticated on-mount callback.
- **Fix:** Use regular links for those transitions and add an authenticated `:sigra_session_management` live session.
- **Files modified:** `lib/sigra/install/features/core.ex`, `priv/templates/sigra.install/core/settings_live.ex`
- **Verification:** The `settings-email` browser journey reached settings and sessions in the generated host.
- **Committed in:** `aacf8c33f`

**2. [Rule 3 - Blocking issue] Corrected a stale generated-template contract assertion**
- **Found during:** Task 1
- **Issue:** A baseline assertion expected `Map.get(_params, ...)` while the generated template used `Map.get(params, ...)`, blocking the focused contract check.
- **Fix:** Updated the assertion to match the existing generated source.
- **Files modified:** `test/sigra/install/generated_confirmation_ci_contract_test.exs`
- **Verification:** The focused ExUnit contract suite passed.
- **Committed in:** `aacf8c33f`

**3. [Rule 1 - Bug] Restored session-revocation feedback**
- **Found during:** Task 2
- **Issue:** Session revocation set an info flash, but `SessionLive` did not pass `@flash` to the shared auth page.
- **Fix:** Pass the LiveView flash into the auth page and assert the generated template contract.
- **Files modified:** `priv/templates/sigra.install/core/session_live.ex`, `test/sigra/install/generated_confirmation_ci_contract_test.exs`
- **Verification:** The generated-host journey observed the revocation status and the remaining current-session row.
- **Committed in:** `e0069e315`

**4. [Rule 1 - Bug] Aligned generated password changes with the account API**
- **Found during:** Task 2
- **Issue:** The adapter supplied a `/3` callback where the API invokes `/2`; after correcting the callback arity, string-keyed LiveView fields mixed with atom-keyed metadata and caused an Ecto cast error.
- **Fix:** Use the `/2` callback and normalize the known password fields to atom keys before calling the API.
- **Files modified:** `priv/templates/sigra.install/core/auth.ex`, `priv/templates/sigra.install/core/settings_live.ex`, `test/sigra/install/generated_confirmation_ci_contract_test.exs`
- **Verification:** The final generated-host password scenario passed and verified the new and old credentials.
- **Committed in:** `e0069e315`

**Total deviations:** 4 auto-fixed issues (3 Rule 1, 1 Rule 3).
**Impact on plan:** The fixes unblock and harden the planned signed-in flows; no new dependencies or architecture were introduced.

## Verification

- `git diff --check HEAD` — passed.
- `bash -n scripts/ci/generated-public-auth-smoke.sh` — passed.
- `mix format --check-formatted lib/sigra/install/features/core.ex test/sigra/install/generated_confirmation_ci_contract_test.exs` — passed.
- `mix test test/sigra/install/generated_confirmation_ci_contract_test.exs` — 9 tests passed.
- Playwright discovery for `@settings-password` — exactly 1 test found.
- Generated-host `settings-email` journey — 1 scenario passed.
- Generated-host `settings-password` journey — 1 scenario passed, 0 failed or skipped; the normal runner cleanup removed its host, database, and raw browser artifacts.

## Known Stubs

None found in the plan’s changed files.

## Deferred Issues

- GSD reports that `.planning/config.json` contains the unrecognized `sigra_defaults` key, which it ignores. This predates Plan 275-01; the user-authored configuration was left unchanged and the cleanup is deferred for owner review.
- The optional deviation append to `.planning/WINDOWS.md` was blocked because its rendered table disagrees with its fenced JSON for row 12. The ledger was left untouched; repair and append are deferred.

## User Setup Required

None - no external service configuration required.

## Next Phase Readiness

Plan 275-01 is complete. Phase 275 remains in progress for its remaining plans; no blocker was found in this plan.

---
*Phase: 275-signed-in-security-and-browser-evidence*
*Completed: 2026-11-26*

## Self-Check: PASSED

- Summary file exists at the required phase path.
- Task commits `aacf8c33f` and `e0069e315` are ancestors of HEAD.
- The pre-existing `sigra_defaults` warning is recorded in the phase deferred-items log.
- The pre-existing `.planning/WINDOWS.md` row 12 inconsistency prevented optional deviation appends; it remains unmodified.
