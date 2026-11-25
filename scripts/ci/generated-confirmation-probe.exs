defmodule <%= app_module %>.GeneratedConfirmationProbeTest do
  use <%= app_module %>Web.ConnCase, async: false

  import Phoenix.LiveViewTest
  import Swoosh.TestAssertions

  alias <%= app_module %>.Accounts.{User, UserSession, UserToken}
  alias <%= app_module %>.Accounts, as: Auth
  alias <%= app_module %>.AccountsFixtures
  alias <%= app_module %>.Repo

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

  test "generated controller confirms links from anonymous and signed-in sessions", %{conn: conn} do
    anonymous_conn = controller_conn(conn)

    for session_state <- [:anonymous, :signed_in] do
      owner = AccountsFixtures.user_fixture()

      {signed_token, _code, link_token, code_token} =
        Sigra.Auth.generate_confirmation_token(Repo, owner,
          secret_key_base: <%= app_module %>Web.Endpoint.config(:secret_key_base),
          user_token_schema: UserToken
        )

      Repo.insert!(link_token)
      Repo.insert!(code_token)

      visitor_conn =
        case session_state do
          :anonymous ->
            anonymous_conn

          :signed_in ->
            visitor =
              AccountsFixtures.user_fixture()
              |> Ecto.Changeset.change(
                confirmed_at: DateTime.utc_now() |> DateTime.truncate(:second)
              )
              |> Repo.update!()

            conn
            |> log_in_user(visitor)
            |> Phoenix.Controller.fetch_flash()
        end

      assert is_nil(Repo.get!(User, owner.id).confirmed_at)

      response =
        <%= app_module %>Web.ConfirmationController.confirm(visitor_conn, %{
          "token" => signed_token
        })

      assert Phoenix.ConnTest.redirected_to(response) == "/"
      assert Repo.get!(User, owner.id).confirmed_at
      IO.puts("PASS confirmation probe: generated controller confirmed link for #{session_state}")
    end
  end

  test "generated controller code and resend actions safely reject anonymous visitors", %{
    conn: conn
  } do
    user = AccountsFixtures.user_fixture()

    {_signed_token, code, link_token, code_token} =
      Sigra.Auth.generate_confirmation_token(Repo, user,
        secret_key_base: <%= app_module %>Web.Endpoint.config(:secret_key_base),
        user_token_schema: UserToken
      )

    Repo.insert!(link_token)
    Repo.insert!(code_token)

    anonymous_conn =
      conn
      |> controller_conn()
      |> Plug.Conn.assign(:current_scope, nil)

    code_response =
      <%= app_module %>Web.ConfirmationController.create(anonymous_conn, %{"code" => code})

    assert Phoenix.ConnTest.redirected_to(code_response) == "/users/log_in"
    assert is_nil(Repo.get!(User, user.id).confirmed_at)

    resend_response =
      <%= app_module %>Web.ConfirmationController.resend(anonymous_conn, %{})

    assert Phoenix.ConnTest.redirected_to(resend_response) == "/users/log_in"
    assert is_nil(Repo.get!(User, user.id).confirmed_at)

    signed_user = AccountsFixtures.user_fixture()

    {_signed_token, signed_code, signed_link_token, signed_code_token} =
      Sigra.Auth.generate_confirmation_token(Repo, signed_user,
        secret_key_base: <%= app_module %>Web.Endpoint.config(:secret_key_base),
        user_token_schema: UserToken
      )

    Repo.insert!(signed_link_token)
    Repo.insert!(signed_code_token)

    signed_conn =
      conn
      |> controller_conn()
      |> Plug.Conn.assign(:current_scope, %{user: signed_user})
    signed_response =
      <%= app_module %>Web.ConfirmationController.create(signed_conn, %{
        "code" => signed_code
      })

    assert Phoenix.ConnTest.redirected_to(signed_response) == "/"
    assert Repo.get!(User, signed_user.id).confirmed_at
  end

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

  test "generated duplicate registration hashes before the database rejects it" do
    existing = AccountsFixtures.user_fixture()
    attrs = %{"email" => existing.email, "password" => "hello world!!"}
    changeset = User.registration_changeset(%User{}, attrs)

    assert changeset.valid?
    assert is_binary(changeset.changes.hashed_password)
    assert {:error, :email_taken} = Auth.register_user(attrs)
  end

  defp controller_conn(conn) do
    conn
    |> Phoenix.ConnTest.init_test_session(%{})
    |> Phoenix.Controller.fetch_flash()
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
