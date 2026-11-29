defmodule <%= web_module %>.SessionController do
  use <%= web_module %>, :controller

  alias <%= context_module %>, as: Auth
  alias <%= web_module %>.UserAuth

  @impersonation_denial_message dgettext("sigra", "You can't change account security settings while impersonating.")

  plug Sigra.Plug.ForbidDuringImpersonation,
       [
         message: @impersonation_denial_message,
         redirect_to: "/users/settings/mfa#passkeys",
         audit_action: "admin.impersonation.denied",
         audit_metadata: %{operation: "account_security_mutation"},
         audit_opts_fun: &__MODULE__.impersonation_denial_audit_opts/2
       ]
       when action in [:complete_passkey_registration, :delete_passkey]

  def impersonation_denial_audit_opts(conn, _scope) do
    Sigra.Auth.audit_opts_from_config(Auth.sigra_config(),
      ip_address: client_ip(conn),
      user_agent: client_user_agent(conn)
    )
  end

  def new(conn, _params) do
    email = Phoenix.Flash.get(conn.assigns.flash, :email) || ""
    form = Phoenix.Component.to_form(%{"email" => email}, as: "user")
    magic_link_form = Phoenix.Component.to_form(%{"email" => email}, as: "user")
    render(conn, :new,
      form: form,
      magic_link_form: magic_link_form,
      enterprise_sign_in_enabled: Auth.enterprise_sign_in_enabled?()<%= if passkeys? do %>,
      passkey_primary_enabled: Auth.passkey_primary_enabled?()<% end %>
    )
  end

  def create(conn, %{"_action" => "magic_link", "user" => %{"email" => email}}) do
    case Auth.queue_recovery_request(:magic_link, email) do
      {:ok, _} ->
        recovery_request_ack(conn)

      {:error, reason} when reason in [:rate_limited, :invalid_request] ->
        recovery_request_ack(conn)

      {:error, _reason} ->
        recovery_request_unavailable(conn)
    end
  end

  # Keep the LiveView reset form usable without its JavaScript client. The
  # signed token remains the sole credential for changing the password.
  def create(conn, %{
        "_action" => "password_reset",
        "user" => %{"token" => token} = user_params
      })
      when is_binary(token) and token != "" do
    case Auth.reset_user_password(token, Map.delete(user_params, "token")) do
      {:ok, _user} ->
        conn
        |> put_flash(:info, dgettext("sigra", "Your password has been reset."))
        |> redirect(to: ~p"/users/log_in")

      {:error, %Ecto.Changeset{}} ->
        conn
        |> put_flash(:error, dgettext("sigra", "We couldn't reset your password. Update the password fields and try again."))
        |> redirect(to: ~p"/users/reset-password/#{token}")

      {:error, _reason} ->
        conn
        |> put_flash(:info, dgettext("sigra", "This password reset link is no longer available. Request a new reset email to continue."))
        |> redirect(to: ~p"/users/reset-password")
    end
  end

  def create(conn, %{"_action" => "password_reset"}) do
    conn
    |> put_flash(:info, dgettext("sigra", "This password reset link is no longer available. Request a new reset email to continue."))
    |> redirect(to: ~p"/users/reset-password")
  end

<%= if organizations? do %>
  def create(conn, %{"_action" => "enterprise", "user" => %{"email" => email}}) do
    if Auth.enterprise_sign_in_enabled?() do
      case <%= app_module %>.Organizations.discover_enterprise_connection(email) do
        {:ok, %{organization_slug: slug}} ->
          conn
          |> redirect(
            to:
              ~p"/organizations/#{slug}/sso?#{%{routing_source: "domain_discovery"}}"
          )

        {:error, reason} ->
          conn
          |> put_flash(:error, enterprise_discovery_error(reason))
          |> put_flash(:email, String.slice(email, 0, 160))
          |> redirect(to: ~p"/users/log_in")
      end
    else
      conn
      |> send_resp(:not_found, "Not Found")
      |> halt()
    end
  end
<% end %>
  def create(conn, %{"_action" => "registered"} = params) do
    create(conn, params, dgettext("sigra", "Account created successfully!"))
  end

  def create(conn, params) do
    create(conn, params, dgettext("sigra", "Welcome back!"))
  end

  defp create(conn, %{"user" => user_params}, info) do
    %{"email" => email, "password" => password} = user_params

    case Auth.authenticate_user(email, password) do
      {:ok, user} ->
        if Auth.mfa_enabled?(user) do
          session_token = Auth.generate_user_session_token(user, type: :mfa_pending)
          return_to = get_session(conn, :user_return_to) || ~p"/"
          remember_me = user_params["remember_me"] == "true"

          conn
          |> UserAuth.put_user_session_token(session_token)
          |> put_session(:mfa_pending, true)
          |> put_session(:mfa_return_to, return_to)
          |> put_session(:mfa_remember_me, remember_me)
          |> put_flash(:info, info)
          |> redirect(to: ~p"/users/mfa")
        else
          conn
          |> put_flash(:info, info)
          |> UserAuth.log_in_user(user, user_params)
        end
<%= if organizations? do %>
      {:error, :sso_required, %{organization_slug: slug}}
      when is_binary(slug) and slug != "" ->
        conn
        |> put_flash(:error, dgettext("sigra", "Your organization requires enterprise sign-in."))
        |> redirect(
          to:
            ~p"/organizations/#{slug}/sso?#{%{routing_source: "local_policy"}}"
        )
<% end %>
      _ ->
        conn
        |> put_flash(:error, dgettext("sigra", "Invalid email or password"))
        |> put_flash(:email, String.slice(email, 0, 160))
        |> redirect(to: ~p"/users/log_in")
    end
  end

  defp recovery_request_ack(conn) do
    conn
    |> put_flash(:info, dgettext("sigra", "If your email is registered, you will receive a magic link shortly."))
    |> redirect(to: ~p"/users/log_in")
  end

  defp recovery_request_unavailable(conn) do
    conn
    |> put_flash(:error, dgettext("sigra", "We couldn't send your request right now. Please try again later."))
    |> redirect(to: ~p"/users/log_in")
  end

  def magic_link(conn, %{"token" => token}) do
    case Auth.verify_magic_link(token) do
      {:ok, user} ->
        if Auth.mfa_enabled?(user) do
          session_token = Auth.generate_user_session_token(user, type: :mfa_pending)

          conn
          |> UserAuth.put_user_session_token(session_token)
          |> put_session(:mfa_pending, true)
          |> put_session(:mfa_return_to, ~p"/")
          |> redirect(to: ~p"/users/mfa")
        else
          conn
          |> put_flash(:info, dgettext("sigra", "Welcome!"))
          |> UserAuth.log_in_user(user)
        end

      {:error, _} ->
        conn
        |> put_flash(:error, dgettext("sigra", "Magic link is invalid or has expired."))
        |> redirect(to: ~p"/users/log_in")
    end
  end

<%= if passkeys? do %>
  def passkey_registration_options(conn, _params) do
    user = conn.assigns.current_scope.user
    config = Sigra.Passkeys.config()
    {conn, challenge} = Sigra.Plug.PasskeyChallenge.issue(conn, :registration, config)

    json(conn, %{
      options: passkey_registration_options_json(user, challenge, Auth.passkeys_for_user(user), config)
    })
  end

  def passkey_authentication_options(conn, %{"conditional" => "true"}) do
    config = Sigra.Passkeys.config()
    {conn, challenge} = Sigra.Plug.PasskeyChallenge.issue(conn, :authentication, config)

    json(conn, %{options: conditional_passkey_authentication_options_json(challenge, config)})
  end

  def passkey_authentication_options(conn, _params) do
    config = Sigra.Passkeys.config()
    {conn, challenge} = Sigra.Plug.PasskeyChallenge.issue(conn, :authentication, config)

    json(conn, %{options: discoverable_passkey_authentication_options_json(challenge, config)})
  end

  def passkey_mfa_options(conn, _params) do
    if get_session(conn, :mfa_pending) == true do
      user = conn.assigns.current_scope.user
      config = Sigra.Passkeys.config()
      {conn, challenge} = Sigra.Plug.PasskeyChallenge.issue(conn, :authentication, config)

      json(conn, %{
        options: passkey_authentication_options_json(user, challenge, Auth.passkeys_for_user(user), config)
      })
    else
      json(conn, %{error: "unavailable"})
    end
  end

  def complete_passkey_registration(conn, %{"passkey" => passkey_params}) do
    user = conn.assigns.current_scope.user

    with {:ok, decoded_response} <- decode_passkey_response(passkey_params),
         {:ok, conn, credential} <-
           Sigra.Plug.PasskeyChallenge.verify(conn, :registration, Sigra.Passkeys.config(), [], fn challenge ->
             Auth.register_passkey(
               user,
               Map.put(decoded_response, "challenge", challenge),
               passkey_registration_details(conn)
             )
           end) do
      _ = credential

      conn
      |> put_flash(:info, dgettext("sigra", "Passkey added."))
      |> redirect(to: ~p"/users/settings/mfa#passkeys")
    else
      {:error, _conn, :duplicate_passkey} ->
        conn
        |> put_flash(:warning, dgettext("sigra", "This passkey is already registered."))
        |> redirect(to: ~p"/users/settings/mfa#passkeys")

      {:error, :duplicate_passkey} ->
        conn
        |> put_flash(:warning, dgettext("sigra", "This passkey is already registered."))
        |> redirect(to: ~p"/users/settings/mfa#passkeys")

      _ ->
        conn
        |> put_flash(:error, dgettext("sigra", "We couldn't finish adding this passkey. Try again or use another way to continue."))
        |> redirect(to: ~p"/users/settings/mfa#passkeys")
    end
  end

  def complete_passkey(conn, %{"passkey" => passkey_params}) do
    with {:ok, decoded_response} <- decode_passkey_response(passkey_params),
         {:ok, conn, {user, _credential}} <-
           Sigra.Plug.PasskeyChallenge.verify(conn, :authentication, Sigra.Passkeys.config(), [], fn challenge ->
             case Auth.authenticate_discoverable_passkey(Map.put(decoded_response, "challenge", challenge)) do
               {:ok, user, credential} -> {:ok, {user, credential}}
               {:error, reason} -> {:error, reason}
             end
           end),
         :ok <- Auth.ensure_passkey_primary_user_eligible(user) do
      conn
      |> put_flash(:info, dgettext("sigra", "Welcome back!"))
      |> UserAuth.log_in_user(user, %{})
    else
      {:error, :email_not_confirmed} -> passkey_login_failed(conn)
      _ -> passkey_login_failed(conn)
    end
  end

  def complete_passkey(conn, _params), do: passkey_login_failed(conn)

  def complete_mfa_passkey(conn, %{"passkey" => passkey_params}) do
    return_to = get_session(conn, :mfa_return_to) || ~p"/"
    remember_me = get_session(conn, :mfa_remember_me) == true
    user = conn.assigns.current_scope.user
    old_session = conn.private[:sigra_session]

    with true <- get_session(conn, :mfa_pending) == true,
         %{type: :mfa_pending} <- old_session,
         {:ok, decoded_response} <- decode_passkey_response(passkey_params),
         {:ok, conn, _credential} <-
           Sigra.Plug.PasskeyChallenge.verify(conn, :authentication, Sigra.Passkeys.config(), [], fn challenge ->
             Auth.authenticate_passkey(user, Map.put(decoded_response, "challenge", challenge))
           end),
         {:ok, %{session: upgraded_session}} <- Auth.complete_mfa_verification(user, old_session, remember_me: remember_me) do
      conn
      |> UserAuth.put_user_session_token(upgraded_session.token, remember_me: remember_me)
      |> delete_session(:mfa_pending)
      |> delete_session(:mfa_return_to)
      |> delete_session(:mfa_remember_me)
        |> put_flash(:info, dgettext("sigra", "Two-factor authentication verified."))
      |> redirect(to: return_to)
    else
      _ ->
        conn
        |> put_flash(:error, dgettext("sigra", "We couldn't finish passkey sign-in. Try again or use another way to continue."))
        |> redirect(to: ~p"/users/mfa")
    end
  end

  def delete_passkey(conn, %{"id" => credential_id}) do
    user = conn.assigns.current_scope.user

    case Auth.delete_passkey(user, credential_id, scope: conn.assigns.current_scope) do
      {:ok, %{remaining_passkeys: 0}} ->
        conn
        |> put_flash(:info, delete_passkey_success_message(:last_deleted))
        |> redirect(to: ~p"/users/settings/mfa#passkeys")

      {:ok, %{}} ->
        conn
        |> put_flash(:info, delete_passkey_success_message(:deleted))
        |> redirect(to: ~p"/users/settings/mfa#passkeys")

      {:error, :impersonation_forbidden} ->
        conn
        |> put_flash(:error, dgettext("sigra", "You can't change account security settings while impersonating."))
        |> redirect(to: ~p"/users/settings/mfa#passkeys")

      {:error, _reason} ->
        conn
        |> put_flash(:error, dgettext("sigra", "We couldn't delete that passkey. Re-authenticate and try again."))
        |> redirect(to: ~p"/users/settings/mfa#passkeys")
    end
  end

  defp delete_passkey_success_message(:last_deleted) do
    dgettext("sigra", "Last passkey deleted. Next time, sign in with your password, authenticator code, backup code, or magic link until you add another passkey.")
  end

  defp delete_passkey_success_message(:deleted), do: dgettext("sigra", "Passkey deleted.")
<% end %>

  def delete(conn, _params) do
    Sigra.Telemetry.event(
      [:sigra, :auth, :logout, :stop],
      %{},
      %{user_id: conn.assigns[:current_scope] && conn.assigns.current_scope.user.id}
    )

    conn
    |> put_flash(:info, dgettext("sigra", "Logged out successfully."))
    |> UserAuth.log_out_user()
  end

  defp client_ip(conn) do
    conn.remote_ip && to_string(:inet.ntoa(conn.remote_ip))
  end

  defp client_user_agent(conn) do
    conn |> get_req_header("user-agent") |> List.first() || ""
  end
<%= if organizations? do %>
  defp enterprise_discovery_error(:multiple_org_matches),
    do: dgettext("sigra", "We couldn't determine your organization from that work email. Enter your organization and try again.")

  defp enterprise_discovery_error(:org_connection_unavailable),
    do: dgettext("sigra", "Enterprise sign-in is not available for that organization right now. Try again or contact your administrator.")

  defp enterprise_discovery_error(_reason),
    do: dgettext("sigra", "We couldn't find an enterprise sign-in route for that work email. Check your organization details and try again.")
<% end %>
<%= if passkeys? do %>
  defp passkey_registration_options_json(user, challenge, passkeys, config) do
    %{
      challenge: Base.url_encode64(challenge.bytes, padding: false),
      rp: %{id: challenge.rp_id, name: Keyword.get(config.passkeys, :rp_name, "Sigra")},
      user: %{
        id: Base.url_encode64(to_string(user.id), padding: false),
        name: user.email,
        displayName: user.email
      },
      pubKeyCredParams: [%{type: "public-key", alg: -7}, %{type: "public-key", alg: -257}],
      timeout: Keyword.get(config.passkeys, :timeout_ms, 60_000),
      attestation: to_string(Keyword.get(config.passkeys, :attestation, :none)),
      authenticatorSelection: %{
        residentKey: "required",
        requireResidentKey: true,
        userVerification: to_string(Keyword.get(config.passkeys, :user_verification, :preferred))
      },
      excludeCredentials: passkey_credentials_json(passkeys)
    }
  end

  defp passkey_authentication_options_json(_user, challenge, passkeys, config) do
    %{
      challenge: Base.url_encode64(challenge.bytes, padding: false),
      rpId: challenge.rp_id,
      timeout: Keyword.get(config.passkeys, :timeout_ms, 60_000),
      userVerification: to_string(Keyword.get(config.passkeys, :user_verification, :preferred)),
      allowCredentials: passkey_credentials_json(passkeys)
    }
  end

  defp conditional_passkey_authentication_options_json(challenge, config) do
    %{
      challenge: Base.url_encode64(challenge.bytes, padding: false),
      rpId: challenge.rp_id,
      timeout: Keyword.get(config.passkeys, :timeout_ms, 60_000),
      userVerification: to_string(Keyword.get(config.passkeys, :user_verification, :preferred)),
      allowCredentials: [],
      useBrowserAutofill: true
    }
  end

  defp discoverable_passkey_authentication_options_json(challenge, config) do
    %{
      challenge: Base.url_encode64(challenge.bytes, padding: false),
      rpId: challenge.rp_id,
      timeout: Keyword.get(config.passkeys, :timeout_ms, 60_000),
      userVerification: to_string(Keyword.get(config.passkeys, :user_verification, :preferred)),
      allowCredentials: []
    }
  end

  defp passkey_credentials_json(passkeys) do
    Enum.map(passkeys, fn passkey ->
      %{
        type: "public-key",
        id: Base.url_encode64(passkey.credential_id, padding: false),
        transports: passkey.transports || []
      }
    end)
  end

  # Hooks submit WebAuthn results in passkey[response] as a JSON string.
  defp decode_passkey_response(%{"response" => json}), do: decode_passkey_response(json)
  defp decode_passkey_response(json) when is_binary(json), do: JSON.decode(json)
  defp decode_passkey_response(_params), do: {:error, :invalid_passkey_response}

  defp passkey_registration_details(conn) do
    %{
      scope: conn.assigns.current_scope,
      device: conn |> get_req_header("user-agent") |> List.first() || "Unknown device",
      ip: conn.remote_ip && to_string(:inet.ntoa(conn.remote_ip)),
      city: "Unknown",
      time: DateTime.utc_now()
    }
  end

  defp passkey_login_failed(conn) do
    conn
    |> put_flash(:error, dgettext("sigra", "We couldn't finish passkey sign-in. Try again or use another way to continue."))
    |> redirect(to: ~p"/users/log_in")
  end
<% end %>
end
