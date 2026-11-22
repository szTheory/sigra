---
phase: 272-generated-auth-inventory-and-sign-in
plan: "02"
subsystem: auth
tags: [phoenix, passkeys, installer, playwright, accessibility]

requires:
  - phase: 272-01
    provides: Fresh generated-host passkey-primary flow and browser smoke routing.
provides:
  - "Keyboard- and pointer-usable alternate sign-in in the passkey-primary composition."
  - "Confirmed-user browser fixture and recovery evidence for canceled and unavailable passkeys."
  - "Visible generated sign-in controller feedback with matching golden output."
affects: [phase-272, generated-auth, auth-ui]

actuals:
  tokens: 9132
  tasks: 3
  commits: 4
  plan_head_before: b2150fdafef88031dd42917aa10503a5f7fce6a7
  plan_head_after: deb05709d0e0ca653408715221e44c981fc77cd1

tech-stack:
  added: []
  patterns:
    - "Control WebAuthn failures in the page while keeping the generated options request and form posts real."
    - "Seed a unique confirmed account only for the disposable passkeys-on browser host."

key-files:
  created:
    - scripts/ci/generated-auth-passkey-seed.exs
    - .planning/phases/272-generated-auth-inventory-and-sign-in/272-02-task2-red-evidence.json
    - .planning/phases/272-generated-auth-inventory-and-sign-in/deferred-items.md
  modified:
    - test/example/priv/playwright/tests/admin-generated.spec.ts
    - test/example/priv/playwright/helpers/generatedAuthSignIn.ts
    - scripts/ci/passkeys-default-smoke.sh
    - priv/templates/sigra.install/core/login_html.ex
    - test/fixtures/install_golden/tree/lib/sigra_install_golden_tmp_web/controllers/session_html.ex

key-decisions:
  - "Use real password sign-in with a disposable confirmed account after both canceled and unavailable passkey attempts; make no mail-delivery claim."
  - "Keep passkey endpoint response semantics and the three auth CSS copies unchanged."

patterns-established:
  - "Assert status copy at the shipped WebAuthn browser seam while preserving real same-origin options requests."
  - "Prove authentication with a real form POST and a fresh login-route redirect check."

requirements-completed: [AUTHUI-05]

coverage:
  - id: D1
    description: "The generated passkeys-off login remains usable by keyboard with correct fields, unique IDs, reflow, theme, and scoped axe coverage."
    requirement: AUTHUI-05
    verification:
      - kind: automated_ui
        ref: "scripts/ci/admin-acceptance-smoke.sh --test auth; passkeys-off generated-host auth case"
        status: pass
    human_judgment: false
  - id: D2
    description: "The passkey-primary page reports canceled and unavailable outcomes and permits real confirmed-password recovery after either outcome."
    requirement: AUTHUI-05
    verification:
      - kind: automated_ui
        ref: "scripts/ci/passkeys-default-smoke.sh --browser; @generated-passkeys-on recovery cases"
        status: pass
    human_judgment: false
  - id: D3
    description: "The native disclosure stays available while a credential request is pending, and timeout and generic failures retain their established live-region status copy."
    requirement: AUTHUI-05
    verification:
      - kind: automated_ui
        ref: "scripts/ci/passkeys-default-smoke.sh --browser; pending, timeout, and generic @generated-passkeys-on cases"
        status: pass
    human_judgment: false
  - id: D4
    description: "Light, Dark, and emulated System themes keep long host text, status, controls, and keyboard focus within the 320px sign-in panel at 200% text size."
    requirement: AUTHUI-05
    verification:
      - kind: automated_ui
        ref: "scripts/ci/passkeys-default-smoke.sh --browser; passkey recovery theme and reflow case"
        status: pass
    human_judgment: false

duration: "1h 04m"
completed: 2026-11-22
status: complete
---

# Phase 272 Plan 02: Generated Auth Inventory and Sign-In Summary

**Fresh generated passkey sign-in keeps its alternate methods accessible, recovers through real password sessions, and displays controller feedback.**

## Performance

- **Duration:** 1 hour 4 minutes.
- **Started:** 2026-11-22T21:21:40Z.
- **Completed:** 2026-11-22T22:25:34Z.
- **Tasks:** 3.
- **Files modified:** 7 plan-owned implementation and evidence files.

## Accomplishments

- Added a browser-only fixture that creates and confirms a unique synthetic account in the disposable generated host. The ordinary non-browser smoke remains unseeded.
- Covered canceled, unsupported, pending, timeout, and generic credential outcomes in the passkeys-on host. The browser keeps the real options request and submits password forms through the generated controller.
- Proved password recovery after both canceled and unavailable passkey attempts, including a fresh redirect check for the authenticated account. A wrong-password response also verifies that normal login feedback is visible.
- Exercised pointer and keyboard disclosure paths, configured field associations and IDs, scoped axe after canceled and unavailable states, and Light/Dark/System reflow with long host content at 320px and 200% text size.
- Fixed the generated login template so the shared auth shell receives controller flash assigns. The corresponding golden controller template now matches.

## Browser Evidence

- The passkeys-off generated-host auth smoke passed for Task 1. The passkeys-off choices retain their visible labels and IDs while the native disclosure opens and closes by keyboard.
- The final fresh passkeys-on host run listed six `@generated-passkeys-on` tests and passed all six. The primary action made its real same-origin options POST; cancellation and unsupported outcomes retained the existing status copy. Both paths opened the alternate disclosure and completed an actual password session with the seeded confirmed account.
- The unavailable flow first submitted an invalid password and observed the generated `Invalid email or password` alert, then signed in successfully. Pending credentials left the polite status region and disclosure available until the deterministic fixture resolved as canceled.
- Timeout and generic failures retained the specified status values and copy. The theme case verified Light, Dark, and System emulation, long product text, error wrapping, panel/viewport bounds, visible controls, and keyboard focus at 320px/32px. Scoped axe checks passed after canceled and unavailable outcomes.

## Verification

- Task 2 exact gate passed: `git diff --check HEAD`, smoke script syntax, seed fixture formatting, focused contracts (29 tests, 0 failures), Playwright selection listing (six tests), and `GITHUB_WORKSPACE="$PWD" scripts/ci/passkeys-default-smoke.sh --browser` (6 tests, 0 failures).
- Task 3 exact gate passed: focused auth UI, asset parity, primary login, and golden diff suites (63 tests, 0 failures); `(cd test/example && mix precommit)` (276 tests, 0 failures, 198 excluded by its configured `:example_app` tag).
- `mix precommit` reported that two Storybook contract filenames do not match the configured test load/ignore filters. This warning is tracked in [deferred-items.md](./deferred-items.md); it is outside the auth plan.
- The first TDD RED run executed both passkey-on browser tests and recorded the expected missing-account failure at the real password session redirect in [272-02-task2-red-evidence.json](./272-02-task2-red-evidence.json). Seeding the disposable confirmed account made the final recovery run pass.

## Task Commits

1. **Task 1: Prove accessible keyboard disclosure with passkeys off** — `fb45ec1c5` (`test(272-02): prove passkeys-off sign-in disclosure`).
2. **Task 2 RED: Prove password recovery after unavailable passkey** — `e95d5a2d2` (`test(272-02): prove password recovery after unavailable passkey`).
3. **Task 2 GREEN: Use alternate sign-in methods after passkey failure** — `180f840f5` (`test(272-02): cover generated passkey recovery paths`).
4. **Task 3: Render generated auth flash feedback** — `deb05709d` (`fix(272-02): render generated auth flash feedback`).

## Decisions Made

- The generated host does not configure a durable `sigra_recovery` dispatcher, so its magic-link submission returns the existing fail-closed service error. Recovery proof uses the confirmed-account password form; no mail delivery is claimed and no endpoint response semantics changed.
- No styling defect reproduced, so all three auth CSS copies were left unchanged.

## Deviations from Plan

### Safe golden update

The repository golden writer command was rejected by automatic approval review because it could rewrite the complete golden tree while unrelated Storybook golden files were dirty. Its non-writing check identified only the `session_html.ex` flash line as drift. I applied that exact one-line mirror directly and verified it with the planned golden-diff and asset-parity suites. No unrelated golden files were staged.

## Issues Encountered

- The first green browser attempt expected the magic-link generic acknowledgement, but the fresh host has no configured recovery dispatcher and correctly returns its existing service error. The browser path was changed to exercise the working confirmed-password alternative instead.
- The reproduced hidden-feedback defect was that `SessionHTML.new/1` called the shared auth page without `@flash`, hiding controller feedback after a real form submission. Passing `flash={@flash}` restores the generated alert and the matching golden output; the final fresh-host invalid-password assertion verifies it.

## User Setup Required

None. The browser fixture uses the disposable local host and database only.

## Next Phase Readiness

Plan 272-02 is complete. Plan 272-03 remains the final plan in Phase 272; no later phase was started.

---
*Phase: 272-generated-auth-inventory-and-sign-in*
*Completed: 2026-11-22*

## Self-Check: PASSED

- Summary file exists at the declared plan output path.
- Task commits `fb45ec1c5`, `e95d5a2d2`, `180f840f5`, and `deb05709d` are ancestors of the current HEAD.
- Measured plan count is 4 commits from `b2150fdafef88031dd42917aa10503a5f7fce6a7` through `deb05709d0e0ca653408715221e44c981fc77cd1`.
