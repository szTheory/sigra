---
phase: 265-close-authentication-enumeration-timing-gaps
plan: 01
subsystem: auth
tags: [authentication, lockout, account-enumeration, verification, ci]

requires:
  - phase: 264
    provides: completed accessibility and fixture-safety baseline before audit closure
provides:
  - Locked and unknown password sign-ins use the configured no-user verifier and return the same generic error
  - Deterministic coverage for locked records with differing stored hashes and lockout durations
  - Bounded documentation and exact-head local/hosted CI evidence
affects: [v1.51 milestone audit, recovery-request timing follow-up]

actuals:
  tokens: 4126
  tasks: 3
  commits: 4

tech-stack:
  added: []
  patterns: [configured dummy verification on the locked path, synchronous test-hasher callback evidence]

key-files:
  created:
    - .planning/phases/265-close-authentication-enumeration-timing-gaps/265-VALIDATION.md
    - .planning/phases/265-close-authentication-enumeration-timing-gaps/265-VERIFICATION.md
    - .planning/phases/265-close-authentication-enumeration-timing-gaps/265-DELIVERY.json
  modified:
    - lib/sigra/auth.ex
    - lib/sigra/lockout.ex
    - test/sigra/auth_test.exs
    - test/sigra/architecture_guides_contract_test.exs
    - test/sigra/brand/claims_docs_test.exs
    - guides/flows/login-and-logout.md
    - guides/introduction/code-walkthrough.md
    - test/fixtures/brand/public-surfaces.json

key-decisions:
  - "Use the configured hasher for one nil-hash verification before returning the locked-account denial; do not verify the stored hash."
  - "Treat callback selection as bounded evidence, not proof of equal wall-clock response time."
  - "Keep allowed reset and magic-link request timing pending because token persistence and delivery remain account-specific."

patterns-established:
  - "Security timing tests assert selected verifier callbacks and stored-hash non-use, never elapsed-time thresholds."
  - "Run diff, format, JSON, and focused contracts before the full local gate and hosted CI."

requirements-completed: []
coverage:
  - id: D1
    description: "Locked and unknown password sign-ins each invoke the configured dummy verifier once and return the same generic error, including across stored-hash and lockout-duration variants."
    verification:
      - kind: unit
        ref: "test/sigra/auth_test.exs"
        status: pass
      - kind: integration
        ref: "PR #384 CI run 44747019875 at 4eef99424e8fe1ca37f281a346633f98da7c8b20"
        status: pass
    human_judgment: false
  - id: D2
    description: "Public docs and the parity registry state only the proven response and dummy-work behavior; recovery timing remains expressly unproven."
    verification:
      - kind: unit
        ref: "test/sigra/brand/claims_docs_test.exs and test/sigra/architecture_guides_contract_test.exs"
        status: pass
    human_judgment: false
  - id: D3
    description: "The open PR head, local full gate, and required pull-request CI match one source SHA."
    verification:
      - kind: other
        ref: ".planning/phases/265-close-authentication-enumeration-timing-gaps/265-DELIVERY.json"
        status: pass
    human_judgment: false

duration: 45 min
completed: 2026-11-20
status: complete
---

# Phase 265 Plan 01 Summary

**Locked-account sign-in now performs the configured dummy password verification and retains a generic failure across lockout variants.**

## Performance

- **Duration:** 45 minutes from context creation through exact-head delivery and state reconciliation.
- **Started:** 2026-11-20T13:18:47Z
- **Completed:** 2026-11-20T14:03:47Z
- **Tasks:** 3
- **Source files modified:** 8

## Accomplishments

- Locked and unknown sign-ins both use the configured hasher's no-user path exactly once and return `{:error, :invalid_credentials}`. Locked stored hashes are never checked, including when records have different hashes and active lockout durations.
- The existing lockout audit remains intact. Public docs and the architecture/claims contracts describe the tested behavior without claiming exact timing equality.
- The repeat-attempt registry stays result-only. Configured reset and magic-link denial checks remain pre-lookup, while allowed recovery-request token persistence and delivery timing stay explicitly open.
- The same source SHA passed the full local gate and required PR #384 CI. The PR remains open and unmerged.

## Task Commits

1. **Task 1 and Task 2: Configured dummy verification, initial coverage, and bounded docs** — `85b867f` (fix)
2. **Task 1: Add stored-hash and lockout-duration variation coverage** — `4eef994` (test)
3. **Task 3: Record validation and exact delivery** — planning/evidence commit

## Decisions Made

- The locked-account branch uses the configured hasher with a nil hash before the existing audit call and generic denial.
- Test callback evidence proves which verification path ran; it does not prove exact response timing.
- Recovery-request timing remains pending until a reviewed delivery design removes account-specific synchronous work or the owner explicitly accepts the limitation.

## Deviations from Plan

The first full local run was restricted by the command sandbox: two existing Phase 235 tests could not invoke their network-denying `sandbox-exec` verifier. The same gate was rerun once with the authorized execution access needed for that nested offline sandbox and passed; no source change or check waiver was made. The completed run preserved the verifier's network denial.

## Issues Encountered

- The initial `MIX_ENV=test mix ci` run exited 2 only because `sandbox-exec` returned `Operation not permitted` in two existing offline-verifier tests. The diagnosed retry passed 3,558 main tests and 69 dependency-off guard tests with no failures.
- The local shell did not retain an end-to-end elapsed timer. ExUnit reported 7.2 seconds for the main suite and 3.1 seconds for the dependency-off guard; the hosted run timing is recorded exactly in the delivery receipt.

## User Setup Required

None.

## Next Phase Readiness

The locked-sign-in shortcut is closed. The major recovery-request timing TODO remains pending: allowed reset and magic-link requests still persist tokens and trigger account-specific delivery for known addresses. Continue with a reviewed recovery-delivery design before milestone archival; do not treat the open limitation as accepted by silence.

---
*Phase: 265-close-authentication-enumeration-timing-gaps*
*Completed: 2026-11-20*
