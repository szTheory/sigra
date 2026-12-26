defmodule <%= app_module %>.GeneratedResetPasswordProbeTest do
  use <%= app_module %>Web.ConnCase, async: false

  import Ecto.Query, only: [from: 2]
<%= if core_mode == "live" do %>
  import Phoenix.LiveViewTest
<% end %>

  alias <%= app_module %>.Accounts
  alias <%= app_module %>.Accounts.AuditEvent
  alias <%= app_module %>.Accounts.UserToken
  alias <%= app_module %>.AccountsFixtures
  alias <%= app_module %>.Repo

  @dispatcher <%= app_module %>.GeneratedRecoveryDispatcher
  @host_id "generated-smoke"
  @reset_flash "If your email is in our system, you will receive reset instructions shortly."
  @magic_flash "If your email is registered, you will receive a magic link shortly."

  setup do
    @dispatcher.setup_table()
    otp_app = Application.fetch_env!(:sigra, :otp_app)
    previous = Application.get_env(otp_app, :sigra_recovery)

    Application.put_env(otp_app, :sigra_recovery,
      host_id: @host_id,
      dispatcher: @dispatcher,
      dispatch_opts: []
    )

    on_exit(fn ->
      if is_nil(previous) do
        Application.delete_env(otp_app, :sigra_recovery)
      else
        Application.put_env(otp_app, :sigra_recovery, previous)
      end
    end)

    :ok
  end

  test "fresh generated host queues reset and magic requests without Oban or account-side effects",
       %{conn: conn} do
    assert_no_oban_dependency!()
    user = AccountsFixtures.user_fixture()
    unknown_email = AccountsFixtures.unique_user_email()
    audit_count = Repo.aggregate(AuditEvent, :count, :id)

    {reset_redirect, reset_flash} = submit_reset_request(conn, user.email)
    {unknown_reset_redirect, unknown_reset_flash} =
      submit_reset_request(build_conn(), unknown_email)

    assert {reset_redirect, reset_flash} == {unknown_reset_redirect, unknown_reset_flash}
    assert reset_redirect == "/users/log_in"
    assert reset_flash["info"] == @reset_flash,
           "expected the generic reset acknowledgment, got #{inspect(reset_flash)}"

    {magic_redirect, magic_response} = submit_magic_link_request(build_conn(), user.email)
    {unknown_magic_redirect, unknown_magic_response} =
      submit_magic_link_request(build_conn(), unknown_email)

    assert {magic_redirect, magic_response} == {unknown_magic_redirect, unknown_magic_response}
    assert magic_redirect == "/users/log_in"
    assert magic_response.flash["info"] == @magic_flash

    assert length(@dispatcher.jobs()) == 4
    assert reset_tokens_for(user.id) == []
    assert tokens_for("magic_link", user.id) == []
    assert Repo.aggregate(AuditEvent, :count, :id) == audit_count
    refute_received {:email, _email}

    assert Enum.all?(@dispatcher.jobs(), fn [_id, host_id, envelope] ->
             host_id == @host_id and is_binary(envelope) and envelope != ""
           end)

    assert Enum.map(drain_jobs(), &elem(&1, 1)) == [
             :delivered,
             :no_delivery,
             :delivered,
             :no_delivery
           ]

    assert [%UserToken{context: "reset_password"}] = reset_tokens_for(user.id)
    assert [%UserToken{context: "magic_link"} = magic_token] = tokens_for("magic_link", user.id)
    assert tokens_for_email("reset_password", unknown_email) == []
    assert tokens_for_email("magic_link", unknown_email) == []

    assert_received {:email, reset_email}
    assert_received {:email, magic_email}
    assert email_contains?(reset_email, user.email, "/users/reset-password/")
    assert email_contains?(magic_email, user.email, "/users/log_in/")

    reset_token = email_token(reset_email, "/users/reset-password/")
    magic_link = email_token(magic_email, "/users/log_in/")

    reset_path = "/users/reset-password/#{reset_token}"

    # Password reset revokes every outstanding credential for the user, so
    # redeem the magic link first. This proves each independently delivered
    # URL works without weakening the cross-token revocation behavior.
    magic_conn = get(build_conn(), "/users/log_in/#{magic_link}")
    assert redirected_to(magic_conn) == "/"
    assert get_session(magic_conn, :user_token)
    refute Repo.get(UserToken, magic_token.id)
    old_session_token = get_session(magic_conn, :user_token)
    assert {session_user, _session} = Accounts.get_user_and_session_by_token(old_session_token)
    assert session_user.id == user.id
    assert html_response(get(magic_conn, "/users/sudo"), 200)

<%= if core_mode == "live" do %>
    {:ok, reset_view, reset_html} = live(build_conn(), reset_path)
    assert reset_html =~ ~s(id="reset_password_form")
    assert has_element?(reset_view, "#reset_password_form")

    invalid_html =
      reset_view
      |> form("#reset_password_form",
        user: %{password: "short", password_confirmation: "short"}
      )
      |> render_submit()

    assert invalid_html =~ "We couldn&#39;t reset your password."
    assert invalid_html =~ ~s(name="user[token]")
    assert length(reset_tokens_for(user.id)) == 1
    assert Accounts.get_user_by_reset_password_token(reset_token).id == user.id

    new_password = "A much stronger reset password 2026!"

    outcome =
      reset_view
      |> form("#reset_password_form", user: %{password: new_password, password_confirmation: new_password})
      |> render_submit()

    assert {:error, {:redirect, %{to: "/users/log_in"}}} = outcome
    assert assert_redirect(reset_view, "/users/log_in")["info"] == "Your password has been reset."
    assert reset_tokens_for(user.id) == []
    assert tokens_for_user(user.id) == []
    assert is_nil(Accounts.get_user_and_session_by_token(old_session_token))

    old_session_response = get(magic_conn, "/users/sudo")
    assert redirected_to(old_session_response) == "/users/log_in"

    assert {:error, _reason} = Accounts.authenticate_user(user.email, fixture_password())
    assert {:ok, _updated_user} = Accounts.authenticate_user(user.email, new_password)

    {:ok, replay_view, replay_html} = live(build_conn(), "/users/reset-password/#{reset_token}")
    assert replay_html =~ "This password reset link is no longer available."
    assert has_element?(replay_view, ~s(a[href="/users/reset-password"]))
    refute has_element?(replay_view, "#reset_password_form")
<% else %>
    edit = get(build_conn(), reset_path)
    assert html_response(edit, 200) =~ ~s(id="reset_password_form")
    assert get_resp_header(edit, "referrer-policy") == ["no-referrer"]

    invalid =
      put(build_conn(), reset_path, %{
        "user" => %{"password" => "short", "password_confirmation" => "short"}
      })

    assert html_response(invalid, 200) =~ "Reset your password"
    assert get_resp_header(invalid, "referrer-policy") == ["no-referrer"]
    assert length(reset_tokens_for(user.id)) == 1
    assert Accounts.get_user_by_reset_password_token(reset_token).id == user.id

    new_password = "A much stronger reset password 2026!"

    reset =
      put(build_conn(), reset_path, %{
        "user" => %{"password" => new_password, "password_confirmation" => new_password}
      })

    assert redirected_to(reset) == "/users/log_in"
    assert Phoenix.Flash.get(reset.assigns.flash, :info) == "Your password has been reset."
    refute get_session(reset, :user_token)
    assert reset_tokens_for(user.id) == []
    assert tokens_for_user(user.id) == []
    assert is_nil(Accounts.get_user_and_session_by_token(old_session_token))

    old_session_response = get(magic_conn, "/users/sudo")
    assert redirected_to(old_session_response) == "/users/log_in"

    old_password_login =
      post(controller_conn(build_conn()), "/users/log_in", %{
        "user" => %{"email" => user.email, "password" => fixture_password()}
      })

    assert redirected_to(old_password_login) == "/users/log_in"

    login =
      post(controller_conn(build_conn()), "/users/log_in", %{
        "user" => %{"email" => user.email, "password" => new_password}
      })

    assert redirected_to(login) == "/"
    assert get_session(login, :user_token)
    assert {session_user, _session} =
             Accounts.get_user_and_session_by_token(get_session(login, :user_token))

    assert session_user.id == user.id

    replay = get(build_conn(), reset_path)
    assert html_response(replay, 200) =~ "Reset link unavailable"
    assert get_resp_header(replay, "referrer-policy") == ["no-referrer"]
    assert html_response(replay, 200) =~ ~s(href="/users/reset-password")
<% end %>

    otp_app = Application.fetch_env!(:sigra, :otp_app)
    previous_config = Application.get_env(otp_app, :sigra_config)
    short_ttl_config = Keyword.put(previous_config || [], :token_ttl, reset_password: 1)

    expired_response =
      try do
        Application.put_env(otp_app, :sigra_config, short_ttl_config)

        assert {:ok, :sent} =
                 Accounts.deliver_user_reset_password_instructions(
                   user.email,
                   &"/users/reset-password/#{&1}"
                 )

        assert_received {:email, expired_reset_email}
        expired_token = email_token(expired_reset_email, "/users/reset-password/")

        wait_until_expired(
          fn -> is_nil(Accounts.get_user_by_reset_password_token(expired_token)) end,
          System.monotonic_time(:millisecond) + 5_000
        )

        expired_response = get(build_conn(), "/users/reset-password/#{expired_token}")
        assert get_resp_header(expired_response, "referrer-policy") == ["no-referrer"]
        expired_response
      after
        if is_nil(previous_config) do
          Application.delete_env(otp_app, :sigra_config)
        else
          Application.put_env(otp_app, :sigra_config, previous_config)
        end
      end

    expired_html = html_response(expired_response, 200)
    assert expired_html =~ "This password reset link is no longer available."
    assert expired_html =~ ~s(href="/users/reset-password")
    refute expired_html =~ ~s(id="reset_password_form")
  end

  test "generated reset controller action uses the durable dispatcher", %{conn: conn} do
    user = AccountsFixtures.user_fixture()
    conn = controller_conn(conn)

    response =
      <%= app_module %>Web.ResetPasswordController.create(conn, %{
        "user" => %{"email" => user.email}
      })

    assert redirected_to(response) == "/users/log_in"
    assert Phoenix.Flash.get(response.assigns.flash, :info) == @reset_flash
    assert reset_tokens_for(user.id) == []
    assert [[_id, @host_id, envelope]] = @dispatcher.jobs()
    assert is_binary(envelope) and envelope != ""
  end

  test "default dispatcher failure stays generic and side-effect-free", %{conn: conn} do
    user = AccountsFixtures.user_fixture()
    unknown_email = AccountsFixtures.unique_user_email()
    audit_count = Repo.aggregate(AuditEvent, :count, :id)
    otp_app = Application.fetch_env!(:sigra, :otp_app)

    Application.put_env(otp_app, :sigra_recovery,
      host_id: @host_id,
      dispatcher: Sigra.Workers.RecoveryRequest,
      dispatch_opts: [queue: :sigra_recovery]
    )

    reset_results =
      Enum.map([user.email, unknown_email], fn email ->
        response =
          <%= app_module %>Web.ResetPasswordController.create(controller_conn(conn), %{
            "user" => %{"email" => email}
          })

        {response.status, redirected_to(response), Phoenix.Flash.get(response.assigns.flash, :error)}
      end)

    assert [reset_known, reset_unknown] = reset_results
    assert reset_known == reset_unknown
    assert elem(reset_known, 0) == 302
    assert elem(reset_known, 1) == "/users/log_in"
    assert elem(reset_known, 2) == "We couldn't send your request right now. Please try again later."

    magic_results =
      Enum.map([user.email, unknown_email], fn email ->
        response =
          post(build_conn(), "/users/log_in", %{
            "_action" => "magic_link",
            "user" => %{"email" => email}
          })

        {response.status, redirected_to(response), Phoenix.Flash.get(response.assigns.flash, :error)}
      end)

    assert [magic_known, magic_unknown] = magic_results
    assert magic_known == magic_unknown
    assert elem(magic_known, 0) == 302
    assert elem(magic_known, 1) == "/users/log_in"
    assert elem(magic_known, 2) == "We couldn't send your request right now. Please try again later."

    assert @dispatcher.jobs() == []
    assert reset_tokens_for(user.id) == []
    assert tokens_for("magic_link", user.id) == []
    assert Repo.aggregate(AuditEvent, :count, :id) == audit_count
    refute_received {:email, _email}
  end

  defp assert_no_oban_dependency! do
    mix_exs = File.read!("mix.exs")
    refute mix_exs =~ ~r/\{\s*:oban\s*,/
  end

  defp submit_reset_request(conn, email) do
<%= if core_mode == "live" do %>
    {:ok, view, html} = live(conn, "/users/reset-password")
    assert html =~ ~s(id="reset_password_request_form")

    outcome =
      view
      |> form("#reset_password_request_form", user: %{email: email})
      |> render_submit()

    assert {:error, {:redirect, %{to: "/users/log_in"}}} = outcome
    flash = assert_redirect(view, "/users/log_in")
    {"/users/log_in", flash}
<% else %>
    conn = controller_conn(conn)
    response = post(conn, "/users/reset-password", %{"user" => %{"email" => email}})

    assert redirected_to(response) == "/users/log_in"
    {"/users/log_in",
     %{
       "info" => Phoenix.Flash.get(response.assigns.flash, :info),
       "error" => Phoenix.Flash.get(response.assigns.flash, :error)
     }}
<% end %>
  end

  defp submit_magic_link_request(conn, email) do
    conn = controller_conn(conn)
    response =
      post(conn, "/users/log_in", %{
        "_action" => "magic_link",
        "user" => %{"email" => email}
      })

    assert redirected_to(response) == "/users/log_in"
    {"/users/log_in",
     %{
       flash: %{
         "info" => Phoenix.Flash.get(response.assigns.flash, :info),
         "error" => Phoenix.Flash.get(response.assigns.flash, :error)
       },
       status: response.status
     }}
  end

  defp controller_conn(conn) do
    conn
    |> Phoenix.ConnTest.init_test_session(%{})
    |> Phoenix.Controller.fetch_flash()
  end

  defp drain_jobs do
    for [id, host_id, envelope] <- @dispatcher.jobs() do
      Sigra.Recovery.process_request(id, host_id, envelope,
        handler: <%= app_module %>.Accounts,
        dispatcher: @dispatcher,
        repo: Repo,
        secret_key_base: <%= app_module %>.Accounts.recovery_secret_key_base()
      )
    end
  end

  defp reset_tokens_for(user_id), do: tokens_for("reset_password", user_id)

  defp wait_until_expired(check, deadline) do
    cond do
      check.() ->
        :ok

      System.monotonic_time(:millisecond) >= deadline ->
        raise ExUnit.AssertionError, message: "reset token did not expire within the bounded short-TTL check"

      true ->
        Process.sleep(25)
        wait_until_expired(check, deadline)
    end
  end

  defp tokens_for_user(user_id) do
    Repo.all(from token in UserToken, where: token.user_id == ^user_id)
  end

  defp fixture_password, do: "CorrectHorseBatteryStaple123!"

  defp tokens_for(context, user_id) do
    Repo.all(
      from token in UserToken,
        where: token.context == ^context and token.user_id == ^user_id
    )
  end

  defp tokens_for_email(context, email) do
    Repo.all(
      from token in UserToken,
        where: token.context == ^context and token.sent_to == ^email
    )
  end

  defp email_contains?(email, recipient, route) do
    recipient_match? =
      Enum.any?(email.to, fn
        {_name, address} -> address == recipient
        address when is_binary(address) -> address == recipient
      end)

    recipient_match? and String.contains?(email.text_body || "", route)
  end

  defp email_token(email, route) do
    body = email.text_body || ""
    [_, token] = Regex.run(Regex.compile!(Regex.escape(route) <> "([A-Za-z0-9_-]+)"), body)
    token
  end
end
