---
phase: "273"
slug: "registration-reactivation-and-reset-requests"
status: validated
nyquist_compliant: true
wave_0_complete: true
created: "2026-11-23"
---

# Phase 273 — Validation Strategy

> Retrospective Nyquist audit reconstructed from the completed plans, summaries, final browser receipts, and current source-contract run.

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | ExUnit and Playwright |
| **Config file** | `mix.exs`; `test/example/priv/playwright/playwright.config.ts` |
| **Quick run command** | `mix test test/sigra/planning/phase_234_playwright_inventory_contract_test.exs test/sigra/install/features/core_test.exs test/sigra/install/generated_confirmation_ci_contract_test.exs test/sigra/install/golden_diff_test.exs` |
| **Full suite command** | `GITHUB_WORKSPACE="$PWD" scripts/ci/generated-public-auth-smoke.sh --matrix tests/generated-public-auth.spec.ts` |
| **Estimated runtime** | ~180 seconds for the four fresh-host modes, based on Phase 273 receipts |

## Sampling Rate

- **After every task commit:** Run the task's focused ExUnit/contract command and exact Playwright selection.
- **After every plan wave:** Run the affected generated-host mode matrix.
- **Before `$gsd-verify-work`:** Run the focused source-contract command and the full public-auth matrix.
- **Max feedback latency:** 43 seconds for the focused contract suite observed at phase closeout.

## Per-Task Verification Map

| Task ID | Plan | Wave | Requirement | Threat Ref | Secure Behavior | Test Type | Automated Command | File Exists | Status |
|---------|------|------|-------------|------------|-----------------|-----------|-------------------|-------------|--------|
| 273-01-01 | 01 | 1 | AUTHUI-06 | — | Generic registration feedback; real confirmation mail | browser | `scripts/ci/generated-public-auth-smoke.sh --core live --passkeys off --journey registration tests/generated-public-auth.spec.ts` | ✅ | ✅ green |
| 273-01-02 | 01 | 1 | AUTHUI-06 | — | Same registration behavior across four generated configurations | browser | `scripts/ci/generated-public-auth-smoke.sh --matrix --journey registration tests/generated-public-auth.spec.ts` | ✅ | ✅ green |
| 273-01-03 | 01 | 1 | AUTHUI-06 | — | Installer output matches LiveView/controller mode | contract | `mix test test/sigra/install/features/core_test.exs test/sigra/install/generated_confirmation_ci_contract_test.exs` | ✅ | ✅ green |
| 273-02-01 | 02 | 2 | AUTHUI-06 | — | Durable, run-scoped recovery dispatch and local mail delivery | integration | `mix test test/sigra/recovery_test.exs`; `scripts/ci/install-smoke.sh` | ✅ | ✅ green |
| 273-02-02 | 02 | 2 | AUTHUI-06 | — | Known and unknown addresses receive equivalent public feedback | browser | `scripts/ci/generated-public-auth-smoke.sh --core live --passkeys off --journey reset tests/generated-public-auth.spec.ts` | ✅ | ✅ green |
| 273-02-03 | 02 | 2 | AUTHUI-06 | — | Reset request works in all four generated configurations | browser | `scripts/ci/generated-public-auth-smoke.sh --matrix --journey reset tests/generated-public-auth.spec.ts` | ✅ | ✅ green |
| 273-03-01 | 03 | 3 | AUTHUI-06 | T-273-06, T-273-07, T-273-08 | Authenticated actor, synthetic fixture accounts, sanitized receipts | browser | `scripts/ci/generated-public-auth-smoke.sh --core live --passkeys off --journey reactivation tests/generated-public-auth.spec.ts` | ✅ | ✅ green |
| 273-03-02 | 03 | 3 | AUTHUI-06 | T-273-06, T-273-07 | Keep-account, sign-out, and rejection preserve the intended account/session state | browser | `scripts/ci/generated-public-auth-smoke.sh --core live --passkeys off --journey reactivation tests/generated-public-auth.spec.ts` | ✅ | ✅ green |
| 273-03-03 | 03 | 3 | AUTHUI-06 | T-273-08 | Browser claims and controller boundary use distinct evidence types | contract + browser | `mix test test/sigra/planning/phase_234_playwright_inventory_contract_test.exs test/sigra/install/features/core_test.exs test/sigra/install/generated_confirmation_ci_contract_test.exs test/sigra/install/golden_diff_test.exs`; `scripts/ci/generated-public-auth-smoke.sh --matrix tests/generated-public-auth.spec.ts` | ✅ | ✅ green |

## Wave 0 Requirements

Existing infrastructure covers all phase requirements: ExUnit, Playwright, the generated-host runner, disposable test databases, and the local test mailbox were already available.

## Manual-Only Verifications

All Phase 273 behaviors have automated verification. The four fresh-host receipts exercise all applicable browser scenarios; controller-mode reactivation absence is checked by a source contract.

## Validation Sign-Off

- [x] All tasks have automated verification commands.
- [x] Sampling continuity: every task has at least one automated verification.
- [x] Wave 0 covers no missing test infrastructure.
- [x] No watch-mode flags are used.
- [x] Feedback latency is under 43 seconds for the focused suite.
- [x] `nyquist_compliant: true` is set in frontmatter.

**Current verification evidence:** The final four-mode generated-host run passes all 14 applicable browser cases with no failures or skips. It includes the new assertion that button-like reactivation links stay un-underlined at rest and on hover. The focused source-contract run passed 69 tests with 0 failures; after the CSS wrapping and action-link selector changes, the focused auth UI and golden-parity tests passed 21 tests with 0 failures.

## Attempt Diagnostics

The first final-matrix attempt ran inside the default sandbox and failed before any browser test body executed. All 14 cases errored at Chromium launch with `mach_port_rendezvous` `Permission denied (1100)`; Playwright reported `browserType.launch: Target page, context or browser has been closed`. The affected run IDs were `sigrapublicauthliveoffzl5odb`, `sigrapublicauthliveonew0mga`, `sigrapublicauthcontrolleroffkq1mz5`, and `sigrapublicauthcontrolleron9xx4as`. The identical matrix then ran with OS permission to launch Chromium and passed all 14 cases. The initial errors were sandbox launch failures, not product assertions.

## Cross-Phase Regression Gate

The GSD regression runner had no configured `workflow.test_command` and does not resolve the repository's Mix test command, so its fallback would not execute the prior phase's tests. The Phase 272 auth regression set was run directly instead:

- `mix test .planning/phases/272-generated-auth-inventory-and-sign-in/validate_auth_inventory_test.exs test/sigra/install/features/passkeys_js_test.exs test/sigra/install/generated_passkey_sign_in_ci_contract_test.exs test/sigra/plug/passkey_challenge_test.exs` — 38 tests, 0 failures.
- `GITHUB_WORKSPACE="$PWD" scripts/ci/passkeys-default-smoke.sh --browser` — all 6 generated passkeys-on browser cases passed.

This covers the prior phase's auth inventory, passkey challenge behavior, and generated passkey sign-in without rerunning the unrelated admin suite.

## Planning State Preservation

Before GSD phase completion regenerates `.planning/state.json`, its existing dirty bytes were preserved and read back from the path-scoped tag `refs/tags/preservation/phase273-state-json-20261123`. The tag's tree contains only `.planning/state.json`; the verified SHA-256 is `73dc187c7b9169ce0a26e0568099382aa15f6c4f7ecae8577b03edf35ede1f0c`. The source file had the same hash immediately after preservation.

**Approval:** approved 2026-11-23
