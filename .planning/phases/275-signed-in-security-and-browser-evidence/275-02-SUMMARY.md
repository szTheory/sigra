---
phase: 275-signed-in-security-and-browser-evidence
plan: "02"
subsystem: auth
tags: [phoenix, liveview, email-reauthentication, playwright]

# Dependency graph
requires:
  - phase: 275-signed-in-security-and-browser-evidence
    provides: "Generated account settings, password changes, and owned generated-host auth test harness from plan 275-01"
provides:
  - "Single-use account- and browser-session-bound email step-up with MFA-preserving return to settings"
  - "Mutation-time first-password eligibility and recent-proof enforcement"
  - "Sanitized generated-host browser evidence for both passwordless security journeys"
affects: [generated-auth, account-settings, browser-evidence]

# Actuals (#2632)
actuals:
  tokens: 13945
  tasks: 2
  commits: 2
commits: 2
plan_head_before: e0069e315bef176d1f829a4cfc988c2f519149c8
plan_head_after: d827469efadc844df0a2b753192c1737058cd90e

# Tech tracking
tech-stack:
  added: []
  patterns:
    - "Explicit POST confirmation for account-bound, session-bound email step-up"
    - "Recheck owner, active session, account eligibility, and recent proof at password mutation"
    - "Sanitized evidence receipts for isolated generated-host browser journeys"

key-files:
  created: []
  modified:
    - priv/templates/sigra.install/core/auth.ex
    - priv/templates/sigra.install/core/settings_live.ex
    - priv/templates/sigra.install/core/sudo_controller.ex
    - priv/templates/sigra.install/core/sudo_html.ex
    - priv/templates/sigra.install/core/emails.ex
    - lib/sigra/install/features/core.ex
    - lib/sigra/workers/email_delivery.ex
    - guides/flows/account-lifecycle.md
    - scripts/ci/generated-public-auth-results.py
    - scripts/ci/generated-public-auth-smoke.sh
    - test/example/priv/playwright/tests/generated-public-auth.spec.ts
    - test/sigra/install/generated_confirmation_ci_contract_test.exs

key-decisions:
  - "Use a short-lived, single-use email link bound to the current account and browser session, followed by deliberate POST confirmation."
  - "Keep existing password sudo and MFA requirements intact; recheck first-password eligibility and proof at the write boundary."
  - "Retain only sanitized passing browser receipts and keep generated-host proof distinct from hosted CI evidence."

patterns-established:
  - "A privileged mutation verifies the active session and current account state at the point of change."
  - "Mailbox helpers snapshot existing credentials so a newly requested link is selected even when timestamps tie."

requirements-completed: [AUTHUI-08, PROOF-04]

coverage:
  - id: D1
    description: "Passwordless users complete account-bound email step-up and return to settings while MFA continues to gate access."
    requirement: AUTHUI-08
    verification:
      - kind: unit
        ref: "test/sigra/install/generated_confirmation_ci_contract_test.exs"
        status: pass
      - kind: automated_ui
        ref: "scripts/ci/generated-public-auth-smoke.sh --core live --passkeys off --journey passwordless-step-up tests/generated-public-auth.spec.ts"
        status: pass
    human_judgment: false
  - id: D2
    description: "Eligible passwordless users set a first password only after fresh proof, and can then sign in with it."
    requirement: AUTHUI-08
    verification:
      - kind: unit
        ref: "test/sigra/install/generated_confirmation_ci_contract_test.exs"
        status: pass
      - kind: automated_ui
        ref: "scripts/ci/generated-public-auth-smoke.sh --core live --passkeys off --journey first-password tests/generated-public-auth.spec.ts"
        status: pass
    human_judgment: false

# Metrics
duration: 56min
completed: 2026-11-27
status: complete
---

# Phase 275 Plan 02: Signed-In Security and Browser Evidence Summary

**Passwordless users now have account- and session-bound email step-up, and first-password changes revalidate fresh proof at the mutation boundary.**

## Performance

- **Duration:** 56 minutes
- **Started:** 2026-11-27T04:32:47Z
- **Completed:** 2026-11-27T05:28:42Z
- **Tasks:** 2
- **Files modified:** 12

## Accomplishments

- Added expiring single-use email step-up with explicit confirmation, account/session binding, safe local return, and existing MFA preservation.
- Enforced first-password eligibility and recent proof at the password write boundary; confirmed the resulting credential works through ordinary sign-in.
- Passed the focused generated-auth contract tests and both isolated generated-host browser journeys; kept sanitized receipts for each run.

## Task Commits

1. **Task 1: Verify account-bound email step-up in the generated host** - `411059ea7` (`feat`)
2. **Task 2: Verify eligibility and mutation-time freshness for the first password** - `d827469ef` (`feat`)

Plan metadata was recorded in the final GSD documentation commit after summary creation.

## Files Created/Modified

- `priv/templates/sigra.install/core/auth.ex` - Session-bound proof issuance, validation, and mutation checks.
- `priv/templates/sigra.install/core/settings_live.ex` - Step-up and first-password settings flow.
- `priv/templates/sigra.install/core/sudo_controller.ex`, `sudo_html.ex`, and `emails.ex` - Confirmation endpoint, rendered form, and delivery content.
- `lib/sigra/install/features/core.ex` and `lib/sigra/workers/email_delivery.ex` - Feature wiring and asynchronous email delivery.
- `guides/flows/account-lifecycle.md` - Documents the account security flow.
- `scripts/ci/generated-public-auth-results.py` and `generated-public-auth-smoke.sh` - Collect sanitized receipts and run scoped generated-host journeys.
- `test/example/priv/playwright/tests/generated-public-auth.spec.ts` - Covers the step-up and first-password browser journeys.
- `test/sigra/install/generated_confirmation_ci_contract_test.exs` - Locks down generated source and contract behavior.

## Decisions Made

- The link is short-lived, single-use, and bound to both the current user and browser session; GET does not perform the privileged confirmation.
- First-password eligibility and proof freshness are checked again when the password mutation is submitted, including for an already-open settings page.
- Browser artifacts retain only sanitized receipts; local generated-host results do not claim hosted CI coverage.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 2 - Missing critical functionality] Wired email step-up into asynchronous delivery.**
- **Found during:** Task 1
- **Issue:** The existing delivery worker had no handler or template for this proof email, so the planned flow could not deliver a link.
- **Fix:** Added the email template and worker handler using the existing delivery path.
- **Files modified:** `priv/templates/sigra.install/core/emails.ex`, `lib/sigra/workers/email_delivery.ex`
- **Verification:** Focused contract test and generated-host step-up journey passed.
- **Committed in:** `411059ea7`

**2. [Rule 3 - Blocking issue] Corrected guarded function heads and stale generated-source assertions.**
- **Found during:** Task 1
- **Issue:** Default arguments on guarded clauses failed the warnings-as-errors build, and existing assertions expected a hard-coded generated module alias and outdated session expression.
- **Fix:** Moved defaults to shared function heads and aligned assertions with the generated context/module and current-session implementation.
- **Files modified:** Generated auth source and `test/sigra/install/generated_confirmation_ci_contract_test.exs`
- **Verification:** `mix test test/sigra/install/generated_confirmation_ci_contract_test.exs` passed.
- **Committed in:** `411059ea7`

**3. [Rule 1 - Bug] Made mailbox selection robust to repeated links with tied timestamps.**
- **Found during:** Tasks 1 and 2
- **Issue:** Browser helpers could select an older, consumed magic or confirmation link when delivery timestamps tied.
- **Fix:** Snapshot prior mailbox URLs and wait for a newly issued credential before continuing.
- **Files modified:** `test/example/priv/playwright/tests/generated-public-auth.spec.ts`
- **Verification:** Both scoped Playwright journeys passed against fresh generated hosts.
- **Committed in:** `411059ea7`, `d827469ef`

**4. [Rule 1 - Bug] Matched the generated password changeset callback arity.**
- **Found during:** Task 2
- **Issue:** The password-change boundary invokes a two-argument changeset callback, while the generated wrapper captured a three-argument function.
- **Fix:** Captured the supported two-argument callback and kept the submitted attributes atom-keyed.
- **Files modified:** `priv/templates/sigra.install/core/auth.ex`, `test/sigra/install/generated_confirmation_ci_contract_test.exs`
- **Verification:** Focused contract test and first-password browser journey passed.
- **Committed in:** `d827469ef`

**Total deviations:** 4 auto-fixed issues (1 Rule 2, 1 Rule 3, 2 Rule 1).  
**Impact on plan:** Each fix was required for correct delivery or validation; scope stayed within the approved account-security and browser-evidence work.

## Issues Encountered

The sandboxed browser process could not launch Chromium. The same scoped browser checks passed after running with the approved elevated process permission. The test runner stopped its generated host and removed raw artifacts; only the sanitized passing receipts were retained.

## User Setup Required

None - no external service configuration required.

## Next Phase Readiness

Both passwordless security journeys and focused generated-source contracts are covered. Continue with plan 275-03; hosted CI evidence remains for the later CI plan.

---
*Phase: 275-signed-in-security-and-browser-evidence*
*Completed: 2026-11-27*

## Self-Check: PASSED

- Summary file exists at the required phase path.
- Both task commits (`411059ea7`, `d827469ef`) are ancestors of the current HEAD.
- The targeted stub scan found only intentional parser/script defaults and an existing deterministic timestamp fallback; no unfinished deliverable stubs were found.
