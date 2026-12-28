# Phase 274: Confirmation, Reset Completion, and Invitations - Discussion Log (Assumptions Mode)

> **Audit trail only.** Do not use as input to planning, research, or execution agents.
> Decisions captured in `274-CONTEXT.md` — this log preserves the analysis.

**Date:** 2026-11-23
**Phase:** 274-confirmation-reset-completion-and-invitations
**Mode:** assumptions
**Areas analyzed:** generated-host proof, confirmation security, reset lifecycle, invitation identity and recovery, adjacent auth-coverage and enumeration TODOs

## Source Identity and Evidence Boundary

- Analysis checkout: HEAD `030cbb69827f9f54438a72e2c4c11d5d4c0c673e`, branch `milestone/v1.52-operator-storybook`; worktree was dirty.
- The installer auth templates and library auth/invitation sources used for the findings were clean. `test/example/lib/example_web/live/invitation_accept_live.ex` and `test/example/lib/example_web/controllers/reset_password_html.ex` were dirty user work and were excluded as evidence of generated output.
- No tests or application flows were run during this discussion. Generated-host route reachability, delivery, persistence, and browser behavior remain planning/verification work.

## Assumptions Presented

### Generated-host evidence and setup
| Assumption | Confidence | Evidence |
|------------|-----------|----------|
| Prove confirmation and reset in both Core modes and invitations where the Organizations route is emitted; use the fresh host's own mailbox and do not let fixture setup hide missing generated config. | Confident | `.planning/phases/273-registration-reactivation-and-reset-requests/273-CONTEXT.md`; `scripts/ci/generated-public-auth-smoke.sh`; `priv/templates/sigra.install/organizations/organizations.ex`; `priv/templates/sigra.install/organizations/router_injection.ex` |

### Confirmation security
| Assumption | Confidence | Evidence |
|------------|-----------|----------|
| Match the controller confirmation input to the emailed spaced code, retain account-scoped verification, and pass through the configured optional attempt limiter. | Likely | `priv/templates/sigra.install/core/emails.ex`; `confirmation_html.ex`; `confirmation_controller.ex`; `auth.ex`; `lib/sigra/auth.ex`; `lib/sigra/config.ex` |
| Require a matching signed-in account and an explicit action before a confirmation link is consumed; GET must remain non-mutating. | Confident | `priv/templates/sigra.install/core/confirmation_live.ex`; `confirmation_controller.ex`; official Phoenix auth guidance; RFC 9110 §9.2.1 |

### Reset lifecycle
| Assumption | Confidence | Evidence |
|------------|-----------|----------|
| Use the signed token at submit, atomically enforce one-time use, keep a valid token available after password validation errors, and require a fresh sign-in after success. | Confident | `priv/templates/sigra.install/core/reset_password_live.ex`; `reset_password_controller.ex`; `auth.ex`; `lib/sigra/auth.ex`; OWASP Forgot Password Cheat Sheet |
| Reset completion should revoke old sessions because the generated contract promises it and the recovery guidance supports it. | Confident | `guides/flows/password-reset.md`; `priv/templates/sigra.install/core/auth.ex`; `priv/templates/sigra.install/core/user_session.ex`; `lib/sigra/auth.ex`; OWASP Forgot Password Cheat Sheet |

### Invitation identity and recovery
| Assumption | Confidence | Evidence |
|------------|-----------|----------|
| The generated wrapper must support real host-issued delivery using generated settings, and acceptance must preserve email binding, reject mismatch, and provide a way back after switching accounts. | Likely | `priv/templates/sigra.install/organizations/organizations.ex`; `lib/sigra/organizations.ex`; `lib/sigra/organizations/invitations.ex`; `priv/templates/sigra.install/organizations/live/invitation_accept_live.ex`; `test/example/lib/example/organizations.ex` (configuration example only) |
| Check pending/expiry/revocation atomically with membership insertion so replay or revocation cannot leave a membership behind. | Likely | `lib/sigra/organizations/invitations.ex`; generated invitation LiveView branches; OWASP email verification guidance |

## User Direction Applied

The user supplied generic and Elixir/Phoenix-specific fan-out guidance and explicitly asked that it guide Phase 274 and that recommendations be followed. I applied the recommended, repo-consistent choices without inventing a separate “yes” response or asking the user to repeat authority already given. No user correction was supplied.

## Corrections Made

No corrections. Recommendations above use the current roadmap and prior phase decisions as the scope boundary.

## Folded Todo

- Folded `2026-09-15-generated-confirm-routes-unreachable-both-session-states.md` into the Phase 274 generated-host matrix as a route and persisted-state check. The current template appears structurally repaired, but it remains pending until generated-host evidence proves both supported modes.
- Reviewed `2026-11-14-generated-reset-request-page-mount-and-user-struct-call.md`; it is completed as of 2026-11-20 and was not folded again.
- Reviewed W-3 (`2026-07-28-w3-generated-auth-runtime-coverage-is-login-only.md`) and W-4 (`2026-07-28-w4-no-axe-run-covers-generated-auth.md`). Their 2026-11-22 status notes say login/confirmation axe evidence now exists and assign the wider auth-surface inventory to Phase 275. Phase 274 therefore adds rendered browser and post-interaction axe evidence for its own confirmation, reset-completion, and invitation journeys without taking on the wider inventory.
- Reviewed `2026-11-13-lockout-and-rate-limit-enumeration-channels.md`. Its unresolved behavior is about login lockout and magic-link/password-reset-request channels, outside this token-completion phase. The optional confirmation-code limiter recommendation is separate and makes no claim to resolve those channels.
- The reset-request page/user-struct TODO is completed as of 2026-11-20; other lower-confidence keyword matches were excluded after checking their scope.

## External Research

- [OWASP Forgot Password Cheat Sheet](https://cheatsheetseries.owasp.org/cheatsheets/Forgot_Password_Cheat_Sheet.html): recovery tokens should be single-use; requests should preserve account privacy; users should sign in normally after reset; session invalidation is recommended.
- [OWASP Email Validation and Verification Cheat Sheet](https://cheatsheetseries.owasp.org/cheatsheets/Email_Validation_and_Verification_Cheat_Sheet.html): ownership tokens should be single-use and time-limited.
- [Phoenix `mix phx.gen.auth` documentation](https://phoenix.hexdocs.pm/Mix.Tasks.Phx.Gen.Auth.html): password registration should require the intended user to be signed in at confirmation to avoid credential pre-stuffing.
- [RFC 9110 §9.2.1](https://www.rfc-editor.org/rfc/rfc9110.html#section-9.2.1): GET has read-only semantics; applying confirmation on controller GET conflicts with that contract. Scanner-consumption risk is an inference from the current side effect.
- [W3C WCAG 2.2 Error Identification](https://www.w3.org/WAI/WCAG22/Understanding/error-identification) and [WAI Forms Notifications](https://www.w3.org/WAI/tutorials/forms/notifications/): textual errors, useful correction guidance, and programmatic relationships should remain available after interactions.

## Convergence Review

The independent security, visitor/accessibility, primary-source, and adversarial reviews converged on the same proof-first generated-host matrix and on keeping rejected token states non-mutating. The final scope distinction is that reset-time session revocation belongs with Phase 274's reset completion and existing contract; Phase 275 still owns session-management UI. The remaining request-new-email, account-switch, and phase-scope choices are resolved by the implementation decisions in `274-CONTEXT.md`; another review would not change them.
