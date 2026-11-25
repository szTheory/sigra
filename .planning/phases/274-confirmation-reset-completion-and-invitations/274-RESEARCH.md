# Phase 274: Confirmation, Reset Completion, and Invitations - Research

**Researched:** 2026-11-25  
**Domain:** Generated Phoenix authentication flows, signed-token redemption, invitation acceptance, and generated-host verification  
**Confidence:** HIGH for repository flow ownership and test seams; MEDIUM for implementation guidance grounded in official documentation.

<user_constraints>
## User Constraints (from CONTEXT.md)

### Phase Boundary

A visitor can use a valid host-issued token to finish the intended generated confirmation, password-reset, or invitation flow and recover when the credential fails. This phase owns AUTHUI-07 and keeps the existing confirmation registration, code-paste, feedback, and axe evidence. It fixes defects reproduced in these generated-host journeys. Signed-in security settings and session-management UI remain Phase 275; broad auth restyling, localization, and unrelated email-client rendering remain outside this phase.

The roadmap acceptance criteria remain authoritative: confirmation rejects a wrong code and permits retry; reset completion accepts a host-issued link, allows correction of an invalid password, and permits sign-in with the new password; invitation acceptance follows the invitee's account state; invalid, expired, mismatched, revoked, or consumed credentials do not grant access and provide an accurate next action.

### Locked Decisions

#### Generated-host evidence and setup
- **D-01:** Prove confirmation and reset completion in both emitted Core modes: LiveView and controller-only. The Organizations invitation route is emitted by the Organizations feature as its own LiveView route, including in controller-only Core hosts; cover it in both Core compositions when the runner supports them, and prove it is absent when Organizations is not installed. Keep generated-host evidence distinct from `test/example` evidence. Add rendered browser and post-interaction axe evidence for these Phase 274 surfaces; the wider generated-auth inventory remains Phase 275.
- **D-02:** Source credentials from the fresh generated host's real local mailbox and use its normal request/issue path. Before adding test-only configuration, prove that a fresh generated Organizations wrapper can create and deliver an invitation. The current generated wrapper passes only repo and schema options while the required signing key, URL builder, email callback, and signup changeset callback default to `nil`; wire these through the generated wrapper using the app endpoint, generated email module, verified route helper, and generated user registration changeset. Do not hide missing generated setup behind a fixture override or example-app behavior.
- **D-03:** Fold the pending historical confirmation-route TODO into this phase's controller-only generated-host proof. The current router template appears to place confirmation routes outside the authenticated redirect scope, but only a generated-host check of route reachability and persisted `confirmed_at` can resolve the TODO. Keep it pending until that evidence exists.

#### Confirmation code and link security
- **D-04:** Accept the exact six-digit code format sent in the email, including its grouping space, in both Core modes. Normalize permitted spaces at the server boundary, keep verification scoped to the currently signed-in account, and prove that a wrong code gives useful feedback before a correct retry succeeds. The controller form must allow the emailed value to be pasted without truncation or native-pattern rejection.
- **D-05:** Pass the host's configured confirmation-code limiter and `confirmation.code_max_attempts` / `code_window_seconds` values into `Sigra.Auth.verify_confirmation_code/3`. The limiter is explicitly optional and disabled when unset; do not add a dependency or promise a default limiter in this phase. Correct generated wrapper documentation so it says the attempt bound applies when a limiter is configured.
- **D-06:** A confirmation-link GET must not confirm the account or consume the token. Require an explicit confirmation action in both modes, and require the signed-in account to match the account identified by the token before consuming it. This app supports password registration, so anonymous and wrong-account visitors must sign in to the intended account and reopen the email link or use the account-scoped code. Keep existing LiveView explicit-action behavior; make the controller flow follow the same safe contract. Invalid, expired, and replayed links must leave account state unchanged and give an accurate recovery path. Token pages must not leak credentials through referrers or third-party requests.

#### Password-reset completion
- **D-07:** Submit the original signed reset token from both generated modes and validate it at the moment of password change. Do not call the legacy user-struct helper from a generated completion path. Claim the exact token atomically with the password update so a stale page, replay, or concurrent redemption cannot change the password a second time. A password validation error must leave the still-valid token usable for correction; an invalid, expired, malformed, or consumed link must leave the password unchanged and offer the existing request-new-email action with truthful, neutral copy.
- **D-08:** After a successful reset, revoke the user's existing sessions and outstanding tokens, do not automatically log the user in, and direct them to the normal sign-in flow with success feedback. This matches the generated reset documentation and the phase's explicit sign-in success criterion. Prove old sessions no longer authenticate and a fresh sign-in with the new password succeeds. Phase 275 still owns the signed-in session-management UI.

#### Invitation identity and recovery
- **D-09:** Preserve the HMAC-bound invited email and server-side identity checks. An anonymous visitor can create an account for the invited address or choose to sign in to an existing account without the page first revealing whether that address has an account. A matching signed-in account can accept. A mismatched account gets no accept control; say to sign out, sign in as the invited address, and reopen the original invitation email. Keep the invitation pending through that switch. Make the locked email readable and keyboard-copyable while retaining server-side enforcement.
- **D-10:** Keep distinct, truthful invalid, expired, revoked, and already-accepted states, with a useful next action and no acceptance control on rejected states. Acceptance must atomically verify that the invitation is still pending, unexpired, and unrevoked while adding membership or registering the invitee; only one acceptance can win. A revocation committed before the acceptance claim must prevent membership creation. Preserve the existing email comparison policy; do not add provider-specific address rewriting.

#### Accessibility and product presentation
- **D-11:** Preserve the current generated `sigra-auth` structure and the v2.0 brand, including Light, Dark, and System behavior. Use existing shared status/alert patterns, text errors associated with their fields, keyboard-operable controls, and targeted axe checks after meaningful interactions on the confirmation, reset-completion, and invitation surfaces in this phase. Do not redesign the auth shell or add broad Storybook work.

### the agent's Discretion
- Choose the smallest reliable generated-host fixture and Playwright helper changes that reuse the fresh-install and local-mailbox patterns from Phase 273.
- Keep malformed/unknown reset credentials privacy-safe; use a general “no longer valid” message when the server cannot truthfully distinguish why a credential failed.
- Use separate fast contract tests for token/session transaction guarantees and browser tests for the visitor journeys. No dependency is approved for these flows.

### Folded Todos
- `2026-09-15-generated-confirm-routes-unreachable-both-session-states.md`: verify the remaining controller-only route behavior in the actual generated host; close only after the expected user state changes are proven, not from response status alone.

### Specific Ideas
- A copied email code should work exactly as displayed, including its grouping space.
- Opening a confirmation link by itself must not consume it; an explicit action by the matching signed-in account completes confirmation.
- After password reset, the user lands at normal sign-in; the newly chosen password must work and old sessions must not.
- An invitee switching away from a mismatched account should be told plainly to sign in as the invited address and reopen the original invitation.
- Keep messages plain, accurate, and next-step focused. Do not expose internal token, database, or installer details in the UI.

### Deferred Ideas (OUT OF SCOPE)
- Signed-in account-security controls and the session-management UI remain Phase 275. Phase 274 includes reset-time revocation only because it is part of the existing password-recovery contract.
- Broad auth restyling, localization, external identity-provider ceremonies, unrelated email-client rendering, and broad Storybook expansion remain outside v1.53.
- The broader generated-auth runtime and axe inventory in W-3/W-4 remains Phase 275; this phase adds generated-host browser and axe evidence only for confirmation, reset completion, and invitation acceptance.
- The login lockout and magic-link/password-reset-request enumeration and throttling behavior tracked in `.planning/todos/pending/2026-11-13-lockout-and-rate-limit-enumeration-channels.md` is outside this token-completion phase. The optional confirmation-code limiter decision above does not claim to resolve those request-channel behaviors.
- The generated reset-request page/user-struct TODO matched by keyword is completed as of 2026-11-20 and was not folded again. Lower-confidence `todo.match-phase` matches were unrelated to AUTHUI-07 and were not brought into scope.
</user_constraints>

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|------------------|
| AUTHUI-07 | A visitor can complete generated confirmation, password-reset completion, and invitation acceptance using host-issued tokens; invalid, expired, or mismatched tokens produce an accurate message and a usable recovery path. | Generated Core mode branches, signed token APIs, Organizations configuration, local mailbox/browser harness, atomicity and accessibility proof seams below. |
</phase_requirements>

## Summary

This phase should be planned as three generated-host token journeys—confirmation, password-reset completion, and invitation acceptance—plus narrowly scoped transaction and session contract tests. Keep installer templates as implementation truth, and exercise actual fresh Phoenix hosts through the Phase 273 local-mailbox path. The existing confirmation browser journey is already a generated-host acceptance pattern; extend its harness for controller mode rather than treating example-app files as generated output. [VERIFIED: `scripts/ci/admin-acceptance-smoke.sh:117-149,607-643`; `test/example/priv/playwright/tests/generated-confirmation.spec.ts:77-128`]

The main implementation risks are concrete gaps at trust boundaries: controller confirmation currently mutates on link GET, reset LiveView appears to use a legacy user-struct completion route, reset success auto-authenticates instead of requiring normal sign-in, and the generated Organizations wrapper omits runtime options required to issue and deliver invitations. The auth and invitation libraries also look up redeemable records before their write transactions, so the plan needs database-backed atomic claim contracts that preserve correction after password validation errors. [VERIFIED: `priv/templates/sigra.install/core/confirmation_controller.ex:78-95`; `priv/templates/sigra.install/core/reset_password_live.ex:75-85,189-199`; `priv/templates/sigra.install/organizations/organizations.ex:33-42`; `lib/sigra/auth.ex:1391-1428`; `lib/sigra/organizations/invitations.ex:567-592`]

**Primary recommendation:** First repair the generated APIs and their transaction contracts, then wire fresh-host organization setup and both Core modes, then extend deterministic generated-host browser and targeted axe evidence. Reuse existing packages, routes, local delivery fixture, shared auth components, and CI lane; add no dependency. [VERIFIED: `.planning/phases/273-registration-reactivation-and-reset-requests/273-CONTEXT.md`; `AGENTS.md:25-36`]

## Architectural Responsibility Map

| Capability | Primary Tier | Secondary Tier | Rationale |
|------------|-------------|----------------|-----------|
| Confirmation and reset route behavior | API / Backend | Frontend Server (SSR / LiveView) | The backend validates/consumes signed or hashed tokens and persists account changes; generated LiveView/controller surfaces collect intent and display outcome. |
| Invitation setup and acceptance | API / Backend | Frontend Server (LiveView) | Organization context, token identity, expiration/revocation, membership and user registration must be enforced by the organizations library; the LiveView reflects the result. |
| Host-issued credential delivery | API / Backend | — | The generated app's email module and local mailbox fixture issue the same links/codes users receive; a test-only override would bypass the host configuration contract. |
| Generated-host browser evidence | Browser / Client | Frontend Server (LiveView) | Playwright proves rendered controls, visitor transitions and accessibility in freshly installed hosts; server contract tests prove atomic state transitions. |

## Standard Stack

### Core

| Library / system | Version | Purpose | Why Standard |
|------------------|---------|---------|--------------|
| Elixir | 1.19.5 local; CI uses project toolchain | Generated host and library | Repository-pinned runtime; source value is `elixir 1.19.5-otp-28`. [VERIFIED: `.tool-versions:1-2`] |
| Phoenix | 1.8.15 | Router, LiveView/controller generator templates | Pinned Phoenix version; exact lock value is `"phoenix": {:hex, :phoenix, "1.8.15", ...}`. [VERIFIED: `mix.lock:47`] Phoenix auth generator docs cover confirmation behavior. [CITED: https://phoenix.hexdocs.pm/1.8.15/Mix.Tasks.Phx.Gen.Auth.html] |
| Ecto | 3.14.2 | Database transactions and row-lock/conditional-claim semantics | Pinned Ecto version; exact lock value is `"ecto": {:hex, :ecto, "3.14.2", ...}`. [VERIFIED: `mix.lock:18`] Use transaction/locking primitives rather than custom coordination. [CITED: https://ecto.hexdocs.pm/3.14.2/Ecto.Query.html#lock/3] |
| PostgreSQL | 15 in generated-auth CI | Validate token, reset, invitation and session state | Workflow pins `docker.io/library/postgres:15@sha256:baa22e6286bf832cb147b8bb5aa9d8bc999846d69c21d11bf63f58fbeed1fa48`. [VERIFIED: `.github/workflows/ci.yml:1527-1536`] |
| Playwright Test | 1.59.1 local | Generated-host visitor flows and axe checks | Existing project browser harness and stable selectors/LiveView readiness conventions. [VERIFIED: `test/example/priv/playwright/package.json`; `scripts/ci/generated-public-auth-smoke.sh:405-460`] |

### Supporting

| Library / system | Version | Purpose | When to Use |
|------------------|---------|---------|-------------|
| Existing local mailbox fixture | In-repo | Capture host-issued email credentials | Use for confirmation, reset, and invitation links/codes from fresh generated hosts. [VERIFIED: `scripts/ci/generated-public-auth-recovery.exs:30-104`] |
| Existing Phoenix VerifiedRoutes | Phoenix 1.8.15 | Build invitation URLs from generated endpoint/routes | Wire through the generated wrapper; this is already the library's documented route-building mechanism. [VERIFIED: `lib/sigra/organizations/invitations.ex:244-263`] |
| Existing `Sigra.Auth.delete_all_sessions/3` | In-repo | Revoke reset user's sessions and broadcast disconnect | Use after successful password reset in the same safe completion path. [VERIFIED: `lib/sigra/auth.ex:1760-1799`] |

### Alternatives Considered

| Instead of | Could Use | Tradeoff |
|------------|-----------|----------|
| Generated-host harness plus in-repo contract tests | More test dependencies or a separate auth test service | Adds maintenance and can bypass host-issued setup; no demonstrated need. [ASSUMED] |
| Ecto/PostgreSQL transaction claims | In-memory locks or process-local mutexes | Process-local coordination does not protect concurrent workers/hosts sharing the database. [CITED: `https://ecto.hexdocs.pm/3.14.2/Ecto.Query.html#lock/3`] |

**Installation:** None. No external package is needed or approved for this phase. [VERIFIED: `.planning/phases/274-confirmation-reset-completion-and-invitations/274-CONTEXT.md` D-05 and Discretion]

## Common Pitfalls

### Pitfall 1: Treating a GET or a loaded LiveView as token consent

**What goes wrong:** An email-security scanner or browser prefetcher can trigger a state change just by opening the link. **Why:** The controller confirmation action currently calls Auth.confirm_user(token) from the GET route; redemption should be an intentional action. [VERIFIED: priv/templates/sigra.install/core/confirmation_controller.ex:78-95; lib/sigra/install/features/core.ex:382-385]

**How to avoid:** GET should only render a safe form/state; require an explicit action for confirmation and password update. Assert persisted state is unchanged after GET and invalid submission. RFC 9110 defines safe methods as read-only in requested semantics. [CITED: https://www.rfc-editor.org/rfc/rfc9110.html#section-9.2.1]

**Warning signs:** A test only checks that a route returns 200/302, or a browser has to follow a link before it can tell whether state changed.

### Pitfall 2: Reset validation errors consuming the token

**What goes wrong:** User corrects a weak password, but the first rejected submit has already consumed the token. **Why:** Token lookup and writes are not currently one atomic claim; reset Multi updates password and then deletes user tokens. [VERIFIED: lib/sigra/auth.ex:1391-1428]

**How to avoid:** Validate password before final token claim or roll back claim on changeset errors, and atomically claim the exact token together with password mutation. On success delete other outstanding tokens and revoke existing sessions; direct to ordinary sign-in rather than logging in. OWASP recommends single-use, user-bound reset tokens, neutral invalid-token feedback, session invalidation, and normal login after reset. [CITED: https://cheatsheetseries.owasp.org/cheatsheets/Forgot_Password_Cheat_Sheet.html]

**Warning signs:** A rejected password submission cannot be retried, a second redemption changes the password, or an old session remains authenticated.

### Pitfall 3: Correct UI masking a generated wrapper that cannot send invitations

**What goes wrong:** Example-app-specific config makes invitation browser tests pass although a fresh generated host cannot create or deliver its own invitation. **Why:** The generated use Sigra.Organizations wrapper passes only repo and schemas; library options emails_module, secret_key_base, url_builder, and user_registration_changeset_fn default to nil, and creation/signup paths require them. [VERIFIED: priv/templates/sigra.install/organizations/organizations.ex:33-42; lib/sigra/organizations.ex:152-208; lib/sigra/organizations/invitations.ex:84-105,244-263,552-565]

**How to avoid:** First prove a newly generated Organizations host can issue/deliver an invite using endpoint, generated email module, existing VerifiedRoutes helper and generated registration changeset. Then capture it via local mailbox and open its invite URL. [VERIFIED: lib/sigra/organizations/invitations.ex:244-263; CONTEXT D-02]

**Warning signs:** Tests manually seed invitation rows/tokens, use the example app's dirty invitation LiveView, or set hidden test-only wrapper options.

### Pitfall 4: Only checking invitation status before the membership transaction

**What goes wrong:** Revocation or another acceptance races after the view loads the invite but before membership is created. **Why:** Current accept/signup paths load the invitation outside their transaction and then write membership and acceptance state. [VERIFIED: lib/sigra/organizations/invitations.ex:293-303,338-347,567-592,632-685]

**How to avoid:** In the same transaction as membership or user registration, lock or conditionally claim the invitation while rechecking pending, expiry, revocation, and unaccepted status. Test accept-versus-revoke and concurrent acceptance against generated PostgreSQL. Ecto exposes query locking. [CITED: https://ecto.hexdocs.pm/3.14.2/Ecto.Query.html#lock/3]

**Warning signs:** A unit test over Ecto.Multi shape is the sole evidence for mutual exclusion; in the DB two users can both receive membership.

### Pitfall 5: Treating link identity as sufficient without account binding

**What goes wrong:** An already signed-in visitor can consume a confirmation token issued to a different user. **Why:** Current confirmation API accepts token without expected account ID; Phoenix generated-auth documentation advises requiring login as the intended account before confirmation to avoid credential pre-stuffing. [VERIFIED: lib/sigra/auth.ex:1097-1153; CITED: https://phoenix.hexdocs.pm/1.8.15/Mix.Tasks.Phx.Gen.Auth.html]

**How to avoid:** Require signed-in account ID to match the token user at the explicit action. Tell anonymous/mismatched visitors to sign in as the intended address and reopen the email; keep state unchanged for those cases.

**Warning signs:** Tests assert rendered state but omit persisted owner and visitor confirmation state after submit.

### Pitfall 6: Treating disabled email input as copyable or as identity proof

**What goes wrong:** Invitee cannot easily recover/copy the bound address, or client data controls which account joins. **How to avoid:** Render the address as readable text or a keyboard-copyable/read-only control while deriving identity from the server-verified invitation envelope. WCAG requires errors to identify the item in error in text; WAI form guidance recommends associating instructions/errors accessibly. [CITED: https://www.w3.org/WAI/WCAG22/Understanding/error-identification; https://www.w3.org/WAI/tutorials/forms/notifications/]

**Warning signs:** Only a disabled field contains the email, no usable sign-in-as-invitee action exists, or the handler trusts submitted email.

### Pitfall 7: Claiming CI parity before the runner can select the new journeys

**What goes wrong:** Tests exist but the owned generated-host job never invokes them, or controller routes are “proven” by direct controller calls. **How to avoid:** Extend the journey selector and runner, preserve generated mode config, add Organizations/no-Organizations host compositions, and keep results in the existing owned CI lane. Current selector permits registration/reset/reactivation and matrixes Core LiveView/controller against passkeys off/on; the workflow invokes the runner. [VERIFIED: scripts/ci/generated-public-auth-smoke.sh:26-31,68-99,447-460; .github/workflows/ci.yml:1506-1589]

**Warning signs:** New Playwright specs only run against the checked-in example app; CI goes green without selecting the new spec or generated host.

## Code Examples

Examples are illustrative implementation shapes for planning; the new function names, option keys and return labels in these sketches are [ASSUMED] placeholders, not a locked public API. Preserve repo/schema injection conventions.

### Explicit confirmation action and expected user

~~~elixir
# Conceptual API boundary: GET renders; explicit submit redeems.
case Auth.confirm_user(token, expected_user_id: current_user.id) do
  {:ok, confirmed_user} -> show_success(confirmed_user)
  {:error, :account_mismatch} -> show_sign_in_as_intended_account()
  {:error, reason} -> show_truthful_recovery(reason)
end
~~~

Current confirm_user/3 has no expected-user argument and current LiveView already separates GET render from explicit confirm_link event; retain that UI action while adding identity binding and changing controller semantics. [VERIFIED: lib/sigra/auth.ex:1097-1153; priv/templates/sigra.install/core/confirmation_live.ex:141-165]

### Token claim in the same transaction as protected mutation

~~~elixir
# Conceptual transaction order; use the repository's existing Ecto.Multi style.
Multi.new()
|> Multi.run(:claim_token, fn repo, _changes ->
  # Lock or conditionally update this exact unconsumed token.
  # Return an error when another transaction already claimed it.
end)
|> Multi.run(:protected_change, fn repo, %{claim_token: token} ->
  # Update password, add membership, or confirm the matching account.
end)
|> repo.transact()
~~~

For reset, a password changeset error must roll back the claim so the user can retry; after success revoke sessions and other tokens. For invitations, the claim must recheck status and expiry atomically with membership/signup. Ecto/PostgreSQL row locking is one standard primitive; a conditional write with checked row count is another. [CITED: https://ecto.hexdocs.pm/3.14.2/Ecto.Query.html#lock/3; https://cheatsheetseries.owasp.org/cheatsheets/Forgot_Password_Cheat_Sheet.html]

### Confirmation code normalization and limiter forwarding

The existing LiveView strips literal spaces then validates six digits before calling the account-scoped code API. Exact source expressions are String.replace(code, " ", "") and ~r/\A[0-9]{6}\z/ in priv/templates/sigra.install/core/confirmation_live.ex:221-225. Keep the same policy at the server boundary for controller input, and forward the configured limiter plus attempts/window. Config declares code options default: 5 and default: 900 (lib/sigra/config.ex:546-555); the library API expects option keys :rate_limiter, :max_code_attempts, and :code_window_ms (lib/sigra/auth.ex:1192-1208). [VERIFIED: cited lines]

Do not promise active rate limiting when host config leaves the limiter unset: config declares default: nil (lib/sigra/config.ex:492-502), and library code bypasses the check when nil. [VERIFIED: cited lines]

## State of the Art

| Older / unsafe behavior | Current recommended behavior | Source | Planning impact |
|-------------------------|-----------------------------|--------|-----------------|
| A GET consumes a confirmation/recovery credential | GET is safe/read-only; explicit user action performs mutation | RFC 9110 §9.2.1: https://www.rfc-editor.org/rfc/rfc9110.html#section-9.2.1 | Separate render from redemption and assert state unchanged after navigation. |
| Reset tokens checked once before mutation | Single-use token claimed atomically with password update; rollback leaves token usable on validation failure | OWASP Forgot Password: https://cheatsheetseries.owasp.org/cheatsheets/Forgot_Password_Cheat_Sheet.html; Ecto lock docs: https://ecto.hexdocs.pm/3.14.2/Ecto.Query.html#lock/3 | Add real PostgreSQL concurrency and rollback contracts. |
| Auto-login after successful reset | Return to regular sign-in; invalidate existing sessions | OWASP Forgot Password: https://cheatsheetseries.owasp.org/cheatsheets/Forgot_Password_Cheat_Sheet.html | Update generated reset templates, tests, and stale flow documentation. |
| Older ASVS category labels | ASVS 5.0 uses current chapter names/versioning | OWASP ASVS 5.0: https://owasp.org/projects/asvs; https://github.com/OWASP/ASVS/tree/master/5.0/en | Use V2, V3, V6, V7, V8, V9, V11 labels below; avoid stale numbering. |

**Deprecated/outdated:** The reset user-struct helper is marked test-only/legacy and must not be called by generated completion. The generated reset flow documentation has a stale sample; update only the directly affected completion example. [VERIFIED: priv/templates/sigra.install/core/auth.ex:709-725; guides/flows/password-reset.md:126-156]

## Assumptions Log

| # | Claim | Section | Risk if Wrong |
|---|-------|---------|---------------|
| A1 | Verify the scoped referrer policy on fresh generated responses and inspect the actual page requests. | Security Domain / Research Resolutions | A token URL could leak in a referrer if policy is absent and a third-party resource loads. |
| A2 | Prove issued and delivered invitations in a fresh Organizations host after the generated wrapper is wired. | Standard Stack / Research Resolutions | Test-only setup could conceal a broken adopter configuration. |
| A3 | The controller route design is settled. Actual anonymous and signed-in requests and persisted account state still need execution evidence. | Research Resolutions | Keep the historical TODO pending until the generated-router receipt exists. |
| A4 | ASVS category mapping is a phase-specific recommendation, not a compliance certification. | Security Domain | Later assurance could overstate coverage. |
| A5 | New function/option/return names in Code Examples are illustrative placeholders only; actual API surface remains a planner implementation choice. | Code Examples | Copying the sketch literally may create unnecessary API churn or fail to compile. |

Other technical claims below cite repository source or primary documentation. Recommendations are labeled as recommendations.

## Research Resolutions

The implementation and proof paths below are settled. Their runtime assertions remain pending in `274-VALIDATION.md`.

1. **Controller confirmation routing** (RESOLVED)
   - The existing controller probe calls the controller directly. Plans 274-01 and 274-04 use a read-only GET and an explicit owner-bound POST on the emitted router. Exercise anonymous, mismatched, matching and replayed requests in a fresh controller install using the host-issued link. [VERIFIED: lib/sigra/install/features/core.ex:382-385; priv/templates/sigra.install/core/confirmation_controller.ex:78-95; scripts/ci/generated-confirmation-probe.exs:110-153]
   - Execution must prove that the requests reach the actual router, GET and rejections leave the token and `confirmed_at` unchanged, and the matching action persists `confirmed_at`. Plan 274-06 keeps the folded historical TODO pending until that receipt exists (D-03, D-06).
2. **Effective token-page referrer policy** (RESOLVED)
   - Plan 274-01 emits the scoped `:sigra_token_page` pipeline using Phoenix's secure browser headers. Apply it to generated confirmation, reset and invitation token routes in Plans 274-01, 274-02 and 274-04.
   - Execution must observe `Referrer-Policy: no-referrer` on actual token-page responses and check for third-party requests from fresh generated pages in Plans 274-04 and 274-06. Generated source inspection alone cannot establish the effective response or requests (D-06).
3. **Fresh Organizations issue and delivery** (RESOLVED)
   - Plan 274-03 wires the generated Organizations wrapper to the host endpoint's runtime key, verified invitation route, Accounts email delivery and generated registration changeset. The existing wrapper omits required options with nil defaults. [VERIFIED: priv/templates/sigra.install/organizations/organizations.ex:33-42; lib/sigra/organizations.ex:152-208; lib/sigra/organizations/invitations.ex:84-105,244-263]
   - Plan 274-04 gates browser acceptance on normal generated `Organizations.create_invitation/1` and the actual local Swoosh delivery. Plan 274-06 expands the proof across supported Core compositions. Execution must show the untouched generated wrapper issues and delivers the exact link without fixture-injected signing, mail or registration config (D-02).
4. **Organizations-off runner and route absence** (RESOLVED)
   - Organizations routes are feature-conditional and the current runner exposes Core and passkeys only. Plan 274-06 adds an Organizations selector and one controller/passkeys-off case installed with `--no-organizations`. Keep the four existing enabled cells and select the absence journey only in its designated case. [VERIFIED: lib/sigra/install/features/organizations.ex:36-38; scripts/ci/generated-public-auth-smoke.sh:26-99]
   - Execution must prove the isolated runner cell omits the invitation fixture, the emitted router has no matching invitation route, and the fresh host returns HTTP 404. Retain invitation acceptance in both Core compositions when Organizations is installed (D-01).

## Environment Availability

Fresh host proof uses the existing Phoenix/Playwright/PostgreSQL setup.

| Dependency | Required By | Available | Version / evidence | Fallback |
|------------|-------------|-----------|--------------------|----------|
| Elixir/Erlang | Host generation and library tests | ✓ | Local Elixir 1.19.5-otp-28 and Erlang 28.5; .tool-versions contains exact lines elixir 1.19.5-otp-28 and erlang 28.5. [VERIFIED: .tool-versions:1-2] | — |
| Phoenix generator | Fresh host creation | ✓ | CI command is mix archive.install --force hex phx_new 1.8.8; project lock value is "phoenix": {:hex, :phoenix, "1.8.15", ...}. [VERIFIED: .github/workflows/ci.yml:1551-1553; mix.lock:47] | — |
| Node/npm | Playwright | ✓ | Local Node 26.10.0/npm 11.19.1; CI sets node-version to 20 and runs npm ci. [VERIFIED: .github/workflows/ci.yml:1540-1544] | Use CI-compatible runtime if needed. |
| Playwright / Chromium | Browser and axe proof | ✓ | Local Playwright Test 1.59.1 and Chromium available; CI installs dependencies and browsers. Existing package lives at test/example/priv/playwright/package.json. | — |
| PostgreSQL | Generated DB state and concurrency contracts | ✓ | Local port 5432 accepts connections; CI pins image docker.io/library/postgres:15@sha256:baa22e6286bf832cb147b8bb5aa9d8bc999846d69c21d11bf63f58fbeed1fa48. [VERIFIED: .github/workflows/ci.yml:1527-1539] | No meaningful substitute for race proof; use generated CI lane. |
| Docker | Optional local generated host/browser runtime | ✓ | Local Docker 29.5.2; not required if local services are available. | Existing local database/toolchain. |

**Missing dependencies with no fallback:** None observed.  
**Missing dependencies with fallback:** None observed.

## Validation Architecture

Nyquist validation is enabled: workflow.nyquist_validation is true in .planning/config.json:16-21. Important existing transaction tests use MockRepo; add real PostgreSQL contract coverage where locking/rollback is the property.

### Test Framework

| Property | Value |
|----------|-------|
| Framework | ExUnit for library contracts; Playwright Test 1.59.1 and axe-core/playwright for browser journeys |
| Config file | mix.exs; test/example/priv/playwright/playwright.config.ts |
| Quick run command | mix test test/sigra/auth_test.exs test/sigra/organizations/invitations_test.exs |
| Full phase proof | After extending journey selection: scripts/ci/generated-public-auth-smoke.sh --matrix tests/generated-public-auth.spec.ts, then the owned CI workflow lane with non-skipped evidence. |

### Phase Requirements → Test Map

| Req ID | Behavior | Test Type | Automated Command | File Exists? |
|--------|----------|-----------|-------------------|-------------|
| AUTHUI-07 | Emailed spaced code works; wrong code rejects then valid retry succeeds; link GET has no side effect; only matching signed-in account can consume; invalid/replay preserves state | Browser + contract | Extend generated-public-auth runner; focused mix test test/sigra/auth_test.exs | Partial: generated-confirmation.spec.ts and confirmation probe exist; controller currently direct-calls controller |
| AUTHUI-07 | Invalid password can be corrected with same token; success revokes sessions/tokens; no auto-login; new password signs in; controller and LiveView use signed token | Browser + real PostgreSQL | Focused auth tests and generated-host reset completion journey | Partial: reset probe proves LiveView completion/replay, not correction/session/sign-in/controller |
| AUTHUI-07 | Invitation signup or matching-account acceptance works; mismatch has no accept action and gives sign-in/reopen path; rejected states have no accept action | Browser + contract | Add invitation journey and Organizations-on/off host cases | Missing generated-host journey; library and generated LiveView tests/source exist |
| AUTHUI-07 | Revocation-before-claim prevents membership; at most one concurrent accept wins; rejected state causes no mutation | Real PostgreSQL contract | Focused invitation/auth contract tests using competing requests | Partial: invitations test lines 1113-1151 checks Multi with MockRepo; no concurrent DB proof found |

**Sampling rate**

- Per task: focused ExUnit files, formatter/static checks, generated-copy parity.
- Before browser execution: Playwright --list; then fresh generated hosts, role selectors/stable hooks, LiveView readiness and no fixed sleeps.
- Phase gate: Core LiveView and controller evidence; invitation in supported Core compositions; route absent when Organizations is omitted; targeted axe after meaningful interactions; CI-owned lane passing with evidence.

**Wave 0 gaps**

- [ ] Extend public-auth runner/spec journey selector for confirmation completion, reset completion, and invitations.
- [ ] Wire generated Organizations setup for real invitation delivery; provide no-Organizations host composition and route-absence assertion.
- [ ] Add real PostgreSQL claim, rollback, session, and invitation-race contracts.
- [ ] Replace controller confirmation direct-call probe with actual router requests and persisted-state checks.
- [ ] Add controller reset browser proof plus password correction, old-session invalidation, and normal sign-in proof.
- [ ] Inspect effective Referrer-Policy and page requests on a fresh host.

## Security Domain

ASVS 5.0 mapping below is specific to these flows, not a compliance certification. Official source: https://github.com/OWASP/ASVS/tree/master/5.0/en

### Applicable ASVS Categories

| ASVS Category | Applies | Standard Control |
|---------------|---------|-----------------|
| V2 Validation and Business Logic | Yes | Validate token state, identity, membership and single-use status in backend; prevent replay/race. |
| V3 Web Frontend | Yes | Safe token-page rendering, avoid referrer leakage, accessible errors/recovery. |
| V6 Authentication | Yes | Bind confirmation/reset to intended user; require normal sign-in after reset. |
| V7 Session Management | Yes | Revoke existing sessions after reset; prove old sessions cannot authenticate. |
| V8 Authorization | Yes | Enforce invitation email/account and membership checks server-side. |
| V9 Self-contained Tokens | Yes | Verify signed envelope, purpose, expiry and one-time behavior. |
| V11 Cryptography | Yes | Preserve HMAC/signing primitives; do not hand-roll token cryptography. |

### Known Threat Patterns for Phoenix/Ecto Generated Auth

| Pattern | STRIDE | Standard Mitigation |
|---------|--------|---------------------|
| GET or scanner consumes token | Tampering | Keep GET safe; explicit submit performs mutation. [CITED: RFC 9110 §9.2.1] |
| Confirmation link confirms a different account | Spoofing / Elevation of privilege | Match current signed-in account ID to token owner at redemption. Phoenix generated-auth docs describe pre-stuffing risk. |
| Reset replay or concurrent redemption | Tampering | Atomic single-use token claim with password update; rollback on validation error; revoke sessions on success. [CITED: OWASP Forgot Password; Ecto lock docs] |
| Invite revoked while accept page is open | Tampering / Elevation of privilege | Recheck and claim invitation in same DB transaction as membership/signup. |
| Token leaks through referrer | Information disclosure | Inspect effective Referrer-Policy; avoid third-party resources and add scoped no-referrer behavior if needed. [CITED: OWASP Forgot Password] |
| Browser changes invitation email | Spoofing / Elevation of privilege | Derive identity from verified server-side invitation, not submitted field. |
| Password error burns reset token | Denial of service | Let failed changeset roll back so the user can correct input. |

### Accessible rejection and recovery states

Associate error text with the affected field/control, keep focus and keyboard use, and give an actionable next step. WCAG 2.2 SC 3.3.1 requires detected input errors be identified and described in text; WAI form notifications describe accessible associations for field guidance and post-submit feedback. [CITED: https://www.w3.org/WAI/WCAG22/Understanding/error-identification; https://www.w3.org/WAI/tutorials/forms/notifications/]

## Sources

### Primary (HIGH confidence)

- Repository source opened in this session: Core route/auth templates, Sigra.Auth, Organizations invitation code/wrapper, generated-host probes/runners, focused tests, workflow, brand and planning context. Claim-level paths are cited inline.
- OWASP Forgot Password Cheat Sheet — https://cheatsheetseries.owasp.org/cheatsheets/Forgot_Password_Cheat_Sheet.html — reset token properties, neutral failure, referrer/session and post-reset sign-in guidance.
- OWASP Email Validation and Verification Cheat Sheet — https://cheatsheetseries.owasp.org/cheatsheets/Email_Validation_and_Verification_Cheat_Sheet.html — ownership verification and email comparison guidance.
- RFC 9110 §9.2.1 — https://www.rfc-editor.org/rfc/rfc9110.html#section-9.2.1 — safe methods do not request state changes.
- Phoenix 1.8.15 auth generator docs — https://phoenix.hexdocs.pm/1.8.15/Mix.Tasks.Phx.Gen.Auth.html — confirmation identity/pre-stuffing guidance.
- Ecto 3.14.2 query lock docs — https://ecto.hexdocs.pm/3.14.2/Ecto.Query.html#lock/3 — database row locking.
- W3C WCAG 2.2 SC 3.3.1 — https://www.w3.org/WAI/WCAG22/Understanding/error-identification — text identification of input errors.
- WAI Forms Notifications — https://www.w3.org/WAI/tutorials/forms/notifications/ — accessible field and submit-result feedback.
- OWASP ASVS 5.0 — https://owasp.org/projects/asvs and https://github.com/OWASP/ASVS/tree/master/5.0/en — current verification categories.

### Secondary (MEDIUM confidence)

- No secondary source was needed for material decisions; project context and primary documentation support the recommendations.

### Tertiary (LOW confidence)

- None used as authoritative evidence.

## Project Constraints (from AGENTS.md)

- Preserve the current `sg-*` cascade-layer/BEM design system, public `--sg-*` token names, the Kiln brand contract, and Light/Dark/System modes. [VERIFIED: AGENTS.md:5-12; brand/BRAND.md:1-5] The required values are quoted in the source: “Preserve the `sg-*` cascade-layer/BEM design system”; “Preserve public `--sg-*` token names”; “Support Light, Dark, and System modes.”
- Keep browser checks deterministic: use role selectors or stable hooks, wait for LiveView readiness, and do not use fixed sleeps. Rehearse the changed journey as a first-time user and apply the v1.52 review lessons. [VERIFIED: `AGENTS.md:13-17`] Exact constraints: “role selectors, stable hooks, LiveView readiness, no sleeps” and “Rehearse the changed task as a first-time user”.
- Prefer existing code or a small local implementation. Add no package unless demonstrated benefits exceed dependency tree, security, and maintenance cost, with a clear adoption boundary. [VERIFIED: `AGENTS.md:21-22`] Exact directive: “Prefer existing code or a small local implementation for bounded needs.”
- Within authorized work, use deterministic tests, browser automation, CI polling, and committed machine-readable evidence; never waive missing evidence. Run cheap consistency checks before long runs and local checks before hosted CI. [VERIFIED: `AGENTS.md:25-31`]
- Measure CI job duration, critical path, repeated work, and cache misses; do not speculate about caches or weaker gates. If Docker is used, name and track task-owned resources and remove only those resources. [VERIFIED: `AGENTS.md:32-36`]
- Do not expand into unrelated auth inventory or Storybook work: Phase 275 owns the wider generated-auth proof inventory. [VERIFIED: `.planning/phases/274-confirmation-reset-completion-and-invitations/274-CONTEXT.md`, Deferred Ideas; `.planning/ROADMAP.md:95-104`]

## Architecture Patterns

### System Architecture Diagram

```mermaid
flowchart LR
  M[Visitor starts journey] --> H[Fresh generated Phoenix host]
  H -->|normal request or invitation setup| D[Host email module]
  D --> B[Run-owned local mailbox]
  B -->|host-issued code/link| V[Generated confirmation, reset, or invitation surface]
  V -->|explicit submit| A[Sigra Auth / Organizations API]
  A -->|validate identity, TTL, status, and claim| T[PostgreSQL transaction]
  T -->|success or truthful rejection| V
  V -->|rendered state and targeted axe| P[Playwright journey evidence]
  A -->|contract assertions| C[Focused backend contract tests]
```

This matches the existing generated-public-auth runner: it creates a fresh app, installs Sigra, starts the host with a local delivery fixture, then runs browser journeys against that host. [VERIFIED: `scripts/ci/generated-public-auth-smoke.sh:361-460`; `scripts/ci/generated-public-auth-recovery.exs:30-104`]

### Recommended Project Structure

Keep changes at the existing seams rather than introducing a new subsystem:

```text
priv/templates/sigra.install/core/       # generated confirmation and reset surfaces/APIs
priv/templates/sigra.install/organizations/ # generated wrapper and invitation surface
lib/sigra/auth.ex                        # account-token claim and session invalidation
lib/sigra/organizations/invitations.ex    # invitation claim + membership transaction
scripts/ci/                              # fresh-host setup and journey orchestration
test/example/priv/playwright/tests/       # browser harness consumed by fresh-host runners
test/sigra/                              # fast contract coverage
```

The `test/example` Playwright files are harness code when explicitly loaded by the fresh-host runners; the generated runtime under test is the freshly scaffolded host, not the checked-in example application. [VERIFIED: `scripts/ci/admin-acceptance-smoke.sh:117-149,607-643`; `scripts/ci/generated-public-auth-smoke.sh:405-460`]

### Pattern 1: Request credential, capture it, redeem it through the emitted surface

**What:** Issue confirmation/reset credentials through normal generated routes and invitation credentials through the generated Organizations wrapper, capture the delivered message in the run-owned mailbox, and redeem the actual value in a browser. Avoid fixture-created tokens because that skips host configuration and email wiring. [VERIFIED: `scripts/ci/generated-public-auth-recovery.exs:30-104`; CONTEXT D-02]

**When to use:** All phase browser acceptance journeys. For fast contracts, construct signed/hashed tokens directly only when the test is explicitly testing library semantics and state changes.

The installed route branches are distinct. Exact router template values:

```elixir
live "/confirm", ConfirmationLive
live "/confirm/:token", ConfirmationLive, :confirm
get "/confirm", ConfirmationController, :new
post "/confirm", ConfirmationController, :create
get "/confirm/:token", ConfirmationController, :confirm
post "/confirm/resend", ConfirmationController, :resend
get "/reset_password/:token", ResetPasswordController, :edit
put "/reset_password/:token", ResetPasswordController, :update
```

These exact route values are emitted by `lib/sigra/install/features/core.ex:376-385,426-429`. The Organizations feature injects `live_session :invitations_public` and `live "/invitations/:token/accept", InvitationAcceptLive` when enabled (`lib/sigra/install/features/organizations.ex:1-13`); test the no-Organizations host separately to prove route absence.

### Pattern 2: Bind every redemption to current identity and a single-use transaction

**What:** A valid signature or token lookup is only the start of redemption. The state-changing transaction must re-read or lock/conditionally claim the exact unconsumed record while applying the protected mutation. [CITED: `https://ecto.hexdocs.pm/3.14.2/Ecto.Query.html#lock/3`]

**When to use:** Confirmation token action, reset token redemption, and invitation acceptance/revocation races. Use real PostgreSQL contract coverage for concurrency and rollback guarantees; mocks can assert Multi shape but cannot establish database locking behavior.

Current seams that need the plan's attention:

- Core `Auth.confirm_user/3` looks up a hashed token before building a Multi and accepts no expected user ID; LiveView's explicit action calls the same API without account-match binding. Exact code values are `repo.get_by(user_token_schema, token: hashed_token, context: "confirm")` and `where: t.user_id == ^user.id` in `lib/sigra/auth.ex:1097-1153`. [VERIFIED: `lib/sigra/auth.ex:1097-1153`]
- Generated wrapper documentation states “Rate-limited to 5 attempts per user per 15 minutes.” Yet confirm_user_by_code/2 passes only user/schema options. Generated sigra_config forwards reset and rate_limiting but not confirmation. Library source reads exact option keys :rate_limiter, :max_code_attempts, and :code_window_ms, with max_attempts default 5 and window_ms default 900_000. [VERIFIED: priv/templates/sigra.install/core/auth.ex:583-597,736-779; lib/sigra/auth.ex:1192-1208]
- `Sigra.Auth.reset_password/4` looks up the token before its Multi and deletes all tokens only after password update; its generated controller already passes the signed token to the safe wrapper, while the generated LiveView form/submit route reaches the legacy user-struct helper and login flow. [VERIFIED: `lib/sigra/auth.ex:1391-1428`; `priv/templates/sigra.install/core/reset_password_controller.ex:59-82`; `priv/templates/sigra.install/core/reset_password_live.ex:75-85,189-199`]
- Invitation view/load and accept paths read the invitation before the transaction. `run_accept_multi` currently appends membership creation then updates invitation acceptance using that already-loaded invitation; signup similarly loads before its transaction. Recheck/claim exact pending, unexpired, unrevoked status inside the membership/signup transaction. [VERIFIED: `lib/sigra/organizations/invitations.ex:293-303,338-347,567-592,632-685`]

### Pattern 3: Keep browser journeys and backend guarantees separate

The existing generated confirmation browser spec covers literal spaced code paste, wrong-code feedback, retry success, and axe. The runner scaffolds a new Phoenix host before invoking it. [VERIFIED: `test/example/priv/playwright/tests/generated-confirmation.spec.ts:77-128`; `scripts/ci/admin-acceptance-smoke.sh:117-149,607-643`]

The existing generated reset probe already completes a LiveView reset, observes that replay no longer succeeds, and checks recovery. It does not prove password-correction then retry, old-session revocation, normal sign-in with the new password, or controller completion. [VERIFIED: `scripts/ci/generated-reset-password-probe.exs:100-114`]

The confirmation backend probe has an explicit-action LiveView path, but its controller branch calls `ConfirmationController.confirm` directly rather than exercising the generated router. Replace the controller shortcut with real host requests and persisted `confirmed_at` assertions; response status alone does not close the folded TODO. [VERIFIED: `scripts/ci/generated-confirmation-probe.exs:43-61,110-153`; CONTEXT D-03]

The public-auth runner treats LiveView compilation with warnings as errors, while controller-only compilation permits warnings from intentionally absent later-phase LiveView routes and reports them. Preserve that distinction; do not broaden Phase 274 to silence unrelated Phase 275 route references. [VERIFIED: `scripts/ci/generated-public-auth-smoke.sh:315-341`]

### Recommended Plan Sequence

1. Close backend contracts first: account-bound explicit confirmation, code normalization/limiter forwarding, reset exact-token claim with rollback/session revocation, and invitation transactional claim. Add real PostgreSQL proof for race and rollback properties.
2. Correct generated surfaces and wrapper wiring: controller confirmation action/input, reset token path and normal sign-in, generated Organizations URL/email/signup callbacks, then invitation mismatch/rejected copy and keyboard-copyable identity.
3. Extend fresh-host setup and mailbox journey selectors for both Core modes; first prove invitation issuance/delivery without hidden fixture config. Add the no-Organizations route-absence case.
4. Run inexpensive formatting, static parsing, generated-copy parity, focused contract checks, and Playwright --list before the fresh-host browser matrix.
5. Capture route/state proof, browser transitions, targeted post-interaction axe, response-header check, and evidence in the current owned CI lane. Review measured runner duration and avoid multiplying passkey combinations outside these journeys.

Invitation LiveView has separate branches for signup, matching-account accept, mismatch, invalid, expired, revoked, and already-accepted states. The verbatim branch values are `:signup`, `:accept`, `:mismatch`, `:invalid`, `:expired`, `:revoked`, and `:already_accepted` in priv/templates/sigra.install/organizations/live/invitation_accept_live.ex:368-396,438-477. Keep rejected branches free of accept controls, preserve server-side identity checks, and provide the locked sign-out/sign-in/reopen guidance for mismatch. [VERIFIED: priv/templates/sigra.install/organizations/live/invitation_accept_live.ex:368-396,438-477]

Controller confirmation code input emits maxlength="6" and pattern="[0-9]{6}"; those constraints reject or truncate the grouped value shown in email. Accept the exact displayed value and normalize only permitted spaces at the server boundary. [VERIFIED: priv/templates/sigra.install/core/confirmation_html.ex:26-38]

### Anti-Patterns to Avoid

- **Confirm on GET:** Crawlers and link prefetchers can follow links; RFC 9110 defines GET as a safe method whose requested semantics are read-only. Keep GET rendering-only and require an explicit POST/LiveView action. [CITED: `https://www.rfc-editor.org/rfc/rfc9110.html#section-9.2.1`]
- **Trust only a signed token or a preloaded record:** Check account identity, expiry, revocation, and single-use status at redemption time; perform the claim with the mutation in one database transaction. [CITED: `https://ecto.hexdocs.pm/3.14.2/Ecto.Query.html#lock/3`; `https://cheatsheetseries.owasp.org/cheatsheets/Forgot_Password_Cheat_Sheet.html`]
- **Automatically log the user in after reset:** OWASP recommends returning to normal authentication after reset and invalidating existing sessions; otherwise success hides the sign-in check and leaves other sessions active. [CITED: `https://cheatsheetseries.owasp.org/cheatsheets/Forgot_Password_Cheat_Sheet.html`]
- **Make invitation controls decide identity:** Keep server-side email binding and authorization, regardless of whether a field is read-only/copyable. Invitation acceptance must be rejected server-side for mismatched signed-in users. [VERIFIED: `priv/templates/sigra.install/organizations/live/invitation_accept_live.ex:147-180,325-361`; CONTEXT D-09]
- **Treat the checked-in example app as generated output:** `test/example/lib/example_web/controllers/reset_password_html.ex` and `test/example/lib/example_web/live/invitation_accept_live.ex` are dirty user-owned files in this checkout; do not overwrite or treat as source truth. Installer templates are canonical. [VERIFIED: git status observed 2026-11-25; `priv/templates/sigra.install/`]

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| Password-reset token validation and expiry | A second bespoke token scheme in templates | Existing signed-token `Auth.reset_user_password(token, attrs)` wrapper and `Sigra.Auth.reset_password/4` | Existing API owns signature verification, token storage lookup, password policy and token cleanup. [VERIFIED: `priv/templates/sigra.install/core/auth.ex:697-707`; `lib/sigra/auth.ex:1391-1428`] |
| Session invalidation | Custom session deletion or client-only logout | Existing `Sigra.Auth.delete_all_sessions/3` and generated `UserSession` persistence | Existing function deletes session records and publishes disconnects. [VERIFIED: `lib/sigra/auth.ex:1760-1799`; `priv/templates/sigra.install/core/user_session.ex:25-39`] |
| Concurrency coordination | Process-local locks | Ecto/PostgreSQL row lock or atomic conditional claim inside transaction | Other app workers share the same database, not the local process. [CITED: `https://ecto.hexdocs.pm/3.14.2/Ecto.Query.html#lock/3`] |
| Shared status/error UI | Per-screen notification mechanism | Existing shared auth status/alert components and field error relationships | Keeps generated visual/accessibility structure consistent. [VERIFIED: `priv/templates/sigra.install/core/components/` and `brand/BRAND.md`] |

**Key insight:** A token journey is not complete when the signature parses. The proof must establish the intended user/org state changed exactly once, rejected state stayed unchanged, and the same user can take the documented next step. [CITED: `https://cheatsheetseries.owasp.org/cheatsheets/Forgot_Password_Cheat_Sheet.html`; CONTEXT D-03, D-06, D-07, D-10]

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH — pinned runtime/dependency versions and existing Playwright/PostgreSQL generated-host lane read from repository/runtime.
- Architecture: HIGH — templates and transaction paths read directly; actual generated route outcome remains open.
- Security: MEDIUM — primary OWASP, RFC, Phoenix, Ecto, W3C and ASVS guidance consulted; final behavior still requires implementation proof.
- Pitfalls: HIGH/MEDIUM — repository defects/evidence gaps observed; concurrency strategy grounded in Ecto/PostgreSQL guidance and requires contract tests.

**Research date:** 2026-11-25  
**Valid until:** 2026-12-25 for repository architecture; re-check official dependency/security guidance after that date.

## RESEARCH COMPLETE
