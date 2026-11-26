---
phase: "274"
slug: "confirmation-reset-completion-and-invitations"
status: validated
nyquist_compliant: true
wave_0_complete: true
created: "2026-11-25"
---

# Phase 274 Validation Strategy

The verification map matches the executable plans. The final independent plan check passed all six plans and 16 tasks; all 11 locked decisions are covered. The path-resolution and failure-direction probes each reported 33 commands with zero blockers or warnings. Execution evidence is recorded in the six plan summaries and `274-AUTH-EVIDENCE.json`; the final review-fix regression run also passed. Hosted CI was not run, so no hosted status is claimed.

## Planning-state preservation

Before GSD's planned-phase update, `.planning/state.json` was modified in the working tree with SHA-256 `2fcec08c90f6aaab1ccd8c9357107ea81cc28c50848154c22c07c0791121fbe6`. Its exact bytes and modified status were preserved and read back from `refs/tags/preservation/phase274-state-json-20261125` (commit `671df90704b4017a20ab9ddc335d052827805d7a`, tree `134b0d0a2b7f31093bf75cc09f1af0659710f6f2`). The preservation tree contains only `.planning/state.json`.

## Test infrastructure

| Property | Planned check |
| --- | --- |
| Framework | ExUnit, real PostgreSQL, and Playwright with axe |
| Config | `mix.exs` and `test/example/priv/playwright/playwright.config.ts` |
| Focused auth checks | `mix test test/sigra/auth_test.exs test/sigra/organizations/invitations_test.exs test/sigra/auth/reset_completion_atomicity_test.exs test/sigra/organizations/invitation_claim_atomicity_test.exs` |
| Full browser matrix | `GITHUB_WORKSPACE="$PWD" scripts/ci/generated-public-auth-smoke.sh --matrix tests/generated-public-auth.spec.ts` |
| Generated request/state checks | `scripts/ci/install-smoke.sh` plus `SIGRA_INSTALL_SMOKE_CORE=controller` with separate disposable app paths |
| Goldens | Use the detached-clone command in 274-06 Task 3. It verifies all four scoped mirror commits from the shared checkout are ancestors of the clone's committed `HEAD`, records its revision and tree, checks clean state before and after, and runs `MIX_ENV=test mix sigra.fixture.rebless_golden --check` plus `mix test test/sigra/install/golden_diff_test.exs` inside that clone. |
| Runtime baseline | The four-host Phase 273 matrix took about 180 seconds. Re-measure after the completion journeys and the feature-off host are in place. |

## Verification order

1. Check the scoped diff and source formatting, parse touched shell files, and run the task's focused installer, planning or library contract. Confirm exact Playwright selections with the task's `--list` command before running its browser check.
2. On the affected wave, run the actual generated route or browser command on headless, run-owned hosts and record the expected selected cases. Use bounded readiness and mailbox polling.
3. Run focused PostgreSQL transaction checks, the existing and expanded generated-host tests and the retained prior-phase proof. Copy only allowlisted golden files or auth router hunks from normalized isolated renders into the shared phase checkout and verify the scoped commits, including preservation of the router's unstaged admin hunk. After the scoped source and golden commits are present, run both golden gates on a clean detached clone of that exact committed tree. Review installer, compile, assets, fixture, host-ready and browser timing for repeated work and critical-path cost.
4. Plan 274-06 did not require hosted CI for acceptance; `274-AUTH-EVIDENCE.json` records `hosted_ci.status: not_run`. No hosted result is claimed. If a later delivery gate requires hosted checks, record the exact-head status separately; local passes do not substitute for a required GitHub status.
5. Complete the phase code, security and Nyquist reviews before sealing. Keep the historical confirmation TODO pending until the controller-router and persisted `confirmed_at` receipts exist.

## Per-task verification map

The plans also specify the quick preflight and observable failure for the commands below.

| Task | Wave | Requirement | Threat ref | Behavior | Evidence | Main automated check | Status |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 274-01-01 | 1 | AUTHUI-07 | T-274-01, T-274-02, T-274-03 | LiveView explicit confirmation and persisted state | Generated request + database | `probe_root="$(mktemp -d /tmp/sigra-public-probe.XXXXXX)" && probe_id="$(basename "$probe_root" \| tr '[:upper:]' '[:lower:]' \| tr -dc 'a-z0-9')" && TMP_APP_DIR="$probe_root/$probe_id" GITHUB_WORKSPACE="$PWD" scripts/ci/install-smoke.sh` | green |
| 274-01-02 | 1 | AUTHUI-07 | T-274-01, T-274-02, T-274-03 | Controller routed confirmation, safe GET, owner-only claim | Generated request + database | `probe_root="$(mktemp -d /tmp/sigra-public-probe.XXXXXX)" && probe_id="$(basename "$probe_root" \| tr '[:upper:]' '[:lower:]' \| tr -dc 'a-z0-9')" && SIGRA_INSTALL_SMOKE_CORE=controller TMP_APP_DIR="$probe_root/$probe_id" GITHUB_WORKSPACE="$PWD" scripts/ci/install-smoke.sh` | green |
| 274-01-03 | 1 | AUTHUI-07 | T-274-04 | Wrong code, exact email value, configured or absent limiter | Generated request + contract | `probe_root="$(mktemp -d /tmp/sigra-public-probe.XXXXXX)" && probe_id="$(basename "$probe_root" \| tr '[:upper:]' '[:lower:]' \| tr -dc 'a-z0-9')" && SIGRA_INSTALL_SMOKE_CORE=controller TMP_APP_DIR="$probe_root/$probe_id" GITHUB_WORKSPACE="$PWD" scripts/ci/install-smoke.sh` | green |
| 274-02-01 | 2 | AUTHUI-07 | T-274-05, T-274-06, T-274-07 | Rollback, single exact claim, credentials and sessions | Independent PostgreSQL connections + contract | `git diff --check HEAD && mix format --check-formatted lib/sigra/auth.ex test/sigra/auth_test.exs test/sigra/auth/reset_completion_atomicity_test.exs && mix test test/sigra/auth_test.exs test/sigra/auth/reset_completion_atomicity_test.exs` | green |
| 274-02-02 | 2 | AUTHUI-07 | T-274-06, T-274-07, T-274-08 | Both emitted reset routes, controller feedback and smoke runner bindings | Focused installer contracts + shell parse | `git diff --check HEAD && bash -n scripts/ci/install-smoke.sh && mix format --check-formatted lib/sigra/install/features/core.ex && mix test test/sigra/install/features/core_test.exs test/sigra/install/generated_confirmation_ci_contract_test.exs` | green |
| 274-03-01 | 2 | AUTHUI-07 | T-274-09, T-274-10 | One winner, revocation ordering and rollback | Independent PostgreSQL connections + contract | `git diff --check HEAD && mix format --check-formatted lib/sigra/organizations/invitations.ex test/sigra/organizations/invitations_test.exs test/sigra/organizations/invitation_claim_atomicity_test.exs && mix test test/sigra/organizations/invitations_test.exs test/sigra/organizations/invitation_claim_atomicity_test.exs` | green |
| 274-03-02 | 2 | AUTHUI-07 | T-274-12 | Runtime wrapper options and host mail delivery contract | Installer + contract | `git diff --check HEAD && mix format --check-formatted lib/sigra/organizations.ex test/sigra/install/features/organizations_test.exs && mix test test/sigra/install/features/organizations_test.exs test/sigra/organizations/invitations_test.exs` | green |
| 274-03-03 | 2 | AUTHUI-07 | T-274-12, T-274-15 | Committed Organizations wrapper mirror | Normalized render + exact-path shared-checkout commit | 274-03 Task 3 ancestry, path and byte-parity check | green |
| 274-04-01 | 3 | AUTHUI-07 | T-274-01, T-274-02, T-274-03, T-274-04, T-274-13, T-274-14 | Confirmation paste, recovery, explicit action and axe | Fresh generated Chromium | `GITHUB_WORKSPACE="$PWD" scripts/ci/generated-public-auth-smoke.sh --matrix --journey confirmation tests/generated-public-auth.spec.ts` | green |
| 274-04-02 | 3 | AUTHUI-07 | T-274-05, T-274-06, T-274-07, T-274-08, T-274-13, T-274-14 | Reset correction, expired/used recovery, revocation, new sign-in, axe and matching adopter guide | Generated request + database + fresh Chromium + contract | 274-04 Task 2 preflight includes `test/sigra/auth/reset_completion_atomicity_test.exs`, followed by its separate LiveView/controller `scripts/ci/install-smoke.sh` commands<br>`GITHUB_WORKSPACE="$PWD" scripts/ci/generated-public-auth-smoke.sh --matrix --journey password-change tests/generated-public-auth.spec.ts` | green |
| 274-04-03 | 3 | AUTHUI-07 | T-274-09, T-274-11, T-274-12 | Actual generated invitation mail, anonymous signup, required-field/consent check, and fixture-matched rendered status/recovery copy assertions | Fresh generated Chromium + branch-level state assertions | `GITHUB_WORKSPACE="$PWD" scripts/ci/generated-public-auth-smoke.sh --core live --passkeys off --journey invitation tests/generated-public-auth.spec.ts` | green |
| 274-05-01 | 4 | AUTHUI-07 | T-274-15 | Committed confirmation mirrors and auth router patch with the admin hunk preserved unstaged | Installer contracts + normalized render + scoped shared-checkout commit | 274-05 Task 1 focused installer tests and commit-path, byte-parity and unstaged-hunk checks | green |
| 274-05-02 | 4 | AUTHUI-07 | T-274-15 | Committed reset and invitation mirrors | Installer contracts + normalized render + exact-path shared-checkout commit | 274-05 Task 2 focused installer tests and commit-path and byte-parity checks | green |
| 274-06-01 | 5 | AUTHUI-07 | T-274-09, T-274-10, T-274-11, T-274-12, T-274-15, T-274-16 | Invitation identity, terminal states, axe, signup field/consent assertions, fixture-matched status/recovery copy, feature absence and committed mailer mirror | Fresh generated Chromium + sanitized branch-level state evidence + exact-path shared-checkout commit | `GITHUB_WORKSPACE="$PWD" scripts/ci/generated-public-auth-smoke.sh --matrix --journey invitation tests/generated-public-auth.spec.ts`<br>`GITHUB_WORKSPACE="$PWD" scripts/ci/generated-public-auth-smoke.sh --core controller --passkeys off --organizations off --journey no-organizations tests/generated-public-auth.spec.ts`<br>274-06 Task 1 mailer ancestry, path and byte-parity check | green |
| 274-06-02 | 5 | AUTHUI-07 | T-274-14, T-274-16, T-274-17 | Complete non-skipped exact-source local matrix and sanitized results | Local generated matrix + sanitized records; hosted CI not run | `GITHUB_WORKSPACE="$PWD" scripts/ci/generated-public-auth-smoke.sh --matrix tests/generated-public-auth.spec.ts`<br>`mix test .planning/phases/272-generated-auth-inventory-and-sign-in/validate_auth_inventory_test.exs test/sigra/install/features/passkeys_js_test.exs test/sigra/install/generated_passkey_sign_in_ci_contract_test.exs test/sigra/plug/passkey_challenge_test.exs` | green locally; hosted CI not run |
| 274-06-03 | 5 | AUTHUI-07 | T-274-01, T-274-02, T-274-15, T-274-16, T-274-18 | All four mirror commits present, whole-tree and stdout parity on committed phase sources, phase receipt and route TODO closure after persisted proof | Clean detached-clone ancestry and parity + evidence assertion | 274-06 Task 3 detached-clone command<br>`python3 -m json.tool .planning/phases/274-confirmation-reset-completion-and-invitations/274-AUTH-EVIDENCE.json >/dev/null`<br>`git diff --check HEAD && test -f .planning/todos/completed/2026-09-15-generated-confirm-routes-unreachable-both-session-states.md && test -f .planning/phases/274-confirmation-reset-completion-and-invitations/274-AUTH-EVIDENCE.json` | green |

## Final review-fix regression

After the review fixes, the focused generated-auth and installer contract suite passed 196 tests with 0 failures across confirmation, reset, organizations, auth UI, Core routes, and generator wiring. `mix test test/sigra/install/golden_diff_test.exs` passed 2 tests with 0 failures after the four generated mirrors were refreshed. The EEx templates rendered and parsed in both passkeys configurations; scoped `git diff --check` passed.

The required prior-phase regression replay passed all 89 tests in the six referenced auth and installer contract files after the final template fix (87.4 seconds, 0 failures). It first exposed a stale assertion that expected the confirmation Playwright results under the former public path; the contract now checks for the run-scoped private output directory. The out-of-tree inventory contract also passed when invoked directly (6 tests). The replay used a task-local Hex cache, which was removed afterward. Hosted CI was not run.

## Verification follow-up — passkey confirmation intent

Goal-backward verification found that Plan 274-01's opt-in passkey enrollment destination had only source-contract coverage. The generated browser case now opts in through the registration form, follows the delivered URL, confirms a mismatched account stays on recovery without consuming the link, and confirms the matching owner is redirected to the sudo route with the expected MFA return target. The focused LiveView/passkeys-on generated-host run passed 1/1; the sanitized receipt and source hashes are in `274-CONFIRMATION-PASSKEY-REDIRECT.json` and `274-AUTH-EVIDENCE.json`.

The first generated-host compile caught an underscored `_params` variable being read in the emitted LiveView. Renaming it to `params` removed the warning; the generated host then compiled with warnings as errors, and `mix test test/sigra/install/golden_diff_test.exs` passed 2 tests. The browser run completed in 43 seconds: dependency fetch 3s, dependency compile/install 17s, generated compile 2s, assets 9s, migrations 2s, host readiness 1s, and browser 4s. The run-owned host, database, and temporary checkout were removed. Chromium required execution outside the workspace sandbox because macOS blocked its Mach bootstrap service; no hosted CI was run.

A read-only follow-up review of the changed LiveView template, normalized mirror, Playwright flow, and passkey CI contract found no issues.

## Evidence and dependencies

- Wave 1 establishes generated confirmation and the scoped token-page route plug used by reset and invitations.
- Wave 2 runs reset and invitation backend ownership in parallel. Independent PostgreSQL checkouts prove row ordering and rollback. The generated wrapper emits invitation signing, mail and signup callbacks, then 274-03 Task 3 copies and commits its normalized mirror into the shared checkout.
- Wave 3 updates the reset probe before running either reset smoke command, proves confirmation and reset in the browser, aligns the reset guide, and proves anonymous invitation signup from real generated issuance and local delivery.
- Wave 4 integrates and commits the nine scoped normalized mirrors in the shared checkout after the invitation page and routing changes are committed. Its separate router patch preserves the existing admin hunk unstaged.
- Wave 5 completes Organizations mode coverage, commits the normalized mailer mirror by exact path in the shared checkout, and runs both golden checks in a new clean detached clone containing all four mirror commits. Record CI and historical TODO disposition. The LiveView/controller matrix, Organizations-off route absence, and original dedicated confirmation lane remain independently identifiable.
- Record proof in `274-AUTH-EVIDENCE.json` using a source revision or scoped fingerprint, runner identity, applied mode, test selection, outcomes, axe results and measured timing. Bind the full golden gate to its exact committed revision and tree. Exclude raw mailbox data and credentials. Checked-in example runtime exercises have separate ownership and cannot satisfy generated-host checks.
- No new framework or dependency is needed. The tasks add the missing PostgreSQL contracts, browser selectors and controller generated probe branches before consuming them.
- The new focused PostgreSQL runtime and generated overall critical path are pending measurement. Phase 273's observed focused work took about 43 seconds.

## Multi-source coverage audit

| Source | ID | Phase scope | Plan coverage | Status |
| --- | --- | --- | --- | --- |
| GOAL | Roadmap goal | Redeem an issued credential and recover on rejection | 01, 02, 03, 04, 06 | Covered |
| GOAL | Roadmap 1 | Generated code paste, wrong code, useful retry and retained registration/axe | 01, 04, 06 | Covered |
| GOAL | Roadmap 2 | Delivered reset link, correction, successful sign-in and request again | 02, 04, 06 | Covered |
| GOAL | Roadmap 3 | Invitation signup, matching acceptance and mismatch recovery | 03, 04, 06 | Covered |
| GOAL | Roadmap 4 | Accurate invalid, expired or mismatched recovery with privacy and unchanged rejected state | 01, 02, 03, 04, 06 | Covered |
| REQ | AUTHUI-07 | All three generated, host-issued completion journeys and accurate recovery | 01–06 | Covered |
| RESEARCH | Architecture and delivery | Keep token and membership decisions in the library, render outcomes in the emitted route, use fresh host and local mailbox | 01–04, 06 | Covered |
| RESEARCH | Persistence and concurrency | Read-only GET, exact claim, valid retry, audit behavior, revoke ordering and session revocation with real PostgreSQL | 01–03 | Covered |
| RESEARCH | Installation and docs | Actual Core modes, Organizations on/off, generated callback/wrapper, safe rebless, direct reset guide correction | 01–06 | Covered |
| RESEARCH | Browser and security | Referrer policy, no third-party page requests, privacy, meaningful axe, bounded runner and owned CI | 01–04, 06 | Covered |
| CONTEXT | D-01 | Both Core modes, feature-off route proof, retained and scoped browser/axe evidence | 01–06 | Covered |
| CONTEXT | D-02 | Real local issuance and mail, working generated Organizations wrapper and registration callback | 01–04, 06 | Covered |
| CONTEXT | D-03 | Actual controller router, unchanged rejected state, persisted `confirmed_at`, evidence-gated TODO | 01, 04, 06 | Covered |
| CONTEXT | D-04 | Literal emailed groups, account scope, wrong attempt and correct retry | 01, 04 | Covered |
| CONTEXT | D-05 | Optional configured limiter and exact attempt/window forwarding | 01 | Covered |
| CONTEXT | D-06 | Safe GET, explicit action, matching account, truthful rejection and referrer protection | 01, 04 | Covered |
| CONTEXT | D-07 | Original signed reset token, atomic claim, correction and neutral retry | 02, 04 | Covered |
| CONTEXT | D-08 | Session/token revocation, ordinary sign-in and new-password proof | 02, 04 | Covered |
| CONTEXT | D-09 | Bound invite, neutral anonymous choice, matching claim, switch/reopen and copyable address | 03, 04, 06 | Covered |
| CONTEXT | D-10 | Clear invite states, one winner, revocation ordering and existing email comparison | 03, 04, 06 | Covered |
| CONTEXT | D-11 | Shared accessible auth shell, theme behavior, keyboard and post-interaction axe | 01–06 | Covered |

The edge probe's empty and encoding assumptions are flagged in Plan 01. The two spec-less prohibitions remain unresolved and descriptor-less in Plan 04, where Task 3 specifies deterministic rendered-state and recovery-copy assertions plus Playwright checks for unrelated fields and promotional consent. Plan 06 Task 1 extends those checks to the full invitation-state coverage. Subjective copy-tone feedback is advisory and does not gate acceptance. The external API detector matched internal authentication interfaces. The reason for excluding an external integration matrix is recorded in `COVERAGE.md`. The assumption-delta probe detected no architectural transition.

## Validation sign-off

- [x] Every task has an automated verification command and a stated failure.
- [x] The map identifies the applicable actual generated composition and persisted-state proof.
- [x] The focused contracts and both generated router modes have run.
- [x] The full applicable browser matrix, accessibility states and installer parity have verified.
- [x] Exact-source receipts and verification timing have been recorded.
- [x] Nyquist validation is complete with no coverage gaps.
- [x] Required security verification and code-review disposition are complete.

## Validation Audit 2026-11-26

| Metric | Count |
|---|---|
| Gaps found | 0 |
| Resolved | 0 |
| Escalated | 0 |

## Security Follow-up Checks 2026-11-26

- Candidate `bf2bfd0169a8741c12a8f2c58c432bdf5b52e29d` (`a20084cf2cfb14c48aade850c4af5e65e27f073a`) passed `mix sigra.fixture.rebless_golden --check` and the 2-test golden diff suite in a clean detached clone. The clone was clean before and after; isolated clone, Hex cache, and build paths were removed.
- Rebless and golden diff use separate fresh build paths. Reusing one let the generated host's `idna 8.0.0` resolution contaminate the root test build, which expects locked `idna 7.1.0`.
- The 196-test focused phase regression suite passed after the diagnostics fixes. Shell syntax, the confirmation browser test listing, the pre-existing-app sentinel guard, and scoped diff checks passed.
- Final security audit closed all 19 threats for this candidate; the code-review disposition has zero open findings. Hosted CI was not run.
