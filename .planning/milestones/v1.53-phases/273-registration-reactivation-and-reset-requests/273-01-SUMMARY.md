---
phase: 273-registration-reactivation-and-reset-requests
plan: "01"
subsystem: auth
tags: [phoenix, liveview, controller, playwright, axe, generated-host]
requires:
  - phase: 272-generated-auth-inventory-and-sign-in
    provides: generated-host sign-in baseline, confirmation flow, and auth surface inventory
provides:
  - Isolated four-configuration generated-host registration browser proof
  - Controller-mode registration artifacts for existing --no-live routes
  - Local CI ownership for generated public auth browser specs
affects: [273-02, 273-03, generated-public-auth, install-core]
actuals:
  tokens: 10953
  tasks: 3
  commits: 5
commits: 5
plan_head_before: febf96aa1489674e87513ff0fa798eec8034ce89
plan_head_after: e1ab3b691ceb89f4e88747aed9039f8511216f86
tech-stack:
  added: []
  patterns: [fresh generated-host matrix, exact Playwright spec ownership, local mailbox assertions]
key-files:
  created:
    - scripts/ci/generated-public-auth-smoke.sh
    - priv/templates/sigra.install/core/registration_controller.ex
    - .planning/phases/273-registration-reactivation-and-reset-requests/273-01-registration-red.json
  modified:
    - test/example/priv/playwright/tests/generated-public-auth.spec.ts
    - test/sigra/install/features/core_test.exs
    - .github/workflows/ci.yml
key-decisions:
  - "Keep LiveView generated-host builds strict; report the known no-live route-reference warnings while requiring controller-mode compilation to succeed."
  - "Use the existing registration route and generic response contract for controller-mode installs."
patterns-established:
  - "Generated public-auth tests own an isolated runner and Playwright project, separate from example-app browser projects."
  - "Use real local mailbox facts for generated auth delivery and never expose confirmation tokens in evidence."
requirements-completed: []
coverage:
  - id: D1
    description: "A visitor can discover registration, recover from rejection, and receive the generic confirmation acknowledgement in all four installer combinations."
    requirement: AUTHUI-06
    verification:
      - kind: automated_ui
        ref: "scripts/ci/generated-public-auth-smoke.sh --matrix --journey registration tests/generated-public-auth.spec.ts; reports generated-public-auth-live-off-sigrapublicauthliveoff7czrjz.xml, generated-public-auth-live-on-sigrapublicauthliveonyeigpy.xml, generated-public-auth-controller-off-sigrapublicauthcontrolleroffvlve42.xml, generated-public-auth-controller-on-sigrapublicauthcontrollerono211e8.xml"
        status: pass
      - kind: unit
        ref: "test/sigra/install/generated_confirmation_ci_contract_test.exs"
        status: pass
    human_judgment: false
  - id: D2
    description: "Registration labels, IDs, keyboard focus, 320px/200% reflow, themes, and post-interaction accessibility remain usable."
    requirement: AUTHUI-06
    verification:
      - kind: automated_ui
        ref: "test/example/priv/playwright/tests/generated-public-auth.spec.ts#@registration"
        status: pass
    human_judgment: false
  - id: D3
    description: "The installer emits the registration implementation appropriate to LiveView or controller mode."
    verification:
      - kind: unit
        ref: "test/sigra/install/features/core_test.exs"
        status: pass
      - kind: unit
        ref: "mix test test/sigra/install/features/core_test.exs test/sigra/install/generated_confirmation_ci_contract_test.exs test/sigra/planning/phase_234_playwright_inventory_contract_test.exs"
        status: pass
    human_judgment: false
duration: 43min
completed: 2026-11-22
status: complete
---

# Phase 273 Plan 01: Registration Summary

**Generated registration now works in LiveView and controller-only hosts, with browser proof across passkey settings and narrow/theme accessibility states.**

## Performance

- **Duration:** 43 min
- **Started:** 2026-11-23T02:20:14Z
- **Completed:** 2026-11-23T03:03:28Z
- **Tasks:** 3
- **Files modified:** 10

## Accomplishments

- Added a run-owned fresh-host launcher, a dedicated Playwright project and an exact CI owner for generated public-auth journeys.
- Proved the first visible registration action, required-field recovery, rejected-password correction, generic acknowledgement for new and duplicate addresses, and local confirmation delivery in all four Core/passkey combinations.
- Reproduced and fixed the controller-only registration route failure, and checked label associations, unique IDs, keyboard focus, 320px/200% reflow, light/dark/system behavior, and targeted axe after interactions.

## Task Commits

1. **Task 1: Prove first-time registration on an owned fresh host** - `a67afc26b` (test)
2. **Task 2: Prove registration in all four install combinations** - `81ef9dc28` (TDD red), `4e16432d9` (fix), `46ad1ccce` (test)
3. **Task 3: Record the registration installer mode contract** - `e1ab3b691` (test)

## Files Created/Modified

- `scripts/ci/generated-public-auth-smoke.sh` - Isolated generated app, database, port, and report roots; supports named journeys and all four installer combinations.
- `test/example/priv/playwright/playwright.config.ts` - Dedicated generated-public-auth project excluded from default desktop and mobile projects.
- `test/example/priv/playwright/spec-ownership.json` - Exact command marker and direct CI ownership for the new spec.
- `test/example/priv/playwright/tests/generated-public-auth.spec.ts` - Registration journey, mail fact polling, label/ID/axe checks, and narrow theme/focus checks.
- `.github/workflows/ci.yml` - Runs the matrix after browser setup even if legacy admin acceptance fails, and preserves both outcomes.
- `lib/sigra/install/features/core.ex` - Emits controller-mode registration artifacts for `--no-live`.
- `priv/templates/sigra.install/core/registration_controller.ex` and `registration_html.ex` - Generated controller flow and form feedback.
- `test/sigra/install/features/core_test.exs` - Checks mode-specific source and target artifacts and updated no-live file count.
- `.planning/phases/273-registration-reactivation-and-reset-requests/273-01-registration-red.json` - Named TDD RED receipt showing the missing controller route failure before implementation.

## Decisions Made

- LiveView generated hosts compile with warnings as errors. Controller-only compilation reports the existing route-reference warnings for later LiveView screens while still requiring compilation success; changing those later-phase routes would exceed this plan.
- Controller registration reuses the existing route, validation, confirmation delivery, passkey enrollment decision, and generic response behavior.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] Implemented the emitted controller-mode registration route**
- **Found during:** Task 2 (four-configuration browser proof)
- **Issue:** A fresh `--no-live` host emitted GET/POST registration routes but omitted `RegistrationController`; the browser reached the route but found no registration form.
- **Fix:** Added the controller and its generated HTML template to controller-mode artifacts. Invalid input now rerenders actionable feedback, while new and duplicate addresses share the existing generic acknowledgement.
- **Files modified:** `lib/sigra/install/features/core.ex`, `priv/templates/sigra.install/core/registration_controller.ex`, `priv/templates/sigra.install/core/registration_html.ex`
- **Verification:** The four-mode fresh-host matrix passed; controller mode performed real POSTs and local confirmation delivery.
- **Committed in:** `4e16432d9`

**2. [Rule 1 - Bug] Corrected controller template rendering and passkeys-off compilation**
- **Found during:** Task 2 (controller-mode browser reruns)
- **Issue:** Initial generated template iterations called the LiveView-only `assign/3` API and referenced the passkey setting in a passkeys-off build.
- **Fix:** Build controller assigns with `Map.put/3` and EEx-gate the passkey lookup to passkeys-enabled hosts.
- **Files modified:** `priv/templates/sigra.install/core/registration_controller.ex`, `priv/templates/sigra.install/core/registration_html.ex`
- **Verification:** Passkeys-off and passkeys-on controller hosts compiled and passed their registration browser case.
- **Committed in:** `4e16432d9`

**3. [Rule 3 - Blocking] Scoped controller compile diagnostics around known no-live route warnings**
- **Found during:** Task 2 (fresh-host build)
- **Issue:** `--warnings-as-errors` rejects 11 pre-existing no-live route-reference warnings for later LiveView screens, including settings, MFA, and reactivation.
- **Fix:** Keep LiveView compilation strict; require ordinary controller-mode compilation to succeed and print a bounded warning count and warning locations. No later-phase route/template changes were made.
- **Files modified:** `scripts/ci/generated-public-auth-smoke.sh`
- **Verification:** All four generated-host builds and browser cases passed; controller reports consistently showed the existing 11 warnings.
- **Committed in:** `4e16432d9`

**Total deviations:** 3 auto-fixed (2 Rule 1, 1 Rule 3)
**Impact on plan:** The controller route and only the necessary template path were added. Existing unrelated later-phase warnings remain visible and unchanged.

## Issues Encountered

- Chromium launch was blocked by the macOS sandbox during an initial attempt. The authorized elevated browser run succeeded; no product or test changes were made for this environment issue.
- An early locator expected the link's accessible name without its arrow glyph. The rendered page showed the expected link; the test now matches the accessible name as rendered.

## User Setup Required

None - no external service configuration required.

## Next Phase Readiness

The generated-host runner and registration proof are ready for Plan 02 to add durable reset-request fixtures and browser coverage.

---
*Phase: 273-registration-reactivation-and-reset-requests*
*Completed: 2026-11-22*

## Self-Check: PASSED

- Summary file exists.
- All five measured task commits are ancestors of the current branch head.
- `.planning/state.json` has been republished from the canonical STATE.md and ROADMAP.md by the parent executor; its phase statuses match those docs before resuming Plan 02.
