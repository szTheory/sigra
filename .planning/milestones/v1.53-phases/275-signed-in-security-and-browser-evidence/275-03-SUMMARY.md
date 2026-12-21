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
  - "Keep the original contrast incident recorded, and clear the plan stop only after the exact restored state passes measured contrast and axe checks across supported theme resolutions."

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
        ref: "generated-public-auth-smoke.sh --journey settings-deletion; earlier fresh-host run and confirmed rerun passed with no axe gate reasons"
        status: pass
      - kind: automated_ui
        ref: "generated-public-auth-smoke.sh --journey settings-deletion; ../../quick/261127-ktz-fix-the-serious-color-contrast-violation/evidence/settings-deletion-theme-matrix-pass.json and settings-deletion-theme-matrix-exit.json; immediate restored-state check plus Light, Dark, System-Light, and System-Dark checks"
        status: pass
    human_judgment: false

duration: 10h 41m
completed: 2026-11-27
status: complete
plan_head_before: f6161af29dca55b616c1f77fc6984c3d66545aca
plan_head_after: dea95f7f7b66ff4e5e96313252142587f442d551
---

# Phase 275 Plan 03: Session revocation and deletion scheduling Summary

**Owner-scoped session revocation and deletion recovery are implemented. The current restored-settings state now passes measured contrast and axe checks across supported theme resolutions.**

## Accomplishments

- Added generated-host proof that revokes only the selected session while the owner and unrelated account retain access.
- Rechecked account ownership, initiating session and fresh same-session proof when confirming deletion.
- Exercised scheduling, sign-out, magic-link reactivation and cancellation through the grace period.
- Allowed magic-link recovery before a scheduled deletion deadline while continuing to reject finalized accounts and password-reset recovery.
- Added a bounded axe contrast diagnostic and synthetic regression. The diagnostic reports only a structural target, validated foreground/background colors, and numeric ratio when the restored-settings check sees the expected serious contrast violation.
- Added a browser-native contrast assertion for the restored `role=status` message and retained the final axe scan at the immediate post-cancellation state, explicit Light and Dark, and System resolved to Light and Dark. The assertion accepts modern computed CSS colors and checks a minimum 4.5:1 ratio.

## Task Commits

1. **Task 1: Owner-scoped session revocation** — `3974ab53d`, `6afccd6e6`
2. **Task 2: Deletion confirmation and recovery** — `8f5b58b59`, `23b584db1`, `dea95f7f7`

## Verification

- Focused generated-auth contract and template-render checks passed, including the emitted template, example and golden recovery-helper parity checks.
- Playwright discovery found the planned session and deletion scenarios once each.
- The session-revocation generated-host browser smoke passed.
- The original deletion journey reached scheduling, sign-out, magic-link reactivation and cancellation, then reported one serious contrast violation at a sanitized target. Its exact cause remains unknown. The same current state later passed two fresh-host runs, and the new immediate-plus-theme-matrix run passed the contrast assertion and axe scan for all four explicit theme resolutions. See the sanitized [theme-matrix receipt](../../quick/261127-ktz-fix-the-serious-color-contrast-violation/evidence/settings-deletion-theme-matrix-pass.json) and [direct exit record](../../quick/261127-ktz-fix-the-serious-color-contrast-violation/evidence/settings-deletion-theme-matrix-exit.json).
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

## Historical Diagnostic Note

- The original one-off serious contrast report is retained as a historical incident, but its cause could not be recovered from the sanitized result. The current generated restored-settings state is deterministically covered by the role-specific 4.5:1 assertion and full axe scans in the default state, Light, Dark, System-Light, and System-Dark. No production CSS correction was selected because no current below-threshold color pair was measured. Safe diagnostics remain available if the incident recurs.

## Next Phase Readiness

**Ready.** The original event remains unexplained, but the reported post-cancellation state is now deterministically checked at the point of restoration and in all supported theme resolutions. The measured role-specific contrast assertion and full axe scans pass; plans 275-04/05 may proceed.

## Self-Check: PASSED

- Session-revocation acceptance passed.
- Deletion and recovery behavior passed on three later fresh hosts, with the latest direct exit-zero run covering immediate, Light, Dark, System-Light and System-Dark restored states and no axe gate reasons.
- The restored message's measured foreground/background behavior is asserted at the 4.5:1 minimum; a CSS Color 4 `oklch()` synthetic case validates the measurement path.
- The original incident's cause remains unknown, but the current state is deterministically ruled out across supported theme resolutions; the safety stop is cleared.

---
*Phase: 275-signed-in-security-and-browser-evidence*
*Completed: 2026-11-27*
