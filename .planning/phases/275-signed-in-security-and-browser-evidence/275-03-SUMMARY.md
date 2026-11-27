---
phase: 275-signed-in-security-and-browser-evidence
plan: "03"
subsystem: auth
tags: [phoenix, liveview, account-security, sessions, deletion, playwright]

requires:
  - phase: 275-02
    provides: account-bound passwordless reauthentication and fresh-proof guards
provides:
  - owner-scoped session revocation with generated-host browser proof
  - mutation-time proof checks for account deletion
  - passwordless recovery for accounts inside the deletion grace period
affects: [275-04, 275-05, generated-auth]

actuals:
  tasks: 1
  commits: 5

tech-stack:
  added: []
  patterns:
    - "Recheck owner, session and fresh proof at the destructive mutation boundary."
    - "Permit grace-period magic-link recovery while keeping finalized accounts and password-reset recovery ineligible."

key-files:
  created: []
  modified:
    - priv/templates/sigra.install/core/session_live.ex
    - priv/templates/sigra.install/core/settings_live.ex
    - priv/templates/sigra.install/core/auth.ex
    - test/example/lib/example/accounts.ex
    - test/fixtures/install_golden/tree/lib/sigra_install_golden_tmp/accounts.ex
    - test/example/priv/playwright/tests/generated-public-auth.spec.ts
    - test/sigra/install/generated_confirmation_ci_contract_test.exs
    - scripts/ci/generated-public-auth-smoke.sh
    - scripts/ci/generated-public-auth-results.py

key-decisions:
  - "Keep scheduled accounts eligible only for magic-link recovery before their deletion deadline; finalized accounts and password-reset recovery remain denied."
  - "Halt plan 275-03 because its required final axe check found a serious contrast violation and the task reached the executor's three-fix limit."

requirements-completed: []

coverage:
  - id: D1
    description: "Only the selected account session is revoked; the owner and unrelated session remain active."
    requirement: AUTHUI-08
    verification:
      - kind: automated_ui
        ref: "generated-public-auth-smoke.sh --journey settings-sessions"
        status: pass
    human_judgment: false
  - id: D2
    description: "Deletion requires fresh same-session proof, signs out, and permits grace-period magic-link reactivation and cancellation."
    requirement: AUTHUI-08
    verification:
      - kind: automated_ui
        ref: "generated-public-auth-smoke.sh --journey settings-deletion"
        status: fail
    human_judgment: false

duration: 10h 41m
completed: 2026-11-27
status: halted
plan_head_before: f6161af29dca55b616c1f77fc6984c3d66545aca
plan_head_after: dea95f7f7b66ff4e5e96313252142587f442d551
---

# Phase 275 Plan 03: Session revocation and deletion scheduling Summary

**Owner-scoped session revocation and deletion recovery work are implemented, but the plan is halted by a serious contrast failure in its final browser check.**

## Accomplishments

- Added generated-host proof that revokes only the selected session while the owner and unrelated account retain access.
- Rechecked account ownership, initiating session and fresh same-session proof when confirming deletion.
- Exercised scheduling, sign-out, magic-link reactivation and cancellation through the grace period.
- Allowed magic-link recovery before a scheduled deletion deadline while continuing to reject finalized accounts and password-reset recovery.

## Task Commits

1. **Task 1: Owner-scoped session revocation** — `3974ab53d`, `6afccd6e6`
2. **Task 2: Deletion confirmation and recovery** — `8f5b58b59`, `23b584db1`, `dea95f7f7`

## Verification

- Focused generated-auth contract and template-render checks passed, including the emitted template, example and golden recovery-helper parity checks.
- Playwright discovery found the planned session and deletion scenarios once each.
- The session-revocation generated-host browser smoke passed.
- The deletion journey reached scheduling, sign-out, magic-link reactivation and cancellation. Its final targeted axe check failed with one **serious `color-contrast` violation** at the sanitized target `.[credential]` in the restored-account settings state. The retained sanitized receipt does not identify the source element or its foreground/background colors.
- The full golden install diff still reports a large pre-existing `accounts.ex` divergence; the narrow recovery-helper parity checks passed and the baseline was not reblessed.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] Passwordless recovery was unavailable during the deletion grace period**
- **Found during:** Task 2
- **Issue:** The generated sign-in path rejected accounts scheduled for deletion, preventing the documented grace-period recovery journey.
- **Fix:** Allow magic-link delivery and redemption only while the deletion deadline is in the future; retain denial for finalized accounts and password-reset flows.
- **Files modified:** `priv/templates/sigra.install/core/auth.ex`, `test/example/lib/example/accounts.ex`, `test/fixtures/install_golden/tree/lib/sigra_install_golden_tmp/accounts.ex`
- **Verification:** Focused contract/render checks passed; generated-host journey reached reactivation and cancellation.
- **Committed in:** `dea95f7f7`

## Deferred Issues

- The final axe check fails on a serious color-contrast issue at the sanitized target `.[credential]`. The exact DOM element and colors are unavailable from the retained receipt. The executor reached the three-fix limit for Task 2, so no styling change, gate weakening, or extra browser run was made. This finding remains unresolved; it is not counted as passing evidence.
- Plan 275-04 depends on this plan and remains blocked while this summary has `status: halted`.

## Next Phase Readiness

**Blocked.** A separate, scoped contrast-diagnosis/remediation task must identify the rendered element, fix its contrast in the generated output, and pass the targeted deletion smoke. Then this summary can be reconciled as complete and plan 275-04 can run.

## Self-Check: FAILED

- Session-revocation acceptance passed.
- Deletion and recovery behavior completed, but the plan's required post-interaction axe gate failed with one serious contrast violation.
- Plan 275-03 is intentionally `halted`; no requirement or missing evidence is marked complete.

---
*Phase: 275-signed-in-security-and-browser-evidence*
*Halted: 2026-11-27*
