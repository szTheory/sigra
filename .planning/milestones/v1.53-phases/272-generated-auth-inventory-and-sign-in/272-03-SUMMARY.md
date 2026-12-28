---
phase: 272-generated-auth-inventory-and-sign-in
plan: 03
subsystem: auth
tags: [generated-host, passkeys, installer, route-topology, evidence]
requires:
  - phase: 272-01
    provides: [fresh generated-host passkey options trace, passkeys-on browser receipt]
  - phase: 272-02
    provides: [generated-host recovery and alternate-method coverage]
provides:
  - Adopter-readable inventory of generated auth routes, screens, gates, and option branches
  - Typed machine-readable evidence catalog with source and fixture identity
  - Source-backed reconciliation of the duplicate passkey-options TODO
affects: [AUTHUI-01, AUTHUI-05, phases 273-275]
actuals:
  tokens: 24695
  tasks: 3
  commits: 3
commits: 3
plan_head_before: be41dae0307c66df3cf8abbd4f5f7adc55a42752
plan_head_after: cd390e7fcfe609a3878b92a1f31b39fcf96a962e
tech-stack:
  added: []
  patterns:
    - Reconcile route topology from rendered installer feature injections and the installed golden router
    - Keep generated-host, source-contract, example-app, and HTTP-only evidence distinct
key-files:
  created:
    - .planning/phases/272-generated-auth-inventory-and-sign-in/272-AUTH-INVENTORY.md
    - .planning/phases/272-generated-auth-inventory-and-sign-in/272-AUTH-EVIDENCE.json
    - .planning/phases/272-generated-auth-inventory-and-sign-in/validate_auth_inventory_test.exs
  modified:
    - .planning/todos/completed/2026-11-13-passkey-options-email-existence-oracle.md
    - .planning/todos/pending/2026-11-13-passkey-options-email-existence-oracle.md (deleted)
    - .planning/phases/272-generated-auth-inventory-and-sign-in/272-03-SUMMARY.md
key-decisions:
  - Treat installer route emission and runtime presentation/security gates as separate claims with separate evidence.
  - Close the stale pending TODO only against the committed fresh generated-host request receipt with the empty request body.
  - Keep the admin all-lane failures explicit and deferred; use the passing, independently selected auth slices for the Phase 272 sign-in claims.
patterns-established:
  - Stable evidence IDs must resolve from inventory prose into machine-readable receipts and existing source paths.
  - A generated-host browser receipt must name its install configuration, fresh fixture, source fingerprint, command, and scenario outcomes.
requirements-completed: [AUTHUI-01, AUTHUI-05]
coverage:
  - id: D1
    description: Installer auth inventory covers route topology and supported feature-option branches.
    requirement: AUTHUI-01
    verification:
      - kind: unit
        ref: .planning/phases/272-generated-auth-inventory-and-sign-in/validate_auth_inventory_test.exs#all installer branches reconcile with rendered route topology and the installed golden router
        status: pass
    human_judgment: false
  - id: D2
    description: Generated-host passkeys-off login, confirmation, and passkeys-on sign-in have distinct passing receipts; example-app passkey cases remain separate.
    requirement: AUTHUI-05
    verification:
      - kind: automated_ui
        ref: .planning/phases/272-generated-auth-inventory-and-sign-in/272-AUTH-EVIDENCE.json#GH-PASSKEY-OFF-FINAL-27203
        status: pass
      - kind: automated_ui
        ref: .planning/phases/272-generated-auth-inventory-and-sign-in/272-AUTH-EVIDENCE.json#GH-CONFIRMATION-FINAL-27203
        status: pass
      - kind: automated_ui
        ref: .planning/phases/272-generated-auth-inventory-and-sign-in/272-AUTH-EVIDENCE.json#GH-PASSKEY-ON-FINAL-27203
        status: pass
      - kind: automated_ui
        ref: .planning/phases/272-generated-auth-inventory-and-sign-in/272-AUTH-EVIDENCE.json#EXAMPLE-PASSKEY-CASES-27203
        status: pass
    human_judgment: false
  - id: D3
    description: The completed passkey-options TODO retains its original resolution and points to the exact generated-host request evidence.
    requirement: AUTHUI-05
    verification:
      - kind: unit
        ref: .planning/phases/272-generated-auth-inventory-and-sign-in/validate_auth_inventory_test.exs#the completed passkey-options TODO preserves its resolution and exact generated-host receipt
        status: pass
    human_judgment: false
duration: 62min
completed: 2026-11-22
status: complete
---

# Phase 272 Plan 03: Generated Auth Inventory and Sign-In Summary

**Installer auth routes now reconcile with seven rendered option branches and typed browser evidence, with the stale passkey-options TODO closed from the exact fresh-host request.**

## Performance

- **Duration:** 1h 1m 43s
- **Started:** 2026-11-22T22:32:19Z
- **Completed:** 2026-11-22T23:34:02Z
- **Tasks:** 3
- **Files modified:** 5 unique plan paths

## Accomplishments

- Added a readable inventory and JSON catalog that reconcile the actual Core, Organizations, Passkeys, and Admin router injections against seven supported installer branches and the installed host golden router.
- Captured exact source, configuration, fixture, command, and named outcomes for the passkeys-off login, confirmation, passkeys-on login, and separate example-app passkey cases. The example-app WebAuthn result is not used as generated-host proof.
- Added inventory checks for duplicate/missing/stale route keys, evidence ID resolution, proof paths, browser-receipt qualification, and negative controls for mismatched or malformed evidence.
- Retired the duplicate pending passkey-options TODO only after verifying the committed 272-01 receipt contains one `POST /users/log_in/passkey/options` with `{}`, HTTP 200, empty `allowCredentials`, and canceled feedback. The completed copy preserves the 2026-11-20 resolution and unique phase history.

## Verification

- Topology and evidence preflight: `mix test .planning/phases/272-generated-auth-inventory-and-sign-in/validate_auth_inventory_test.exs test/sigra/planning/phase_234_playwright_inventory_contract_test.exs test/sigra/install/generated_passkey_sign_in_ci_contract_test.exs test/sigra/install/generated_confirmation_ci_contract_test.exs test/sigra/install/asset_parity_test.exs --exclude auth_inventory_final` — **52 tests, 0 failures**.
- Final inventory/evidence validator: `mix test .planning/phases/272-generated-auth-inventory-and-sign-in/validate_auth_inventory_test.exs --exclude auth_inventory_todo` — **5 tests, 0 failures**. TODO closure gate with `--only auth_inventory_todo` — **1 test, 0 failures**.
- Runtime capability source gate: `mix test test/sigra/install/generated_capability_gates_test.exs` — **4 tests, 0 failures**.
- Playwright selection preflight listed **6** passkeys-on cases, **9** passkeys-off/admin cases, **1** confirmation case, and **4** example-app passkey cases.
- Fresh generated-host auth-only and revocation checks passed **1/1 each**; fresh generated-host confirmation passed **1/1**; passkeys-on passed **6/6**; the separate example-app passkey lane passed **4/4**. The example host was stopped and its task-created database was dropped after the run.
- `git diff --check`, both smoke-script `bash -n` checks, JSON parsing, and validator formatting checks passed.
- The required `scripts/ci/admin-acceptance-smoke.sh --test all` lane was attempted. After Chromium launch permission was granted, the passkeys-off/admin batch returned **6 passed, 2 failed, 1 skipped**. The exact two failures and all named outcomes are retained in `272-AUTH-EVIDENCE.json` under `verification_diagnostics`; this lane is not reported as green.

## Task Commits

1. **Task 1: Connect an adopter inventory entry to the installer and its evidence** — `2c365af68` (`docs(272-03): trace passkey options to generated-host proof`)
2. **Task 2: Reconcile every auth surface and verify the evidence matrix** — `ebe763fcf` (`docs(272-03): reconcile generated auth inventory evidence`)
3. **Task 3: Reconcile the stale passkey-options TODO using generated-host proof** — `cd390e7fc` (`docs(272-03): close verified passkey options TODO`)

The summary, uppercase STATE.md, ROADMAP.md, and REQUIREMENTS.md will be captured in the separate plan metadata commit after the required state updates.

## Files Created/Modified

- `.planning/phases/272-generated-auth-inventory-and-sign-in/272-AUTH-INVENTORY.md` — adopter-facing route, configuration, gate, and remaining-gap lookup.
- `.planning/phases/272-generated-auth-inventory-and-sign-in/272-AUTH-EVIDENCE.json` — typed case receipts, topology data, source fingerprints, and the non-passing full-lane diagnostic.
- `.planning/phases/272-generated-auth-inventory-and-sign-in/validate_auth_inventory_test.exs` — source-derived topology, evidence integrity, and TODO closure contract.
- `.planning/todos/completed/2026-11-13-passkey-options-email-existence-oracle.md` — retained the old resolution and added the generated-host proof link.
- `.planning/todos/pending/2026-11-13-passkey-options-email-existence-oracle.md` — deleted after the exact receipt assertion passed.

## Decisions Made

- Route output is derived from rendered feature injections and compared in both directions; runtime/UI claims remain separate from route existence.
- Generated-host, source-contract, example-app, and HTTP-only evidence cannot substitute for one another.
- Passkey request/cancellation evidence supports the options contract, not successful generated-host enrollment or WebAuthn completion.
- The two admin shell assertions from the combined acceptance lane remain deferred to the existing admin UI work; no unrelated admin/Storybook files were changed.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] The route AST walker did not descend through top-level keyword-list tuples**
- **Found during:** Task 1 (connect the passkey-options inventory row)
- **Issue:** The first topology gate missed injected routes nested in keyword-list AST nodes.
- **Fix:** Extended the route walker to traverse the tuple values and preserve route/scope context.
- **Files modified:** `.planning/phases/272-generated-auth-inventory-and-sign-in/validate_auth_inventory_test.exs`
- **Verification:** Topology gate passed for the passkey route and all seven installer branches.
- **Committed in:** `2c365af68`

**2. [Rule 1 - Bug] Corrected the TODO contract's module-attribute declaration**
- **Found during:** Task 3 (passkey-options TODO closure)
- **Issue:** The first closure-test draft split a module attribute from its value, leaving the path unset.
- **Fix:** Kept the `Path.join/2` expression in the attribute declaration.
- **Files modified:** `.planning/phases/272-generated-auth-inventory-and-sign-in/validate_auth_inventory_test.exs`
- **Verification:** `--only auth_inventory_todo` passed 1 test with 0 failures.
- **Committed in:** `cd390e7fc`

**Total deviations:** 2 auto-fixed (2 Rule 1 bugs). The fixes were limited to the plan's validator. The two admin UI assertions remain outside this plan and are recorded separately below.

## Deferred Issues

The full `--test all` acceptance lane did not pass. `generated host admin shell renders on desktop and mobile` failed because its expected admin overview link was absent; `generated host admin denial responses show explicit copy` failed because the expected organization header was absent. Six other cases passed and one revocation case was skipped in that batch; the standalone revocation check passed. The detailed outcomes are in `272-AUTH-EVIDENCE.json` under `verification_diagnostics`. These admin assertions intersect the pre-existing dirty admin/Storybook work and were not changed in this auth inventory plan. A clean combined admin acceptance result remains outstanding before anyone claims that full lane is green.

## Issues Encountered

The initial sandboxed full-lane attempt could not launch Chromium because macOS denied the browser bootstrap. The same command was rerun with local browser launch permission; it then reached assertions and exposed the two admin-only failures documented above. All required auth-only, confirmation, passkeys-on, and example-app slices passed independently.

## User Setup Required

None. No external service configuration is required.

## Next Phase Readiness

The AUTHUI-01 inventory and AUTHUI-05 sign-in evidence are ready for phase verification. Registration/recovery, token lifecycle, MFA/enrollment, session/sudo, and organization/admin configuration gaps remain assigned to Phases 273–275. The unrelated combined admin acceptance failures must be resolved in the existing admin UI scope before describing that broader lane as green.

---
*Phase: 272-generated-auth-inventory-and-sign-in*
*Completed: 2026-11-22*

## Self-Check: PASSED

The inventory, evidence JSON, validator, summary, and completed TODO are present; the pending duplicate is absent; and all three task commits are ancestors of HEAD. `gsd_run check evaluation-scope --plan 272-03 --commits-only --raw` returned `resolved` with no missing, outside-union, or unreachable commits.
