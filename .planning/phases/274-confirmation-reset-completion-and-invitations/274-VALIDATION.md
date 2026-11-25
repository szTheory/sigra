---
phase: "274"
slug: "confirmation-reset-completion-and-invitations"
status: draft
nyquist_compliant: false
wave_0_complete: false
created: "2026-11-25"
---

# Phase 274 — Validation Strategy

> Drafted from the phase research before plan decomposition. Reconcile task IDs and exact commands against the final plans.

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | ExUnit for library contracts; Playwright Test with axe for generated-host browser journeys |
| **Config file** | `mix.exs`; `test/example/priv/playwright/playwright.config.ts` |
| **Quick run command** | `mix test test/sigra/auth_test.exs test/sigra/organizations/invitations_test.exs` |
| **Full suite command** | `GITHUB_WORKSPACE="$PWD" scripts/ci/generated-public-auth-smoke.sh --matrix tests/generated-public-auth.spec.ts` (after the Phase 274 journey selectors and host setup are added) |
| **Estimated runtime** | ~300 seconds, provisional; Phase 273's four-mode matrix took about 180 seconds, and Phase 274 adds invitation setup and completion journeys |

## Sampling Rate

- **After every task commit:** Run the focused ExUnit/contract command for changed transaction behavior, plus formatter, generated-copy parity, and the exact Playwright `--list` selection when browser coverage changes.
- **After every plan wave:** Run the affected generated-host journeys; run the full supported mode matrix before phase completion.
- **Before `$gsd-verify-work`:** Run focused source-contract checks and the full generated-public-auth matrix with non-skipped Phase 274 evidence.
- **Max feedback latency:** 43 seconds for the focused auth contracts, based on Phase 273's measured focused suite; re-measure when new PostgreSQL contracts are added.

## Per-Task Verification Map

| Task ID | Plan | Wave | Requirement | Threat Ref | Secure Behavior | Test Type | Automated Command | File Exists | Status |
|---------|------|------|-------------|------------|-----------------|-----------|-------------------|-------------|--------|
| TBD | TBD | TBD | AUTHUI-07 | Assigned in plan | Confirmation GET has no side effect; only the matching signed-in account can confirm; wrong grouped code rejects and correct retry succeeds | contract + browser | Focused `test/sigra/auth_test.exs`; generated confirmation journey in both Core modes; route/state probe must exercise the actual generated router | Partial: LiveView journey and probe exist; controller probe bypasses router | ⬜ pending |
| TBD | TBD | TBD | AUTHUI-07 | Assigned in plan | Invalid password correction keeps the exact reset token usable; successful reset claims it once, revokes sessions/tokens, and requires normal sign-in | real PostgreSQL contract + browser | Focused auth contracts; generated reset-completion journey in both Core modes | Partial: reset probe covers LiveView completion/replay, not correction, session revocation, sign-in, or controller completion | ⬜ pending |
| TBD | TBD | TBD | AUTHUI-07 | Assigned in plan | Invitation setup uses the fresh host's normal delivery path; matching identity can accept; mismatch and rejected states cannot accept | contract + browser | Organizations-on generated-host invitation journey in each supported Core composition; Organizations-off route-absence assertion | Missing generated-host journey and fresh-wrapper setup proof | ⬜ pending |
| TBD | TBD | TBD | AUTHUI-07 | Assigned in plan | A revoke-before-claim blocks membership; only one concurrent acceptance wins; rejected credentials preserve state | real PostgreSQL contract | Focused invitation/auth contract tests using competing claims and persisted-state assertions | Partial: current mock-repo Multi coverage does not prove database races | ⬜ pending |
| TBD | TBD | TBD | AUTHUI-07 | Assigned in plan | Meaningful success and error states remain keyboard-operable, associated with inputs, and accurately recoverable | browser + axe | Targeted axe assertions after confirmation retry, reset correction/result, and invitation account-state transitions | Partial: confirmation axe exists; reset and invitation generated-host journeys are missing | ⬜ pending |

## Wave 0 Requirements

- [ ] Extend the generated-host runner and browser selector for Phase 274 journeys while retaining the existing confirmation registration/code-paste evidence.
- [ ] Add real PostgreSQL contract coverage for token claim, password-validation rollback, session revocation, and invitation acceptance/revocation races; mocks alone cannot prove these properties.
- [ ] Add generated Organizations setup and delivery proof using the fresh host's normal callbacks and local mailbox; add an Organizations-off route-absence check.
- [ ] Replace the controller confirmation probe's direct controller call with a real generated-router request and persisted `confirmed_at` assertion.

Existing ExUnit, Playwright, PostgreSQL, fresh-host runner, and local mailbox infrastructure is available; no dependency or new test framework is needed.

## Manual-Only Verifications

All phase acceptance behaviors are intended to have deterministic browser or database-backed verification. No manual-only verification is planned.

## Validation Sign-Off

- [ ] All tasks have an automated verification command or a Wave 0 dependency.
- [ ] Sampling continuity: no 3 consecutive tasks without automated verification.
- [ ] Wave 0 covers the identified missing proof seams.
- [ ] No watch-mode flags are used.
- [ ] Feedback latency remains bounded and is measured after the new focused contracts exist.
- [ ] `nyquist_compliant: true` set in frontmatter after the final plan and validation map are reconciled.

**Approval:** pending
