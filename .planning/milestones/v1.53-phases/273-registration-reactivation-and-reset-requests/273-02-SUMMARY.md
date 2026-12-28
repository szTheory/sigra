---
phase: 273-registration-reactivation-and-reset-requests
plan: "02"
subsystem: auth
tags: [phoenix, liveview, controller, playwright, accessibility, password-reset]
requires:
  - phase: 273-01
    provides: Fresh-host registration harness and generated-auth browser patterns
provides:
  - Durable generated-host reset request delivery through the local Swoosh mailbox
  - Reset request discovery from the shared generated password sign-in disclosure
  - Four-mode reset request browser proof
affects: [AUTHUI-06, 273-03, 274-token-completion]
actuals:
  tokens: 7690
  tasks: 3
  commits: 4
plan_head_before: e1ab3b691ceb89f4e88747aed9039f8511216f86
plan_head_after: 6f1d6c07685a251d8c42e0c00b1e5d73fd1db84e
tech-stack:
  added: []
  patterns:
    - Shared encrypted dispatcher rendered into disposable generated hosts
    - Same-VM recovery worker for real local mailbox delivery
key-files:
  created:
    - scripts/ci/generated-public-auth-recovery.exs
    - scripts/ci/generated-recovery-dispatcher.ex.eex
  modified:
    - scripts/ci/generated-public-auth-smoke.sh
    - scripts/ci/generated-reset-password-probe.exs
    - scripts/ci/install-smoke.sh
    - test/example/priv/playwright/tests/generated-public-auth.spec.ts
    - priv/templates/sigra.install/core/login_html.ex
    - priv/templates/sigra.install/core/reset_password_html.ex
    - test/fixtures/install_golden/tree/lib/sigra_install_golden_tmp_web/controllers/session_html.ex
    - test/fixtures/install_golden/tree/lib/sigra_install_golden_tmp_web/controllers/reset_password_html.ex
key-decisions:
  - "Use the existing durable recovery dispatcher and local Swoosh mailbox in a disposable generated host."
  - "Keep the reset action inside the existing password sign-in disclosure and preserve current auth styling and copy."
  - "Keep AUTHUI-06 pending until Plan 03 completes the reactivation proof."
patterns-established:
  - "Generated reset mail is proven by processing a durable queued request in the same host VM that owns the local mailbox."
  - "The shared sign-in route is a controller in both install modes; LiveView readiness begins after navigation to a LiveView route."
requirements-completed: []
coverage:
  - id: D1
    description: "Visitors can find and complete the generated reset request flow with equivalent known/unknown feedback and actual local delivery in all four install configurations."
    requirement: AUTHUI-06
    verification:
      - kind: automated_ui
        ref: "scripts/ci/generated-public-auth-smoke.sh --core live --passkeys off --journey reset; generated-public-auth-live-off-sigrapublicauthliveoff1vsa9u.xml"
        status: pass
      - kind: automated_ui
        ref: "scripts/ci/generated-public-auth-smoke.sh --matrix --journey reset; four run-specific JUnit receipts listed below"
        status: pass
    human_judgment: false
duration: 49min
started: 2026-11-23T06:30:05-05:00
completed: 2026-11-23
status: complete
---

# Phase 273 Plan 02: Reset Requests Summary

**The generated reset request is reachable from password sign-in, renders in controller and LiveView hosts, and returns equivalent acknowledgement with actual local delivery.**

## Performance

- **Duration:** About 49 minutes, from the first Plan 02 fixture edit through the final four-mode matrix.
- **Started:** 2026-11-23T06:30:05-05:00 (first Plan 02 fixture file timestamp; work began earlier in this session).
- **Completed:** 2026-11-23T12:18:48Z.
- **Tasks:** 3
- **Files created or modified:** 10

## Accomplishments

- Reused the existing encrypted durable dispatcher in the disposable browser host and processed a real reset request through the generated context and local Swoosh mailbox. The HTTP probe remains separate from browser evidence.
- Added a keyboard-accessible “Forgot your password?” link to the existing password sign-in disclosure. The reset journey now covers required and malformed input recovery, isolated known/unknown requests, equivalent visible status, and delivery for the known account.
- Fixed the controller reset request page crash by binding the email input to its existing Phoenix form field. The binding restores the generated value and label ID without changing the endpoint or request behavior.
- Verified labels, unique IDs, focus, targeted axe, 320px reflow, 200% text sizing, and Light/Dark/System presentation after meaningful interactions.

## Task Commits

1. **Task 1: Reuse the durable recovery fixture in the browser host** — `76708b2f0` (`test`)
2. **Task 2: Add the reset browser contract (TDD red)** — `656fc76d2` (`test`)
3. **Task 2: Expose reset from password sign-in** — `6b189b276` (`fix`)
4. **Task 2 deviation: Bind the controller reset email field** — `6f1d6c076` (`fix`)

## Files Created/Modified

- `scripts/ci/generated-public-auth-recovery.exs` — Seeds a confirmed synthetic account and drains durable jobs only in the run-owned dev host.
- `scripts/ci/generated-recovery-dispatcher.ex.eex` — Shared generated-host dispatcher preserving encrypted admission and checkpoint transactions.
- `scripts/ci/generated-public-auth-smoke.sh` — Renders the dispatcher and starts the local recovery fixture for reset selections.
- `scripts/ci/generated-reset-password-probe.exs` — Imports the shared dispatcher instead of defining a duplicate.
- `scripts/ci/install-smoke.sh` — Renders the shared dispatcher into its disposable probe app.
- `test/example/priv/playwright/tests/generated-public-auth.spec.ts` — Reset journey, controller/LiveView boundary, feedback, delivery, and accessibility assertions.
- `priv/templates/sigra.install/core/login_html.ex` and its session golden — Adds the link inside the existing password form disclosure.
- `priv/templates/sigra.install/core/reset_password_html.ex` and its golden — Uses a bound form field so the controller request page renders with an associated label and ID.

## Verification

- `mix test test/sigra/recovery_test.exs` — 6 tests, 0 failures.
- `scripts/ci/install-smoke.sh` in a run-owned disposable app — 14 tests, 0 failures.
- `mix test test/sigra/install/golden_diff_test.exs` — 2 tests, 0 failures after both generated template changes.
- `mix test test/sigra/install/generated_passkey_sign_in_ci_contract_test.exs test/sigra/install/generated_confirmation_ci_contract_test.exs test/sigra/planning/phase_234_playwright_inventory_contract_test.exs` — 16 tests, 0 failures.
- Playwright `--grep @reset --list` — exactly one named test.
- Live/off tracer — pass; JUnit: `test/example/priv/playwright/playwright-report/generated-public-auth-live-off-sigrapublicauthliveoff1vsa9u.xml`.
- Controller/off tracer — pass; JUnit: `test/example/priv/playwright/playwright-report/generated-public-auth-controller-off-sigrapublicauthcontrolleroffzqr03a.xml`.
- Final fresh-host `--matrix --journey reset` — all four modes passed one test with zero failures or skips:
  - LiveView, passkeys off: `test/example/priv/playwright/playwright-report/generated-public-auth-live-off-sigrapublicauthliveoffwq9ysw.xml`
  - LiveView, passkeys on: `test/example/priv/playwright/playwright-report/generated-public-auth-live-on-sigrapublicauthliveon4vyedc.xml`
  - Controller, passkeys off: `test/example/priv/playwright/playwright-report/generated-public-auth-controller-off-sigrapublicauthcontrolleroff1jfrfl.xml`
  - Controller, passkeys on: `test/example/priv/playwright/playwright-report/generated-public-auth-controller-on-sigrapublicauthcontrolleronkeokud.xml`
- Browser evidence is local-only; hosted CI was not started by this plan.

## Decisions Made

- The existing dispatcher and generated Accounts handlers are the delivery path; no test endpoint, alternate auth path, or dependency was added.
- The sign-in route is controller-rendered in both Core modes. The test uses LiveView readiness only after it reaches the LiveView reset route.
- Reset token completion was not exercised; the request journey ends at generic acknowledgement and local mail receipt.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] Fixed the controller reset request render crash**
- **Found during:** Task 3 controller/off matrix.
- **Issue:** The generated controller template passed a raw `name` to the shared input component without a value or field ID. A fresh controller host raised `KeyError` on `GET /users/reset-password`.
- **Fix:** Bound `f[:email]` from the existing blank Phoenix form and synchronized only its owned generated golden.
- **Files modified:** `priv/templates/sigra.install/core/reset_password_html.ex`, `test/fixtures/install_golden/tree/lib/sigra_install_golden_tmp_web/controllers/reset_password_html.ex`.
- **Verification:** Controller/off tracer and all four final reset matrix cases passed; golden diff passed.
- **Committed in:** `6f1d6c076`.

**Total deviations:** 1 auto-fixed bug. The missing sign-in link was the planned narrow fix after the required TDD red. No scope expansion.

## Issues Encountered

- The first reset test version waited for LiveView readiness on `/users/log_in`; the installer emits that route through `SessionController` in both modes. The test now asserts this boundary and waits for LiveView only on the reset route.
- Chromium exposes the disclosure as a native `summary`, not the button role assumed in the initial selector. The test now focuses and presses Enter on the native summary and verifies its `details` element opens.
- The controller failure appeared in both controller matrix configurations and was identical; the full matrix was rerun after the field-binding fix. The initial failing receipts remain available under `generated-public-auth-controller-off-sigrapublicauthcontrollerofftoxfyd.xml` and `generated-public-auth-controller-on-sigrapublicauthcontrolleron8hjpof.xml` for diagnosis.
- `mix format` cannot parse the raw EEx installer source. The rendered golden files pass formatter checks, and the generated-copy parity test passes.
- No stubs, skipped checks, or unrun plan verifications remain. The existing install probe emitted a pre-existing OAuth EEx deprecation warning; it is unrelated to this reset flow and was left unchanged.

## User Setup Required

None. The proof uses local disposable hosts, PostgreSQL databases, and synthetic accounts.

## Next Phase Readiness

Plan 03 can exercise reactivation using the established generated-host runner. `AUTHUI-06` remains pending until that plan proves the reactivation flow and final public-auth evidence matrix.

## Self-Check: PASSED

- Both new fixture files and the summary exist.
- All four task commits are ancestors of the current branch head.
- The recorded plan base/head span exactly four commits.

---
*Phase: 273-registration-reactivation-and-reset-requests, Plan: 02*
*Completed: 2026-11-23*
