---
phase: "272"
slug: "generated-auth-inventory-and-sign-in"
status: validated
nyquist_compliant: true
wave_0_complete: true
created: "2026-11-22"
---

# Phase 272 — Validation Strategy

Reconstructed from the three completed plans and summaries, `272-CONTEXT.md`,
`272-VERIFICATION.md`, the review records, the committed auth inventory, and
its typed evidence catalog. The existing generated-host browser tests and
inventory validator already cover AUTHUI-01 and AUTHUI-05, so this audit adds
no duplicate tests.

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | ExUnit via Mix; Playwright for generated-host browser behavior |
| **Config file** | `mix.exs`; `test/example/priv/playwright/playwright.config.ts` |
| **Quick run command** | `mix test .planning/phases/272-generated-auth-inventory-and-sign-in/validate_auth_inventory_test.exs` |
| **Focused browser command** | `GITHUB_WORKSPACE="$PWD" scripts/ci/passkeys-default-smoke.sh --browser` |
| **Broad acceptance command** | `GITHUB_WORKSPACE="$PWD" scripts/ci/admin-acceptance-smoke.sh --test all` — previously failed and deferred; never count this lane as green |
| **Estimated runtime** | ~1 second for the inventory validator; about 1 minute for a fresh generated host on a cold local dependency cache |

Mix warns that the phase-scoped validator is outside configured test discovery;
invoking its path directly runs it. The audit invocation passed all 6 tests.

## Sampling Rate

- **After every task commit:** Run the task's focused ExUnit/contract command.
- **After each plan wave:** Run the relevant generated-host slice and its Playwright selection preflight.
- **Before `$gsd-verify-work`:** Re-run the phase inventory validator and required generated-host slices.
- **Max feedback latency:** ~60 seconds for the focused fresh-host browser run after setup; the ExUnit validator completed in under 1 second.

## Per-Task Verification Map

| Task ID | Plan | Wave | Requirement | Threat Ref | Secure Behavior | Test Type | Automated Command | File Exists | Status |
|---------|------|------|-------------|------------|-----------------|-----------|-------------------|-------------|--------|
| 272-01-01 | 01 | 1 | AUTHUI-05 | T-272-01 / T-272-02 | The untouched passkey action makes one empty anonymous options request and cancellation leaves recovery feedback. | generated-host browser + integration | `GITHUB_WORKSPACE="$PWD" scripts/ci/passkeys-default-smoke.sh --browser` | ✅ | ✅ green — rerun in this audit: 6/6 cases passed |
| 272-01-02 | 01 | 1 | AUTHUI-05 | T-272-02 | The owned CI path keeps passkeys-off, confirmation, revocation, and passkeys-on selections distinct. | contract + selection smoke | `mix test test/sigra/install/generated_passkey_sign_in_ci_contract_test.exs test/sigra/install/generated_confirmation_ci_contract_test.exs test/sigra/planning/phase_234_playwright_inventory_contract_test.exs`; Playwright `--list` selections | ✅ | ✅ green in Plan 01 summary; current selection lists passed |
| 272-02-01 | 02 | 2 | AUTHUI-05 | T-272-04 | The passkeys-off login keeps keyboard disclosure, associated labels, unique IDs, reflow, theme, and scoped axe checks. | generated-host browser | `GITHUB_WORKSPACE="$PWD" scripts/ci/admin-acceptance-smoke.sh --test auth` | ✅ | ✅ green in committed fresh-host receipt; not rerun here because the local harness deletes its fixed `/tmp/sigra_admin_smoke` directory and drops fixed `sigra_admin_smoke_dev` databases |
| 272-02-02 | 02 | 2 | AUTHUI-05 | T-272-03 / T-272-04 | Canceled/unavailable passkey attempts preserve usable alternate methods and real password recovery. | generated-host browser | `GITHUB_WORKSPACE="$PWD" scripts/ci/passkeys-default-smoke.sh --browser` | ✅ | ✅ green — current fresh-host run passed all 6 cases |
| 272-02-03 | 02 | 2 | AUTHUI-05 | T-272-03 | Generated login feedback remains visible and shipped/example/golden copies agree. | unit + integration | `mix test test/sigra/install/auth_ui_contract_test.exs test/sigra/install/asset_parity_test.exs test/sigra/install/generator_passkey_primary_login_test.exs test/sigra/install/golden_diff_test.exs`; `(cd test/example && mix precommit)` | ✅ | ✅ green in Plan 02 summary; 63 focused tests passed |
| 272-03-01 | 03 | 3 | AUTHUI-01 | T-272-05 | Rendered installer routes and golden-router rows reconcile across the supported feature branches. | source-derived integration | `mix test .planning/phases/272-generated-auth-inventory-and-sign-in/validate_auth_inventory_test.exs --only auth_inventory_topology` | ✅ | ✅ green — included in the current 6-test validator run |
| 272-03-02 | 03 | 3 | AUTHUI-01 / AUTHUI-05 | T-272-05 / T-272-06 | Every inventory claim links to correctly typed evidence; generated-host proof for each required login mode stays separate from example/HTTP evidence. | contract + generated-host browser | `mix test .planning/phases/272-generated-auth-inventory-and-sign-in/validate_auth_inventory_test.exs`; `GITHUB_WORKSPACE="$PWD" scripts/ci/admin-acceptance-smoke.sh --test all` | ✅ | ✅ requirement coverage green; ⚠️ broad `--test all` remains failed/deferred: 6 passed, 2 admin assertions failed, 1 skipped |
| 272-03-03 | 03 | 3 | AUTHUI-05 | T-272-06 | The completed passkey-options record is tied to the exact empty-body generated-host receipt. | contract | `mix test .planning/phases/272-generated-auth-inventory-and-sign-in/validate_auth_inventory_test.exs --only auth_inventory_todo` | ✅ | ✅ green — included in the current 6-test validator run |

## Current Audit Results

- `mix test .planning/phases/272-generated-auth-inventory-and-sign-in/validate_auth_inventory_test.exs` — **6 tests, 0 failures**. It checked route topology, evidence classification and references, negative controls, and the exact passkey-options/TODO receipt.
- The current Playwright list contains all **6 passkeys-on cases** and the passkeys-off auth case. The generated auth portions of `admin-generated.spec.ts` are unchanged by the existing dirty admin edits.
- `GITHUB_WORKSPACE="$PWD" scripts/ci/passkeys-default-smoke.sh --browser` — **6/6 generated-host cases passed** against a newly installed passkeys-on host, including the untouched primary action, alternate recovery, native disclosure, pending state, status copy, and theme/reflow behavior.
- The first sandboxed browser launch was blocked by macOS Chromium bootstrap permission before any test assertion ran. The same command with local browser-launch access completed and passed; this is an environment startup failure, not a failing auth assertion.
- The passkeys-off fresh-host result is retained from `GH-PASSKEY-OFF-FINAL-27203`. It was not rerun because the local harness deletes a fixed temporary app and drops fixed PostgreSQL databases. The passkeys-off auth test remains present and selected; the committed receipt records its behavioral result.
- The committed `admin-acceptance-smoke.sh --test all` result remains **failed/deferred**, not green: the broad run recorded 6 passed, 2 admin-only assertion failures, and 1 skipped case. Those failures are outside AUTHUI-01/05, and the separate passkeys-off, confirmation, and passkeys-on receipts do not change the broad-lane result.
- `.planning/state.json` was not changed by this audit.

## Wave 0 Requirements

Existing infrastructure covers all phase requirements; no Wave 0 install or fixture work is required.

## Manual-Only Verifications

All AUTHUI-01 and AUTHUI-05 behaviors have automated source/contract or generated-host browser evidence. The route inventory explicitly keeps remaining high-risk authentication flows with their Phase 273–275 or out-of-scope owners.

## Validation Sign-Off

- [x] All tasks have automated verify commands or existing focused evidence
- [x] Sampling continuity: every task has a focused automated command
- [x] Wave 0 covers all MISSING references; no MISSING references remain
- [x] No watch-mode flags
- [x] Focused feedback latency is recorded above
- [x] `nyquist_compliant: true` set in frontmatter

**Approval:** approved 2026-11-22 (AUTHUI-01 and AUTHUI-05 coverage; broad admin lane remains failed/deferred)
