---
phase: 274-confirmation-reset-completion-and-invitations
plan: "04"
subsystem: auth
tags: [confirmation, password-reset, invitations, generated-host, playwright, liveview, accessibility]

requires:
  - phase: 274-01
    provides: Generated confirmation journeys and token-page response protections.
  - phase: 274-02
    provides: Signed password-reset completion and recovery in both generated Core modes.
  - phase: 274-03
    provides: Generated Organizations invitation issuance, URL signing, and host mail delivery.
provides:
  - Fresh generated-host browser proof for confirmation and password-reset completion in LiveView and controller modes.
  - Fresh generated-host invitation delivery, anonymous signup, and stale-invitation recovery proof.
  - A reset completion guide aligned with the signed-token route and ordinary sign-in outcome.
affects: [274-05, 274-06, generated-auth, password-reset, invitations]

actuals:
  tokens: 21498.25
  tasks: 3
  commits: 9
  plan_head_before: cd41f04f356d5ecbc0882b80b5054c2c5302f925
  plan_head_after: 32ac9a646075d28f65b7b58b3d286d1c966cc535

tech-stack:
  added: []
  patterns:
    - Keep generated-host browser evidence run-owned and obtain credential links from the ordinary local mailbox.
    - Re-resolve invitation state after a rejected action and let terminal branches present their own recovery copy.

key-files:
  created:
    - scripts/ci/generated-public-auth-invitations.exs
  modified:
    - guides/flows/password-reset.md
    - priv/templates/sigra.install/core/auth.ex
    - priv/templates/sigra.install/core/confirmation_html.ex
    - priv/templates/sigra.install/core/confirmation_live.ex
    - priv/templates/sigra.install/core/sigra_auth.css
    - priv/templates/sigra.install/organizations/live/invitation_accept_live.ex
    - priv/templates/sigra.install/organizations/router_injection.ex
    - scripts/ci/generated-public-auth-recovery.exs
    - scripts/ci/generated-public-auth-smoke.sh
    - scripts/ci/generated-reset-password-probe.exs
    - scripts/ci/install-smoke.sh
    - test/example/priv/playwright/tests/generated-confirmation.spec.ts
    - test/example/priv/playwright/tests/generated-public-auth.spec.ts

key-decisions:
  - "Use the exact delivered invitation email and generated endpoint origin as the browser journey source of truth."
  - "Keep invited email readonly and selectable, while preserving server-side identity binding."
  - "After invitation state changes, render the newly resolved branch without a duplicate generic flash."

patterns-established:
  - "Generated auth journey fixtures verify ordinary mail delivery before the browser opens a credential link."
  - "Token journey receipts retain run-owned result names and omit raw signed URLs and cookies."

requirements-completed: [AUTHUI-07]
coverage:
  - id: D1
    description: Generated confirmation registration, code retry, link action, and recovery remain proven in both Core modes.
    requirement: AUTHUI-07
    verification:
      - kind: e2e
        ref: GITHUB_WORKSPACE="$PWD" scripts/ci/generated-public-auth-smoke.sh --matrix --journey confirmation tests/generated-public-auth.spec.ts
        status: pass
    human_judgment: false
  - id: D2
    description: A visitor corrects a rejected password on the delivered reset page, returns to ordinary sign-in, and can authenticate with the new password in both Core modes.
    requirement: AUTHUI-07
    verification:
      - kind: e2e
        ref: GITHUB_WORKSPACE="$PWD" scripts/ci/generated-public-auth-smoke.sh --matrix --journey password-change tests/generated-public-auth.spec.ts
        status: pass
      - kind: integration
        ref: scripts/ci/install-smoke.sh (fresh LiveView and controller Core installs)
        status: pass
    human_judgment: false
  - id: D3
    description: A fresh generated host delivers an invitation; the invitee copies the readonly identity, corrects signup, joins, signs in, and receives accurate stale-link recovery.
    requirement: AUTHUI-07
    verification:
      - kind: unit
        ref: mix test test/sigra/install/features/organizations_test.exs test/sigra/planning/phase_234_playwright_inventory_contract_test.exs
        status: pass
      - kind: automated_ui
        ref: GITHUB_WORKSPACE="$PWD" scripts/ci/generated-public-auth-smoke.sh --core live --passkeys off --journey invitation tests/generated-public-auth.spec.ts
        status: pass
    human_judgment: false

duration: 3h 47m
completed: 2026-11-26
status: complete
---

# Phase 274 Plan 04: Confirmation, Reset Completion, and Invitations Summary

**Fresh generated hosts now prove confirmation and reset completion across both Core modes, plus delivered invitation signup and truthful stale-link recovery.**

## Performance

- **Duration:** 3h 47m
- **Started:** 2026-11-26T01:00:37Z (GSD execution-start state record)
- **Completed:** 2026-11-26T04:47:11Z
- **Tasks:** 3
- **Files modified:** 14

## Accomplishments

- Kept the existing confirmation coverage and added generated-host proof for delivered code and link journeys in LiveView and controller modes.
- Proved reset correction, session and credential revocation, ordinary sign-in, and unusable-link recovery against freshly installed hosts in both Core modes; updated the adopter guide to match the observed route.
- Added a run-owned invitation fixture that creates an invitation through the generated API and waits for real Swoosh delivery. The browser used the exact mailbox URL, copied the readonly invited address, corrected a rejected password, joined, signed in, and recovered accurately from a stale open link.
- Added no-referrer routing for the invitation page and narrow-screen wrapping for long invited addresses. Terminal and mismatch branches now show their own recovery copy without a duplicate generic flash.

## Verification

- `git diff --check HEAD` and `bash -n scripts/ci/generated-public-auth-smoke.sh` passed.
- Confirmation browser matrix passed for LiveView and controller Core modes with passkeys off and on.
- Password-change browser matrix passed for both Core modes with passkeys off and on. Fresh install smoke passed for controller mode (7/7) and LiveView mode (12/12).
- The focused invitation and Playwright inventory suite passed: 75 tests, 0 failures. Playwright listed the single `@invitation` scenario.
- The required fresh-host invitation run passed 1/1 browser cases, including delivered-link origin and no-referrer checks, readonly keyboard-copy, signup correction and acceptance, ordinary sign-in, stale-link recovery, narrow reflow, themes, and axe checks.
- Repo-wide suite status is not claimed here; unrelated admin/Storybook edits and previously identified downstream drift remain outside this plan's verification scope.

## Task Commits

1. **Task 1: Exercise confirmation code, link action and recovery in both Core modes** — `de7565e4a`, `e89847f40`, `473df76fe`, `87f0c27a6`, `bdadbabc1`, `9be50fb1c`, `092ac315e`.
2. **Task 2: Prove reset correction, revocation and sign-in and document the generated flow** — `0de3f95a1`.
3. **Task 3: Join through an invitation delivered by a fresh generated host** — `32ac9a646`.

## Decisions Made

- Generate invitation mail through the installed host's normal API and verify delivery before launching the browser journey.
- Keep the invited email focusable and copyable while enforcing the invitation identity again in the server callback.
- When a rejected action observes a terminal invitation state, display the current state and its next step without a redundant flash.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 3 - Blocking issue] Restored a generated invitation handler binding required by the success path**
- **Found during:** Task 3
- **Issue:** The first fresh generated host could not compile after the handler destructuring omitted an organization value still used on success.
- **Fix:** Restored the organization binding and rechecked strict generated compilation.
- **Files modified:** `priv/templates/sigra.install/organizations/live/invitation_accept_live.ex`
- **Verification:** The final fresh-host run compiled successfully and passed its browser journey.
- **Committed in:** `32ac9a646`.

**2. [Rule 3 - Blocking issue] Used the telemetry API that accepts multiple delivery events**
- **Found during:** Task 3
- **Issue:** The fixture passed an event list to the single-event telemetry attach function, so the run-owned delivery signal was not installed.
- **Fix:** Registered the invitation delivery event with `attach_many` and kept the fixture waiting for observed delivery.
- **Files modified:** `scripts/ci/generated-public-auth-invitations.exs`
- **Verification:** The final fresh-host run reached its browser only after the invitation delivery event.
- **Committed in:** `32ac9a646`.

**3. [Rule 1 - Bug] Wrapped long invited addresses at narrow widths**
- **Found during:** Task 3
- **Issue:** A synthetic long address overflowed the 320px signup surface in Chromium.
- **Fix:** Added invitation-scoped `overflow-wrap: anywhere` with selector specificity that applies to the generated button and its content.
- **Files modified:** `priv/templates/sigra.install/core/sigra_auth.css`
- **Verification:** An isolated 320px Chromium check found no document overflow; the final invitation run also passed narrow reflow and axe.
- **Committed in:** `32ac9a646`.

**4. [Rule 1 - Test harness] Corrected a Playwright assertion call**
- **Found during:** Task 3
- **Issue:** A stale-form assertion called a matcher directly on a locator.
- **Fix:** Used the supported `expect(locator).toHaveValue(...)` matcher.
- **Files modified:** `test/example/priv/playwright/tests/generated-public-auth.spec.ts`
- **Verification:** The final fresh-host invitation test passed.
- **Committed in:** `32ac9a646`.

**5. [Rule 1 - Bug] Removed a low-contrast duplicate flash from terminal recovery states**
- **Found during:** Task 3
- **Issue:** The stale accepted-link path showed its correct branch message plus a generic error flash that failed axe contrast on the generated host.
- **Fix:** Keep a generic flash only while signup or acceptance remains actionable; terminal and mismatch branches rely on their precise recovery copy.
- **Files modified:** `priv/templates/sigra.install/organizations/live/invitation_accept_live.ex`
- **Verification:** The final fresh-host run passed the stale-link axe check and the whole journey.
- **Committed in:** `32ac9a646`.

**Total deviations:** 5 auto-fixed (2 blocking issues, 2 bugs, 1 test-harness correction).
**Impact on plan:** Each fix addressed a deterministic compile, delivery, viewport, matcher, or accessibility failure found while completing the planned fresh-host invitation proof.

## Issues Encountered

The first browser attempt exposed the low-contrast duplicate flash described above. It was corrected and the bounded fresh-host rerun passed. No package installs, external services, or user setup were required. The scoped auth checks pass; no repo-wide pass is claimed.

## User Setup Required

None - no external service configuration required.

## Next Phase Readiness

Plan 274-05 can proceed with generated confirmation, reset, and invitation browser evidence committed. The run-owned invitation fixture is limited to the LiveView, passkeys-off slice; the remaining invitation branches and mode coverage stay with Plan 274-06 as planned.

## Self-Check: PASSED

- Summary path exists and all 14 plan output files were present at summary creation.
- All nine task commits listed above are ancestors of the current branch head.
- Task 3 changes were committed only on its six scoped paths; unrelated admin, Storybook, and pre-existing planning edits were left untouched.

---
*Phase: 274-confirmation-reset-completion-and-invitations*
*Completed: 2026-11-26*
