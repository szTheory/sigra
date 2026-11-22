---
phase: 272-generated-auth-inventory-and-sign-in
plan: "01"
subsystem: auth
tags: [phoenix, passkeys, installer, playwright, generated-host]

requires: []
provides:
  - "Fresh generated-host proof for the passkey-primary action and anonymous options request."
  - "CI routing for passkeys-off and passkeys-on generated-host acceptance runs."
affects: [phase-272, generated-auth, ci]

actuals:
  tokens: 6984
  tasks: 2
  commits: 2
  plan_head_before: 4e97c90ae9bb293a29b220e7492c1ed653b7baba
  plan_head_after: 7c053149d1646edd4b93d9166d10e81e7cebcf1f

tech-stack:
  added: []
  patterns:
    - "Fresh installer browser smoke with owned disposable host, database, and report paths."
    - "Connection secret takes precedence for passkey challenge tokens, with configured-secret fallback."

key-files:
  created:
    - test/sigra/install/generated_passkey_sign_in_ci_contract_test.exs
  modified:
    - scripts/ci/passkeys-default-smoke.sh
    - scripts/ci/admin-acceptance-smoke.sh
    - test/example/priv/playwright/tests/admin-generated.spec.ts
    - lib/sigra/install/injector.ex
    - test/sigra/install/features/passkeys_js_test.exs
    - priv/templates/sigra.install/passkeys/passkey_browser.js
    - test/example/assets/js/passkey_browser.js
    - lib/sigra/plug/passkey_challenge.ex
    - test/sigra/plug/passkey_challenge_test.exs

key-decisions:
  - "Use the connection endpoint secret for challenge signing and verification, falling back to the configured secret when the connection has none."
  - "Allow browser fetch to negotiate Accept while retaining the JSON content type, CSRF token, empty JSON body, and existing response contract."
  - "Reuse the generated-host admin Playwright project and tag, keeping passkeys-off and passkeys-on selection explicit in the existing acceptance command."

patterns-established:
  - "Assert installer JavaScript imports and startup registration after repeated injection to protect idempotency."
  - "Run passkey-on browser proof against a fresh generated host and fixture-owned database."

requirements-completed: [AUTHUI-05]
coverage:
  - id: D1
    description: "A fresh passkey-enabled host sends one empty anonymous options request from the untouched primary action and reports deterministic cancellation."
    requirement: AUTHUI-05
    verification:
      - kind: integration
        ref: "test/sigra/plug/passkey_challenge_test.exs; test/sigra/install/features/passkeys_js_test.exs"
        status: pass
      - kind: automated_ui
        ref: "scripts/ci/passkeys-default-smoke.sh --browser; @generated-passkeys-on: generated passkey sign-in tries the untouched primary action"
        status: pass
    human_judgment: false
  - id: D2
    description: "The existing generated-host acceptance command routes the passkeys-off and passkeys-on runs while retaining admin and confirmation cases."
    verification:
      - kind: unit
        ref: "test/sigra/install/generated_passkey_sign_in_ci_contract_test.exs"
        status: pass
      - kind: integration
        ref: "admin-generated --grep-invert @generated-passkeys-on --list; generated-host-chromium generated-confirmation --list"
        status: pass
    human_judgment: false

duration: "~2h"
completed: 2026-11-22
status: complete
---

# Phase 272 Plan 01: Generated Auth Inventory and Sign-In Summary

**Fresh installer passkey sign-in now reaches the discoverable options route, and the existing CI command exercises both generated-host configurations.**

## Performance

- **Duration:** About 2 hours across the execution and continuation turns.
- **Tasks:** 2
- **Files modified:** 10 task-owned files.

## Accomplishments

- Added a disposable fresh-host browser mode and a tagged test for the untouched passkey-primary action. The browser made exactly one same-origin POST with `{}`, received the existing JSON challenge with empty `allowCredentials`, and showed the existing canceled-operation status.
- Preserved both installer passkey imports and the complete DOMContentLoaded startup registration in generated `app.js`, with repeated-install assertions for idempotency.
- Made challenge issue and verification use the endpoint connection secret first, with the configured secret as fallback. Token purpose, max age, payload, session slots, and controller response remain unchanged.
- Wired the current generated-host acceptance command to select the passkeys-off suite, then run the passkeys-on tracer after the existing admin, confirmation, and revocation cases. Added a CI contract test for the route and selections.

## Verification

- Focused Task 1 gate: `git diff --check HEAD`, both smoke-script `bash -n` checks, formatter check, and the ordered ExUnit suite passed (74 tests, 0 failures).
- Focused challenge test passed (13 tests, 0 failures), covering connection-secret signing and verification, session consumption, and configured-secret fallback.
- `GITHUB_WORKSPACE="$PWD" scripts/ci/passkeys-default-smoke.sh --browser` passed against a fresh generated host. The `admin-generated` project listed and ran `generated passkey sign-in tries the untouched primary action`; the real response contained a challenge and an empty credential list.
- Task 2 gate passed: CI contract, confirmation contract, and Playwright ownership contract passed (14 tests, 0 failures). The passkeys-off list included its existing generated admin/auth cases and excluded the tagged passkey-on case; the generated-host confirmation list retained its existing journey.
- API coverage recheck: `node /Users/jon/.codex/gsd-core/bin/gsd-tools.cjs check api-coverage.verify-pre .planning/phases/272-generated-auth-inventory-and-sign-in --raw` returned `block: false`, `passed: true`, `detected: false`; no external-API coverage matrix is required.

## Task Commits

1. **Task 1: Try passkey sign-in on the untouched generated page** — `daa49e512` (`fix(272-01): wire generated passkey sign-in`)
2. **Task 2: Wire the two configurations into the owned acceptance command** — `7c053149d` (`feat(272-01): wire generated auth configurations into CI`)

## Issues Encountered

The first fresh-host tracer exposed three request-path defects: injected `app.js` dropped the passkey attachment import and startup callback; the browser sent an `Accept: application/json` header rejected with 406 by the generated HTML pipeline; and challenge signing used a nil configured secret despite the endpoint connection carrying its secret. The revised plan authorized these reproduced fixes. The rerun passed without changing endpoint, router, or response semantics.

The initial STATE.md position had no labeled plan counter, so `state.advance-plan` declined without writing. `state.begin-phase` then derived the next unexecuted plan from the on-disk summaries and recorded Phase 272 at Plan 2 of 3.

## Deviations from Plan

None. The three reproduced defects and their minimal fixes were added to the revised plan before implementation continued.

## User Setup Required

None. The browser tracer uses the repository's existing Playwright installation and a disposable local generated host.

## Next Phase Readiness

Plan 01 is complete. The passkeys-on tracer and the passkeys-off/confirmation selections are ready for the remaining Phase 272 inventory and interaction-coverage plans.

---
*Phase: 272-generated-auth-inventory-and-sign-in*
*Completed: 2026-11-22*

## Self-Check: PASSED

- Summary file exists at the declared plan output path.
- Task commits `daa49e512` and `7c053149d` are ancestors of the current HEAD.
