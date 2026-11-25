<%= if core_mode == "controller" do %>
defmodule <%= app_module %>.GeneratedConfirmationProbeLimiter do
  def check_rate(key, limit, window_ms) do
    send(self(), {:confirmation_code_rate_limit, key, limit, window_ms})
    {:allow, 1}
  end
end
<% end %>

defmodule <%= app_module %>.GeneratedConfirmationProbeTest do
  use <%= app_module %>Web.ConnCase, async: false

<%= if core_mode == "live" do %>
  import Phoenix.LiveViewTest
<% end %>
  import Swoosh.TestAssertions

  alias <%= app_module %>.Accounts.{User, UserSession, UserToken}
  alias <%= app_module %>.Accounts, as: Auth
  alias <%= app_module %>.AccountsFixtures
  alias <%= app_module %>.Repo

<%= if core_mode == "live" do %>
  test "anonymous link visits are read-only and the owner must explicitly confirm", %{conn: conn} do
    user = AccountsFixtures.user_fixture()

    {:ok, tokenless_view, tokenless_html} = live(conn, "/users/confirm")
    assert tokenless_html =~ ~s(id="confirmation_form")

    tokenless_click_html = render_click(tokenless_view, "confirm_link", %{})
    assert tokenless_click_html =~ "This confirmation link is invalid or has expired."
    assert tokenless_click_html =~ ~s(id="confirmation_form")

    {:ok, malformed_view, malformed_html} = live(conn, "/users/confirm?token[]=invalid")
    assert malformed_html =~ "This confirmation link is invalid or has expired."
    assert malformed_html =~ ~s(id="confirmation_form")

    malformed_submit_html = render_click(malformed_view, "confirm_link", %{})
    assert malformed_submit_html =~ "This confirmation link is invalid or has expired."
    assert malformed_submit_html =~ ~s(id="confirmation_form")
    assert is_nil(Repo.get!(User, user.id).confirmed_at)
    assert Repo.aggregate(UserSession, :count, :id) == 0

    {signed_token, _code} = issue_confirmation(user)

    assert is_nil(Repo.get!(User, user.id).confirmed_at)
    assert Repo.aggregate(UserSession, :count, :id) == 0

    token_response = get(conn, "/users/confirm/#{signed_token}")
    assert response(token_response, 200)
    assert get_resp_header(token_response, "referrer-policy") == ["no-referrer"]

    {:ok, anonymous_view, anonymous_html} = live(conn, "/users/confirm/#{signed_token}")
    assert anonymous_html =~ "Please sign in to confirm your email."
    assert anonymous_html =~ ~s(href="/users/log_in")
    refute anonymous_html =~ ~s(id="confirmation_link_form")
    assert is_nil(Repo.get!(User, user.id).confirmed_at)
    assert Repo.get_by(UserToken, user_id: user.id, context: "confirm")
    assert Repo.get_by(UserToken, user_id: user.id, context: "confirm_code")
    assert Repo.aggregate(UserSession, :count, :id) == 0
    assert render_click(anonymous_view, "confirm_link", %{}) =~ "This confirmation link is invalid or has expired."

    owner_session_token = Auth.generate_user_session_token(user)
    owner_conn =
      conn
      |> Phoenix.ConnTest.init_test_session(%{})
      |> Plug.Conn.put_session(:user_token, owner_session_token)

    owner_session_count = Repo.aggregate(UserSession, :count, :id)
    assert owner_session_count == 1

    {:ok, view, html} = live(owner_conn, "/users/confirm/#{signed_token}")
    assert html =~ ~s(id="confirmation_link_form")
    assert html =~ "Confirm email"
    assert is_nil(Repo.get!(User, user.id).confirmed_at)
    IO.puts("PASS confirmation probe: GET rendered explicit action and left confirmed_at unchanged")

    submitted_html = view |> element("#confirmation_link_form") |> render_submit()
    assert submitted_html =~ ~s(role="status")
    assert submitted_html =~ "Your email has been confirmed."
    confirmed_user = Repo.get!(User, user.id)
    assert confirmed_user.confirmed_at
    assert Repo.aggregate(UserSession, :count, :id) == owner_session_count
    IO.puts("PASS confirmation probe: submit persisted confirmed_at without changing the session")

    {:ok, replay_view, _replay_html} = live(owner_conn, "/users/confirm/#{signed_token}")
    replay_html = replay_view |> element("#confirmation_link_form") |> render_submit()
    assert replay_html =~ "This confirmation link is invalid or has expired."
    assert Repo.get!(User, user.id).confirmed_at == confirmed_user.confirmed_at
    IO.puts("PASS confirmation probe: consumed link could not be replayed")
  end

  test "a mismatched signed-in visitor cannot consume the link, while the owner can", %{conn: conn} do
    owner = AccountsFixtures.user_fixture()
    visitor = AccountsFixtures.user_fixture()

    visitor =
      Repo.update!(
        Ecto.Changeset.change(visitor,
          confirmed_at: DateTime.utc_now() |> DateTime.truncate(:second)
        )
      )

    {signed_token, _code} = issue_confirmation(owner)

    visitor_conn = log_in_user(conn, visitor)
    visitor_token = get_session(visitor_conn, :user_token)
    visitor_confirmed_at = visitor.confirmed_at

    assert is_nil(Repo.get!(User, owner.id).confirmed_at)
    assert {session_user, _session} = Auth.get_user_and_session_by_token(visitor_token)
    assert session_user.id == visitor.id
    assert Repo.aggregate(UserSession, :count, :id) == 1

    {:ok, view, html} = live(visitor_conn, "/users/confirm/#{signed_token}")
    assert html =~ ~s(id="confirmation_link_form")
    assert is_nil(Repo.get!(User, owner.id).confirmed_at)
    assert Repo.get!(User, visitor.id).confirmed_at == visitor_confirmed_at
    assert {session_user, _session} = Auth.get_user_and_session_by_token(visitor_token)
    assert session_user.id == visitor.id

    submitted_html = view |> element("#confirmation_link_form") |> render_submit()
    assert submitted_html =~ "Sign in as the account that received this email"
    assert submitted_html =~ "reopen the original confirmation email"
    assert is_nil(Repo.get!(User, owner.id).confirmed_at)
    assert Repo.get_by(UserToken, user_id: owner.id, context: "confirm")
    assert Repo.get!(User, visitor.id).confirmed_at == visitor_confirmed_at
    assert {session_user, _session} = Auth.get_user_and_session_by_token(visitor_token)
    assert session_user.id == visitor.id
    assert Repo.aggregate(UserSession, :count, :id) == 1

    owner_session_token = Auth.generate_user_session_token(owner)
    owner_conn =
      conn
      |> Phoenix.ConnTest.init_test_session(%{})
      |> Plug.Conn.put_session(:user_token, owner_session_token)

    {:ok, owner_view, _owner_html} = live(owner_conn, "/users/confirm/#{signed_token}")
    owner_html = owner_view |> element("#confirmation_link_form") |> render_submit()

    assert owner_html =~ "Your email has been confirmed."
    assert Repo.get!(User, owner.id).confirmed_at
    assert Repo.get!(User, visitor.id).confirmed_at == visitor_confirmed_at
    assert {session_user, _session} = Auth.get_user_and_session_by_token(visitor_token)
    assert session_user.id == visitor.id
    assert Repo.aggregate(UserSession, :count, :id) == 2
    IO.puts("PASS confirmation probe: mismatched session preserved the token and owner confirmation succeeded")
  end
<% end %>

<%= if core_mode == "controller" do %>
  test "controller routes keep GET read-only and redeem only for the matching session", %{conn: conn} do
    owner = AccountsFixtures.user_fixture()
    {signed_token, _code} = issue_confirmation(owner)
    link_path = "/users/confirm/#{signed_token}"

    anonymous_link = get(conn, link_path)
    assert is_nil(Repo.get!(User, owner.id).confirmed_at)
    assert Repo.get_by(UserToken, user_id: owner.id, context: "confirm")
    assert Repo.get_by(UserToken, user_id: owner.id, context: "confirm_code")
    anonymous_html = html_response(anonymous_link, 200)
    assert get_resp_header(anonymous_link, "referrer-policy") == ["no-referrer"]
    assert anonymous_html =~ "Please sign in to confirm your email."
    assert anonymous_html =~ ~s(href="/users/log_in")
    refute anonymous_html =~ signed_token

    assert Phoenix.Router.route_info(<%= app_module %>Web.Router, "GET", link_path, "localhost").plug_opts == :confirm
    assert Phoenix.Router.route_info(<%= app_module %>Web.Router, "POST", link_path, "localhost").plug_opts == :redeem

    anonymous_login_page = get(conn, "/users/log_in")
    anonymous_csrf = csrf_token(anonymous_login_page)
    anonymous_post = post(anonymous_login_page, link_path, %{"_csrf_token" => anonymous_csrf})
    assert html_response(anonymous_post, 200) =~ "Please sign in to confirm your email."
    assert is_nil(Repo.get!(User, owner.id).confirmed_at)
    assert Repo.get_by(UserToken, user_id: owner.id, context: "confirm")
    assert Repo.aggregate(UserSession, :count, :id) == 0

    visitor =
      AccountsFixtures.user_fixture()
      |> Ecto.Changeset.change(confirmed_at: DateTime.utc_now() |> DateTime.truncate(:second))
      |> Repo.update!()

    visitor_conn = log_in_user(build_conn(), visitor)
    visitor_before = visitor.confirmed_at
    visitor_token = get_session(visitor_conn, :user_token)
    visitor_link = get(visitor_conn, link_path)
    visitor_csrf = csrf_token(visitor_link)
    visitor_post = post(visitor_link, link_path, %{"_csrf_token" => visitor_csrf})

    assert html_response(visitor_post, 200) =~ "Sign in as the account that received this email"
    assert is_nil(Repo.get!(User, owner.id).confirmed_at)
    assert Repo.get_by(UserToken, user_id: owner.id, context: "confirm")
    assert Repo.get!(User, visitor.id).confirmed_at == visitor_before
    assert {session_user, _session} = Auth.get_user_and_session_by_token(visitor_token)
    assert session_user.id == visitor.id
    assert Repo.aggregate(UserSession, :count, :id) == 1

    owner_conn = log_in_user(build_conn(), owner)
    owner_token = get_session(owner_conn, :user_token)
    passkey_hint_get = get(owner_conn, link_path <> "?enroll_passkey=1")
    assert html_response(passkey_hint_get, 200) =~ "Confirm email"
    assert is_nil(Repo.get!(User, owner.id).confirmed_at)
    assert Repo.get_by(UserToken, user_id: owner.id, context: "confirm")
    assert {session_user, _session} = Auth.get_user_and_session_by_token(owner_token)
    assert session_user.id == owner.id
    assert Repo.aggregate(UserSession, :count, :id) == 2
    assert html_response(passkey_hint_get, 200) =~ ~s(name="enroll_passkey")

    owner_link = passkey_hint_get
    owner_csrf = csrf_token(owner_link)
    owner_sessions_before = Repo.aggregate(UserSession, :count, :id)
    owner_post =
      post(owner_link, link_path, %{"_csrf_token" => owner_csrf, "enroll_passkey" => "1"})

    assert Phoenix.ConnTest.redirected_to(owner_post) ==
             "/users/sudo?return_to=%2Fusers%2Fsettings%2Fmfa%3Fbootstrap_passkey%3D1%23passkeys"
    confirmed_at = Repo.get!(User, owner.id).confirmed_at
    assert confirmed_at
    assert Repo.get_by(UserToken, user_id: owner.id, context: "confirm") == nil
    assert Repo.get_by(UserToken, user_id: owner.id, context: "confirm_code") == nil
    assert {session_user, _session} = Auth.get_user_and_session_by_token(owner_token)
    assert session_user.id == owner.id
    assert Repo.aggregate(UserSession, :count, :id) == owner_sessions_before

    replay_link = get(owner_post, link_path)
    replay_post = post(replay_link, link_path, %{"_csrf_token" => csrf_token(replay_link)})
    assert html_response(replay_post, 200) =~ "invalid or has expired"
    assert Repo.get!(User, owner.id).confirmed_at == confirmed_at
    assert {session_user, _session} = Auth.get_user_and_session_by_token(owner_token)
    assert session_user.id == owner.id
    assert Repo.aggregate(UserSession, :count, :id) == owner_sessions_before

    unusable_link = get(owner_post, "/users/confirm/not-a-valid-token")
    assert html_response(unusable_link, 200) =~ "confirmation_link_form"
    unusable_post =
      post(unusable_link, "/users/confirm/not-a-valid-token", %{
        "_csrf_token" => csrf_token(unusable_link)
      })

    assert html_response(unusable_post, 200) =~ "invalid or has expired"
    assert Repo.get!(User, owner.id).confirmed_at == confirmed_at
    assert {session_user, _session} = Auth.get_user_and_session_by_token(owner_token)
    assert session_user.id == owner.id
    assert Repo.aggregate(UserSession, :count, :id) == owner_sessions_before
    IO.puts("PASS confirmation probe: actual controller routes preserved rejected state and confirmed the matching owner")
  end

  test "controller code entry accepts mailed groups and rejects malformed values", %{conn: conn} do
    owner = AccountsFixtures.user_fixture()
    {_signed_token, emailed_code} = issue_confirmation(owner)
    owner_conn = log_in_user(conn, owner)

    code_page = get(owner_conn, "/users/confirm")
    code_html = html_response(code_page, 200)
    csrf = csrf_token(code_page)

    assert code_html =~ ~s(name="code")
    refute code_html =~ ~s(maxlength="6")
    refute code_html =~ ~s(pattern="[0-9]{6}")

    wrong_post = post(code_page, "/users/confirm", %{"_csrf_token" => csrf, "code" => "000 000"})
    wrong_html = html_response(wrong_post, 200)
    assert wrong_html =~ "Invalid confirmation code. Please try again."
    assert wrong_html =~ ~s(value="000 000")
    assert is_nil(Repo.get!(User, owner.id).confirmed_at)
    assert Repo.get_by(UserToken, user_id: owner.id, context: "confirm_code")

    for malformed_code <- ["", "12345", "123 456 7", "123\t456", "١٢٣٤٥٦", %{"bad" => "shape"}] do
      malformed_post =
        post(code_page, "/users/confirm", %{"_csrf_token" => csrf, "code" => malformed_code})

      malformed_html = html_response(malformed_post, 200)
      assert malformed_html =~ "Invalid confirmation code. Please try again."
      assert malformed_html =~ ~s(role="alert")
      assert is_nil(Repo.get!(User, owner.id).confirmed_at)
      assert Repo.get_by(UserToken, user_id: owner.id, context: "confirm_code")
    end

    missing_post = post(code_page, "/users/confirm", %{"_csrf_token" => csrf})
    assert html_response(missing_post, 200) =~ "Invalid confirmation code. Please try again."
    assert is_nil(Repo.get!(User, owner.id).confirmed_at)
    assert Repo.get_by(UserToken, user_id: owner.id, context: "confirm_code")

    success_post =
      post(code_page, "/users/confirm", %{"_csrf_token" => csrf, "code" => emailed_code})

    assert Phoenix.ConnTest.redirected_to(success_post) == "/"
    assert Repo.get!(User, owner.id).confirmed_at
    assert Repo.get_by(UserToken, user_id: owner.id, context: "confirm_code") == nil
    assert Repo.get_by(UserToken, user_id: owner.id, context: "confirm") == nil
    IO.puts("PASS confirmation probe: wrong controller code stayed recoverable and mailed groups confirmed")
  end

  test "controller code verifier forwards configured optional limiter settings" do
    owner = AccountsFixtures.user_fixture()
    original_config = Application.get_env(<%= app_module %>, :sigra_config, [])

    Application.put_env(
      <%= app_module %>,
      :sigra_config,
      Keyword.merge(original_config,
        rate_limiting: [limiter: <%= app_module %>.GeneratedConfirmationProbeLimiter],
        confirmation: [code_max_attempts: 7, code_window_seconds: 42]
      )
    )

    on_exit(fn -> Application.put_env(<%= app_module %>, :sigra_config, original_config) end)

    assert {:error, :invalid_code} = Auth.confirm_user_by_code(owner, "000 000")

    assert_received {:confirmation_code_rate_limit, key, 7, 42_000}
    assert key == "sigra:confirm_code:#{owner.id}"
  end
<% end %>

<%= if core_mode == "live" do %>
  test "anonymous code and resend events show sign-in guidance without changing an account", %{conn: conn} do
    user = AccountsFixtures.user_fixture()

    {_signed_token, code, link_token, code_token} =
      Sigra.Auth.generate_confirmation_token(Repo, user,
        secret_key_base: <%= app_module %>Web.Endpoint.config(:secret_key_base),
        user_token_schema: UserToken
      )

    Repo.insert!(link_token)
    Repo.insert!(code_token)

    for submitted_code <- [code, "12345", "123\t456", "١٢٣٤٥٦", "", nil] do
      {:ok, code_view, _html} = live(conn, "/users/confirm")

      code_html =
        code_view
        |> element("#confirmation_form")
        |> render_submit(%{
          "confirmation" => %{"code" => submitted_code, "user_id" => to_string(user.id)}
        })

      assert code_html =~ "Please sign in to confirm your email."
      assert code_html =~ ~s(href="/users/log_in")
      refute code_html =~ "Invalid confirmation code. Please try again."
      assert is_nil(Repo.get!(User, user.id).confirmed_at)
      assert Repo.aggregate(UserSession, :count, :id) == 0
    end

    {:ok, resend_view, _html} = live(conn, "/users/confirm")
    resend_html = resend_view |> element("button[phx-click=resend]") |> render_click()

    assert resend_html =~ "Please sign in to confirm your email."
    assert resend_html =~ ~s(href="/users/log_in")
    assert is_nil(Repo.get!(User, user.id).confirmed_at)
    assert Repo.aggregate(UserSession, :count, :id) == 0
    IO.puts("PASS confirmation probe: anonymous code and resend showed sign-in guidance")
  end

  test "client account identifiers cannot choose the code confirmation target", %{conn: conn} do
    owner = AccountsFixtures.user_fixture()
    visitor = AccountsFixtures.user_fixture()

    {_signed_token, owner_code, link_token, code_token} =
      Sigra.Auth.generate_confirmation_token(Repo, owner,
        secret_key_base: <%= app_module %>Web.Endpoint.config(:secret_key_base),
        user_token_schema: UserToken
      )

    Repo.insert!(link_token)
    Repo.insert!(code_token)

    visitor_conn = log_in_user(conn, visitor)
    {:ok, view, _html} = live(visitor_conn, "/users/confirm")

    response_html =
      view
      |> element("#confirmation_form")
      |> render_submit(%{
        "confirmation" => %{"code" => owner_code, "user_id" => to_string(owner.id)}
      })

    assert response_html =~ "Invalid confirmation code. Please try again."
    assert is_nil(Repo.get!(User, owner.id).confirmed_at)
    assert is_nil(Repo.get!(User, visitor.id).confirmed_at)
    IO.puts("PASS confirmation probe: client account identifier did not select confirmation target")
  end

  test "confirmation codes stay account-bound and accept the exact email spacing", %{conn: conn} do
    owner = AccountsFixtures.user_fixture()
    current_user = AccountsFixtures.user_fixture()

    {_signed_token, owner_code, link_token, code_token} =
      Sigra.Auth.generate_confirmation_token(Repo, owner,
        secret_key_base: <%= app_module %>Web.Endpoint.config(:secret_key_base),
        user_token_schema: UserToken
      )

    Repo.insert!(link_token)
    Repo.insert!(code_token)

    owner_before = Repo.get!(User, owner.id).confirmed_at
    current_before = Repo.get!(User, current_user.id).confirmed_at
    assert is_nil(owner_before)
    assert is_nil(current_before)

    current_session_token = Auth.generate_user_session_token(current_user)

    current_conn =
      conn
      |> Phoenix.ConnTest.init_test_session(%{})
      |> Plug.Conn.put_session(:user_token, current_session_token)

    {:ok, current_view, _html} = live(current_conn, "/users/confirm")

    rejected_html =
      current_view
      |> element("#confirmation_form")
      |> render_submit(%{
        "confirmation" => %{
          "code" => Enum.join(String.graphemes(owner_code), " "),
          "user_id" => to_string(owner.id)
        }
      })

    assert rejected_html =~ "Invalid confirmation code. Please try again."
    assert Repo.get!(User, owner.id).confirmed_at == owner_before
    assert Repo.get!(User, current_user.id).confirmed_at == current_before
    IO.puts("PASS confirmation probe: another account's code left both persisted users unchanged")

    owner_session_token = Auth.generate_user_session_token(owner)

    owner_conn =
      conn
      |> Phoenix.ConnTest.init_test_session(%{})
      |> Plug.Conn.put_session(:user_token, owner_session_token)

    {:ok, owner_view, _html} = live(owner_conn, "/users/confirm")

    changed_html =
      owner_view
      |> element("#confirmation_form")
      |> render_change(%{"confirmation" => %{"code" => owner_code}})

    assert changed_html =~ ~s(id="confirmation_form")
    assert is_nil(Repo.get!(User, owner.id).confirmed_at)
    assert Repo.get_by(UserToken, user_id: owner.id, context: "confirm_code")

    for malformed_code <- [
          "123\t456",
          "123\n456",
          "123 456",
          "١٢٣٤٥٦",
          "12a456",
          "12345",
          "1234567"
        ] do
      malformed_html =
        owner_view
        |> element("#confirmation_form")
        |> render_submit(%{"confirmation" => %{"code" => malformed_code}})

      assert malformed_html =~ "Invalid confirmation code. Please try again."
      assert malformed_html =~ ~s(role="alert")
      assert malformed_html =~ ~s(id="confirmation_form")
      assert is_nil(Repo.get!(User, owner.id).confirmed_at)
      assert Repo.get_by(UserToken, user_id: owner.id, context: "confirm_code")
    end

    accepted_html =
      owner_view
      |> element("#confirmation_form")
      |> render_submit(%{
        "confirmation" => %{"code" => Enum.join(String.graphemes(owner_code), " ")}
      })

    assert accepted_html =~ "Your email has been confirmed."
    assert accepted_html =~ ~s(role="status")
    refute accepted_html =~ "Invalid confirmation code. Please try again."
    assert Repo.get!(User, owner.id).confirmed_at
    assert Repo.get!(User, current_user.id).confirmed_at == current_before
    assert Repo.get_by(UserToken, user_id: owner.id, context: "confirm_code") == nil
    assert Repo.get_by(UserToken, user_id: owner.id, context: "confirm") == nil
    IO.puts("PASS confirmation probe: owner accepted the spaced code and consumed confirmation credentials")
  end
<% end %>

  test "generated duplicate registration hashes before the database rejects it" do
    existing = AccountsFixtures.user_fixture()
    attrs = %{"email" => existing.email, "password" => "hello world!!"}
    changeset = User.registration_changeset(%User{}, attrs)

    assert changeset.valid?
    assert is_binary(changeset.changes.hashed_password)
    assert {:error, :email_taken} = Auth.register_user(attrs)
  end

  defp csrf_token(conn) do
    html = html_response(conn, 200)
    [input] = Regex.run(~r/<input[^>]*name="_csrf_token"[^>]*>/s, html)
    [_, token] = Regex.run(~r/value="([^"]+)"/, input)
    token
  end

  defp issue_confirmation(user) do
    {:ok, :sent} =
      Auth.deliver_user_confirmation_instructions(user, fn token ->
        "http://localhost/users/confirm/#{token}"
      end)

    test_pid = self()

    assert_email_sent(fn email ->
      send(test_pid, {:confirmation_email, email})
      true
    end)

    assert_received {:confirmation_email, email}
    [_, signed_token] =
      Regex.run(~r{http://localhost/users/confirm/([A-Za-z0-9_-]+)}, email.text_body)

    email_text = Regex.replace(~r/<[^>]+>/, email.html_body, " ")
    [_, code] = Regex.run(~r/Your confirmation code:\s*([0-9](?:\s+[0-9]){5})/, email_text)

    {signed_token, String.replace(code, ~r/\s+/, " ")}
  end
end
