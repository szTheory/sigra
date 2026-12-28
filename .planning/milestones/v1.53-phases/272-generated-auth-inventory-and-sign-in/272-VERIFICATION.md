---
phase: 272-generated-auth-inventory-and-sign-in
verified: 2026-11-23T01:49:03Z
status: passed
score: 10/10 must-haves verified
covered_files:
  - .planning/phases/272-generated-auth-inventory-and-sign-in/272-01-PLAN.md
  - .planning/phases/272-generated-auth-inventory-and-sign-in/272-01-SUMMARY.md
  - .planning/phases/272-generated-auth-inventory-and-sign-in/272-02-PLAN.md
  - .planning/phases/272-generated-auth-inventory-and-sign-in/272-02-SUMMARY.md
  - .planning/phases/272-generated-auth-inventory-and-sign-in/272-02-task2-red-evidence.json
  - .planning/phases/272-generated-auth-inventory-and-sign-in/272-03-PLAN.md
  - .planning/phases/272-generated-auth-inventory-and-sign-in/272-03-SUMMARY.md
  - .planning/phases/272-generated-auth-inventory-and-sign-in/272-AUTH-EVIDENCE.json
  - .planning/phases/272-generated-auth-inventory-and-sign-in/272-AUTH-INVENTORY.md
  - .planning/phases/272-generated-auth-inventory-and-sign-in/deferred-items.md
  - .planning/phases/272-generated-auth-inventory-and-sign-in/validate_auth_inventory_test.exs
  - .planning/todos/completed/2026-11-13-passkey-options-email-existence-oracle.md
  - lib/sigra/install/injector.ex
  - lib/sigra/plug/passkey_challenge.ex
  - priv/templates/sigra.install/core/login_html.ex
  - priv/templates/sigra.install/passkeys/passkey_browser.js
  - scripts/ci/admin-acceptance-smoke.sh
  - scripts/ci/generated-auth-passkey-seed.exs
  - scripts/ci/passkeys-default-smoke.sh
  - test/example/assets/js/passkey_browser.js
  - test/example/priv/playwright/helpers/generatedAuthSignIn.ts
  - test/example/priv/playwright/tests/admin-generated.spec.ts
  - test/fixtures/install_golden/tree/lib/sigra_install_golden_tmp_web/controllers/session_html.ex
  - test/sigra/install/features/passkeys_js_test.exs
  - test/sigra/install/generated_passkey_sign_in_ci_contract_test.exs
  - test/sigra/plug/passkey_challenge_test.exs
covered_digest: "v4:sha256:ace123c5ab81899e1ef076ea96c27651fa1b2169c1b8948a81784e6504893c09"
behavior_unverified: 0
overrides_applied: 0
decision_coverage:
  honored: 0
  total: 0
  not_honored: []
---

# Phase 272: Generated Auth Inventory and Sign-In Verification Report

**Phase Goal:** Adopters can trace the current generated auth surfaces to their evidence and use the sign-in choices their host enables.
**Verified:** 2026-11-23T01:49:03Z
**Status:** passed
**Re-verification:** No — initial-mode verification; the prior no-gap report was stale after the keyboard-recovery test change.

## Goal Achievement

### Observable Truths

| # | Truth | Status | Evidence |
|---|---|---|---|
| 1 | Every emitted auth screen, route, supported installer branch, and runtime presentation/security branch is mapped to claim-level evidence with its evidence type and remaining high-risk gaps. | ✓ VERIFIED | `272-AUTH-INVENTORY.md` enumerates the routes, templates, gates, and seven installer branches. `validate_auth_inventory_test.exs` checks rendered topology, golden-router parity, evidence references, proof locations, and branch coverage; the focused run passed 6 tests. The five declared high-risk gaps have explicit Phase 273–275 or out-of-scope ownership. |
| 2 | A fresh passkeys-off host presents the expected blank sign-in controls, and keyboard disclosure, labels, focus, theme/reflow, and targeted accessibility checks remain intact. | ✓ VERIFIED | `GH-PASSKEY-OFF-FINAL-27203` records the fresh `--no-passkeys` host auth case passing. The test asserts the untouched email-link primary, keyboard disclosure order, visible label associations, unique IDs, theme/reflow, and scoped axe checks. |
| 3 | A fresh passkeys-on host shows the passkey primary action before input and sends an anonymous options request without an email identifier. | ✓ VERIFIED | `GH-PASSKEY-OPTIONS-27201` records one same-origin `POST /users/log_in/passkey/options` with `{}`, HTTP 200, a challenge, empty `allowCredentials`, and canceled feedback. The final passkeys-on receipt also passes the untouched-primary case. |
| 4 | The passkey-enabled visitor can reach configured alternate methods from the untouched screen by pointer or keyboard and can use them after passkey cancellation or unavailability. | ✓ VERIFIED | `GH-PASSKEY-RECOVERY-27202` and `GH-PASSKEY-ON-FINAL-27203` record passing recovery and disclosure cases. The final follow-up JUnit run also records `keyboard disclosure order supports recovery after a canceled passkey` passing: keyboard action → real options POST → canceled status → visible-focus reflow → disclosure → successful password session (6 tests, 0 failures). |
| 5 | Visible sign-in fields have the correct labels and associations, and their IDs remain unique in both compositions with alternates closed, open, and dismissed. | ✓ VERIFIED | `assertGeneratedSignInFields` checks exact labels, native `label.control`, stable IDs, selector uniqueness, and all page IDs including hidden descendants. Passkeys-off and passkeys-on cases exercise the disclosure states; their scoped receipts pass. |
| 6 | Unsupported, canceled, timed-out, and generic passkey outcomes retain their status copy, and the pending attempt leaves the polite status region and native disclosure usable. | ✓ VERIFIED | The six-case passkeys-on receipt records cancellation, unavailable, pending, timeout, and generic-error cases passing. The pending test holds the credential promise, checks the empty polite status and usable disclosure, then verifies canceled feedback. |
| 7 | Long host-provided text and passkey status remain readable at narrow width and 200% text size, without horizontal overflow or hidden keyboard focus, under Light, Dark, and System themes. | ✓ VERIFIED | The passkeys-on theme/reflow case passed in `GH-PASSKEY-ON-FINAL-27203`; `assertGeneratedSignInReflow` measures panel and viewport bounds, wrapping, control visibility, and focus ring at 320px/32px. The follow-up canceled-state run also passed that helper while keyboard focus remained on the passkey action. The recorded Plan 02 receipt reports scoped axe checks passing. |
| 8 | The owned CI entry point retains explicit passkeys-off, confirmation, revocation, and passkeys-on selections on fresh hosts. | ✓ VERIFIED | `.github/workflows/ci.yml` invokes `admin-acceptance-smoke.sh --test all`; the CI contract checks the passkeys-on handoff and retained confirmation/revocation selections. Separate passing fresh-host receipts cover off login, confirmation, on login, and the standalone revocation case. The attempted combined run is reported separately below and is not claimed as green. |
| 9 | The stale pending passkey-options record is closed only against the exact generated-host request receipt, while preserving its original resolution. | ✓ VERIFIED | The focused validator checks the completed note, exact `GH-PASSKEY-OPTIONS-27201` scenario fields, and absence of the stale pending duplicate; the validator run passed. |
| 10 | Example-app passkey evidence remains distinct from generated-host proof and cannot substitute for either required generated-host sign-in composition. | ✓ VERIFIED | `EXAMPLE-PASSKEY-CASES-27203` is typed `example_app`, names its own fixture/configuration, and records 4/4 passing. The inventory and evidence validator keep this receipt separate from the generated-host receipt IDs. |

**Score:** 10/10 truths verified (0 present, behavior-unverified)

### Required Artifacts

| Artifact | Expected | Status | Details |
|---|---|---|---|
| `scripts/ci/passkeys-default-smoke.sh` | Fresh passkeys-on generated-host browser runner | ✓ VERIFIED | Substantive install/boot/readiness and browser path; invoked by the recorded passing passkeys-on receipts and wired from the owned acceptance script. |
| `test/example/priv/playwright/tests/admin-generated.spec.ts` | Generated sign-in interactions and response assertions | ✓ VERIFIED | Contains six active `@generated-passkeys-on` cases plus the passkeys-off auth case; current Playwright listing confirms selection. The only current dirty edits in this file are two admin assertions outside these auth cases. |
| `test/sigra/install/generated_passkey_sign_in_ci_contract_test.exs` | CI configuration and test-selection contract | ✓ VERIFIED | Substantive assertions for workflow invocation, off/on routing, confirmation, revocation, and the passkey-on handoff; passing recorded source/contract receipt. |
| `test/example/priv/playwright/helpers/generatedAuthSignIn.ts` | Shared label/ID and reflow checks | ✓ VERIFIED | Checks label association, unique IDs across hidden descendants, panel/viewport bounds, wrapping, and focus visibility; imported by the generated-host spec. |
| `scripts/ci/generated-auth-passkey-seed.exs` | Disposable confirmed account for recovery | ✓ VERIFIED | Seed script is invoked by the passkeys-on browser mode for the fresh disposable host; recovery receipt reports successful password sessions. |
| `.planning/phases/272-generated-auth-inventory-and-sign-in/272-AUTH-INVENTORY.md` | Adopter-readable route, branch, evidence, and gap map | ✓ VERIFIED | Substantive inventory covers core, controller mode, organizations, passkeys, admin, optional API/JWT, runtime gates, and follow-up gaps. |
| `.planning/phases/272-generated-auth-inventory-and-sign-in/272-AUTH-EVIDENCE.json` | Typed evidence catalog with exact claims and results | ✓ VERIFIED | Valid JSON; generated-host, source-contract, example-app, and HTTP-only types remain distinct. Required scoped receipts are passing; the broad-lane failure is separately marked `partial_failure`. |
| `.planning/phases/272-generated-auth-inventory-and-sign-in/validate_auth_inventory_test.exs` | Reconciliation and evidence/TODO contract | ✓ VERIFIED | Direct focused run: 6 tests, 0 failures; validates route topology, receipt qualification, and TODO closure. |

**Artifacts:** 8/8 verified.

### Key Link Verification

| From | To | Via | Status | Details |
|---|---|---|---|---|
| `.github/workflows/ci.yml` | `scripts/ci/admin-acceptance-smoke.sh` | Owned job invokes `--test all` | ✓ WIRED | Workflow invocation is present; the CI contract asserts it. |
| `scripts/ci/admin-acceptance-smoke.sh` | `scripts/ci/passkeys-default-smoke.sh` | All-mode handoff after passkeys-off, confirmation, and revocation steps | ✓ WIRED | Script has the passkeys-on handoff and `set -euo pipefail`. The attempted all-mode run stopped before that handoff because the passkeys-off/admin batch failed; separate scoped passkeys-on proof is recorded. |
| `admin-generated.spec.ts` | Generated `SessionController.passkey_authentication_options` | Same-origin options POST from the fresh generated host | ✓ WIRED | Browser assertion captures the request and response; the generated route/controller emits the challenge and empty credential list. |
| `admin-generated.spec.ts` | `core/login_html.ex` | Fresh generated host renders real controller page and labels | ✓ WIRED | Tests navigate to `/users/log_in` and assert the exact controls and associations rendered by the installer template. |
| `passkeys-default-smoke.sh` | `generated-auth-passkey-seed.exs` | Disposable host account seed before recovery cases | ✓ WIRED | Seed is run only in browser mode against the unique temporary host/database. |
| `admin-generated.spec.ts` | `passkeys/passkey_browser.js` | Generated browser helper invokes options request and updates status | ✓ WIRED | The real generated JavaScript/request remains in path; only the browser credential boundary is controlled for cancellation/unavailability. |
| `272-AUTH-INVENTORY.md` | Installer feature injections and golden router | Validator parses actual rendered topology across supported branches | ✓ WIRED | Three topology-tagged assertions are in the passing validator run; branch reconciliation checks in both directions. |
| `272-AUTH-INVENTORY.md` | `272-AUTH-EVIDENCE.json` | Stable evidence IDs resolve to qualified receipts | ✓ WIRED | Validator rejects malformed/dangling references and validates the required receipt set. |
| Completed passkey-options TODO | `272-AUTH-EVIDENCE.json` | Exact untouched-primary generated-host receipt | ✓ WIRED | Validator confirms the completed note preserves its resolution and the receipt has the exact POST/body/status/challenge outcome. |

**Wiring:** 9/9 links verified. The automated key-link heuristic did not understand these generated-host/evidence-file relationships; each connection was traced through the script, browser test, source contract, and passing validator.

### Data-Flow Trace (Level 4)

| Artifact | Data variable | Source | Produces real data | Status |
|---|---|---|---|---|
| Generated passkey sign-in | `options` response and `data-passkey-login-status` | Fresh host route → `SessionController.passkey_authentication_options` → `Sigra.Plug.PasskeyChallenge` | Yes; real HTTP 200 challenge with empty credential list, then browser-controlled canceled/unavailable outcomes | ✓ FLOWING |
| Generated sign-in page | Rendered labels, controls, and disclosure state | Installer-generated `login_html.ex` and host runtime configuration | Yes; fresh-host browser receipts verify the actual rendered controls and interactions | ✓ FLOWING |
| Auth inventory | Evidence ID references and branch topology | Rendered installer feature injections, installed golden router, and typed JSON receipts | Yes; the validator checks both topology and every required evidence reference | ✓ FLOWING |

### Behavioral Spot-Checks

| Behavior | Command/evidence | Result | Status |
|---|---|---|---|
| Passkeys-off sign-in and keyboard disclosure | `GH-PASSKEY-OFF-FINAL-27203` | Fresh-host auth case passed; receipt also records standalone revocation success. | ✓ PASS |
| Confirmation journey | `GH-CONFIRMATION-FINAL-27203` | Fresh-host confirmation passed 1/1. | ✓ PASS |
| Passkeys-on primary and alternate recovery | `GH-PASSKEY-ON-FINAL-27203` | Fresh-host tagged cases passed 6/6, no skips. | ✓ PASS |
| Keyboard recovery after canceled passkey | `test/example/priv/playwright/playwright-report/generated-passkeys-on-sigrapasskeysdefaultrjDM1U.xml` | Latest fresh generated-host run passed 6/6; this case asserts canceled feedback, focus-visible reflow, keyboard disclosure, and successful password sign-in. | ✓ PASS |
| Example-app passkey cases | `EXAMPLE-PASSKEY-CASES-27203` | Separate example-app lane passed 4/4; not used as generated-host evidence. | ✓ PASS |
| Inventory/evidence contract | `mix test .planning/phases/272-generated-auth-inventory-and-sign-in/validate_auth_inventory_test.exs` | 6 tests, 0 failures. Mix warned this explicitly invoked phase test is outside configured test discovery; direct invocation succeeded. | ✓ PASS |
| Combined `--test all` acceptance lane | Recorded `admin_acceptance_all` diagnostic | **Failed, not passed:** exit 1, 6 passed, 2 failed, 1 skipped. The failing assertions were `generated host admin shell renders on desktop and mobile` (expected admin overview link absent) and `generated host admin denial responses show explicit copy` (expected organization header absent). This run stopped before confirmation and passkeys-on handoff; those required slices have their own passing receipts above. These two admin-only failures are deferred to the separate admin UI work. | ✗ FAIL — deferred/out of Phase 272 scope |

The four focused Playwright `--list` checks succeeded and enumerate 6 passkeys-on cases, 9 passkeys-off/admin cases, 1 confirmation case, and 4 example-app cases. They establish test selection only; passing behavior is credited from the recorded receipts above.

### Probe Execution

Not applicable. Phase 272 declares no probe-based acceptance command; its HTTP-only reference remains explicitly separate from browser evidence.

### Requirements Coverage

| Requirement | Source plan | Description | Status | Evidence |
|---|---|---|---|---|
| AUTHUI-01 | 272-03 | Map every emitted auth surface and supported configuration to its actual evidence class and expose high-risk gaps. | ✓ SATISFIED | Inventory plus passing topology/evidence validator and typed receipts. |
| AUTHUI-05 | 272-01, 272-02, 272-03 | Fresh-host browser proof for passkeys-off/on sign-in, primary passkey action, alternates, labels, and unique IDs. | ✓ SATISFIED | Separate passing passkeys-off, passkeys-on, and confirmation receipts; example-app receipt remains separate. |

No requirements assigned to Phase 272 are orphaned. `REQUIREMENTS.md` maps only AUTHUI-01 and AUTHUI-05 to this phase.

### Test Quality Audit

| Test file | Linked requirement | Active proof | Skipped | Circular | Assertion level | Verdict |
|---|---|---|---|---|---|---|
| `admin-generated.spec.ts` | AUTHUI-05 | Fresh generated-host interaction and value assertions; receipts record off/on outcomes | No skip in auth cases | None found | Behavioral/value | Sufficient |
| `passkeys_js_test.exs`, `passkey_challenge_test.exs` | AUTHUI-05 | Installer attachment/idempotency and challenge-secret regression checks | None found | None found | Value/behavioral | Sufficient; passing receipts in Plan 01 summary |
| `generated_passkey_sign_in_ci_contract_test.exs` | AUTHUI-05 | Workflow command and mode selection assertions | None found | None found | Contract/value | Sufficient for wiring only |
| `validate_auth_inventory_test.exs` | AUTHUI-01, AUTHUI-05 | Branch topology, evidence qualification, and TODO closure | None found | None found | Value/contract | Sufficient; current direct run passed |
| `passkey-login.spec.ts`, `passkey-options.spec.ts`, `passkeys-hooks.spec.ts` | AUTHUI-05 evidence boundary | Four example-app cases recorded separately | None in selected list | None found | Behavioral/value | Sufficient for example-app claims only |

The six selected auth cases are active and the latest JUnit run records zero skipped cases. The only `test.skip` declaration found in the combined spec is the unrelated revoked-admin case, which is intentionally enabled by the smoke runner after revocation; its separate scoped receipt passed. The all-mode diagnostic's skip is not counted as a pass.

### Decision Coverage

No trackable decisions were present in `272-CONTEXT.md`; the decision-coverage gate returned `skipped: true`, `total: 0`, `honored: 0`.

### Anti-Patterns Found

| File | Line | Pattern | Severity | Impact |
|---|---|---|---|---|
| `test/example/priv/playwright/tests/admin-generated.spec.ts` | Recorded diagnostic | Admin overview-link assertion failed in broad acceptance run | ⚠️ Deferred failure | Admin-only assertion; explicitly not counted as passed and not a Phase 272 auth criterion. |
| `test/example/priv/playwright/tests/admin-generated.spec.ts` | Recorded diagnostic | Admin denial organization-header assertion failed in broad acceptance run | ⚠️ Deferred failure | Admin-only assertion; explicitly not counted as passed and not a Phase 272 auth criterion. |

No unreferenced `TBD`, `FIXME`, or `XXX` debt markers, product placeholders, or empty implementation stubs were found in the phase implementation paths. The `return null` matches are in installer test harness callbacks, not user-visible production paths.

### Human Verification Required

None. The phase acceptance criteria are covered by deterministic fresh-host browser receipts and source/evidence contracts, consistent with the project's automation-first verification policy.

### Gaps Summary

No Phase 272 goal or requirement gaps were found. AUTHUI-01 and AUTHUI-05 are supported by the passing scoped receipts and current source contracts. The broad `--test all` lane is **not green**: its two admin-only assertions failed and are explicitly deferred; the run stopped before its later steps. No result from that combined lane is presented as a pass. Remaining generated-auth risks are listed in the inventory with their follow-up owners.

---

_Verified: 2026-11-23T01:49:03Z_
_Verifier: the agent (gsd-verifier)_
