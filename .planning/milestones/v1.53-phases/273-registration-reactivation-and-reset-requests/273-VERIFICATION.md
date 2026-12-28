---
phase: 273-registration-reactivation-and-reset-requests
verified: 2026-11-23T21:10:04Z
status: passed
score: 10/10 must-haves verified
covered_files:
  - .github/workflows/ci.yml
  - .planning/phases/273-registration-reactivation-and-reset-requests/273-01-PLAN.md
  - .planning/phases/273-registration-reactivation-and-reset-requests/273-01-SUMMARY.md
  - .planning/phases/273-registration-reactivation-and-reset-requests/273-02-PLAN.md
  - .planning/phases/273-registration-reactivation-and-reset-requests/273-02-SUMMARY.md
  - .planning/phases/273-registration-reactivation-and-reset-requests/273-03-PLAN.md
  - .planning/phases/273-registration-reactivation-and-reset-requests/273-03-SUMMARY.md
  - .planning/phases/273-registration-reactivation-and-reset-requests/273-AUTH-EVIDENCE.json
  - .planning/phases/273-registration-reactivation-and-reset-requests/273-REVIEW-DISPOSITION.md
  - .planning/phases/273-registration-reactivation-and-reset-requests/273-REVIEW.md
  - .planning/phases/273-registration-reactivation-and-reset-requests/273-SECURITY.md
  - .planning/phases/273-registration-reactivation-and-reset-requests/273-UI-REVIEW.md
  - .planning/phases/273-registration-reactivation-and-reset-requests/273-VALIDATION.md
  - .planning/phases/273-registration-reactivation-and-reset-requests/deferred-items.md
  - lib/sigra/auth.ex
  - lib/sigra/install/features/core.ex
  - priv/templates/sigra.install/core/login_html.ex
  - priv/templates/sigra.install/core/reactivation_live.ex
  - priv/templates/sigra.install/core/registration_controller.ex
  - priv/templates/sigra.install/core/registration_html.ex
  - priv/templates/sigra.install/core/registration_live.ex
  - priv/templates/sigra.install/core/reset_password_html.ex
  - priv/templates/sigra.install/core/settings_live.ex
  - priv/templates/sigra.install/core/sigra_auth.css
  - priv/templates/sigra.install/core/sigra_auth_components.ex
  - scripts/ci/generated-public-auth-reactivation-seed.exs
  - scripts/ci/generated-public-auth-recovery.exs
  - scripts/ci/generated-public-auth-smoke.sh
  - scripts/ci/generated-recovery-dispatcher.ex.eex
  - scripts/ci/generated-reset-password-probe.exs
  - scripts/ci/install-smoke.sh
  - test/example/priv/playwright/playwright.config.ts
  - test/example/priv/playwright/spec-ownership.json
  - test/example/priv/playwright/tests/generated-public-auth.spec.ts
  - test/fixtures/install_golden/tree/lib/sigra_install_golden_tmp_web/components/sigra_auth_components.ex
  - test/fixtures/install_golden/tree/lib/sigra_install_golden_tmp_web/controllers/reset_password_html.ex
  - test/fixtures/install_golden/tree/lib/sigra_install_golden_tmp_web/controllers/session_html.ex
  - test/fixtures/install_golden/tree/lib/sigra_install_golden_tmp_web/live/reactivation_live.ex
  - test/fixtures/install_golden/tree/lib/sigra_install_golden_tmp_web/live/registration_live.ex
  - test/fixtures/install_golden/tree/lib/sigra_install_golden_tmp_web/live/settings_live.ex
  - test/fixtures/install_golden/tree/lib/sigra_install_golden_tmp_web/router.ex
  - test/fixtures/install_golden/tree/priv/static/assets/sigra_auth.css
  - test/sigra/install/auth_ui_contract_test.exs
  - test/sigra/install/features/core_test.exs
covered_digest: "v4:sha256:a99f17ff963f3fee7725a07326c3a6fab044127903edd989ea0daf79707cb2ea"
behavior_unverified: 0
overrides_applied: 0
decision_coverage:
  honored: 0
  total: 0
  not_honored: []
deferred:
  - truth: "Final account-deletion execution still reads audit_schema from a Sigra.Config struct with get_in/2."
    addressed_in: "Phase 275"
    evidence: "Phase 273 deferred-items.md assigns this to lifecycle work; Phase 275 success criterion 3 covers destructive-account controls and resulting deletion state."
---

# Phase 273: Registration, Reactivation, and Reset Requests — Verification Report

**Phase Goal:** A visitor can start account creation or recovery from a fresh host and tell what happened and what to do next.
**Verified:** 2026-11-23T21:10:04Z
**Status:** passed
**Verification refresh:** After the committed receipt fingerprint correction; no source or test rerun.

## Goal Achievement

### Observable Truths

| # | Truth | Status | Evidence |
|---|---|---|---|
| 1 | A first-time visitor can find registration from sign-in, try it before typing, correct a rejected submission, and reach confirmation instructions. | ✓ VERIFIED | The generated-host `@registration` case starts at `/users/log_in`, follows the visible link, checks required and server-rejected input recovery, submits valid details, and checks generic confirmation guidance plus local confirmation mail. The case passed in all four configurations. |
| 2 | Registration works in LiveView and controller-only hosts with passkeys on and off, and emitted labels, optional enrollment, and IDs match the configuration. | ✓ VERIFIED | Current spec checks `phx-submit` versus real document POST, passkey checkbox presence/absence and native label association, email/password labels, and unique IDs. The four matrix receipts report one passing registration case per mode. |
| 3 | Registration error/success feedback, keyboard focus, narrow reflow, theme behavior, and post-interaction accessibility remain usable. | ✓ VERIFIED | The named browser case asserts native required-field focus, visible alert/status and feedback colors, 320px/200% reflow, Light/Dark/System focus, unique IDs, and targeted axe. The final UI review records 24/24; current source/golden auth UI recheck is recorded as 21/0. |
| 4 | A returning account in the grace period sees its date and both choices; keeping it restores settings access with feedback, and an inapplicable action provides a useful next step. | ✓ VERIFIED | The LiveView notice renders the scheduled date and keep/sign-out actions from the authenticated current scope. The browser cases assert the keep-account success and restored settings, plus active-account guidance without a false schedule or cancel action. Both LiveView/passkey configurations passed. |
| 5 | Signing out ends the session while leaving the deletion schedule intact. | ✓ VERIFIED | The named browser case activates sign-out by keyboard, observes the normal POST with `_method=delete`, verifies gated settings redirects to sign-in, then signs in again and confirms the schedule remains. It passed in both LiveView modes. |
| 6 | Reactivation is absent from controller-only installs, while the LiveView route provides accurate accessible recovery guidance for an active account. | ✓ VERIFIED | `Core.router_injection/3` emits the authenticated lifecycle route and active-account plug only for LiveView. `core_test.exs` asserts those elements are absent under `--no-live`; the live browser case verifies status, next action, keyboard focus, unique IDs, and axe. |
| 7 | A visitor can discover reset from sign-in, recover from invalid email, and see an actionable next step. | ✓ VERIFIED | `login_html.ex` renders the visible reset link; the browser case activates it by keyboard from untouched sign-in, tests required and malformed addresses, then checks the generic status on the sign-in page. LiveView and controller submissions are separately asserted. |
| 8 | Known and unknown reset addresses receive equivalent visible outcomes in all four configurations, and a known request delivers through the local durable path. | ✓ VERIFIED | Isolated contexts compare normalized path and status for known/unknown addresses. The known address is observed in the mailbox after the generated recovery worker processes the queued encrypted request. All four mode receipts pass with no skips. |
| 9 | Reset form labels, IDs, focus, narrow reflow, and targeted axe remain sound after validation and acknowledgement. | ✓ VERIFIED | Current spec checks native label association, unique IDs, keyboard correction, 320px/200% reflow, and targeted axe at malformed and acknowledgement states; the same checks run for both host modes. |
| 10 | Current receipts distinguish browser behavior from the controller-mode source boundary. | ✓ VERIFIED | Tracked `273-AUTH-EVIDENCE.json` contains four sanitized generated-host receipts and a separate `source_contract` topology claim for the controller reactivation boundary. |

**Score:** 10/10 truths verified (0 present, behavior-unverified)

## Deferred Items

| # | Item | Addressed In | Evidence |
|---|---|---|---|
| 1 | `Sigra.Auth.execute_deletion/3` still accesses `audit_schema` through `get_in/2` on `%Sigra.Config{}`; final deletion execution was outside this phase's registration/reset/reactivation goal. | Phase 275 | Phase 275 success criterion 3 covers destructive-account controls and resulting deletion state; Phase 273's deferred-items ledger calls out this lifecycle follow-up. |

## Decision Coverage

The GSD decision-coverage gate found no trackable `<decisions>` entries in `273-CONTEXT.md` (0/0). No decision was omitted from the shipped artifacts.

## Required Artifacts

| Artifact | Expected | Status | Details |
|---|---|---|---|
| `scripts/ci/generated-public-auth-smoke.sh` | Fresh generated-host matrix runner | ✓ VERIFIED | Exists and substantive; allowlists arguments, generates run-owned app/DB/port/report roots, installs the selected options, checks the real sign-in page, selects the explicit Playwright project/spec, and cleans only its run-owned resources. |
| `test/example/priv/playwright/tests/generated-public-auth.spec.ts` | Registration, reset, and reactivation browser proof | ✓ VERIFIED | Named flows exercise rendered forms, handlers, validation, real local delivery, state changes, IDs, labels, focus, reflow, themes, and axe. |
| `test/example/priv/playwright/spec-ownership.json` | Exact browser owner and lane | ✓ VERIFIED | The sorted entry names the literal spec, `generated_admin_playwright_smoke` job, project, and direct command marker. |
| `scripts/ci/generated-recovery-dispatcher.ex.eex` | Durable generated-host dispatcher | ✓ VERIFIED | Substantive Postgres enqueue and transactional encrypted checkpoint; it persists the job identity and outcome rather than returning a static acknowledgement. |
| `scripts/ci/generated-public-auth-recovery.exs` | Disposable reset fixture processing | ✓ VERIFIED | Restricts to dev, checks run/database/host identity, seeds a synthetic confirmed account, starts the worker, calls `Sigra.Recovery.process_request/4`, and signals readiness only after initialization. |
| `scripts/ci/generated-public-auth-reactivation-seed.exs` | Run-owned lifecycle fixtures | ✓ VERIFIED | Restricts to dev, validates run-owned paths/database/emails, creates separate scheduled and active users, and confirms the configured grace period. |
| `.planning/phases/273-registration-reactivation-and-reset-requests/273-AUTH-EVIDENCE.json` | Sanitized browser and source-contract receipts | ✓ VERIFIED | Tracked machine-readable evidence records four configurations, fourteen passing cases, no skipped cases, and the controller route boundary separately. |
| `priv/templates/sigra.install/core/registration_controller.ex` and `registration_html.ex` | Controller-only registration route behavior | ✓ VERIFIED | Installer emits these for `--no-live`; controller calls the generated registration API, delivers confirmation, returns generic acknowledgement for new/duplicate accounts, and rerenders invalid input. |
| `priv/templates/sigra.install/core/login_html.ex` and `reset_password_html.ex` | Reset discovery and controller form | ✓ VERIFIED | The sign-in template exposes the reset link before typing; the controller template binds the email field and exposes a labeled submit/return path. |
| `priv/templates/sigra.install/core/reactivation_live.ex`, `settings_live.ex`, and `lib/sigra/auth.ex` | Authenticated lifecycle rendering and mutations | ✓ VERIFIED | The route reads current persisted user state; cancellation uses the existing scoped API, renders flash feedback, and returns to settings. |
| `.github/workflows/ci.yml` | Owned CI selection | ✓ VERIFIED | The existing generated-host job invokes the matrix step after browser setup even if admin acceptance fails, then preserves both results. |

## Key Link Verification

| From | To | Via | Status | Details |
|---|---|---|---|---|
| `.github/workflows/ci.yml` | `scripts/ci/generated-public-auth-smoke.sh` | Named matrix step in the existing job | WIRED | GSD key-link query confirmed the source reference. |
| `scripts/ci/generated-public-auth-smoke.sh` | `tests/generated-public-auth.spec.ts` | Strict literal spec allowlist and `$SPEC` passed to the dedicated Playwright project | WIRED | GSD's static matcher did not resolve the variable indirection; manual trace confirmed the allowlist, argument handoff, config project, and runtime receipts. |
| `scripts/ci/generated-public-auth-smoke.sh` | `scripts/ci/generated-public-auth-recovery.exs` | Reset/full-mode startup, run-owned readiness file | WIRED | GSD key-link query confirmed the source reference; startup waits for fixture initialization before accepting the generated host as ready. |
| `scripts/ci/generated-public-auth-smoke.sh` | `scripts/ci/generated-public-auth-reactivation-seed.exs` | Live-mode fixture setup | WIRED | GSD key-link query confirmed the source reference; controller mode does not seed reactivation users. |
| `test/example/priv/playwright/tests/generated-public-auth.spec.ts` | `priv/templates/sigra.install/core/login_html.ex` | Rendered sign-in action and reset link | WIRED | The browser test navigates to the generated host, asserts the rendered registration/reset links and routes, and receipts pass. GSD's import-based matcher cannot see this runtime coupling. |
| `test/example/priv/playwright/tests/generated-public-auth.spec.ts` | `priv/templates/sigra.install/core/reactivation_live.ex` | Authenticated session, gated settings route, event and logout | WIRED | The browser uses an ordinary password session and `/users/settings`; route injection connects to this LiveView and receipts cover the resulting state transitions. |
| `priv/templates/sigra.install/core/registration_controller.ex` | Generated `Auth` context | `register_user/1`, confirmation delivery and response | WIRED | New/duplicate submissions share generic feedback; valid registration uses real account persistence and local confirmation delivery. |
| Reset form handlers | `Sigra.Recovery` and generated durable dispatcher | `queue_recovery_request/2` → encrypted enqueue → worker processing | WIRED | Both LiveView and controller handlers enqueue through the real recovery API; the fixture invokes the production handler and delivery path. |

## Data-Flow Trace (Level 4)

| Artifact | Data variable | Source | Produces real data | Status |
|---|---|---|---|---|
| Registration pages/controllers | submitted `user` fields and resulting user/changeset | Generated registration API and Ecto repository; confirmation mailer uses the persisted user | Yes; valid and rejected paths exercised, confirmation delivered to the synthetic mailbox | ✓ FLOWING |
| Reset request pages/controllers | submitted email, queued envelope, delivery result | `Sigra.Recovery.enqueue/3`, Postgres dispatcher/checkpoint, generated `Accounts.prepare_recovery_request/2` and delivery handler | Yes; known/unknown responses compare equal, known request reaches local mailbox | ✓ FLOWING |
| Reactivation/settings pages | `current_scope.user`, `scheduled_deletion_at`, `deleted_at`, updated lifecycle state | Authenticated LiveView scope and generated account/deletion repository functions | Yes; browser proves persisted schedule, sign-out session boundary, cancellation, and restored settings | ✓ FLOWING |

## Behavioral Spot-Checks

The verifier did not execute tests, probes, or the application because the task explicitly prohibited test runs. I inspected the committed typed receipt, the corresponding on-disk JUnit result files, current test source, current implementation, and current source-contract result metadata.

| Behavior | Evidence inspected | Result | Status |
|---|---|---|---|
| Registration in LiveView/controller × passkeys off/on | Four generated-host JUnit reports and `273-AUTH-EVIDENCE.json` | One named registration case per mode; all passed | ✓ PASS (recorded run) |
| Reset correction, known/unknown equivalence, and local delivery across four modes | Four generated-host JUnit reports, receipt, and reset browser assertions | One named reset case per mode; all passed with no skips | ✓ PASS (recorded run) |
| Reactivation keep, sign-out, and active-account guidance in LiveView × passkeys off/on | Two LiveView JUnit reports, receipt, and current browser assertions | Three named lifecycle cases per mode; schedule/session outcomes passed | ✓ PASS (recorded run) |
| `--no-live` lifecycle-route boundary | Current installer route injection and `core_test.exs`; typed source-contract receipt | Controller route/guard absence asserted separately from browser claims | ✓ PASS (recorded source contract) |
| Source-contract and auth UI/golden regressions | `273-AUTH-EVIDENCE.json` final results | Full focused source contracts 69/0; latest auth UI/golden recheck 21/0; Phase 272 regression 38/0 and six passkey browser cases | ✓ PASS (recorded runs) |

**Browser-launch diagnostic:** The first default-sandbox attempt failed before any test body ran: Chromium could not complete macOS MachPort rendezvous (`Permission denied (1100)`). The identical authorized matrix then passed 14/14 cases with zero failures, skips, or errors. The initial launch failure is an environment restriction, not a product assertion failure.

**Source linkage note:** The tracked receipt’s top-level and all four per-mode fingerprints (`da757365…`) match the current fingerprint scope, recomputed from the 21 listed repository files. The four browser runs used that dirty source tree at revision `9562245…`; the subsequent source commit recorded the already-tested bytes. Their named scenarios and counts agree with the JUnit files inspected. The machine-readable JSON is tracked; the referenced JUnit XML files are present locally but are not Git-tracked. The browser matrix was not rerun during verification.

## Probe Execution

| Probe | Command | Result | Status |
|---|---|---|---|
| `scripts/ci/generated-reset-password-probe.exs` (used by the disposable install smoke) | Not executed during this verification | The path exists and its source was inspected. The generated-host browser evidence independently verifies request acknowledgement and local delivery. | SKIPPED per explicit “do not run tests” instruction |

## Test Quality Audit

| Test File | Linked Requirement | Disabled | Circular fixture generation | Assertion strength | Verdict |
|---|---|---|---|---|---|
| `test/example/priv/playwright/tests/generated-public-auth.spec.ts` | AUTHUI-06 | 0 matches | No system-under-test plus expected-value writer pattern found | Multi-step behavioral | PASS |
| `test/sigra/install/features/core_test.exs` | AUTHUI-06 | 0 matches | No circular writer pattern found | Installer route/artifact contract | PASS |
| `test/sigra/install/auth_ui_contract_test.exs` | AUTHUI-06 | 0 matches | No circular writer pattern found | Source/golden contract | PASS |

No skipped requirement-linked tests or circular expected-value generators were found. The active browser cases make value- and behavior-level assertions rather than merely checking presence or status codes.

## Requirements Coverage

| Requirement | Source Plan | Description | Status | Evidence |
|---|---|---|---|---|
| AUTHUI-06 | 273-01, 273-02, 273-03 | Visitor can use generated registration, reactivation, and password-reset request screens and receive clear success/rejection/recovery feedback where applicable. | SATISFIED | All three roadmap truths and the added mode, accessibility, local-delivery, and lifecycle must-haves are verified above. `REQUIREMENTS.md` currently still lists this requirement as pending; that bookkeeping has not yet been advanced by phase closeout. |

No phase-mapped requirement was orphaned. No additional requirement IDs appear in the three plan frontmatters.

## Anti-Patterns Found

| File | Line | Pattern | Severity | Impact |
|---|---|---|---|---|
| — | — | None actionable | — | No unresolved TODO/FIXME/XXX debt marker, UI stub, static empty data path, or console-only implementation found in the phase-owned source. The `XXXXXX` match was `mktemp`'s unique-directory template; `placeholder` matches described the existing auth brand mark. |

## Human Verification Required

None. The user-visible journeys, keyboard interactions, feedback, reflow, themes, label relationships, and accessibility checks have deterministic generated-host coverage, and the phase's UI review evidence is present. No manual UAT item remains for this goal.

## Gaps Summary

No blocking gaps were found. Registration and reset paths are wired to real generated account/recovery behavior, and reactivation is protected by the authenticated LiveView lifecycle route. One unrelated final-deletion execution issue is explicitly deferred to Phase 275. The phase's current roadmap/requirement checkboxes still require normal GSD closeout bookkeeping.

---

_Verified: 2026-11-23T21:10:04Z_  
_Verifier: the agent (gsd-verifier)_
