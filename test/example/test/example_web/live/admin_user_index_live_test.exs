defmodule ExampleWeb.AdminUserIndexLiveTest do
  use ExampleWeb.ConnCase, async: false

  import Example.AccountsFixtures

  alias Example.Accounts.User
  alias Example.Repo

  describe "Phase 28 admin user index contracts" do
    test "search and pagination preserve URL state when operators open a user and return", %{
      conn: conn
    } do
      platform_admin = platform_admin_fixture()

      target =
        user_fixture(%{
          email: "alice-index@example.com"
        })
        |> update_user(%{display_name: "Alice Index"})

      _other =
        user_fixture(%{
          email: "zebra-index@example.com"
        })
        |> update_user(%{display_name: "Zebra Index"})

      conn =
        conn
        |> log_in_user(platform_admin)
        |> get(
          "/admin/users?q=alice-index&page=1&page_size=1&order_by=inserted_at&order_direction=asc"
        )

      html = html_response(conn, 200)

      assert html =~ "Alice Index"
      assert html =~ "Open user"

      encoded =
        URI.encode_www_form(
          "/admin/users?order_by=inserted_at&order_direction=asc&page=1&page_size=1&q=alice-index"
        )

      assert html =~ "/admin/users/#{target.id}?return_to=#{encoded}"
    end

    test "desktop rows and mobile cards share the same user query contract", %{conn: conn} do
      platform_admin = platform_admin_fixture()

      matched =
        user_fixture(%{
          email: "shared-surface@example.com"
        })
        |> update_user(%{display_name: "Shared Surface"})

      _other =
        user_fixture(%{
          email: "other-surface@example.com"
        })
        |> update_user(%{display_name: "Other Surface"})

      conn = conn |> log_in_user(platform_admin) |> get("/admin/users?q=shared-surface")
      html = html_response(conn, 200)

      assert html =~ ~s(data-testid="admin-users-desktop-results")
      assert html =~ ~s(data-testid="admin-users-mobile-results")
      assert html =~ "Shared Surface"
      assert html =~ matched.email
      assert html =~ matched.id
      refute html =~ "Other Surface"
    end

    test "Open user remains the primary row action on the list surface", %{conn: conn} do
      platform_admin = platform_admin_fixture()
      user = user_fixture(%{email: "open-user@example.com", display_name: "Open User"})

      conn = conn |> log_in_user(platform_admin) |> get("/admin/users?q=open-user")
      html = html_response(conn, 200)

      assert html =~ "Open user"
      assert html =~ "/admin/users/#{user.id}?return_to="
    end

    test "single-page result sets omit redundant count copy and disabled pagination", %{
      conn: conn
    } do
      platform_admin = platform_admin_fixture()
      user_fixture(%{email: "single-page-result@example.com", display_name: "Single Result"})
      user_fixture(%{email: "other-single-page@example.com", display_name: "Other Result"})

      conn = conn |> log_in_user(platform_admin) |> get("/admin/users?q=single-page-result")
      html = html_response(conn, 200)

      assert html =~ "Single Result"
      refute html =~ "Showing all 1 user"
      refute html =~ "Showing 1–1 of 1 users"
      refute html =~ ~s(aria-label="Previous page")
      refute html =~ ~s(aria-label="Next page")
      refute html =~ "Page 1 of 1"
    end

    test "compact user health summary omits percentage detail", %{conn: conn} do
      platform_admin = platform_admin_fixture()
      conn = conn |> log_in_user(platform_admin) |> get("/admin/users")
      html = html_response(conn, 200)

      assert html =~ ~s(class="sg-metric-grid sg-metric-grid--compact")
      refute html =~ "of total users"
    end

    test "multi-page result sets keep previous and next navigation", %{conn: conn} do
      platform_admin = platform_admin_fixture()
      user_fixture(%{email: "paged-result-a@example.com", display_name: "Paged Result A"})
      user_fixture(%{email: "paged-result-b@example.com", display_name: "Paged Result B"})

      conn = conn |> log_in_user(platform_admin) |> get("/admin/users?q=paged-result&page_size=1")
      html = html_response(conn, 200)

      assert html =~ ~s(aria-label="Previous page")
      assert html =~ ~s(aria-label="Next page")
      assert html =~ "Page 1 of 2"
      refute html =~ "Showing all 2 users"
    end

    test "status marks reflect the persisted user state in desktop and mobile results", %{
      conn: conn
    } do
      platform_admin = platform_admin_fixture()

      _active =
        user_fixture(%{email: "status-mark-active@example.com"})
        |> update_user(%{confirmed_at: DateTime.utc_now() |> DateTime.truncate(:second)})

      _unconfirmed = user_fixture(%{email: "status-mark-unconfirmed@example.com"})

      _locked =
        user_fixture(%{email: "status-mark-locked@example.com"})
        |> locked_user_fixture()

      _deleting_and_locked =
        scheduled_deletion_fixture(%{email: "status-mark-deleting@example.com"})
        |> locked_user_fixture()

      conn = conn |> log_in_user(platform_admin) |> get("/admin/users?q=status-mark")
      html = html_response(conn, 200)
      desktop_marker = ~s(data-testid="admin-users-desktop-results")
      mobile_marker = ~s(data-testid="admin-users-mobile-results")
      [_, desktop_after_marker] = String.split(html, desktop_marker, parts: 2)
      [desktop_section, _] = String.split(desktop_after_marker, mobile_marker, parts: 2)
      [_, mobile_section] = String.split(html, mobile_marker, parts: 2)

      expected_marks =
        [
          {"active", "Active"},
          {"deleting", "Deletion scheduled"},
          {"locked", "Locked"},
          {"unconfirmed", "Unconfirmed"}
        ]
        |> Enum.sort()

      for section <- [desktop_section, mobile_section] do
        assert status_marks(section) == expected_marks
      end

      refute html =~ "Suspended"
    end

    test "status pills only show confirmed account warnings in desktop and mobile rows", %{
      conn: conn
    } do
      platform_admin = platform_admin_fixture()
      confirmed_at = DateTime.utc_now() |> DateTime.truncate(:second)

      secured_active =
        user_fixture(%{email: "status-pill-secured@example.com"})
        |> update_user(%{confirmed_at: confirmed_at})

      passkey_fixture(secured_active)

      _confirmed_unsecured =
        user_fixture(%{email: "status-pill-unsecured@example.com"})
        |> update_user(%{confirmed_at: confirmed_at})

      _unconfirmed_locked =
        user_fixture(%{email: "status-pill-locked@example.com"})
        |> locked_user_fixture()

      scheduled_deletion =
        scheduled_deletion_fixture(%{email: "status-pill-deleting@example.com"})
        |> update_user(%{confirmed_at: confirmed_at})

      passkey_fixture(scheduled_deletion)

      conn = conn |> log_in_user(platform_admin) |> get("/admin/users?q=status-pill")
      html = html_response(conn, 200)
      desktop_marker = ~s(data-testid="admin-users-desktop-results")
      mobile_marker = ~s(data-testid="admin-users-mobile-results")
      [_, desktop_after_marker] = String.split(html, desktop_marker, parts: 2)
      [desktop_section, _] = String.split(desktop_after_marker, mobile_marker, parts: 2)
      [_, mobile_section] = String.split(html, mobile_marker, parts: 2)

      expected_pills = [
        {"status-pill-secured@example.com", []},
        {"status-pill-unsecured@example.com", ["No MFA"]},
        {"status-pill-locked@example.com", ["Unconfirmed", "No MFA", "Locked"]},
        {"status-pill-deleting@example.com", ["Deletion scheduled"]}
      ]

      for {tag, section} <- [{"tr", desktop_section}, {"article", mobile_section}],
          {email, expected} <- expected_pills do
        actual = status_pills_for_row(section, tag, email)

        assert actual == expected,
               "#{tag} for #{email} should show only #{inspect(expected)}, rendered #{inspect(actual)}"
      end
    end

    test "activity and registration dates stay on one line without changing their text", %{
      conn: conn
    } do
      platform_admin = platform_admin_fixture()
      user = user_fixture(%{email: "nowrap-dates@example.com"})
      registered = Calendar.strftime(user.inserted_at, "%Y-%m-%d")

      conn = conn |> log_in_user(platform_admin) |> get("/admin/users?q=nowrap-dates")
      html = html_response(conn, 200)

      assert html =~ "<span class=\"sg-nowrap\">#{registered}</span>"

      text =
        html
        |> LazyHTML.from_fragment()
        |> LazyHTML.text()
        |> String.replace(~r/\s+/, " ")

      assert text =~ "Registered: #{registered}"
      assert text =~ "Last activity: None recorded"
    end
  end

  defp platform_admin_fixture do
    user_fixture(%{
      email: "platform-admin+#{System.unique_integer([:positive])}@example.com",
      display_name: "Platform Admin"
    })
  end

  defp update_user(%User{} = user, attrs) do
    user
    |> Ecto.Changeset.change(attrs)
    |> Repo.update!()
  end

  defp status_pills_for_row(section, tag, email) do
    [row] =
      section
      |> LazyHTML.from_fragment()
      |> LazyHTML.query(tag)
      |> Enum.to_list()
      |> Enum.filter(fn row -> String.contains?(LazyHTML.text(row), email) end)

    row
    |> LazyHTML.query(".sg-status-pill")
    |> Enum.map(fn pill -> LazyHTML.text(pill) |> String.trim() end)
  end

  defp status_marks(section) do
    section
    |> LazyHTML.from_fragment()
    |> LazyHTML.query(".sg-status-mark")
    |> Enum.map(fn mark ->
      status = mark |> LazyHTML.attribute("data-status") |> List.first()
      label = mark |> LazyHTML.text() |> String.replace(~r/\s+/, " ") |> String.trim()
      {status, label}
    end)
    |> Enum.sort()
  end
end
