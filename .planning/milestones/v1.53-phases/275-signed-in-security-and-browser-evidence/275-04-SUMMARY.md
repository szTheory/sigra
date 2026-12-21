---
phase: 275-signed-in-security-and-browser-evidence
plan: "04"
subsystem: auth
tags: [phoenix, liveview, mfa, backup-codes, passkeys, playwright]

requires:
  - phase: 275-03
    provides: deletion and session security paths exercised by the generated-host suite
provides:
  - generated-host proof for MFA enrollment, one-time backup-code recovery, controller MFA, and real passkey registration/removal
  - stable controller MFA fixture timing and persisted passwordless fixture checks
affects: [275-05, generated-auth, installer]

actuals:
  tokens: 4200
  tasks: 2
  commits: 0

tech-stack:
  added: []
  patterns:
    - "Use persisted generated-host fixture state and emitted authentication options in browser proofs."
    - "Wait for a later TOTP step before proving a fresh controller MFA challenge."

key-files:
  created: []
  modified:
    - priv/templates/sigra.install/core/mfa_settings_live.ex
    - priv/templates/sigra.install/core/session_controller.ex
    - priv/templates/sigra.install/core/auth.ex
    - priv/templates/sigra.install/passkeys/router_injection.ex
    - scripts/ci/generated-public-auth-smoke.sh
    - scripts/ci/generated-public-auth-results.py
    - test/example/priv/playwright/tests/generated-public-auth.spec.ts
    - test/sigra/install/generated_confirmation_ci_contract_test.exs

key-decisions:
  - "Keep MFA backup codes and authenticator material private to the generated-host run; publish only sanitized scenario receipts."
  - "Use persisted passkey registration and removal through the generated UI, not an options-only proxy."

patterns-established:
  - "Generated-host fixtures are reloaded from Repo before their eligible state is trusted."
  - "TOTP challenges wait past the enrollment step to avoid replaying the same code."

requirements-completed: [AUTHUI-08, PROOF-04]

coverage:
  - id: D1
    description: "Generated LiveView MFA enrollment recovers from a rejected code and accepts a one-time backup code."
    requirement: AUTHUI-08
    verification:
      - kind: automated_ui
        ref: "evidence/275-05/generated-public-auth-live-off-organizations-on-sigrapublicauthliveofforganizationsonnopdnu.json"
        status: pass
    human_judgment: false
  - id: D2
    description: "Generated passkeys-on settings perform real registration, recovery and removal; controller mode completes MFA."
    requirement: AUTHUI-08
    verification:
      - kind: automated_ui
        ref: "evidence/275-05/generated-public-auth-live-on-organizations-on-sigrapublicauthliveonorganizationsoncgj4dg.json"
        status: pass
      - kind: automated_ui
        ref: "evidence/275-05/generated-public-auth-controller-off-organizations-on-sigrapublicauthcontrollerofforganizationson0q9r2m.json"
        status: pass
    human_judgment: false

duration: "~45m"
completed: 2026-11-28
status: complete
---

# Phase 275 Plan 04: MFA and passkey evidence summary

**Fresh generated hosts prove backup-code recovery, controller MFA, and real passkey enrollment and removal.**

## Accomplishments

- Proved LiveView MFA enrollment, correction after a rejected code, and one-time backup-code recovery.
- Proved controller MFA and passkey registration, persistence, recovery, and removal against the generated host's emitted options.
- Fixed generated fixture checks to verify persisted account state and wait past the TOTP enrollment interval before controller challenge.
- Kept raw MFA secrets and browser output in disposable private directories; only sanitized receipts are retained in [the Phase 275 evidence directory](./evidence/275-05/).

## Verification

- Focused template-render, admin-router, and generated-auth contract checks passed.
- Sequential Playwright discovery matched the five planned composition counts: 20, 20, 11, 10, and 1.
- The final sequential generated-host matrix passed all five compositions. The first run had one intermittent scheduled-deletion route timeout; the isolated reactivation slice and the bounded full-matrix retry passed.
- The result parser's fixture contract passed.

## Task Commits

No commits were created. The shared worktree contains broad existing changes, so this execution preserved them without staging or committing.

## Deviations and Issues

- The no-Organizations boundary discovered during adjacent Plan 05 work exposed a missing generated audit column for authentication writes. Plan 05's local proof covers the migration correction and runtime behavior; details are in [275-05-SUMMARY.md](./275-05-SUMMARY.md).

## Next Phase Readiness

Plan 04 is complete. Plan 05 has complete local evidence and remains halted only at the hosted PR/push CI gate; see [275-05-SUMMARY.md](./275-05-SUMMARY.md).
