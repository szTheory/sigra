---
phase: 274-confirmation-reset-completion-and-invitations
verified: 2026-11-26T15:29:26Z
status: passed
score: 26/26 must-haves verified
re_verification:
  previous_status: human_needed
  previous_score: 25/26
  gaps_closed:
    - "The emitted LiveView passkey-enrollment redirect now has a focused generated-host behavior test and matching-owner/mismatched-session assertions."
  gaps_remaining: []
  regressions: []
covered_files:
  - ".github/workflows/ci.yml"
  - ".planning/phases/272-generated-auth-inventory-and-sign-in/272-AUTH-EVIDENCE.json"
  - ".planning/phases/272-generated-auth-inventory-and-sign-in/272-AUTH-INVENTORY.md"
  - ".planning/phases/274-confirmation-reset-completion-and-invitations/274-01-PLAN.md"
  - ".planning/phases/274-confirmation-reset-completion-and-invitations/274-01-SUMMARY.md"
  - ".planning/phases/274-confirmation-reset-completion-and-invitations/274-02-PLAN.md"
  - ".planning/phases/274-confirmation-reset-completion-and-invitations/274-02-SUMMARY.md"
  - ".planning/phases/274-confirmation-reset-completion-and-invitations/274-03-PLAN.md"
  - ".planning/phases/274-confirmation-reset-completion-and-invitations/274-03-SUMMARY.md"
  - ".planning/phases/274-confirmation-reset-completion-and-invitations/274-04-PLAN.md"
  - ".planning/phases/274-confirmation-reset-completion-and-invitations/274-04-SUMMARY.md"
  - ".planning/phases/274-confirmation-reset-completion-and-invitations/274-05-PLAN.md"
  - ".planning/phases/274-confirmation-reset-completion-and-invitations/274-05-SUMMARY.md"
  - ".planning/phases/274-confirmation-reset-completion-and-invitations/274-06-PLAN.md"
  - ".planning/phases/274-confirmation-reset-completion-and-invitations/274-06-SUMMARY.md"
  - ".planning/phases/274-confirmation-reset-completion-and-invitations/274-AUTH-EVIDENCE.json"
  - ".planning/phases/274-confirmation-reset-completion-and-invitations/274-CONFIRMATION-PASSKEY-REDIRECT.json"
  - ".planning/phases/274-confirmation-reset-completion-and-invitations/274-UAT.md"
  - ".planning/phases/274-confirmation-reset-completion-and-invitations/274-VALIDATION.md"
  - ".planning/todos/completed/2026-09-15-generated-confirm-routes-unreachable-both-session-states.md"
  - "guides/flows/password-reset.md"
  - "lib/sigra/auth.ex"
  - "lib/sigra/install/features/core.ex"
  - "lib/sigra/organizations.ex"
  - "lib/sigra/organizations/invitations.ex"
  - "priv/templates/sigra.install/core/auth.ex"
  - "priv/templates/sigra.install/core/confirmation_controller.ex"
  - "priv/templates/sigra.install/core/confirmation_html.ex"
  - "priv/templates/sigra.install/core/confirmation_live.ex"
  - "priv/templates/sigra.install/core/emails.ex"
  - "priv/templates/sigra.install/core/reset_password_controller.ex"
  - "priv/templates/sigra.install/core/reset_password_html.ex"
  - "priv/templates/sigra.install/core/reset_password_live.ex"
  - "priv/templates/sigra.install/core/sigra_auth.css"
  - "priv/templates/sigra.install/organizations/live/invitation_accept_live.ex"
  - "priv/templates/sigra.install/organizations/organization_invitation_email.ex"
  - "priv/templates/sigra.install/organizations/organizations.ex"
  - "priv/templates/sigra.install/organizations/router_injection.ex"
  - "scripts/ci/generated-confirmation-probe.exs"
  - "scripts/ci/generated-public-auth-invitations.exs"
  - "scripts/ci/generated-public-auth-recovery.exs"
  - "scripts/ci/generated-public-auth-results.py"
  - "scripts/ci/generated-public-auth-smoke.sh"
  - "scripts/ci/generated-reset-password-probe.exs"
  - "scripts/ci/install-smoke.sh"
  - "test/example/priv/playwright/tests/generated-confirmation.spec.ts"
  - "test/example/priv/playwright/tests/generated-public-auth.spec.ts"
  - "test/fixtures/install_golden/tree/lib/sigra_install_golden_tmp/accounts.ex"
  - "test/fixtures/install_golden/tree/lib/sigra_install_golden_tmp/accounts/emails.ex"
  - "test/fixtures/install_golden/tree/lib/sigra_install_golden_tmp/organizations.ex"
  - "test/fixtures/install_golden/tree/lib/sigra_install_golden_tmp_web/controllers/confirmation_controller.ex"
  - "test/fixtures/install_golden/tree/lib/sigra_install_golden_tmp_web/controllers/confirmation_html.ex"
  - "test/fixtures/install_golden/tree/lib/sigra_install_golden_tmp_web/controllers/reset_password_controller.ex"
  - "test/fixtures/install_golden/tree/lib/sigra_install_golden_tmp_web/controllers/reset_password_html.ex"
  - "test/fixtures/install_golden/tree/lib/sigra_install_golden_tmp_web/controllers/session_controller.ex"
  - "test/fixtures/install_golden/tree/lib/sigra_install_golden_tmp_web/live/confirmation_live.ex"
  - "test/fixtures/install_golden/tree/lib/sigra_install_golden_tmp_web/live/invitation_accept_live.ex"
  - "test/fixtures/install_golden/tree/lib/sigra_install_golden_tmp_web/live/reset_password_live.ex"
  - "test/fixtures/install_golden/tree/lib/sigra_install_golden_tmp_web/router.ex"
  - "test/fixtures/install_golden/tree/priv/static/assets/sigra_auth.css"
  - "test/sigra/auth/reset_completion_atomicity_test.exs"
  - "test/sigra/auth_test.exs"
  - "test/sigra/install/auth_ui_contract_test.exs"
  - "test/sigra/install/features/core_test.exs"
  - "test/sigra/install/features/organizations_test.exs"
  - "test/sigra/install/generated_confirmation_ci_contract_test.exs"
  - "test/sigra/install/generated_passkey_sign_in_ci_contract_test.exs"
  - "test/sigra/install/generated_token_journeys_ci_contract_test.exs"
  - "test/sigra/install/generator_reset_test.exs"
  - "test/sigra/install/generator_wiring_test.exs"
  - "test/sigra/organizations/invitation_claim_atomicity_test.exs"
  - "test/sigra/organizations/invitations_test.exs"
covered_digest: "v4:sha256:bac3df0cb8e1c8bfb64d024ec28e01a8fc2b80e8e21b3e873c5802b08597562b"
behavior_unverified: 0
overrides_applied: 0
---

# Phase 274: Confirmation, Reset Completion, and Invitations Verification Report

**Phase Goal:** A visitor can use a valid host-issued token to finish the intended flow and recover when the credential fails.

**Verified:** 2026-11-26T15:29:26Z  
**Status:** passed  
**Re-verification:** Yes — after closure of the passkey-confirmation behavior gap

## Goal Achievement

### Observable Truths

| # | Truth | Status | Evidence |
| --- | --- | --- | --- |
| 1 | A new registrant can use the generated confirmation route and paste a host-issued code, see a wrong-code rejection, and retry to success; existing confirmation registration, paste, feedback, and axe coverage remains active. | ✓ VERIFIED | The final receipt records the confirmation code/link journeys in generated LiveView and controller hosts with passkeys on and off. The controller probe observed routed GET/POST, unchanged rejected state, persisted confirmation for the matching owner, and consumed replay (4/4). The parent’s focused regression replay passed 89 tests, including the current confirmation contract. |
| 2 | A visitor can open a host-issued reset link, correct a rejected password on that link, set a valid password, sign in with it, and request a fresh reset for an unusable link. | ✓ VERIFIED | The generated-host matrix records password-change journeys in both Core modes with passkeys on and off: 13/13, 10/10, 10/10, and 13/13 after a retained initial contrast failure and focused diagnosis. Phase validation also records the generated reset probes and focused PostgreSQL rollback/session tests as green. |
| 3 | An invitee can use the host-issued invitation path matching their account to join the intended organization; a mismatched signed-in account can switch identities and reopen the same email. | ✓ VERIFIED | The actual generated invitation URL was delivered through the run-owned Swoosh mailbox and exercised in four Core/passkey combinations; each invitation matrix run passed 6/6. The receipt covers anonymous signup, identity switch, accepted replay, invalid, expired, and revoked states. Organizations-off returned an uncached 404 (1/1). |
| 4 | Invalid, expired, and mismatched credentials are rejected with accurate, privacy-preserving feedback and a usable next action. | ✓ VERIFIED | Generated browser assertions cover fixture-matched copy and recovery, no-referrer behavior, no external requests, and no accept controls in terminal invitation states. Confirmation controller receipts prove rejected requests leave protected state unchanged. |
| 5 | A matching signed-in visitor who confirms a link carrying enroll_passkey=1 reaches the passkey-enrollment destination; mismatched visitors do not. | ✓ VERIFIED | The focused generated-host Playwright case passes in LiveView/passkeys-on. It opts in through the generated registration form, asserts the delivered URL flag, confirms the mismatched account stays on recovery without consuming the link, then confirms as the owner and checks the exact sudo MFA return target. The sanitized 1/1 receipt’s implementation-template, golden-mirror, and Playwright-spec hashes match the current committed files. |

**Score:** 26/26 truths verified (0 present, behavior-unverified).

### Plan Must-Haves

All 21 plan-frontmatter truths were checked against current source, tests, generated-host receipts, and parity records. They add route ownership, transaction and rollback behavior, generated-host composition, mirror provenance, and evidence integrity to the four roadmap outcomes above.

| Plan | Count | Status | Evidence |
| --- | ---: | --- | --- |
| 274-01 | 3 | ✓ 3/3 VERIFIED | Owner-bound confirmation API and actual controller route are present; controller probe verifies persisted state. Wrong-code correction and configured limiter are covered by generated contracts and confirmation journeys. |
| 274-02 | 3 | ✓ 3/3 VERIFIED | Reset token claim, rollback, token/session revocation, and retry behavior are implemented in the transaction and covered by the focused PostgreSQL tests recorded in phase validation; both generated Core modes exercise correction and sign-in. |
| 274-03 | 4 | ✓ 4/4 VERIFIED | Generated wrapper resolves signing, URL, mail, registration changeset, and AuditEvent schema; invitation service enforces the bound identity and serialized claim; generated wrapper mirror is proven by the clean-clone parity record. |
| 274-04 | 4 | ✓ 4/4 VERIFIED | Generated browser scenarios verify delivered confirmation code/link flows, reset correction and sign-in, and anonymous invitation signup using the actual delivered URL. The invitation form assertions prove the limited signup fields and consent behavior. |
| 274-05 | 3 | ✓ 3/3 VERIFIED | Installer templates and committed mirrors are substantive; final clean detached-clone rendering and golden checks pass. The scoped mirror commits preserved unrelated pre-existing admin edits. |
| 274-06 | 4 | ✓ 4/4 VERIFIED | Invitation states pass in four Core/passkey configurations; feature absence is verified; result parsing and CI workflow are wired; final clone evidence binds all four mirror commits to a clean exact candidate. |

The passkey-enrollment transition in row 5 is specified in Plan 274-01 Task 1 and is verified separately from the 21 plan-frontmatter truths because it is not listed as a plan-frontmatter truth.

### Prohibition Assessment

Plan 274-04 and 274-06 retain two descriptor-less flags as unresolved in 274-AUTH-EVIDENCE.json. I assessed them against the actual plan acceptance wording and source-bound browser assertions:

| Prohibition | Assessment | Evidence |
| --- | --- | --- |
| Do not use invented deadlines, account-loss warnings, or guilt to pressure visitors into redeeming a credential. | ✓ VERIFIED for the shipped acceptance scope; subjective tone feedback is advisory and non-gating by plan. | Invitation expiry text is derived from the invitation record’s expires_at value. The inspected invitation copy gives a neutral “safely ignore” option and contains no account-loss or guilt language. Expired and revoked browser cases assert fixture-matched status and next action. |
| Do not require unrelated personal information or promotional consent to recover access or accept an invitation. | ✓ VERIFIED | The active @invitation browser case asserts exactly the readonly invited email and password controls, zero consent/marketing/promo inputs, and no other required field; it submits using only those inputs. The sanitized receipt reports these assertions passing in all four invitation matrix combinations. |

The evidence JSON retains its original unresolved flags because no descriptor was added to its probe schema. They are not silently treated as gaps: the first is explicitly non-gating by the plans, and the second has direct rendered-form and submission evidence. No product decision remains open for either item.

## Required Artifacts

The artifact query passed all 23 declarations across the six plans. Paths repeated by multiple plans are listed once below.

| Artifact | Expected | Status | Details |
| --- | --- | --- | --- |
| lib/sigra/auth.ex; priv/templates/sigra.install/core/auth.ex | Confirmation and reset token operations | ✓ VERIFIED | Substantive transactional logic; generated wrappers call the library API and tests exercise rollback and successful completion. |
| priv/templates/sigra.install/core/confirmation_live.ex; confirmation_controller.ex; confirmation_html.ex | Confirmation route, explicit action, code form, and feedback | ✓ VERIFIED | Rendered through generated routes; owner binding and recovery wiring inspected. |
| priv/templates/sigra.install/core/reset_password_live.ex; reset_password_controller.ex; reset_password_html.ex | Reset token completion and recovery | ✓ VERIFIED | Generated LiveView/controller routes call the reset wrapper; browser journeys verify correction and sign-in. |
| lib/sigra/install/features/core.ex; priv/templates/sigra.install/organizations/router_injection.ex | Feature-dependent route installation and token-page headers | ✓ VERIFIED | Route wiring is emitted for supported modes; Organizations-off route absence is exercised. |
| lib/sigra/organizations/invitations.ex; lib/sigra/organizations.ex; priv/templates/sigra.install/organizations/organizations.ex | Invitation issuance, identity checks, claim, and wrapper | ✓ VERIFIED | Real invitation and acceptance paths flow through the generated wrapper and library transaction. |
| priv/templates/sigra.install/organizations/live/invitation_accept_live.ex | Signup, matching, mismatch, and terminal recovery branches | ✓ VERIFIED | Substantive branches render the current invitation state; browser cases check their output and actions. |
| priv/templates/sigra.install/core/emails.ex; priv/templates/sigra.install/organizations/organization_invitation_email.ex | Delivered confirmation, reset, and invitation mail | ✓ VERIFIED | The invitation email uses the actual expiry value and generated signed URL; reference and canonical fragments match. |
| scripts/ci/generated-confirmation-probe.exs; scripts/ci/generated-reset-password-probe.exs; scripts/ci/install-smoke.sh | Installed-host request/state probes | ✓ VERIFIED | Controller confirmation probe has a 4/4 receipt; reset behavior is covered by the installed-host and browser matrices. |
| scripts/ci/generated-public-auth-invitations.exs; generated-public-auth-recovery.exs; generated-public-auth-smoke.sh | Run-owned generated-host fixtures and journey selection | ✓ VERIFIED | Runner and fixture are wired; actual mailbox URL and generated endpoint are used in browser evidence. |
| scripts/ci/generated-public-auth-results.py; .github/workflows/ci.yml | Fail-closed result validation and required CI lane | ✓ VERIFIED | Workflow calls the runner; runner feeds selected scenarios to the structured gate and sanitized result artifact. Hosted CI was not required or launched. |
| test/example/priv/playwright/tests/generated-public-auth.spec.ts; generated-confirmation.spec.ts | Rendered confirmation, reset, and invitation behavior | ✓ VERIFIED | Named browser journeys assert recovery and form behavior. The new opt-in passkey redirect is the one uncovered transition. |
| test/sigra/auth/reset_completion_atomicity_test.exs; test/sigra/auth_test.exs; test/sigra/organizations/invitation_claim_atomicity_test.exs; test/sigra/organizations/invitations_test.exs | Transaction and credential invariants | ✓ VERIFIED | Focused SQL-backed outcomes are recorded in phase validation; implementation uses exact row claims and rollback. |
| test/sigra/install/features/core_test.exs; organizations_test.exs; auth_ui_contract_test.exs; generated_confirmation_ci_contract_test.exs; generated_token_journeys_ci_contract_test.exs; generator_reset_test.exs; generator_wiring_test.exs | Installer, emitted route, and generated-wrapper contracts | ✓ VERIFIED | Current source-contract and regression receipts pass; EEx output parses in both passkey configurations. |
| test/fixtures/install_golden/tree/** | Committed normalized generated output | ✓ VERIFIED | Clean detached clone verifies all four mirror ancestors, full-tree parity, stdout parity, and golden tests. |
| guides/flows/password-reset.md | Adopter reset guide | ✓ VERIFIED | Documents the generated reset route and recovery behavior exercised by the host journeys. |
| .planning/phases/274-confirmation-reset-completion-and-invitations/274-AUTH-EVIDENCE.json; 274-VALIDATION.md; .planning/todos/completed/2026-09-15-generated-confirm-routes-unreachable-both-session-states.md | Source-bound evidence and closure record | ✓ VERIFIED | Receipts include sanitized browser matrices, probe state, final golden proof, cleanup, and explicit hosted-CI disposition. |

## Key Link Verification

The static key-link query directly matched 3/20 links. It reported the other 17 as “Target not referenced in source” because it does not follow EEx context-module interpolation or generated mirror/render relationships. I manually traced those links; the generated-host and clean-clone receipts verify their runtime outputs.

| Plan links | Status | Manual trace |
| --- | --- | --- |
| 274-01 confirmation LiveView/controller → generated Auth wrapper → Sigra.Auth | ✓ WIRED | Both handlers call the owner-bound generated API; the wrapper delegates to the library transaction. The emitted controller GET/POST and persisted state are observed by the installed-host probe. The new focused LiveView case also exercises the passkey-intent redirect after owner-bound redemption. |
| 274-02 reset LiveView/controller → generated Auth wrapper → Sigra.Auth | ✓ WIRED | Both modes submit the original signed token through the generated wrapper. The library transaction owns exact claim, password update, token/session invalidation, and rollback. |
| 274-03 Organizations wrapper → Sigra.Organizations.Invitations and normalized host mirror | ✓ WIRED | Generated create/accept functions delegate to the library module. Runtime wrapper tests check endpoint, mailer, changeset, and audit-schema values; final mirror parity passes. |
| 274-04 runner → fixture → real mail → generated browser scenario | ✓ WIRED | The runner starts the host with run-owned fixture inputs; the fixture uses the generated create_invitation API and real Swoosh delivery; Playwright consumes that delivered URL. |
| 274-04 invitation LiveView → generated Organizations acceptance callbacks | ✓ WIRED | The LiveView loads the current branch through the library, then calls the generated host wrapper on accept; terminal branches have no accept control and stale actions re-resolve state. |
| 274-05 generated templates/router → golden outputs | ✓ WIRED | The renderer produces committed normalized mirrors; final detached-clone ancestry and parity checks bind them to the emitted implementation. |
| 274-06 CI workflow → smoke runner → structured gate → sanitized receipt | ✓ WIRED | CI invokes the matrix; the runner passes selected JUnit results to the fail-closed parser; the report links to the source-bound evidence and controller probe. |

## Data-Flow Trace (Level 4)

| Artifact | Data variable | Source | Produces real data | Status |
| --- | --- | --- | --- | --- |
| Confirmation forms and status | Delivered code/token and current user | Generated Swoosh email, signed token row, authenticated scope, and persisted confirmed_at | Yes | ✓ FLOWING |
| Reset completion and recovery | Signed reset token and account | Token row resolved to exact user; changeset updates password and transaction revokes credentials/sessions | Yes | ✓ FLOWING |
| Invitation page and email | Invitation token, email, organization, role, expiry, and current state | Generated issuance API, actual local mailbox, and persisted invitation row | Yes | ✓ FLOWING |
| Structured phase result | Candidate, selected scenarios, and branch results | Runner JUnit output validated by generated-public-auth-results.py | Yes | ✓ FLOWING |

No rendered user-facing value terminates in a static fixture fallback.

## Behavioral Spot-Checks

These are results from existing phase receipts and the post-review regression record. No test suite or hosted workflow was rerun during this verification.

| Behavior | Evidence command or named case | Result | Status |
| --- | --- | --- | --- |
| Confirmation, reset, registration, invitation, and reactivation journeys | generated-public-auth-smoke.sh --matrix tests/generated-public-auth.spec.ts | 13/13 LiveView/passkeys off; 10/10 controller/off; 10/10 controller/on; 13/13 LiveView/on after focused contrast diagnosis; zero skips on final runs | ✓ PASS |
| Invitation signup and terminal states across all supported combinations | generated-public-auth-smoke.sh --matrix --journey invitation | Four runs, each 6/6; 24/24 selected cases passed with no skipped cases | ✓ PASS |
| Organizations-disabled route absence | generated-public-auth-smoke.sh --core controller --passkeys off --organizations off --journey no-organizations | Direct and full-matrix selections pass 1/1; uncached request returns 404 without invitation output | ✓ PASS |
| Controller confirmation state transition | Focused generated install-smoke confirmation probe | 4 tests, 0 failures; rejected states preserve credential; matching POST persists confirmation; replay stays consumed | ✓ PASS |
| Post-review auth and installer regressions | Phase validation and parent’s focused replay | 196 tests and golden checks passed in the phase record; later six-file replay passed 89 tests and the out-of-tree inventory contract passed 6 | ✓ PASS |
| Matching-user passkey bootstrap redirect after generated link confirmation | Focused generated-host confirmation journey in LiveView/passkeys-on; 274-CONFIRMATION-PASSKEY-REDIRECT.json | 1/1; opt-in is in the delivered link, mismatch retains the credential, and matching owner reaches the exact MFA bootstrap return target. Receipt hashes for template, golden mirror, and browser spec match current committed bytes. | ✓ PASS |

## Probe Execution

| Probe | Command/evidence | Result | Status |
| --- | --- | --- | --- |
| Generated controller confirmation probe | Focused install-smoke receipt in 274-AUTH-EVIDENCE.json | 4/4; actual emitted router and persisted state observed | PASS |
| Generated reset completion | Phase validation’s installed-host probes plus password-change scenario in the four-host generated matrix | Correction, successful sign-in, and failure recovery pass in both Core modes | PASS |
| Generated invitation state journey | Invitation matrix receipt | Six named scenarios per Core/passkey combination; 24/24 | PASS |
| Passkey enrollment intent after link confirmation | Focused generated-public-auth-smoke.sh --core live --passkeys on --journey confirmation run and sanitized follow-up receipt | 1/1; opt-in delivered-link flag, mismatch recovery/token reuse, and exact owner redirect asserted | PASS |
| Conventional scripts/*/tests/probe-*.sh | No phase-declared shell probe path | Not applicable | — |

## Requirements Coverage

| Requirement | Source plan | Description | Status | Evidence |
| --- | --- | --- | --- | --- |
| AUTHUI-07 | Plans 274-01 through 274-06 | Complete generated confirmation, reset completion, and invitation acceptance using host-issued credentials; rejected credentials receive accurate recovery | ✓ SATISFIED | All four roadmap outcomes and the Plan 274-01 passkey-enrollment redirect are verified by generated-host browser evidence. No phase-mapped requirement is orphaned. |

## Anti-Patterns Found

| File | Line | Pattern | Severity | Impact |
| --- | ---: | --- | --- | --- |
| — | — | No unreferenced TBD, FIXME, or XXX markers in phase-modified implementation files | — | No debt-marker blocker. TODO/PLACEHOLDER grep hits are comments, tracked follow-up text, test helpers, or rendering fallbacks; none is a user-facing stub. |

## Human Verification Required

None. The previously unverified transition now has a focused generated-host Playwright result; no product decision or manual UAT item remains.

## Gaps Summary

No missing artifacts, broken links, or unverified phase behaviors remain. The previously uncovered opt-in passkey bootstrap redirect now passes a focused generated-host case that exercises both the mismatched and matching identities. The current generated template, normalized golden mirror, and browser spec match the hashes in the sanitized receipt.

Hosted CI was not run and is not claimed; Plan 274-06 did not require it. The run-owned hosts, databases, detached clone, local build paths, and temporary evidence directories are recorded as cleaned in the phase receipt. No Docker resource was created.

---

_Verified: 2026-11-26T15:29:26Z_  
_Verifier: gsd-verifier_
