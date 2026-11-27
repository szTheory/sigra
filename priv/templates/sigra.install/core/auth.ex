defmodule <%= context_module %> do
  @sudo_email_link_ttl_seconds 600

  @moduledoc """
  The authentication context.

  This module provides the primary API for user authentication,
  registration, and account management. All security-critical operations
  delegate to Sigra library functions.
  """

  import Ecto.Query, warn: false
  alias <%= repo_module %>, as: Repo
  alias <%= context_module %>.<%= schema_alias %>
  alias <%= context_module %>.UserToken
<%= if passkeys? do %>
  alias <%= context_module %>.Emails
<% end %>
  alias Sigra.Auth, as: SigraAuth

  ## Database getters

  @doc """
  Gets a user by email.

  ## Examples

      iex> get_user_by_email("foo@example.com")
      %<%= schema_alias %>{}

      iex> get_user_by_email("unknown@example.com")
      nil

  """
  def get_user_by_email(email) when is_binary(email) do
    Repo.get_by(<%= schema_alias %>, email: email)
  end

  @doc """
  Gets a user by email and password.

  ## Examples

      iex> get_user_by_email_and_password("foo@example.com", "correct_password")
      %<%= schema_alias %>{}

      iex> get_user_by_email_and_password("foo@example.com", "invalid_password")
      nil

  """
  def get_user_by_email_and_password(email, password)
      when is_binary(email) and is_binary(password) do
    case authenticate_user(email, password) do
      {:ok, user} -> user
      _ -> nil
    end
  end

  @doc "Authenticates a user and preserves typed denial results for controller handling."
  def authenticate_user(email, password)
      when is_binary(email) and is_binary(password) do
    case SigraAuth.authenticate(sigra_config(), %{"email" => email, "password" => password}) do
      {:ok, user} -> {:ok, user}
      {:ok, user, _session_meta} -> {:ok, user}
      {:error, :sso_required} -> typed_local_auth_denial(email, :sso_required)
      {:error, reason} -> {:error, reason}
    end
  end

  @doc """
  Gets a single user.

  Raises `Ecto.NoResultsError` if the User does not exist.

  ## Examples

      iex> get_user!(123)
      %<%= schema_alias %>{}

      iex> get_user!(456)
      ** (Ecto.NoResultsError)

  """
  def get_user!(id), do: Repo.get!(<%= schema_alias %>, id)

  ## User registration

  @doc """
  Registers a user.

  ## Examples

      iex> register_user(%{field: value})
      {:ok, %<%= schema_alias %>{}}

      iex> register_user(%{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def register_user(attrs, opts \\ []) do
    changeset_fn = fn a -> <%= schema_alias %>.registration_changeset(%<%= schema_alias %>{}, a) end
    confirmation_url_fun = Keyword.get(opts, :confirmation_url_fun)

    case SigraAuth.register(Repo, attrs, changeset_fn: changeset_fn) do
      {:ok, user} ->
        # CONF-01: Auto-send confirmation email on registration
        if confirmation_url_fun do
          deliver_user_confirmation_instructions(user, confirmation_url_fun)
        end

        {:ok, user}

      {:error, :email_taken} -> {:error, :email_taken}
      {:error, changeset} -> {:error, changeset}
    end
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking user changes.

  ## Examples

      iex> change_user_registration(user)
      %Ecto.Changeset{data: %<%= schema_alias %>{}}

  """
  def change_user_registration(%<%= schema_alias %>{} = user, attrs \\ %{}) do
    <%= schema_alias %>.registration_changeset(user, attrs, hash_password: false, validate_email: false)
  end

  ## Magic link

  @doc "Requests a magic link. Normalize the result before displaying it because library outcomes differ for existing and unknown addresses."
  def request_magic_link(email, url_fun) when is_binary(email) and is_function(url_fun, 1) do
    config = sigra_config()

    SigraAuth.request_magic_link(Repo, email,
      user_schema: <%= schema_alias %>,
      user_token_schema: UserToken,
      url_fun: url_fun,
      rate_limiter: Keyword.get(config.rate_limiting, :limiter),
      max_requests: Keyword.get(config.magic_link, :max_requests, 3),
      window_ms: Keyword.get(config.magic_link, :window_seconds, 900) * 1_000<%= if organizations? do %>,
      enterprise_auth_policy: <%= app_module %>.Organizations<% end %>
    )
  end

  @doc "Enqueues a lookup-free reset or magic-link request through the configured durable dispatcher."
  def queue_recovery_request(operation, email)
      when operation in [:reset, :magic_link] and is_binary(email) do
    config = sigra_config()
    recovery_config = Application.get_env(<%= inspect(otp_app) %>, :sigra_recovery, [])
    limits = if operation == :magic_link, do: config.magic_link, else: config.reset
    dispatcher = Keyword.get(recovery_config, :dispatcher, Sigra.Workers.RecoveryRequest)
    host_id = Keyword.get(recovery_config, :host_id, "<%= otp_app %>")
    dispatch_opts = Keyword.get(recovery_config, :dispatch_opts, [queue: :sigra_recovery])

    Sigra.Recovery.enqueue(operation, email,
      host_id: host_id,
      secret_key_base: <%= web_module %>.Endpoint.config(:secret_key_base),
      dispatcher: dispatcher,
      rate_limiter: Keyword.get(config.rate_limiting, :limiter),
      max_requests: Keyword.get(limits, :max_requests, 3),
      window_ms: Keyword.get(limits, :window_seconds, 900) * 1_000,
      dispatch_opts: dispatch_opts
    )
  end

  def queue_recovery_request(operation, _email) when operation in [:reset, :magic_link],
    do: {:error, :invalid_request}

  @doc false
  def recovery_secret_key_base, do: <%= web_module %>.Endpoint.config(:secret_key_base)

  @doc false
  def recovery_repo, do: Repo

  @doc false
  def recovery_oban_prefix, do: "public"

  @doc false
  def prepare_recovery_request(operation, address) when operation in [:reset, :magic_link] do
    auth_opts = [
      user_schema: <%= schema_alias %>,
      user_token_schema: UserToken,
      secret_key_base: recovery_secret_key_base(),
      audit_schema: <%= context_module %>.AuditEvent<%= if organizations? do %>,
      enterprise_auth_policy: <%= app_module %>.Organizations<% end %>
    ]

    case Sigra.Auth.prepare_recovery(Repo, operation, address, auth_opts) do
      {:ok, :no_delivery} ->
        {:ok, %{descriptor: %{delivery: nil}, audit_changes: %{}}}

<%= if organizations? do %>
      {:ok, {:policy_denied, user}} when operation == :reset ->
        policy = <%= app_module %>.Organizations.local_auth_policy_for(user)
        descriptor = enterprise_reset_guidance_descriptor(user, policy)
        {:ok, %{descriptor: %{delivery: descriptor}, audit_changes: %{}}}
<% end %>

      {:ok, %{user: user, token: token, token_hash: token_hash, changes: changes}} ->
        {email_type, url} = recovery_email_url(operation, token)
        email = apply(<%= context_module %>.Emails, email_type, [user, url])

        descriptor = %{
          email_type: email_type,
          to: user.email,
          user_id: user.id,
          token_hash: token_hash,
          context: if(operation == :magic_link, do: "magic_link", else: "reset_password"),
          subject: email.subject,
          body: %{html: email.html_body, text: email.text_body}
        }

        {:ok, %{descriptor: %{delivery: descriptor}, audit_changes: changes}}

      {:error, _reason} ->
        {:error, :recovery_failed}
    end
  end

  @doc false
  def deliver_recovery_request(%{email_type: email_type} = descriptor) do
    if recovery_delivery_current?(descriptor) do
      Sigra.Delivery.deliver_sync(email_type, descriptor, mailer: <%= context_module %>.Mailer)
    else
      {:ok, :suppressed}
    end
  end

  defp recovery_email_url(:reset, token),
    do: {:reset_password_email, <%= web_module %>.Endpoint.url() <> "/users/reset-password/#{token}"}

  defp recovery_email_url(:magic_link, token),
    do: {:magic_link_email, <%= web_module %>.Endpoint.url() <> "/users/log_in/#{token}"}

<%= if organizations? do %>
  defp recovery_delivery_current?(%{
         email_type: :reset_password_guidance,
         user_id: user_id,
         to: to,
         organization_slug: organization_slug
       }) do
    case Repo.get(<%= schema_alias %>, user_id) do
      %<%= schema_alias %>{} = user ->
        policy = <%= app_module %>.Organizations.local_auth_policy_for(user)

        user.email == to and is_nil(Map.get(user, :deleted_at)) and
          local_password_reset_denied?(policy) and policy[:organization_slug] == organization_slug

      _ ->
        false
    end
  end
<% end %>

  defp recovery_delivery_current?(%{
         user_id: user_id,
         to: to,
         token_hash: token_hash,
         context: context
       }) do
    token = Repo.get_by(UserToken, token: token_hash, context: context, user_id: user_id, sent_to: to)
    user = Repo.get(<%= schema_alias %>, user_id)
    ttl = recovery_token_ttl(context)

    not is_nil(token) and not is_nil(user) and user.email == to and
      recovery_account_eligible?(user, context) and
      DateTime.diff(DateTime.utc_now(), token.inserted_at, :second) <= ttl
  end

  defp recovery_delivery_current?(_), do: false

  defp recovery_account_eligible?(user, "magic_link") do
    case {Map.get(user, :deleted_at), Map.get(user, :scheduled_deletion_at)} do
      {nil, _scheduled_at} ->
        true

      {deleted_at, %DateTime{} = scheduled_at} when not is_nil(deleted_at) ->
        DateTime.compare(scheduled_at, DateTime.utc_now()) == :gt

      _ ->
        false
    end
  end

  defp recovery_account_eligible?(user, _context),
    do: is_nil(Map.get(user, :deleted_at))

  defp recovery_token_ttl("magic_link"),
    do: Keyword.get(sigra_config().magic_link, :ttl, 600)

  defp recovery_token_ttl("reset_password"),
    do: Keyword.get(sigra_config().token_ttl, :reset_password, 3_600)

<%= if organizations? do %>
  defp enterprise_reset_guidance_descriptor(user, auth_policy) do
    if slug = auth_policy[:organization_slug] do
      url = <%= web_module %>.Endpoint.url() <> "/organizations/#{slug}/sso"
      email = <%= context_module %>.Emails.enterprise_sso_reset_email(user, auth_policy[:organization_name] || slug, url)

      %{
        email_type: :reset_password_guidance,
        user_id: user.id,
        to: user.email,
        organization_slug: slug,
        subject: email.subject,
        body: %{html: email.html_body, text: email.text_body},
        url: url
      }
    end
  end
<% end %>

  @doc """
  Verifies a magic link token.

  Returns `{:ok, user}` if valid (token is consumed), or `{:error, reason}`.
  Also confirms unconfirmed users.
  """
  def verify_magic_link(token) when is_binary(token) do
    if magic_link_recovery_available?() do
      config = sigra_config()

      authorize_fun = fn user, _token_record ->
        authorize_magic_link(user)
      end

      SigraAuth.verify_magic_link(Repo, token,
        user_schema: <%= schema_alias %>,
        user_token_schema: UserToken,
        magic_link_ttl: Keyword.get(config.magic_link, :ttl, 600),
        authorize_fun: authorize_fun,
        audit_schema: <%= context_module %>.AuditEvent
      )
    else
      {:error, :invalid}
    end
  end

  defp authorize_magic_link(user) do
    if recovery_account_eligible?(user, "magic_link") do
<%= if organizations? do %>
      case Sigra.EnterpriseAuthPolicy.password_login_allowed?(
             [enterprise_auth_policy: <%= app_module %>.Organizations],
             user
           ) do
        :allow -> :ok
        _ -> {:error, :invalid}
      end
<% else %>
      :ok
<% end %>
    else
      {:error, :invalid}
    end
  end

  ## Settings

  @doc """
  Returns an `%Ecto.Changeset{}` for changing the user email.

  ## Examples

      iex> change_user_email(user)
      %Ecto.Changeset{data: %<%= schema_alias %>{}}

  """
  def change_user_email(%<%= schema_alias %>{} = user, attrs \\ %{}) do
    <%= schema_alias %>.email_changeset(user, attrs, validate_email: false)
  end

  @doc """
  Updates the user email using the given token.

  If the token matches, the user email is updated and the token is deleted.
  The confirmed_at date is also updated to the current time.
  """
  def update_user_email(user, token) do
    context = "change:#{user.email}"

    with {:ok, query} <- UserToken.verify_email_token_query(token, context),
         %<%= schema_alias %>{} = user_from_token <- Repo.one(query),
         true <- user.id == user_from_token.id || :token_user_mismatch do
      user_changeset = user |> <%= schema_alias %>.email_changeset(%{email: user_from_token.email}) |> <%= schema_alias %>.confirm_changeset()
      Ecto.Multi.new()
      |> Ecto.Multi.update(:user, user_changeset)
      |> Ecto.Multi.delete_all(:tokens, UserToken.by_user_and_contexts_query(user, [context]))
      |> Repo.transaction()
      |> case do
        {:ok, %{user: user}} -> {:ok, user}
        {:error, :user, changeset, _} -> {:error, changeset}
      end
    else
      _ -> :error
    end
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for changing the user password.

  ## Examples

      iex> change_user_password(user)
      %Ecto.Changeset{data: %<%= schema_alias %>{}}

  """
  def change_user_password(%<%= schema_alias %>{} = user, attrs \\ %{}) do
    <%= schema_alias %>.password_changeset(user, attrs, hash_password: false)
  end

  @doc """
  Updates the user password.

  ## Examples

      iex> update_user_password(user, "valid password", %{password: ...})
      {:ok, %<%= schema_alias %>{}}

      iex> update_user_password(user, "invalid password", %{password: ...})
      {:error, %Ecto.Changeset{}}

  """
  def update_user_password(%<%= schema_alias %>{} = user, password, attrs, opts \\ []) do
    with :ok <- forbid_sensitive_operation(opts, user, "account.password_change") do
      do_update_user_password(user, password, attrs)
    end
  end

  defp do_update_user_password(%<%= schema_alias %>{} = user, password, attrs) do
    changeset =
      user
      |> <%= schema_alias %>.password_changeset(attrs)
      |> <%= schema_alias %>.validate_current_password(password)

    Ecto.Multi.new()
    |> Ecto.Multi.update(:user, changeset)
    |> Ecto.Multi.delete_all(:tokens, UserToken.by_user_and_contexts_query(user, :all))
    |> Repo.transaction()
    |> case do
      {:ok, %{user: user}} -> {:ok, user}
      {:error, :user, changeset, _} -> {:error, changeset}
    end
  end

  ## Session

  @doc """
  Generates a session token by writing a row to Sigra's canonical
  `user_sessions` store via `Sigra.Auth.create_session/4`.

  Returns the raw (Base64url-encoded) token to put in the session cookie.
  The SHA-256 hash of the decoded raw bytes is what's persisted — never
  the raw token itself.

  ## Options

    * `:ip` - client IP address captured at login (string)
    * `:user_agent` - client user agent header at login (string)
    * `:type` - session type atom (default `:standard`)
  """
  def generate_user_session_token(%<%= schema_alias %>{} = user, opts \\ []) do
    metadata = %{
      type: Keyword.get(opts, :type, :standard),
      ip: Keyword.get(opts, :ip),
      user_agent: Keyword.get(opts, :user_agent)
    }

    case Sigra.Auth.create_session(sigra_config(), user, metadata, []) do
      {:ok, session} ->
        session.token

      {:error, reason} ->
        raise "Sigra.Auth.create_session failed: #{inspect(reason)}"
    end
  end

  @doc """
  Gets the user for the given raw session token by looking up the
  hashed token in Sigra's canonical `user_sessions` store.
  """
  def get_user_by_session_token(raw_token) when is_binary(raw_token) do
    case get_user_and_session_by_token(raw_token) do
      {user, _session} -> user
      nil -> nil
    end
  end

  def get_user_by_session_token(_), do: nil

  @doc """
  Looks up both the user and the session record by raw session cookie
  token. Returns `{user, session}` on success or `nil` on failure. Used
  by code paths that need the session record itself — e.g. the sudo
  controller needs `session.hashed_token` to mark sudo confirmation.
  """
  def get_user_and_session_by_token(raw_token) when is_binary(raw_token) do
    with {:ok, raw_bytes} <- Base.url_decode64(raw_token, padding: false) do
      hashed = Sigra.Token.hash_token(raw_bytes)
      config = sigra_config()
      session_config = config.session
      store = Keyword.fetch!(session_config, :store)

      store_opts = [
        repo: config.repo,
        session_schema: Keyword.fetch!(session_config, :session_schema)
      ]

      case store.fetch(hashed, store_opts) do
        {:ok, session} ->
          case Repo.get(<%= schema_alias %>, session.user_id) do
            nil -> nil
            user -> {user, session}
          end

        {:error, :not_found} ->
          nil
      end
    else
      _ -> nil
    end
  end

  def get_user_and_session_by_token(_), do: nil

  @doc "Check whether a hashed session is still active for the given user."
  def active_session?(user_id, hashed_token) when is_binary(hashed_token) do
    config = sigra_config()
    session_config = config.session
    store = Keyword.fetch!(session_config, :store)

    store_opts = [
      repo: config.repo,
      session_schema: Keyword.fetch!(session_config, :session_schema)
    ]

    case store.fetch(hashed_token, store_opts) do
      {:ok, %{user_id: ^user_id}} -> true
      _ -> false
    end
  end

  def active_session?(_user_id, _hashed_token), do: false

  @doc """
  Deletes the session identified by the given raw token from
  Sigra's canonical `user_sessions` store. Idempotent — missing
  tokens are no-ops.
  """
  def delete_user_session_token(raw_token) when is_binary(raw_token) do
    case Base.url_decode64(raw_token, padding: false) do
      {:ok, raw_bytes} ->
        hashed = Sigra.Token.hash_token(raw_bytes)
        Sigra.Auth.delete_session(sigra_config(), hashed, [])
        :ok

      :error ->
        :ok
    end
  end

  def delete_user_session_token(_), do: :ok

  ## Confirmation

  @doc """
  Delivers the confirmation email to the given user.

  Generates both a link token (HMAC-signed) and a 6-digit code.
  Delivers via Oban (async) or inline (sync) based on config.

  Returns `{:ok, :sent}` on success, `{:error, :already_confirmed}` if
  already confirmed.
  """
  def deliver_user_confirmation_instructions(%<%= schema_alias %>{} = user, confirmation_url_fun)
      when is_function(confirmation_url_fun, 1) do
    if user.confirmed_at do
      {:error, :already_confirmed}
    else
      {signed_token, code, link_token, code_token} =
        Sigra.Auth.generate_confirmation_token(Repo, user,
          secret_key_base: <%= web_module %>.Endpoint.config(:secret_key_base),
          user_token_schema: UserToken
        )

      Repo.insert!(link_token)
      Repo.insert!(code_token)

      url = confirmation_url_fun.(signed_token)
      email = <%= context_module %>.Emails.confirmation_email(user, url, code)

      Sigra.Delivery.deliver(:confirmation, %{
        user_id: user.id,
        to: user.email,
        subject: email.subject,
        body: %{html: email.html_body, text: email.text_body},
        token: signed_token,
        code: code,
        url: url
      }, delivery_opts())

      {:ok, :sent}
    end
  end

  @doc """
  Confirms a user by HMAC-signed link token.

  Verifies the HMAC signature, looks up the token in the database,
  sets `confirmed_at`, and deletes all confirm/confirm_code tokens.
  """
  def confirm_user(signed_token) when is_binary(signed_token) do
    Sigra.Auth.confirm_user(Repo, signed_token,
      user_schema: <%= schema_alias %>,
      user_token_schema: UserToken,
      secret_key_base: <%= web_module %>.Endpoint.config(:secret_key_base),
      confirmation_ttl: 48 * 60 * 60,
      audit_schema: <%= context_module %>.AuditEvent
    )
  end

  @doc "Confirms a signed link only when it belongs to the current user."
  def confirm_user(signed_token, expected_user_id) when is_binary(signed_token) do
    Sigra.Auth.confirm_user(Repo, signed_token,
      user_schema: <%= schema_alias %>,
      user_token_schema: UserToken,
      secret_key_base: <%= web_module %>.Endpoint.config(:secret_key_base),
      confirmation_ttl: 48 * 60 * 60,
      expected_user_id: expected_user_id,
      audit_schema: <%= context_module %>.AuditEvent
    )
  end

  @doc """
  Confirms a user by 6-digit code entry.

  Uses the configured limiter and confirmation attempt window when present.
  Without a configured limiter, code verification remains available without an attempt limit.
  """
  def confirm_user_by_code(%<%= schema_alias %>{} = user, code) do
    case normalize_confirmation_code(code) do
      {:ok, normalized_code} ->
        config = sigra_config()

        # Code verification hashes and looks up the code directly; it does not
        # need the host secret key. Account scope always comes from the user.
        Sigra.Auth.verify_confirmation_code(Repo, normalized_code,
          user_id: user.id,
          user_schema: <%= schema_alias %>,
          user_token_schema: UserToken,
          audit_schema: <%= context_module %>.AuditEvent,
          rate_limiter: Keyword.get(config.rate_limiting, :limiter),
          max_code_attempts: Keyword.get(config.confirmation, :code_max_attempts, 5),
          code_window_ms: Keyword.get(config.confirmation, :code_window_seconds, 900) * 1_000
        )

      :error ->
        {:error, :invalid_code}
    end
  end

  defp normalize_confirmation_code(code) when is_binary(code) do
    if String.valid?(code) do
      normalized_code = String.replace(code, " ", "")

      if Regex.match?(~r/\A[0-9]{6}\z/, normalized_code) do
        {:ok, normalized_code}
      else
        :error
      end
    else
      :error
    end
  end

  defp normalize_confirmation_code(_code), do: :error

  ## Reset password

  @doc "Requests reset instructions. The generated page normalizes the result; unknown-address requests perform a dummy hash without guaranteeing timing equivalence."
  def deliver_user_reset_password_instructions(email, reset_password_url_fun)
      when is_binary(email) and is_function(reset_password_url_fun, 1) do
    config = sigra_config()

    case Sigra.Auth.request_password_reset(Repo, email,
           user_schema: <%= schema_alias %>,
           user_token_schema: UserToken,
           secret_key_base: <%= web_module %>.Endpoint.config(:secret_key_base),
           url_fun: reset_password_url_fun,
           rate_limiter: Keyword.get(config.rate_limiting, :limiter),
           max_requests: Keyword.get(config.reset, :max_requests, 3),
           window_ms: Keyword.get(config.reset, :window_seconds, 900) * 1_000<%= if organizations?, do: ",\n           enterprise_auth_policy: #{app_module}.Organizations", else: "" %>
         ) do
      {:ok, {signed_token, url}} ->
        user = get_user_by_email(email)

        if user do
          email_struct = <%= context_module %>.Emails.reset_password_email(user, url)

          Sigra.Delivery.deliver(:reset_password, %{
            user_id: user.id,
            to: user.email,
            subject: email_struct.subject,
            body: %{html: email_struct.html_body, text: email_struct.text_body},
            token: signed_token,
            url: url
          }, delivery_opts())
        end

        {:ok, :sent}

      {:ok, :sent} ->
        if user = get_user_by_email(email) do
          auth_policy = <%= if organizations?, do: "#{app_module}.Organizations.local_auth_policy_for(user)", else: "%{}" %>

          if local_password_reset_denied?(auth_policy) do
            maybe_deliver_enterprise_reset_guidance(user, auth_policy)
          end
        end

        # Normalize the result returned to the generated request page.
        {:ok, :sent}

      {:error, :rate_limited} ->
        {:error, :rate_limited}
    end
  end

  @doc """
  Gets the user by reset password token.

  Verifies the HMAC signature and looks up the token in the database.

  ## Examples

      iex> get_user_by_reset_password_token("validtoken")
      %<%= schema_alias %>{}

      iex> get_user_by_reset_password_token("invalidtoken")
      nil

  """
  def get_user_by_reset_password_token(signed_token)
      when is_binary(signed_token) and signed_token != "" do
    secret_key_base = <%= web_module %>.Endpoint.config(:secret_key_base)
    reset_ttl = Keyword.get(sigra_config().token_ttl, :reset_password, 3_600)

    with {:ok, signed} <- Base.url_decode64(signed_token, padding: false),
         {:ok, raw_token} <- Plug.Crypto.verify(secret_key_base, "sigra-reset-token", signed, max_age: reset_ttl) do
      hashed_token = Sigra.Token.hash_token(raw_token)

      Repo.one(
        from t in UserToken,
          join: u in assoc(t, :user),
          where: t.token == ^hashed_token,
          where: t.context == "reset_password",
          select: u
      )
    else
      _ -> nil
    end
  end

  def get_user_by_reset_password_token(_), do: nil

  @doc """
  Resets the user password.

  Uses `Sigra.Auth.reset_password/4` which verifies the HMAC-signed token,
  atomically consumes it with the password update, and revokes outstanding
  tokens and generated sessions. The user must sign in normally afterward.

  ## Examples

      iex> reset_user_password(signed_token, %{password: "new long password", password_confirmation: "new long password"})
      {:ok, %<%= schema_alias %>{}}

  """
  def reset_user_password(signed_token, attrs) when is_binary(signed_token) do
    reset_ttl = Keyword.get(sigra_config().token_ttl, :reset_password, 3_600)

    Sigra.Auth.reset_password(Repo, signed_token, attrs,
      secret_key_base: <%= web_module %>.Endpoint.config(:secret_key_base),
      user_token_schema: UserToken,
      user_schema: <%= schema_alias %>,
      changeset_fn: &<%= schema_alias %>.password_changeset/2,
      reset_ttl: reset_ttl,
      session_config: sigra_config(),
      audit_schema: <%= context_module %>.AuditEvent,
      pubsub: <%= app_module %>.PubSub<%= if organizations?, do: ",\n      enterprise_auth_policy: #{app_module}.Organizations", else: "" %>
    )
  end

  # Legacy API accepting a user struct. Test-only helper — bypasses the
  # HMAC signature rewind, audit log row, and telemetry events that the
  # signed-token clause above emits via `Sigra.Auth.reset_password/4`. Do
  # NOT call this from controllers; production flows must use the signed
  # token clause so security signals are preserved. Tokens
  # are invalidated in a single transaction so the caller can create a
  # normal sign-in after reset.
  @doc false
  def reset_user_password(%<%= schema_alias %>{} = user, attrs) do
    Ecto.Multi.new()
    |> Ecto.Multi.update(:user, <%= schema_alias %>.password_changeset(user, attrs))
    |> Ecto.Multi.delete_all(:tokens, UserToken.by_user_and_contexts_query(user, :all))
    |> Repo.transaction()
    |> case do
      {:ok, %{user: user}} -> {:ok, user}
      {:error, :user, changeset, _} -> {:error, changeset}
    end
  end

  ## Session management

  @doc """
  Returns the Sigra config struct for this application.

  Used by generated controllers and plugs that need to pass
  configuration to Sigra library functions.
  """
  def sigra_config do
    runtime_config = Application.get_env(<%= inspect(otp_app) %>, :sigra_config, [])
    legacy_config = Application.get_env(<%= inspect(otp_app) %>, :sigra, [])

    Sigra.Config.new!(
      repo: <%= repo_module %>,
      user_schema: <%= schema_alias %>,
      scope_module: <%= context_module %>.Scope,
<%= if organizations?, do: "      organizations_module: #{app_module}.Organizations,", else: "" %>
      branding: [
        product_name: "<%= app_name %>",
        email_from_name: "<%= app_name %>",
        email_from_address: "<%= from_email %>"
      ],
      session: [
        store: Sigra.SessionStores.Ecto,
        session_schema: <%= context_module %>.UserSession
      ],
      lockout: [
        threshold: 5,
        duration: 900
      ],
      token_ttl: Keyword.get(runtime_config, :token_ttl, Keyword.get(legacy_config, :token_ttl, [])),
      magic_link: Keyword.get(runtime_config, :magic_link, Keyword.get(legacy_config, :magic_link, [])),
      reset: Keyword.get(runtime_config, :reset, Keyword.get(legacy_config, :reset, [])),
      rate_limiting: Keyword.get(runtime_config, :rate_limiting, Keyword.get(legacy_config, :rate_limiting, [])),
      confirmation: Keyword.get(runtime_config, :confirmation, Keyword.get(legacy_config, :confirmation, [])),
      mfa: Keyword.get(runtime_config, :mfa, Keyword.get(legacy_config, :mfa, [])),
      passkeys:
        Keyword.get(runtime_config, :passkeys, Keyword.get(legacy_config, :passkeys, [])),
      enterprise:
        Keyword.get(
          runtime_config,
          :enterprise,
          Keyword.get(legacy_config, :enterprise, [])
        ),
      oauth: Keyword.get(runtime_config, :oauth, Keyword.get(legacy_config, :oauth, [])),
      # Activate Sigra's built-in audit integration. Without this wiring,
      # Sigra.Audit.log_safe/2 is a silent no-op and no audit rows are
      # written for session.create, auth.login.*, etc.
      audit: [
        audit_schema: <%= context_module %>.AuditEvent
      ]
    )
  end

  @doc "List all active sessions for a user."
  def list_sessions(user) do
    Sigra.Auth.list_sessions(sigra_config(), user.id)
  end

  @doc "Revoke a specific session by its hashed token."
  def revoke_session(hashed_token, opts \\ []) do
    Sigra.Auth.revoke_session(sigra_config(), hashed_token, opts)
  end

  @doc "Revoke all sessions for a user. Broadcasts PubSub disconnect."
  def revoke_all_sessions(user, opts \\ []) do
    Sigra.Auth.delete_all_sessions(sigra_config(), user.id, Keyword.put(opts, :pubsub, <%= app_module %>.PubSub))
  end

  @doc "Confirm sudo mode for a session."
  def confirm_sudo(hashed_token) do
    Sigra.Auth.confirm_sudo(sigra_config(), hashed_token)
  end

  @doc "Send a short-lived email link that confirms the current passwordless session."
  def request_sudo_email_link(user, session, return_to, opts \\ [])

  def request_sudo_email_link(user, %Sigra.Session{} = session, return_to, opts)
      when is_binary(return_to) do
    with :ok <- forbid_sensitive_operation(opts, user, "account.password_set_reauthentication"),
         true <- current_owner_scope?(user, opts),
         true <- valid_step_up_session?(user, session),
         %<%= schema_alias %>{hashed_password: nil} = current_user <- Repo.get(<%= schema_alias %>, user.id) do
      context = sudo_email_link_context(session.hashed_token)
      Repo.delete_all(from(token in UserToken, where: token.user_id == ^current_user.id and token.context == ^context))

      {encoded_token, token_record} = UserToken.build_email_token(current_user, context)

      case Repo.insert(token_record) do
        {:ok, _token_record} ->
          url =
            <%= web_module %>.Endpoint.url() <>
              "/users/sudo/confirm/#{encoded_token}?return_to=#{URI.encode_www_form(return_to)}"

          email = <%= context_module %>.Emails.sudo_email_link_email(current_user, url)

          case Sigra.Delivery.deliver(
                 :sudo_email_link,
                 %{
                   user_id: current_user.id,
                   to: current_user.email,
                   subject: email.subject,
                   body: %{html: email.html_body, text: email.text_body},
                   url: url
                 },
                 delivery_opts()
               ) do
            {:ok, _delivery} -> :ok
            {:error, _reason} ->
              Repo.delete(token_record)
              {:error, :delivery_failed}
          end

        {:error, _changeset} ->
          {:error, :delivery_failed}
      end
    else
      {:error, _reason} = error -> error
      _ -> {:error, :invalid_session}
    end
  end

  def request_sudo_email_link(_user, _session, _return_to, _opts),
    do: {:error, :invalid_session}

  @doc "Confirm an email link for the current passwordless account and session."
  def confirm_sudo_email_link(encoded_token, user, session, opts \\ [])

  def confirm_sudo_email_link(encoded_token, user, %Sigra.Session{} = session, opts)
      when is_binary(encoded_token) do
    with :ok <- forbid_sensitive_operation(opts, user, "account.password_set_reauthentication"),
         true <- current_owner_scope?(user, opts),
         true <- valid_step_up_session?(user, session),
         {:ok, raw_token} <- Base.url_decode64(encoded_token, padding: false) do
      token_hash = Sigra.Token.hash_token(raw_token)
      context = sudo_email_link_context(session.hashed_token)

      Repo.transaction(fn ->
        token_record =
          Repo.one(
            from(token in UserToken,
              where: token.token == ^token_hash,
              where: token.context == ^context,
              where: token.user_id == ^user.id,
              where: token.sent_to == ^user.email,
              where: token.inserted_at > ago(@sudo_email_link_ttl_seconds, "second"),
              lock: "FOR UPDATE"
            )
          )

        current_user = Repo.get(<%= schema_alias %>, user.id)

        if token_record && current_user && is_nil(current_user.hashed_password) &&
             token_record.sent_to == current_user.email && valid_step_up_session?(current_user, session) do
          case SigraAuth.confirm_sudo(sigra_config(), session.hashed_token, user_id: current_user.id) do
            :ok ->
              Repo.delete!(token_record)
              current_user

            {:ok, _session} ->
              Repo.delete!(token_record)
              current_user

            _ ->
              Repo.rollback(:invalid)
          end
        else
          Repo.rollback(:invalid)
        end
      end)
      |> case do
        {:ok, current_user} -> {:ok, current_user}
        {:error, _reason} -> {:error, :invalid}
      end
    else
      {:error, :impersonation_forbidden} -> {:error, :impersonation_forbidden}
      _ -> {:error, :invalid}
    end
  end

  def confirm_sudo_email_link(_encoded_token, _user, _session, _opts),
    do: {:error, :invalid}

  @doc "Checks current-session sudo freshness against the configured window."
  def sudo_session_fresh?(user_id, hashed_token) when is_binary(hashed_token) do
    config = sigra_config()
    session_config = config.session
    store = Keyword.fetch!(session_config, :store)
    window = min(Keyword.get(session_config, :sudo_timeout, 300), 300)

    store_opts = [
      repo: config.repo,
      session_schema: Keyword.fetch!(session_config, :session_schema)
    ]

    case store.fetch(hashed_token, store_opts) do
      {:ok, %{user_id: ^user_id, type: type, sudo_at: %DateTime{} = sudo_at}}
      when type in [:standard, :remember_me] ->
        age = DateTime.diff(DateTime.utc_now(), sudo_at, :second)
        age >= 0 and age <= window

      _ ->
        false
    end
  end

  def sudo_session_fresh?(_user_id, _hashed_token), do: false

  @doc "Check if user is locked out."
  def locked?(user) do
    Sigra.Lockout.locked?(user, lockout_opts())
  end

  @doc "Get lock status for a user."
  def lock_status(user) do
    Sigra.Lockout.lock_status(user, lockout_opts())
  end

  defp lockout_opts do
    config = sigra_config()
    [
      threshold: Keyword.get(config.lockout, :threshold, 5),
      duration: Keyword.get(config.lockout, :duration, 900)
    ]
  end

  defp typed_local_auth_denial(email, reason) do
    case get_user_by_email(email) do
<%= if organizations?, do: "      %#{schema_alias}{} = user ->\n        {:error, reason, #{app_module}.Organizations.local_auth_policy_for(user)}", else: "      %#{schema_alias}{} ->\n        {:error, reason}" %>

      _ ->
        {:error, reason}
    end
  end

<%= if organizations? do %>  defp local_password_reset_denied?(%{password_reset: :deny}), do: true
<% end %>  defp local_password_reset_denied?(_policy), do: false

  defp maybe_deliver_enterprise_reset_guidance(user, auth_policy) do
    if slug = auth_policy[:organization_slug] do
      url = <%= web_module %>.Endpoint.url() <> "/organizations/#{slug}/sso"
      email =
        <%= context_module %>.Emails.enterprise_sso_reset_email(
          user,
          auth_policy[:organization_name] || slug,
          url
        )

      Sigra.Delivery.deliver(
        :reset_password_guidance,
        %{
          user_id: user.id,
          to: user.email,
          subject: email.subject,
          body: %{html: email.html_body, text: email.text_body},
          url: url
        },
        delivery_opts()
      )
    end
  end

  ## MFA

  alias <%= context_module %>.UserMFACredential
  alias <%= context_module %>.UserBackupCode
<%= if passkeys? do %>
  alias <%= context_module %>.UserPasskey
<% end %>

  @doc "Returns whether the generated MFA surface is available."
  def mfa_capability_enabled? do
    Sigra.Config.mfa_enabled?(sigra_config())
  end

  @doc "Returns whether the generated passkey surface is available."
  def passkeys_enabled? do
<%= if passkeys? do %>
    Sigra.Config.passkeys_enabled?(sigra_config())
<% else %>
    false
<% end %>
  end

  @doc "Returns whether generated enterprise/work-email discovery is available."
  def enterprise_sign_in_enabled? do
<%= if organizations? do %>
    Sigra.Config.enterprise_enabled?(sigra_config())
<% else %>
    false
<% end %>
  end

  @doc "Begin MFA enrollment. Returns secret, otpauth URI, and QR code SVG."
  def mfa_enroll(opts \\ []) do
    Sigra.MFA.enroll(sigra_config(), opts)
  end

  @doc "Confirm MFA enrollment with a TOTP code. Creates credential and backup codes."
  def mfa_confirm_enrollment(user, raw_secret, code, opts \\ []) do
    Sigra.MFA.confirm_enrollment(sigra_config(), user, raw_secret, code,
      Keyword.merge([
        mfa_credential_schema: UserMFACredential,
        backup_code_schema: UserBackupCode
      ], opts))
  end

  @doc "Verify a TOTP code for MFA challenge."
  def mfa_verify(user, code, opts \\ []) do
    Sigra.MFA.verify(sigra_config(), user, code,
      Keyword.merge([mfa_credential_schema: UserMFACredential], opts))
  end

  @doc "Verify a backup code for MFA challenge."
  def mfa_verify_backup(user, code, opts \\ []) do
    Sigra.MFA.verify_backup(sigra_config(), user, code,
      Keyword.merge([
        mfa_credential_schema: UserMFACredential,
        backup_code_schema: UserBackupCode
      ], opts))
  end

  @doc "Disable MFA for a user. Requires valid TOTP or backup code."
  def mfa_disable(user, code, opts \\ []) do
    with :ok <- forbid_sensitive_operation(opts, user, "mfa.disable") do
      Sigra.MFA.disable(sigra_config(), user, code,
        Keyword.merge([
          mfa_credential_schema: UserMFACredential,
          backup_code_schema: UserBackupCode
        ], opts))
    end
  end

  @doc """
  Regenerates backup codes after verifying a TOTP code.

  Requires `{:totp, code}` — backup codes **cannot** authorize rotation.
  """
  def mfa_regenerate_backup_codes(user, {:totp, _} = verification, opts \\ []) do
    with :ok <- forbid_sensitive_operation(opts, user, "mfa.regenerate_backup_codes") do
      Sigra.MFA.regenerate_backup_codes(sigra_config(), user, verification,
        Keyword.merge([
          mfa_credential_schema: UserMFACredential,
          backup_code_schema: UserBackupCode
        ], opts))
    end
  end

  @doc "Check if a user has MFA enabled."
  def mfa_enabled?(user) do
    mfa_capability_enabled?() and
      Sigra.MFA.enabled?(sigra_config(), user, mfa_credential_schema: UserMFACredential)
  end

  @doc "Upgrade an MFA-pending Sigra session after second-factor verification."
  def complete_mfa_verification(user, old_session, opts \\ []) do
    Sigra.Auth.complete_mfa_verification(sigra_config(), user, old_session, opts)
  end

  @doc "Get MFA status for a user (enrollment state, backup code count, etc.)."
  def mfa_status(user) do
    if mfa_capability_enabled?() do
      Sigra.MFA.status(sigra_config(), user,
        mfa_credential_schema: <%= context_module %>.UserMFACredential,
        backup_code_schema: <%= context_module %>.UserBackupCode
      )
    else
      %{enabled: false, backup_codes_remaining: 0}
    end
  end

<%= if passkeys? do %>
  ## Passkeys

  @doc "List passkeys for a user."
  def passkeys_for_user(user) do
    if passkeys_enabled?(),
      do: Sigra.Passkeys.list_for_user(sigra_config(), user, user_passkey_schema: UserPasskey),
      else: []
  end

  @doc "Count passkeys for a user."
  def passkey_count_for_user(user) do
    if passkeys_enabled?(),
      do: Sigra.Passkeys.count_for_user(sigra_config(), user, user_passkey_schema: UserPasskey),
      else: 0
  end

  @doc "Return the user-facing label for a passkey."
  def passkey_label(passkey) do
    Sigra.Passkeys.DeviceName.label(passkey)
  end

  @doc "Register a new passkey for a user."
  def register_passkey(user, attestation_params, details \\ %{}) do
    with :ok <- forbid_sensitive_operation(details, user, "passkey.register"),
         :ok <- Sigra.Passkeys.rate_limit_ceremony(Sigra.Passkeys.config(), user.id, :registration),
         {:ok, normalized_params} <- normalize_passkey_registration_params(attestation_params, Map.get(attestation_params, "challenge") || Map.get(attestation_params, :challenge)) do
      case Sigra.Passkeys.register(sigra_config(), user, normalized_params, user_passkey_schema: UserPasskey) do
        {:ok, credential} ->
          deliver_passkey_registration_notification(user, Map.merge(details, %{passkey: credential}))
          {:ok, credential}

        {:error, %Ecto.Changeset{} = changeset} ->
          if duplicate_passkey_changeset?(changeset) do
            {:error, :duplicate_passkey}
          else
            {:error, changeset}
          end

        {:error, reason} ->
          {:error, reason}
      end
    else
      {:error, :rate_limited, _meta} -> {:error, :rate_limited}
      {:error, reason} -> {:error, reason}
    end
  end

  @doc "Authenticate a passkey for a known user."
  def authenticate_passkey(user, assertion_params) do
    with :ok <- Sigra.Passkeys.rate_limit_ceremony(Sigra.Passkeys.config(), user.id, :authentication),
         {:ok, normalized_params} <- normalize_passkey_assertion_params(assertion_params, Map.get(assertion_params, "challenge") || Map.get(assertion_params, :challenge)) do
      Sigra.Passkeys.authenticate(sigra_config(), user, normalized_params, user_passkey_schema: UserPasskey)
    else
      {:error, :rate_limited, _meta} -> {:error, :invalid_passkey}
      {:error, _reason} -> {:error, :invalid_passkey}
    end
  end

  @doc "Authenticate a discoverable passkey without a typed email address."
  def authenticate_discoverable_passkey(assertion_params) do
    with {:ok, normalized_params} <- normalize_passkey_assertion_params(assertion_params, Map.get(assertion_params, "challenge") || Map.get(assertion_params, :challenge)),
         credential_id when is_binary(credential_id) <- Map.get(normalized_params, :credential_id),
         %UserPasskey{} = passkey <- Repo.get_by(UserPasskey, credential_id: credential_id),
         %<%= schema_alias %>{} = user <- Repo.get(<%= schema_alias %>, passkey.user_id),
         :ok <- verify_discoverable_user_handle(normalized_params, passkey),
         :ok <- Sigra.Passkeys.rate_limit_ceremony(Sigra.Passkeys.config(), user.id, :authentication),
         {:ok, credential} <- Sigra.Passkeys.authenticate(sigra_config(), user, normalized_params, user_passkey_schema: UserPasskey) do
      {:ok, user, credential}
    else
      _ -> {:error, :invalid_passkey}
    end
  end

  @doc "Rename a passkey."
  def rename_passkey(user, credential_id, nickname, opts \\ []) do
    with :ok <- forbid_sensitive_operation(opts, user, "passkey.rename"),
         {:ok, credential_id} <- normalize_passkey_credential_id(credential_id) do
      Sigra.Passkeys.rename(sigra_config(), user, credential_id, nickname || "", user_passkey_schema: UserPasskey)
    end
  end

  @doc "Delete a passkey."
  def delete_passkey(user, credential_id, opts \\ []) do
    with :ok <- forbid_sensitive_operation(opts, user, "passkey.delete"),
         {:ok, credential_id} <- normalize_passkey_credential_id(credential_id) do
      Sigra.Passkeys.delete_with_posture(sigra_config(), user, credential_id,
        user_passkey_schema: UserPasskey
      )
    end
  end

  @doc "Returns true when passkey-primary login is enabled."
  def passkey_primary_enabled?() do
    passkeys_enabled?() and
      case Application.fetch_env(<%= inspect(otp_app) %>, :passkey_primary_enabled) do
        {:ok, bool} when is_boolean(bool) ->
          bool

        _ ->
          Keyword.get(sigra_config().passkeys, :passkey_primary_enabled, false)
      end
  end

  @doc "Returns true when a user may use passkey-primary login."
  def passkey_primary_user_eligible?(%<%= schema_alias %>{} = user) do
    passkey_primary_enabled?() and user.confirmed_at != nil
  end

  def passkey_primary_user_eligible?(_user), do: false

  @doc "Checks whether a discovered user may use passkey-primary login."
  def ensure_passkey_primary_user_eligible(%<%= schema_alias %>{} = user) do
    cond do
      not passkey_primary_enabled?() ->
        {:error, :passkey_primary_disabled}

      not passkey_primary_user_eligible?(user) ->
        {:error, :email_not_confirmed}

      true ->
        :ok
    end
  end

  def ensure_passkey_primary_user_eligible(_user), do: {:error, :invalid_user}
<% end %>

  @doc "Returns whether magic-link recovery is available for login."
  def magic_link_recovery_available?() do
<%= if passkeys? do %>
    # PK-UX-07 makes magic-link recovery mandatory for passkey-primary accounts.
    if passkey_primary_enabled?() do
      true
    else
      sigra_config()
      |> Map.get(:magic_link, [])
      |> Keyword.get(:enabled, true)
    end
<% else %>
    sigra_config()
    |> Map.get(:magic_link, [])
    |> Keyword.get(:enabled, true)
<% end %>
  end

<%= if passkeys? do %>
  @doc "Delivers a passkey registration notification email."
  def deliver_passkey_registration_notification(user, details) do
    email = Emails.passkey_registration_email(user, details)

    Sigra.Delivery.deliver(:passkey_registration, %{
      user_id: user.id,
      to: user.email,
      subject: email.subject,
      body: %{html: email.html_body, text: email.text_body},
      details: details
    }, delivery_opts())
  end

  defp normalize_passkey_registration_params(params, challenge) when is_map(params) do
    response = Map.get(params, "response") || Map.get(params, :response) || %{}

    with {:ok, credential_id} <- decode_base64url(Map.get(params, "rawId") || Map.get(params, :rawId) || Map.get(params, "id") || Map.get(params, :id)),
         {:ok, attestation_object} <- decode_base64url(Map.get(response, "attestationObject") || Map.get(response, :attestationObject)),
         {:ok, client_data_json} <- decode_base64url(Map.get(response, "clientDataJSON") || Map.get(response, :clientDataJSON)),
         {:ok, challenge_bytes} <- normalize_challenge(challenge) do
      {:ok,
       %{
         credential_id: credential_id,
         attestation_object: attestation_object,
         client_data_json: client_data_json,
         challenge: challenge_bytes,
         nickname: blank_to_nil(Map.get(params, "nickname") || Map.get(params, :nickname)),
         device_hint: blank_to_nil(Map.get(params, "device_hint") || Map.get(params, :device_hint) || Map.get(params, "deviceHint") || Map.get(params, :deviceHint)),
         transports: Map.get(response, "transports") || Map.get(response, :transports) || []
       }}
    else
      _ -> {:error, :invalid_passkey}
    end
  end

  defp normalize_passkey_registration_params(_params, _challenge), do: {:error, :invalid_passkey}

  defp normalize_passkey_assertion_params(params, challenge) when is_map(params) do
    response = Map.get(params, "response") || Map.get(params, :response) || %{}

    with {:ok, credential_id} <- decode_base64url(Map.get(params, "rawId") || Map.get(params, :rawId) || Map.get(params, "id") || Map.get(params, :id)),
         {:ok, authenticator_data} <- decode_base64url(Map.get(response, "authenticatorData") || Map.get(response, :authenticatorData)),
         {:ok, signature} <- decode_base64url(Map.get(response, "signature") || Map.get(response, :signature)),
         {:ok, client_data_json} <- decode_base64url(Map.get(response, "clientDataJSON") || Map.get(response, :clientDataJSON)),
         {:ok, user_handle} <- decode_optional_base64url(Map.get(response, "userHandle") || Map.get(response, :userHandle)),
         {:ok, challenge_bytes} <- normalize_challenge(challenge) do
      {:ok,
       %{
         credential_id: credential_id,
         authenticator_data: authenticator_data,
         signature: signature,
         client_data_json: client_data_json,
         challenge: challenge_bytes,
         user_handle: user_handle
       }}
    else
      _ -> {:error, :invalid_passkey}
    end
  end

  defp normalize_passkey_assertion_params(_params, _challenge), do: {:error, :invalid_passkey}

  defp decode_base64url(value) when is_binary(value), do: Base.url_decode64(value, padding: false)
  defp decode_base64url(_value), do: {:error, :invalid_passkey}

  defp normalize_passkey_credential_id(credential_id) when is_binary(credential_id) do
    case decode_base64url(credential_id) do
      {:ok, decoded} -> {:ok, decoded}
      {:error, :invalid_passkey} -> {:ok, credential_id}
    end
  end

  defp normalize_passkey_credential_id(_credential_id), do: {:error, :invalid_passkey}

  defp decode_optional_base64url(nil), do: {:ok, nil}
  defp decode_optional_base64url(""), do: {:ok, nil}
  defp decode_optional_base64url(value), do: decode_base64url(value)

  defp normalize_challenge(%Wax.Challenge{bytes: bytes}) when is_binary(bytes), do: {:ok, bytes}
  defp normalize_challenge(bytes) when is_binary(bytes), do: {:ok, bytes}
  defp normalize_challenge(_challenge), do: {:error, :invalid_passkey}

  defp blank_to_nil(value) when is_binary(value) do
    case String.trim(value) do
      "" -> nil
      trimmed -> trimmed
    end
  end

  defp blank_to_nil(_value), do: nil

  defp duplicate_passkey_changeset?(%Ecto.Changeset{} = changeset) do
    Enum.any?(changeset.errors, fn
      {:credential_id, {_message, opts}} -> Keyword.get(opts, :constraint) == :unique or Keyword.has_key?(opts, :constraint_name)
      _ -> false
    end)
  end

  defp verify_discoverable_user_handle(%{user_handle: nil}, _passkey), do: :ok
  defp verify_discoverable_user_handle(%{user_handle: user_handle}, passkey) do
    if user_handle == to_string(passkey.user_id), do: :ok, else: {:error, :invalid_passkey}
  end
<% end %>

  ## Account Lifecycle

  @doc """
  Request an email change. Sends confirmation to the new address and
  notification to the old address.

  Returns `{:ok, user, encoded_token}` or `{:error, changeset}`.
  """
  def request_email_change(user, new_email, opts \\ []) do
    with :ok <- forbid_sensitive_operation(opts, user, "account.email_change_request"),
         {:ok, updated_user, token} <-
           Sigra.Auth.request_email_change(
             sigra_config(),
             user,
             new_email,
             Keyword.merge(
               [
                 changeset_fn: &<%= schema_alias %>.pending_email_changeset/2,
                 user_token_schema: UserToken
               ],
               opts
             )
           ) do
      url =
        <%= web_module %>.Endpoint.url() <>
          "/users/settings/confirm-email?token=#{URI.encode_www_form(token)}"

      email = <%= context_module %>.Emails.email_change_confirmation_email(updated_user, new_email, url)

      Sigra.Delivery.deliver(
        :email_change_confirmation,
        %{
          user_id: user.id,
          to: new_email,
          subject: email.subject,
          body: %{html: email.html_body, text: email.text_body},
          token: token,
          url: url
        },
        delivery_opts()
      )

      {:ok, updated_user, token}
    end
  end

  @doc """
  Confirm an email change via the token from the confirmation email.

  Returns `{:ok, user}` or `:error`.
  """
  def confirm_email_change(encoded_token, opts \\ []) do
    expected_user_id = Keyword.get(opts, :expected_user_id)

    with {:ok, query} <- UserToken.verify_email_token_query(encoded_token, "change:"),
         %<%= schema_alias %>{} = user <- Repo.one(query),
         true <- is_nil(expected_user_id) or user.id == expected_user_id,
         :ok <- forbid_sensitive_operation(opts, user, "account.email_change_confirm") do
      Sigra.Auth.confirm_email_change(
        sigra_config(),
        encoded_token,
        Keyword.merge(
          [
            user_token_schema: UserToken,
            user_schema: <%= schema_alias %>,
            session_store: Sigra.SessionStores.Ecto
          ],
          Keyword.delete(opts, :expected_user_id)
        )
      )
    else
      {:error, :impersonation_forbidden} -> {:error, :impersonation_forbidden}
      _ -> :error
    end
  end

  @doc """
  Cancel a pending email change.

  Returns `{:ok, user}` or `{:error, changeset}`.
  """
  def cancel_email_change(user, opts \\ []) do
    with :ok <- forbid_sensitive_operation(opts, user, "account.email_change_cancel") do
      Sigra.Auth.cancel_email_change(
        sigra_config(),
        user,
        Keyword.merge(
          [
            changeset_fn: &<%= schema_alias %>.pending_email_changeset/2,
            user_token_schema: UserToken
          ],
          opts
        )
      )
    end
  end

  @doc """
  Change the user's password, verifying the current password.

  All other sessions are invalidated on success.
  Returns `{:ok, user}` or `{:error, changeset}`.
  """
  def change_password(user, current_password, attrs, opts \\ []) do
    with :ok <- forbid_sensitive_operation(opts, user, "account.password_change") do
      Sigra.Auth.change_password(sigra_config(), user, current_password, attrs,
        Keyword.merge([changeset_fn: &<%= schema_alias %>.password_changeset/2], opts)
      )
    end
  end

  @doc """
  Set a password for an OAuth-only user who doesn't have one yet.

  Requires sudo mode. Returns `{:ok, user}` or `{:error, changeset}`.
  """
  def set_password(user, attrs, opts \\ []) do
    with :ok <- forbid_sensitive_operation(opts, user, "account.password_set"),
         true <- current_owner_scope?(user, opts),
         hashed_token when is_binary(hashed_token) <- Keyword.get(opts, :session_hash) do
      Repo.transaction(fn ->
        current_user =
          Repo.one(
            from(account in <%= schema_alias %>,
              where: account.id == ^user.id,
              lock: "FOR UPDATE"
            )
          )

        cond do
          is_nil(current_user) or not is_nil(current_user.hashed_password) ->
            Repo.rollback(:ineligible)

          not sudo_session_fresh?(user.id, hashed_token) ->
            Repo.rollback(:reauthentication_required)

          true ->
            case Sigra.Auth.set_password(sigra_config(), current_user, attrs,
                   changeset_fn: &<%= schema_alias %>.password_changeset/2,
                   scope: extract_scope(opts)
                 ) do
              {:ok, updated_user} -> updated_user
              {:error, reason} -> Repo.rollback(reason)
            end
        end
      end)
      |> case do
        {:ok, updated_user} -> {:ok, updated_user}
        {:error, reason} -> {:error, reason}
      end
    else
      {:error, :impersonation_forbidden} -> {:error, :impersonation_forbidden}
      _ -> {:error, :reauthentication_required}
    end
  end

  @doc """
  Schedule account deletion with configured grace period.

  Returns `{:ok, user, scheduled_date}` or `{:error, reason}`.
  """
  def schedule_deletion(user, opts \\ []) do
    with :ok <- forbid_sensitive_operation(opts, user, "account.deletion_schedule"),
         true <- current_owner_scope?(user, opts),
         hashed_token when is_binary(hashed_token) <- Keyword.get(opts, :session_hash),
         true <- sudo_session_fresh?(user.id, hashed_token) do
      Sigra.Auth.schedule_deletion(sigra_config(), user,
        Keyword.merge(
          [
            changeset_fn: &User.deletion_changeset/2,
            user_token_schema: UserToken,
            session_store: Sigra.SessionStores.Ecto
          ],
          opts
        )
      )
    else
      {:error, :impersonation_forbidden} -> {:error, :impersonation_forbidden}
      _ -> {:error, :reauthentication_required}
    end
  end

  @doc """
  Cancel a scheduled account deletion.

  Returns `{:ok, user}` or `{:error, reason}`.
  """
  def cancel_deletion(user, opts \\ []) do
    with :ok <- forbid_sensitive_operation(opts, user, "account.deletion_cancel") do
      Sigra.Auth.cancel_deletion(sigra_config(), user,
        Keyword.merge([changeset_fn: &<%= schema_alias %>.deletion_changeset/2], opts)
      )
    end
  end

  @doc """
  Check if the user's account is scheduled for deletion.
  """
  def deletion_scheduled?(user) do
    Sigra.Account.deletion_scheduled?(user)
  end

  @doc """
  Get deletion status: `{:scheduled, days_remaining}` | `:not_scheduled` | `:deleted`.
  """
  def deletion_status(user) do
    Sigra.Account.deletion_status(user)
  end

  @doc """
  Export Sigra-owned auth and account data for a user.

  Caller opts may provide optional generated schemas such as OAuth
  identities, passkeys, or organization memberships.
  """
  def export_auth_data(user, opts \\ []) do
    with :ok <- forbid_sensitive_operation(opts, user, "account.data_export") do
      Sigra.DataExport.export_auth_data(Repo, user,
        Keyword.merge(default_auth_export_opts(), opts)
      )
    end
  end

  @doc """
  Check if the user must change their password.
  """
  def must_change_password?(user) do
    Sigra.Account.must_change_password?(user)
  end

  # -- Private helpers --

  defp default_auth_export_opts do
    [
      session_schema: <%= context_module %>.UserSession,
      audit_schema: <%= context_module %>.AuditEvent,
      mfa_credential_schema: <%= context_module %>.UserMFACredential,
      backup_code_schema: <%= context_module %>.UserBackupCode
    ]
  end

  defp delivery_opts do
    [
      mailer: <%= context_module %>.Mailer,
      delivery_mode: :auto,
      oban_queue: "sigra_mailer"
    ]
  end

  # Defense-in-depth: refuse sensitive account operations while an admin is
  # impersonating the target user, and audit the denied attempt. Sigra enforces
  # this at the library layer too; this app-level guard keeps the denial close to
  # the context call and records it against your AuditEvent schema.
  defp forbid_sensitive_operation(opts, user, operation) do
    case extract_scope(opts) do
      %{impersonating_from: impersonator} = scope when not is_nil(impersonator) ->
        Sigra.Audit.log_safe("admin.impersonation.denied", scope,
          audit_schema: <%= context_module %>.AuditEvent,
          repo: Repo,
          actor_id: impersonator.id,
          target_id: user.id,
          outcome: "failure",
          metadata: %{operation: operation}
        )

        {:error, :impersonation_forbidden}

      _ ->
        :ok
    end
  end

  defp extract_scope(opts) when is_list(opts), do: Keyword.get(opts, :scope)
  defp extract_scope(%{} = opts), do: Map.get(opts, :scope)
  defp extract_scope(_other), do: nil

  defp current_owner_scope?(user, opts) do
    case extract_scope(opts) do
      %{user: %{id: id}, impersonating_from: nil} -> id == user.id
      _ -> false
    end
  end

  defp valid_step_up_session?(user, %Sigra.Session{
         user_id: user_id,
         hashed_token: hashed_token,
         type: type
       })
       when user_id == user.id and type in [:standard, :remember_me] and is_binary(hashed_token) do
    active_session?(user.id, hashed_token)
  end

  defp valid_step_up_session?(_user, _session), do: false

  defp sudo_email_link_context(hashed_token) do
    "sudo_email_link:" <> Base.url_encode64(hashed_token, padding: false)
  end
end
