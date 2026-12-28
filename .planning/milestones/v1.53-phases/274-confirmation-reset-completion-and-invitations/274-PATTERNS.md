# Phase 274: Confirmation, Reset Completion, and Invitations - Pattern Map

**Mapped:** 2026-11-25  
**Files analyzed:** 24 inferred/expected implementation and evidence files  
**Analogs found:** 22 / 24; the two new PostgreSQL contract suites have infrastructure analogs but no direct concurrency-behavior analog

The file set below is inferred from CONTEXT.md and RESEARCH.md; exact new test filenames remain a planner choice. Installer templates are generated-host implementation truth. The checked-in Playwright specs are harness patterns that the fresh-host runner loads, not generated-host evidence by themselves. The checked-in example Organizations wrapper is used only as a configuration reference. Dirty example runtime files, including test/example/lib/example_web/controllers/reset_password_html.ex and test/example/lib/example_web/live/invitation_accept_live.ex, are excluded.

All named analogs were checked with git ls-files and are tracked source. No local .codex/skills or .agents/skills files were present.

## File Classification

| New/Modified File | Role | Data Flow | Closest Analog | Match Quality |
|-------------------|------|-----------|----------------|---------------|
| lib/sigra/auth.ex | service | request-response | lib/sigra/auth.ex token APIs | exact |
| lib/sigra/organizations/invitations.ex | service | request-response | lib/sigra/organizations/invitations.ex acceptance APIs | exact |
| lib/sigra/install/features/core.ex | route/config | request-response | same feature route emission | exact |
| priv/templates/sigra.install/core/auth.ex | service wrapper | request-response | same generated auth context wrapper | exact |
| priv/templates/sigra.install/core/confirmation_live.ex | controller (LiveView) | event-driven | same template’s explicit confirmation action | exact |
| priv/templates/sigra.install/core/confirmation_controller.ex | controller | request-response | same controller’s code/resend actions | exact |
| priv/templates/sigra.install/core/confirmation_html.ex | component | request-response | same generated auth HTML forms | exact |
| priv/templates/sigra.install/core/reset_password_live.ex | controller (LiveView) | event-driven | same template’s validation and recovery states | exact |
| priv/templates/sigra.install/core/reset_password_controller.ex | controller | request-response | same controller’s signed-token update | exact |
| priv/templates/sigra.install/organizations/organizations.ex | service wrapper/config | request-response | same generated Organizations wrapper | exact |
| priv/templates/sigra.install/organizations/router_injection.ex | route | request-response | same public invitation route | exact |
| priv/templates/sigra.install/organizations/live/invitation_accept_live.ex | controller (LiveView) | event-driven | same invitation branch/action structure | exact |
| scripts/ci/generated-confirmation-probe.exs | test | request-response | same generated-host probe | exact |
| scripts/ci/generated-reset-password-probe.exs | test | request-response | same generated-host probe | exact |
| scripts/ci/generated-public-auth-recovery.exs | test/utility | event-driven | same local recovery mailbox fixture | exact |
| scripts/ci/generated-public-auth-smoke.sh | utility/config | batch | same fresh-host runner | exact |
| test/example/priv/playwright/tests/generated-confirmation.spec.ts | test | event-driven | same code-paste journey and axe check | exact |
| test/example/priv/playwright/tests/generated-public-auth.spec.ts | test | event-driven | shared readiness, feedback, and axe helpers | role-match |
| test/example/priv/playwright/tests/generated-invitation-acceptance.spec.ts (inferred) | test | event-driven | generated-confirmation.spec.ts and generated-public-auth.spec.ts | partial |
| test/sigra/auth_test.exs | test | request-response | same unit token/code/reset tests | exact |
| test/sigra/organizations/invitations_test.exs | test | request-response | same unit invitation state/Multi tests | exact |
| test/sigra/auth/reset_completion_atomicity_test.exs (inferred) | test | request-response | test/sigra/auth/magic_link_and_reset_request_audit_atomicity_test.exs; test/support/postgres_case.ex | role-match |
| test/sigra/organizations/invitation_claim_atomicity_test.exs (inferred) | test | request-response | test/support/postgres_case.ex; invitations_test.exs Multi assertions | partial |
| guides/flows/password-reset.md | documentation | transform | current password-reset flow guide | exact |

## Pattern Assignments

### Library token and session services

**Files:** lib/sigra/auth.ex, lib/sigra/organizations/invitations.ex  
**Role/data flow:** service, request-response with database transactions

**Confirmation analog — lib/sigra/auth.ex (selected excerpt from lines 1095-1134):**

The surrounding token decoding, hashed-token lookup, query binding, and return handling are omitted here; the excerpt shows the existing mutation Multi shape.

~~~elixir
hashed_token = Token.hash_token(raw_token)

case repo.get_by(user_token_schema, token: hashed_token, context: "confirm") do
  nil ->
    {:error, :token_invalid}

  token_record ->
    multi =
      Multi.new()
      |> Multi.run(:confirm_user, fn _repo, _changes ->
        user = repo.get!(user_schema, token_record.user_id)

        if user.confirmed_at do
          {:error, :already_confirmed}
        else
          now = DateTime.utc_now() |> DateTime.truncate(:second)
          changeset = Ecto.Changeset.change(user, confirmed_at: now)

          case repo.update(changeset) do
            {:ok, updated} -> {:ok, updated}
            {:error, changeset} -> {:error, changeset}
          end
        end
      end)
      |> Multi.run(:delete_tokens, fn _repo, _changes ->
        import Ecto.Query

        query =
          from(t in user_token_schema,
            where: t.user_id == ^token_record.user_id,
            where: t.context in ["confirm", "confirm_code"]
          )

        repo.delete_all(query)
        {:ok, :deleted}
      end)
end
~~~

This is the transaction/error-return shape to extend, not a safe claim implementation to copy unchanged: token lookup currently precedes the transaction and the API has no expected-account argument. Recheck or lock the exact token and enforce the intended signed-in user within the claim transaction; invalid/replayed tokens must leave both account and token state unchanged.

**Confirmation-code configuration analog — lib/sigra/auth.ex (lines 1192-1208):**

~~~elixir
def verify_confirmation_code(repo, code, opts \\ []) do
  user_id = Keyword.fetch!(opts, :user_id)
  user_token_schema = Keyword.fetch!(opts, :user_token_schema)
  user_schema = Keyword.fetch!(opts, :user_schema)
  rate_limiter = Keyword.get(opts, :rate_limiter)
  max_attempts = Keyword.get(opts, :max_code_attempts, 5)
  window_ms = Keyword.get(opts, :code_window_ms, 900_000)

  if rate_limiter do
    rate_limiter.check_rate("sigra:confirm_code:#{user_id}", max_attempts, window_ms)
  else
    :ok
  end
end
~~~

The generated wrapper must pass the configured limiter when present, confirmation.code_max_attempts, and confirmation.code_window_seconds converted to milliseconds. The limiter is optional; do not describe attempts as bounded when it is unset.

**Reset transaction analog — lib/sigra/auth.ex (selected excerpt from lines 1396-1428):**

The surrounding signed-token decoding, lookup, and return handling are omitted; the excerpt shows the current password-update/token-cleanup transaction.

~~~elixir
case repo.get_by(user_token_schema, token: hashed_token, context: "reset_password") do
  nil ->
    {:error, :token_invalid}

  token_record ->
    user = repo.get!(user_schema, token_record.user_id)

    case EnterpriseAuthPolicy.password_reset_allowed?(opts, user, opts) do
      {:deny, reason, _metadata} ->
        {:error, reason}

      :allow ->
        multi =
          Multi.new()
          |> Multi.run(:reset_password, fn _repo, _changes ->
            changeset = changeset_fn.(user, password_attrs)

            case repo.update(changeset) do
              {:ok, updated} -> {:ok, updated}
              {:error, changeset} -> {:error, changeset}
            end
          end)
          |> Multi.run(:delete_all_tokens, fn _repo, _changes ->
            import Ecto.Query

            query =
              from(t in user_token_schema,
                where: t.user_id == ^token_record.user_id
              )

            repo.delete_all(query)
            {:ok, :deleted}
          end)
    end
end
~~~

Keep password validation failure inside a transaction that rolls back without consuming the still-valid token. The current lookup happens before the Multi; make the exact-token claim atomic with the protected password change and token cleanup. A reset completion must not use the generated legacy user-struct helper.

**Session revocation analog — lib/sigra/auth.ex (lines 1772-1799):**

~~~elixir
def delete_all_sessions(config, user_id, opts \\ []) do
  {session_store, store_opts} = session_store_and_opts(config, opts)
  sessions = session_store.list_by_user(user_id, store_opts)

  except_token = Keyword.get(opts, :except_token)

  delete_opts =
    if except_token,
      do: Keyword.put(store_opts, :except_token, except_token),
      else: store_opts

  {count, _} = session_store.delete_all_for_user(user_id, delete_opts)
  pubsub = Keyword.get(opts, :pubsub)

  if pubsub do
    sessions
    |> Enum.reject(fn s -> except_token && s.hashed_token == except_token end)
    |> Enum.each(fn session ->
      live_socket_id = "users_sessions:#{Base.url_encode64(session.hashed_token)}"
      Phoenix.PubSub.broadcast(pubsub, live_socket_id, :disconnect)
    end)
  end

  Telemetry.event([:sigra, :session, :revoke_all, :stop], %{count: count}, %{user_id: user_id})
end
~~~

Reuse this session-store seam after a successful reset. The generated UserSession schema at priv/templates/sigra.install/core/user_session.ex:25-38 is persistence shape, not a second deletion implementation.

**Invitation acceptance analog — lib/sigra/organizations/invitations.ex (lines 293-303, 567-592, 632-685):**

~~~elixir
def accept(config, signed_token, %{email: _} = current_user) when is_binary(signed_token) do
  :ok = assert_secret_key_base!(config)
  with {:ok, invitation, _bound_email} <- verify_and_load(config, signed_token),
       :ok <- assert_user_matches_invitation(current_user, invitation),
       {:ok, org} <- fetch_org(config, invitation),
       {:ok, result} <- run_accept_multi(config, invitation, current_user, org) do
    {:ok, result}
  end
end

Multi.new()
|> Multi.append(Sigra.Organizations.add_member_multi(config, user_scope, org, user, invitation.role))
|> Multi.update(:accept_invitation, accept_changeset)
|> append_audit(config, "organization.invitation.accepted", user_scope, ...)
|> config.repo.transact()
~~~

The existing code already centralizes membership plus accepted_at and audit in a Multi, and signup chains user creation, confirmation, membership, and invitation update. Its invitation row is preloaded before the transaction. Move the pending/unexpired/unrevoked check and exact-row conditional claim into that same transaction; a prior committed revoke must win, and only one concurrent accept may insert membership. Existing email normalization and HMAC-bound identity checks remain authoritative.

**Invitation host setup analog — lib/sigra/organizations/invitations.ex (lines 84-97, 244-263):** creation asserts signing configuration, builds an accept URL through the supplied url_builder, then delivers email after successful creation. A nil url_builder fails clearly. This is why browser fixtures must request an invitation through the generated host and capture its delivered URL.

### Generated confirmation and reset templates

**Files:** priv/templates/sigra.install/core/auth.ex, confirmation_live.ex, confirmation_controller.ex, confirmation_html.ex, reset_password_live.ex, reset_password_controller.ex

**Generated context wrapper — core/auth.ex (lines 574-597, 697-707, 736-762):**

~~~elixir
def confirm_user(signed_token) when is_binary(signed_token) do
  Sigra.Auth.confirm_user(Repo, signed_token,
    user_schema: <%= schema_alias %>,
    user_token_schema: UserToken,
    secret_key_base: <%= web_module %>.Endpoint.config(:secret_key_base),
    confirmation_ttl: 48 * 60 * 60
  )
end

def confirm_user_by_code(%<%= schema_alias %>{} = user, code) when is_binary(code) do
  Sigra.Auth.verify_confirmation_code(Repo, code,
    user_id: user.id,
    user_schema: <%= schema_alias %>,
    user_token_schema: UserToken
  )
end

def reset_user_password(signed_token, attrs) when is_binary(signed_token) do
  reset_ttl = Keyword.get(sigra_config().token_ttl, :reset_password, 3_600)

  Sigra.Auth.reset_password(Repo, signed_token, attrs,
    secret_key_base: <%= web_module %>.Endpoint.config(:secret_key_base),
    user_token_schema: UserToken,
    user_schema: <%= schema_alias %>,
    changeset_fn: &<%= schema_alias %>.password_changeset/2,
    reset_ttl: reset_ttl
  )
end
~~~

Keep wrappers thin and use the host endpoint, schemas, and generated changeset. Update the confirmation-code docs (lines 583-597): current prose promises a fixed rate limit, but the wrapper sends no limiter or configured attempt/window values and Sigra.Config already declares those settings at lib/sigra/config.ex:492-555. Also forward the confirmation settings in generated sigra_config (core/auth.ex:736-762).

**LiveView confirmation — core/confirmation_live.ex (lines 141-165, 221-240):** GET params only assign the token and render an explicit phx-submit action; the emailed code path strips permitted spaces, validates six digits, and retains useful retry feedback. Keep that division. Add current-account binding to the explicit action and apply the same permitted-space normalization at the controller server boundary.

~~~elixir
def handle_params(%{"token" => token}, _uri, socket) do
  {:noreply, assign(socket, confirmation_token: token, live_action: :confirm)}
end

def handle_event("confirm_link", _params, socket) do
  case socket.assigns[:confirmation_token] do
    token when is_binary(token) and byte_size(token) > 0 ->
      confirm_link_token(socket, token)

    _ ->
      invalid_confirmation_link_response(socket)
  end
end

defp do_confirm_user(socket, user, code) when is_binary(code) do
  normalized_code = String.replace(code, " ", "")
  if Regex.match?(~r/\A[0-9]{6}\z/, normalized_code) do
    case Auth.confirm_user_by_code(user, normalized_code) do
      {:error, :invalid_code} -> invalid_code_response(socket, code)
      {:error, :rate_limited} -> ...
    end
  end
end
~~~

**Controller and HTML — core/confirmation_controller.ex (lines 25-53, 78-95) and confirmation_html.ex (lines 26-43):** code POST already uses current_scope_user and rerenders validation feedback; the link GET currently calls Auth.confirm_user immediately, which is unsafe. Keep GET read-only and add a distinct explicit POST action. The current HTML input has maxlength="6" and pattern="[0-9]{6}"; remove those constraints or widen them so the exact grouped email value can be pasted. Preserve the existing sigra-auth form and button components.

~~~elixir
def create(conn, %{"code" => code}) do
  case current_scope_user(conn) do
    nil ->
      sign_in_to_confirm(conn)

    user ->
      case Auth.confirm_user_by_code(user, code) do
        {:ok, _user} ->
          conn
          |> put_flash(:info, dgettext("sigra", "Your email has been confirmed."))
          |> redirect(to: ~p"/")

        {:error, :invalid_code} ->
          conn
          |> put_flash(:error, dgettext("sigra", "Invalid confirmation code. Please try again."))
          |> render(:new)
      end
  end
end
~~~

The controller-only route is emitted from lib/sigra/install/features/core.ex:372-410. Preserve its public route scope and add only the explicit state-changing route/action needed; the historical route TODO requires a real generated-router request plus persisted confirmed_at assertion.

**Reset LiveView/controller — reset_password_live.ex (lines 75-85, 124-151, 189-199) and reset_password_controller.ex (lines 48-57, 63-83):** the form already keeps the original token in assigns and returns changeset errors to the same form. However, the LiveView calls reset_user_password(user_struct, attrs) and triggers login, while the controller calls the safe signed-token wrapper but auto-logs in. Both must call the signed-token API at submit time, preserve retry on a validation error, and route success to normal sign-in with clear feedback. Do not trust the user struct loaded at mount as token consent.

~~~elixir
case Auth.reset_user_password(token, password_params) do
  {:ok, _user} ->
    conn
    |> put_flash(:info, "Your password has been reset.")
    |> redirect(to: "/users/log_in")

  {:error, changeset} ->
    render(conn, :edit, changeset: changeset, token: token, user: user)
end
~~~

### Generated Organizations wrapper and invitation surface

**Files:** priv/templates/sigra.install/organizations/organizations.ex, router_injection.ex, live/invitation_accept_live.ex

The generated wrapper currently invokes use Sigra.Organizations with only repo and schemas (organizations.ex:33-42). Add host-owned settings there using generated app names. test/example/lib/example/organizations.ex:33-63 is a tracked configuration reference only; its concrete options are emails_module, endpoint secret_key_base, verified route url_builder, and user_registration_changeset_fn. Do not copy Example module names or treat that checked-in application as generated output. The runtime requirements and VerifiedRoutes example in lib/sigra/organizations/invitations.ex:244-263 are the implementation contract.

The route template at router_injection.ex:1-13 is the right access shape: one unscoped live_session with current-scope mounting lets anonymous signup and signed-in matching/mismatching accounts reach the same branch selector. Keep this route when Organizations is installed and assert it is absent in a host installed without Organizations.

**Invitation branch/action analog — invitation_accept_live.ex (lines 40-108, 121-145, 147-180, 231-248, 331-360, 364-408):** preserve the existing branch vocabulary (:signup, :accept, :mismatch, :invalid, :expired, :revoked, :already_accepted). Event handlers are bound only on signup/accept branches; rejected branches contain no acceptance control. Server-side identity checks remain required even if the invited address is made read-only and keyboard-copyable.

~~~elixir
def mount(%{"token" => signed_token}, _session, socket) do
  config = Organizations.__sigra_org_config__()
  current_user = current_user_from_scope(socket.assigns[:current_scope])
  branch = Sigra.Organizations.Invitations.load_for_view(config, signed_token, current_user)
  {:ok, assign_branch(socket, signed_token, branch)}
end

def handle_event("accept_invitation", _params, %{assigns: %{branch: :accept}} = socket) do
  Organizations.accept_invitation(socket.assigns.token, socket.assigns.accepting_user)
end
~~~

Update mismatch recovery text to say to sign out, sign in as the invited address, and reopen the original email; keep the invitation pending through that switch. Keep distinct invalid, expired, revoked, and already-accepted copy with a usable next action and no accept control.

### Fresh generated-host probes and browser journeys

**Files:** scripts/ci/generated-confirmation-probe.exs, generated-reset-password-probe.exs, generated-public-auth-recovery.exs, generated-public-auth-smoke.sh

The confirmation probe is a strong generated-host state pattern for issuing a token, observing GET without state change, submitting an explicit action, and asserting persisted confirmed_at. Its controller test at generated-confirmation-probe.exs:110-153 directly calls ConfirmationController.confirm; replace that shortcut with real ConnTest requests through the emitted router and assert state, including anonymous and signed-in cases. Response status alone does not prove route reachability or correct account state.

The reset probe at generated-reset-password-probe.exs:100-114 already captures an issued link, completes the LiveView flow, and checks replay rejection. Extend it for invalid-password correction with the same token, successful new-password sign-in, no auto-login, outstanding token cleanup, and old-session invalidation. Add controller-mode completion proof.

generated-public-auth-recovery.exs:30-44 and 67-104 show the run-owned local mailbox fixture pattern: assert the disposable database/host identity, create only the needed fixture, start a worker for delivered messages, then publish a readiness file. Extend the fixture to create and deliver an invitation via the generated Organizations setup; do not seed invitation tokens or override missing host options in the fixture.

The runner at generated-public-auth-smoke.sh:121-197, 226-246, and 405-460 creates a fresh Phoenix project, installs the selected Core mode, starts a disposable database/host, passes an explicit browser journey selector, and runs Playwright. Its current journey set is registration/reset/reactivation and it does not expose Organizations on/off composition. Extend selector and install flags for confirmation completion/invitation acceptance and no-Organizations route absence while preserving the LiveView/controller distinction and existing passkey matrix. The runner currently invokes only generated-public-auth.spec.ts; route new specs through this owned lane rather than counting standalone example-app runs as generated evidence.

### Browser and ExUnit tests

**Browser analog — test/example/priv/playwright/tests/generated-confirmation.spec.ts (lines 15-19, 21-75, 77-129):** use readiness based on [data-phx-session].phx-connected, poll the local mailbox for the actual emailed value, use role/name selectors, prove wrong-code feedback followed by a literal spaced clipboard paste, and run axe. Keep the existing code-paste, retry, and accessibility evidence. For controller-only forms, use deterministic response/DOM assertions without waiting for LiveView readiness. test/example/priv/playwright/tests/generated-public-auth.spec.ts:11-15, 131-140 provides shared auth readiness and targeted axe conventions. An invitation acceptance spec is a partial analog: no generated-host invite browser spec exists yet.

**Unit contract analogs — test/sigra/auth_test.exs (lines 768-980, 1102-1145) and test/sigra/organizations/invitations_test.exs (lines 1059-1151, 1194-1281):** keep fast Mox tests for API options, errors, user/account scoping, and expected Ecto.Multi steps. They establish shape, not concurrency or database rollback behavior. In particular, the existing invitation test only inspects an Ecto.Multi; it cannot prove revoke/accept ordering under PostgreSQL.

**PostgreSQL test infrastructure — test/support/postgres_case.ex (lines 1-49) and test/sigra/auth/magic_link_and_reset_request_audit_atomicity_test.exs (lines 1-98):** use Sigra.Test.PostgresCase, async: false for real transaction/rollback assertions. Existing library tests in test/sigra do not provide a direct concurrent token-claim or invitation revoke/accept race example. Add focused DB-backed contracts for reset correction/replay/session state and invitation single-winner/revoke-before-claim state; the mock tests should remain a separate fast layer. Do not use example-app transaction tests as the source pattern for library guarantees.

### Documentation and no-referrer behavior

**Documentation analog — guides/flows/password-reset.md (lines 126-156):** update the directly affected completion sample to match the signed-token API, validation retry, successful sign-in redirect, and session invalidation contract. Leave unrelated reset-request semantics out of scope.

**Referrer-Policy:** a repository search found no existing Referrer-Policy implementation in lib/ or installer templates, so there is no direct middleware/header analog. The nearest source seam is lib/sigra/install/features/core.ex’s generated auth route emission; keep the protection scoped to confirmation/reset token pages and use standard Plug response-header behavior. Verify the effective response header and that token pages do not trigger third-party requests in a fresh generated host. Do not broaden it to unrelated routes without a product reason.

## Shared Patterns

### Installer output is implementation truth

Use priv/templates/sigra.install/core and priv/templates/sigra.install/organizations as the canonical source for generated application files. The generated-host runtime is created afresh by generated-public-auth-smoke.sh. Playwright files under test/example/priv/playwright are harness code only when the runner loads them. The modified example reset HTML and invitation LiveView files are user-owned and must not be used as analogs or edited for this phase.

### Credentials come from the host’s normal issue and delivery path

Use the fresh host’s registration/reset/invitation route, generated email callbacks, and local mailbox. Keep API contract tests free to build direct signed/hash tokens only when they are explicitly testing library semantics. Browser journeys must redeem the value actually sent to the visitor.

### Claims combine identity, token state, and protected mutation

GET or LiveView mount renders only. The explicit action checks the current account against the credential identity, then atomically claims the exact pending/unconsumed token while applying confirmation/password/membership changes. Validation failures preserve a still-valid reset token; rejected, expired, revoked, consumed, or mismatched credentials do not mutate protected state.

### Preserve the generated auth UI contract

Use existing sigra-auth layout/components, status and alert semantics, and field-error associations. Keep controls keyboard-operable and test meaningful post-interaction states with targeted axe. Confirmation code input accepts the exact grouped value sent by email; no native maxlength or pattern may truncate/reject it.

## No Analog Found

| File/Concern | Role | Data Flow | Reason |
|--------------|------|-----------|--------|
| test/sigra/auth/reset_completion_atomicity_test.exs (inferred) | test | request-response | No current test/sigra Postgres contract proves token correction, replay claim, and session invalidation together; PostgresCase is the infrastructure analog. |
| test/sigra/organizations/invitation_claim_atomicity_test.exs (inferred) | test | request-response | Existing invitation tests use MockRepo and inspect Multi shape; no library-level PostgreSQL concurrent accept/revocation proof was found. |
| Scoped Referrer-Policy wiring for generated token pages | middleware/config | request-response | No Referrer-Policy source pattern exists; apply the smallest route-scoped Plug header pattern and prove it against a fresh host. |

## Metadata

**Analog search scope:** lib/sigra, lib/sigra/install/features, priv/templates/sigra.install/core, priv/templates/sigra.install/organizations, scripts/ci, test/sigra, test/support, test/example/priv/playwright, guides/flows, and the owning generated-host CI job.  
**Tracked-source gate:** every analog file named above was verified with git ls-files.  
**Pattern extraction date:** 2026-11-25
