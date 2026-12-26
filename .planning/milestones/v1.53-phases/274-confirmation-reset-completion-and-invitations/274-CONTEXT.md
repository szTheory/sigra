# Phase 274: Confirmation, Reset Completion, and Invitations - Context

**Gathered:** 2026-11-23 (assumptions mode)
**Status:** Ready for planning

<domain>
## Phase Boundary

A visitor can use a valid host-issued token to finish the intended generated confirmation, password-reset, or invitation flow and recover when the credential fails. This phase owns AUTHUI-07 and keeps the existing confirmation registration, code-paste, feedback, and axe evidence. It fixes defects reproduced in these generated-host journeys. Signed-in security settings and session-management UI remain Phase 275; broad auth restyling, localization, and unrelated email-client rendering remain outside this phase.

The roadmap acceptance criteria remain authoritative: confirmation rejects a wrong code and permits retry; reset completion accepts a host-issued link, allows correction of an invalid password, and permits sign-in with the new password; invitation acceptance follows the invitee's account state; invalid, expired, mismatched, revoked, or consumed credentials do not grant access and provide an accurate next action.
</domain>

<decisions>
## Implementation Decisions

### Generated-host evidence and setup
- **D-01:** Prove confirmation and reset completion in both emitted Core modes: LiveView and controller-only. The Organizations invitation route is emitted by the Organizations feature as its own LiveView route, including in controller-only Core hosts; cover it in both Core compositions when the runner supports them, and prove it is absent when Organizations is not installed. Keep generated-host evidence distinct from `test/example` evidence. Add rendered browser and post-interaction axe evidence for these Phase 274 surfaces; the wider generated-auth inventory remains Phase 275.
- **D-02:** Source credentials from the fresh generated host's real local mailbox and use its normal request/issue path. Before adding test-only configuration, prove that a fresh generated Organizations wrapper can create and deliver an invitation. The current generated wrapper passes only repo and schema options while the required signing key, URL builder, email callback, and signup changeset callback default to `nil`; wire these through the generated wrapper using the app endpoint, generated email module, verified route helper, and generated user registration changeset. Do not hide missing generated setup behind a fixture override or example-app behavior.
- **D-03:** Fold the pending historical confirmation-route TODO into this phase's controller-only generated-host proof. The current router template appears to place confirmation routes outside the authenticated redirect scope, but only a generated-host check of route reachability and persisted `confirmed_at` can resolve the TODO. Keep it pending until that evidence exists.

### Confirmation code and link security
- **D-04:** Accept the exact six-digit code format sent in the email, including its grouping space, in both Core modes. Normalize permitted spaces at the server boundary, keep verification scoped to the currently signed-in account, and prove that a wrong code gives useful feedback before a correct retry succeeds. The controller form must allow the emailed value to be pasted without truncation or native-pattern rejection.
- **D-05:** Pass the host's configured confirmation-code limiter and `confirmation.code_max_attempts` / `code_window_seconds` values into `Sigra.Auth.verify_confirmation_code/3`. The limiter is explicitly optional and disabled when unset; do not add a dependency or promise a default limiter in this phase. Correct generated wrapper documentation so it says the attempt bound applies when a limiter is configured.
- **D-06:** A confirmation-link GET must not confirm the account or consume the token. Require an explicit confirmation action in both modes, and require the signed-in account to match the account identified by the token before consuming it. This app supports password registration, so anonymous and wrong-account visitors must sign in to the intended account and reopen the email link or use the account-scoped code. Keep existing LiveView explicit-action behavior; make the controller flow follow the same safe contract. Invalid, expired, and replayed links must leave account state unchanged and give an accurate recovery path. Token pages must not leak credentials through referrers or third-party requests.

### Password-reset completion
- **D-07:** Submit the original signed reset token from both generated modes and validate it at the moment of password change. Do not call the legacy user-struct helper from a generated completion path. Claim the exact token atomically with the password update so a stale page, replay, or concurrent redemption cannot change the password a second time. A password validation error must leave the still-valid token usable for correction; an invalid, expired, malformed, or consumed link must leave the password unchanged and offer the existing request-new-email action with truthful, neutral copy.
- **D-08:** After a successful reset, revoke the user's existing sessions and outstanding tokens, do not automatically log the user in, and direct them to the normal sign-in flow with success feedback. This matches the generated reset documentation and the phase's explicit sign-in success criterion. Prove old sessions no longer authenticate and a fresh sign-in with the new password succeeds. Phase 275 still owns the signed-in session-management UI.

### Invitation identity and recovery
- **D-09:** Preserve the HMAC-bound invited email and server-side identity checks. An anonymous visitor can create an account for the invited address or choose to sign in to an existing account without the page first revealing whether that address has an account. A matching signed-in account can accept. A mismatched account gets no accept control; say to sign out, sign in as the invited address, and reopen the original invitation email. Keep the invitation pending through that switch. Make the locked email readable and keyboard-copyable while retaining server-side enforcement.
- **D-10:** Keep distinct, truthful invalid, expired, revoked, and already-accepted states, with a useful next action and no acceptance control on rejected states. Acceptance must atomically verify that the invitation is still pending, unexpired, and unrevoked while adding membership or registering the invitee; only one acceptance can win. A revocation committed before the acceptance claim must prevent membership creation. Preserve the existing email comparison policy; do not add provider-specific address rewriting.

### Accessibility and product presentation
- **D-11:** Preserve the current generated `sigra-auth` structure and the v2.0 brand, including Light, Dark, and System behavior. Use existing shared status/alert patterns, text errors associated with their fields, keyboard-operable controls, and targeted axe checks after meaningful interactions on the confirmation, reset-completion, and invitation surfaces in this phase. Do not redesign the auth shell or add broad Storybook work.

### the agent's Discretion
- Choose the smallest reliable generated-host fixture and Playwright helper changes that reuse the fresh-install and local-mailbox patterns from Phase 273.
- Keep malformed/unknown reset credentials privacy-safe; use a general “no longer valid” message when the server cannot truthfully distinguish why a credential failed.
- Use separate fast contract tests for token/session transaction guarantees and browser tests for the visitor journeys. No dependency is approved for these flows.

### Folded Todos
- `2026-09-15-generated-confirm-routes-unreachable-both-session-states.md`: verify the remaining controller-only route behavior in the actual generated host; close only after the expected user state changes are proven, not from response status alone.

</decisions>

<canonical_refs>
## Canonical References

**Downstream agents MUST read these before planning or implementing.**

- `.planning/ROADMAP.md` — Phase 274 goal, requirements, and success criteria.
- `.planning/REQUIREMENTS.md` — AUTHUI-07.
- `.planning/PROJECT.md` — current v1.53 scope and proof-first direction.
- `.planning/METHODOLOGY.md` — decisive defaults, escalation threshold, and automation-first verification.
- `.planning/phases/272-generated-auth-inventory-and-sign-in/272-CONTEXT.md` — emitted surfaces and retained confirmation evidence.
- `.planning/phases/273-registration-reactivation-and-reset-requests/273-CONTEXT.md` — Core mode matrix, local delivery, UI preservation, and explicit Phase 274 boundary.
- `.planning/todos/pending/2026-09-15-generated-confirm-routes-unreachable-both-session-states.md` — historical generated confirmation route gap, with current-state notes.
- `.planning/todos/pending/2026-07-28-w3-generated-auth-runtime-coverage-is-login-only.md` and `.planning/todos/pending/2026-07-28-w4-no-axe-run-covers-generated-auth.md` — broader generated-auth coverage gaps; their current notes assign the remaining surface inventory to Phase 275. Phase 274 adds proof only for its owned token journeys.
- `prompts/fan-out-prompt.txt` — bounded adversarial review and source identity expectations.
- `prompts/Phoenix Auth Library — Jobs to Be Done, Personas & User Flows.md` and `prompts/Auth Domain Language — A Field Guide.md` — visitor jobs, token vocabulary, and recovery paths.
- `prompts/Building the gold-standard Elixir:Phoenix authentication library.md` — prior-art and security posture.
- `brand/BRAND.md` and `brand/tokens.json` — current v2.0 brand contract.
- `lib/sigra/install/features/core.ex` — Core route branches and confirmation routing.
- `priv/templates/sigra.install/core/auth.ex`, `confirmation_live.ex`, `confirmation_controller.ex`, and `confirmation_html.ex` — generated confirmation and reset APIs, forms, and feedback.
- `priv/templates/sigra.install/core/reset_password_live.ex`, `reset_password_controller.ex`, and `user_session.ex` — generated reset completion and session shape.
- `lib/sigra/auth.ex` and `lib/sigra/config.ex` — token verification, reset transactions, session operations, and optional limiter settings.
- `priv/templates/sigra.install/organizations/organizations.ex`, `router_injection.ex`, and `live/invitation_accept_live.ex` — generated invitation setup, route, and account-state branches.
- `lib/sigra/organizations.ex` and `lib/sigra/organizations/invitations.ex` — invitation configuration and acceptance lifecycle.
- `scripts/ci/generated-confirmation-probe.exs` and `scripts/ci/generated-reset-password-probe.exs` — current generated-host backend probes.
- `scripts/ci/generated-public-auth-smoke.sh`, `test/example/priv/playwright/tests/generated-confirmation.spec.ts`, and `test/example/priv/playwright/tests/generated-public-auth.spec.ts` — fresh-host browser patterns; example-app specs are not generated-host evidence.
- `guides/flows/password-reset.md` and `test/example/lib/example/organizations.ex` — existing reset contract and configured Organizations example. The latter is a configuration reference only.

External primary sources used to constrain the decisions:
- [OWASP Forgot Password Cheat Sheet](https://cheatsheetseries.owasp.org/cheatsheets/Forgot_Password_Cheat_Sheet.html) — single-use tokens, generic request feedback, usual sign-in after reset, and session invalidation.
- [OWASP Email Validation and Verification Cheat Sheet](https://cheatsheetseries.owasp.org/cheatsheets/Email_Validation_and_Verification_Cheat_Sheet.html) — ownership-bound, single-use, time-limited verification.
- [Phoenix `mix phx.gen.auth` documentation](https://phoenix.hexdocs.pm/Mix.Tasks.Phx.Gen.Auth.html) — password registration must require the intended account to be signed in at confirmation to prevent credential pre-stuffing.
- [RFC 9110 §9.2.1](https://www.rfc-editor.org/rfc/rfc9110.html#section-9.2.1) — GET is a safe, read-only method by contract.
- [W3C WCAG 2.2: Error Identification](https://www.w3.org/WAI/WCAG22/Understanding/error-identification) and [WAI Forms: Notifications](https://www.w3.org/WAI/tutorials/forms/notifications/) — textual error descriptions, field relationships, and useful correction feedback.

</canonical_refs>

<code_context>
## Existing Code Insights

### Reusable Assets
- Phase 273's `generated-public-auth` runner and local Swoosh mailbox establish fresh-host setup and deterministic delivery.
- The generated confirmation and reset probes already exercise real host-issued tokens and persisted outcomes; extend them where a fast backend assertion is needed, but keep browser evidence for the visitor path.
- `test/example/priv/playwright/tests/generated-confirmation.spec.ts` covers the LiveView wrong-code, literal paste, success, and axe path. It is a pattern, not evidence for controller mode.
- `priv/templates/sigra.install/organizations/live/invitation_accept_live.ex` already has separate signup, matching-account, mismatch, invalid, expired, revoked, and already-accepted branches. Keep its no-accept-control invariant for mismatched or rejected states.
- `Sigra.Auth.delete_all_sessions/3` and the generated `UserSession` schema provide the existing session-revocation seam for reset completion.

### Established Patterns
- `lib/sigra/install/features/core.ex` emits separate LiveView and controller-only confirmation/reset routes. Organizations injects its own invitation LiveView route when enabled.
- Generated reset links are HMAC-signed, time-limited, and stored as hashed tokens. `Sigra.Auth.reset_password/4` is the signed-token API; the user-struct overload is marked as a test-only legacy helper.
- The generated organization invitation envelope binds an email identity and the UI has server-side matching checks; keep these even if the client-side email field changes.
- Shared auth components already expose status and alert semantics. Use those and field associations rather than inventing a new notification system.
- The repository has no confirmation/reset `Referrer-Policy` match in the generated templates or source; verify effective response headers and add the scoped no-referrer behavior if it is not already supplied by the host.

### Integration Points
- Confirmation and reset paths connect generated templates, `Accounts` helpers, `UserToken`, `UserSession`, local email delivery, router injection, and the generated-host browser runner.
- Invitation acceptance connects `--organizations` route generation, `use Sigra.Organizations` runtime options, generated email delivery, the HMAC envelope, and membership transaction.
- The generated `Organizations` wrapper currently omits options whose documented defaults are nil. Use the generated host's actual setup as the proof boundary and reconcile the installer template rather than injecting hidden test configuration.
- `test/example/lib/example_web/live/invitation_accept_live.ex` and `test/example/lib/example_web/controllers/reset_password_html.ex` are dirty user files in this checkout; do not treat them as installer output or overwrite them.
</code_context>

<specifics>
## Specific Ideas

- A copied email code should work exactly as displayed, including its grouping space.
- Opening a confirmation link by itself must not consume it; an explicit action by the matching signed-in account completes confirmation.
- After password reset, the user lands at normal sign-in; the newly chosen password must work and old sessions must not.
- An invitee switching away from a mismatched account should be told plainly to sign in as the invited address and reopen the original invitation.
- Keep messages plain, accurate, and next-step focused. Do not expose internal token, database, or installer details in the UI.
</specifics>

<deferred>
## Deferred Ideas

- Signed-in account-security controls and the session-management UI remain Phase 275. Phase 274 includes reset-time revocation only because it is part of the existing password-recovery contract.
- Broad auth restyling, localization, external identity-provider ceremonies, unrelated email-client rendering, and broad Storybook expansion remain outside v1.53.
- The broader generated-auth runtime and axe inventory in W-3/W-4 remains Phase 275; this phase adds generated-host browser and axe evidence only for confirmation, reset completion, and invitation acceptance.
- The login lockout and magic-link/password-reset-request enumeration and throttling behavior tracked in `.planning/todos/pending/2026-11-13-lockout-and-rate-limit-enumeration-channels.md` is outside this token-completion phase. The optional confirmation-code limiter decision above does not claim to resolve those request-channel behaviors.
- The generated reset-request page/user-struct TODO matched by keyword is completed as of 2026-11-20 and was not folded again. Lower-confidence `todo.match-phase` matches were unrelated to AUTHUI-07 and were not brought into scope.
</deferred>
