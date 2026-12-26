defmodule ExampleWeb.AdminShellTest do
  use ExampleWeb.ConnCase, async: false

  alias Example.AccountsFixtures
  alias Example.Accounts.Scope
  alias ExampleWeb.Components.AdminShell
  alias ExampleWeb.Layouts
  alias ExampleWeb.AuthErrorHandler

  import Phoenix.LiveViewTest

  describe "admin shell scope chrome" do
    test "renders Admin and Global for the global admin shell" do
      platform_admin =
        AccountsFixtures.user_fixture(%{
          email: "platform-admin+#{System.unique_integer([:positive])}@example.com"
        })

      conn = build_conn() |> log_in_user(platform_admin) |> get(~p"/admin")

      html = html_response(conn, 200)

      assert html =~ "Admin"
      assert html =~ ~s(aria-label="Sigra admin overview")
      assert html =~ "sg-brand-mark__lockup"
      assert html =~ ~s(src="/images/sigra-logo-primary.svg")
      assert html =~ ~s(src="/images/sigra-logo-primary-dark.svg")
      refute html =~ "sg-brand-mark__word"
      refute html =~ "sg-brand-mark__rail-accent"
      refute html =~ "sg-brand-mark__core"
      assert html =~ "role=\"radiogroup\""
      assert html =~ "aria-label=\"Theme\""
      assert html =~ "data-theme-value=\"light\""
      assert html =~ "data-theme-value=\"dark\""
      assert html =~ "data-theme-value=\"system\""
      assert html =~ "phx-hook=\"ThemeSwitch\""
      assert html =~ "data-sg-admin-js"
      assert html =~ "data-sg-admin-theme-preference"
      assert html =~ "data-sg-admin-time-preference"
      assert html =~ "data-sg-admin-time-js"

      time_switch = time_switch_markup(html)
      assert time_switch =~ ~s(role="radiogroup")
      assert time_switch =~ ~s(aria-label="Timestamps")
      assert time_switch =~ ~s(phx-hook="TimeSwitch")
      [utc_half, local_half] = String.split(time_switch, ~s(data-time-value="local"))
      assert utc_half =~ ~s(data-time-value="utc")
      assert utc_half =~ ~s(aria-checked="true")
      assert utc_half =~ ~s(tabindex="0")
      assert local_half =~ ~s(aria-checked="false")
      assert local_half =~ ~s(tabindex="-1")
      assert html =~ ~s(id="sg-timestamp-copy-hint")
      assert html =~ "Copies the timestamp in UTC"
      assert html =~ "sg-admin-loading-bar"
      assert html =~ "data-sg-admin-loading-bar"
      assert html =~ "aria-hidden=\"true\""
      assert html =~ "Global"
      assert html =~ "Users"
      assert html =~ "href=\"/admin/users\""
      assert html =~ "Audit"
      assert html =~ "href=\"/admin/audit\""
      assert html =~ "Branding"
      assert html =~ "href=\"/admin/auth-branding\""
      assert_live_nav_link(html, "/admin")
      assert_current_nav_link(html, "/admin")
      assert_live_nav_link(html, "/admin/users")
      assert_live_nav_link(html, "/admin/audit")
      assert_live_nav_link(html, "/admin/auth-branding")
      assert html =~ "What do you need to do?"
      assert html =~ "User snapshot"
      # Phase 209 (commit f5d8fb84) removed the duplicated total-users chip from
      # the Global Overview strip; the Users-List strip is the single owner now.
      refute html =~ ~s(id="overview-metric-total-users")
      refute html =~ ~s(<dd class="sg-metric__caption">total users</dd>)
      assert html =~ ~s(id="overview-metric-new-users")
      assert html =~ ~s(data-icon="sparkles")
      refute html =~ ~s(data-icon="calendar-plus")
      assert html =~ "new this week"
      assert html =~ ~s(id="overview-metric-active-users")
      assert html =~ "active this week"
      refute html =~ ~r/<dd class="sg-metric__subvalue">\d+ this month<\/dd>/
      assert html =~ "data-scope=\"global\""
      assert flat_admin_navigation?(html)
      assert bottom_nav_overview_first?(html)
      refute html =~ ~s(aria-label="Breadcrumb")
    end

    test "ships the book's path-only Sigra lockup assets with one title" do
      # The brand book sits at the repository root, four directories above this file.
      brand_logo_dir = Path.expand("../../../../brand/assets/logo", __DIR__)

      for {path, book_file} <- [
            {"priv/static/images/sigra-logo-primary.svg", "sigra-lockup-light.svg"},
            {"priv/static/images/sigra-logo-primary-dark.svg", "sigra-lockup-dark.svg"}
          ] do
        source = File.read!(path)
        book = File.read!(Path.join(brand_logo_dir, book_file))
        [view_box] = Regex.run(~r/viewBox="([^"]+)"/, book, capture: :all_but_first)

        assert source =~ ~s(viewBox="#{view_box}")
        assert source =~ "<path"
        refute source =~ "<text"
        refute source =~ "font-family"
        assert length(String.split(source, "<title>sigra</title>")) == 2
      end
    end

    test "uses the page title without a breadcrumb for top-level workspace pages" do
      platform_admin =
        AccountsFixtures.user_fixture(%{
          email: "platform-admin+users-crumb-#{System.unique_integer([:positive])}@example.com"
        })

      conn = build_conn() |> log_in_user(platform_admin) |> get(~p"/admin/users")

      html = html_response(conn, 200)

      refute html =~ ~s(aria-label="Breadcrumb")
      assert html =~ ~s(<h1 class="sg-page-title sg-visually-hidden">Users</h1>)
    end

    test "renders explicit multi-step breadcrumbs when a page supplies them" do
      html =
        render_component(&AdminShell.admin_shell/1,
          admin_scope: %{mode: :global, platform_admin?: true},
          current_scope: nil,
          page_title: "User",
          admin_breadcrumbs: [
            %{label: "Overview", href: "/admin"},
            %{
              label: "Users",
              href: "/admin/users?order_by=inserted_at&order_direction=desc"
            },
            %{label: "person@example.com"}
          ],
          inner_block: [%{inner_block: fn _, _ -> "Body" end}]
        )

      breadcrumb = breadcrumb_fragment(html)

      assert html_offset(html, "class=\"sg-admin-main") <
               html_offset(html, "aria-label=\"Breadcrumb\"")

      assert breadcrumb =~ ~s(href="/admin")
      assert breadcrumb =~ "Overview"
      assert breadcrumb =~ ~s(href="/admin/users?order_by=inserted_at&amp;order_direction=desc")
      assert breadcrumb =~ "Users"
      assert breadcrumb =~ ~s(aria-current="page")
      assert breadcrumb =~ "person@example.com"
      assert html_offset(breadcrumb, "Overview") < html_offset(breadcrumb, "Users")
      assert html_offset(breadcrumb, "Users") < html_offset(breadcrumb, "person@example.com")
      assert_current_nav_link(html, "/admin/users")
    end

    test "renders the Sigra mark and the organization name for an organization scope" do
      org_admin =
        AccountsFixtures.user_fixture(%{
          email: "platform-admin+org-shell-#{System.unique_integer([:positive])}@example.com"
        })

      organization =
        AccountsFixtures.create_organization(%{name: "Acme Ops", slug: "acme-ops-shell"})

      AccountsFixtures.create_membership(org_admin, organization, :admin)

      conn =
        build_conn()
        |> log_in_user(org_admin)
        |> get(~p"/admin/organizations/#{organization.slug}")

      html = html_response(conn, 200)

      assert html =~ ~s(aria-label="Sigra admin overview")
      assert html =~ "Acme Ops"
      assert html =~ "Organization overview"
      assert html =~ "Users"
      assert html =~ "href=\"/admin/organizations/#{organization.slug}/users\""
      assert html =~ "Audit"
      assert html =~ "href=\"/admin/organizations/#{organization.slug}/audit\""
      assert html =~ "Members, audit events, and invitations stay within this organization."
      assert html =~ "data-scope=\"organization\""
      assert html =~ "Org · Acme Ops"
      assert flat_admin_navigation?(html)
      refute html =~ ~s(aria-label="Breadcrumb")
      sidebar = admin_navigation_fragment(html)
      assert_live_nav_link(sidebar, "/admin/organizations/#{organization.slug}")
      assert_live_nav_link(sidebar, "/admin/organizations/#{organization.slug}/users")
      assert_live_nav_link(sidebar, "/admin/organizations/#{organization.slug}/audit")
      refute_live_nav_link(html, "/admin")
    end

    test "preserves a maximum-length organization name in shell labels" do
      org_admin =
        AccountsFixtures.user_fixture(%{
          email: "platform-admin+long-shell-#{System.unique_integer([:positive])}@example.com"
        })

      prefix = "Phase 264 #{System.unique_integer([:positive])} "
      name = prefix <> String.duplicate("🧪", 255 - String.length(prefix))
      assert String.length(name) == 255

      organization =
        AccountsFixtures.create_organization(%{name: name, slug: "phase264-long-shell"})

      AccountsFixtures.create_membership(org_admin, organization, :admin)

      html =
        build_conn()
        |> log_in_user(org_admin)
        |> get(~p"/admin/organizations/#{organization.slug}")
        |> html_response(200)

      assert html =~ name
      assert html =~ "Org · #{name}"
      assert html =~ "data-overview-label=\"#{name}\""
    end

    test "uses the Users title without a breadcrumb for organization workspace pages" do
      org_admin =
        AccountsFixtures.user_fixture(%{
          email: "org-admin+users-crumb-#{System.unique_integer([:positive])}@example.com"
        })

      organization =
        AccountsFixtures.create_organization(%{
          name: "Acme Ops",
          slug: "acme-ops-users-crumb"
        })

      AccountsFixtures.create_membership(org_admin, organization, :admin)

      conn =
        build_conn()
        |> log_in_user(org_admin)
        |> get(~p"/admin/organizations/#{organization.slug}/users")

      html = html_response(conn, 200)

      refute html =~ ~s(aria-label="Breadcrumb")
      assert html =~ ~s(<h1 class="sg-page-title sg-visually-hidden">Users</h1>)
    end

    test "renders explicit impersonation chrome with real admin, effective user, and app-wide stop path" do
      admin =
        AccountsFixtures.user_fixture(%{
          email: "platform-admin+#{System.unique_integer([:positive])}@example.com",
          display_name: "Real Admin"
        })

      target =
        AccountsFixtures.user_fixture(%{
          email: "impersonated+#{System.unique_integer([:positive])}@example.com",
          display_name: "Impersonated User"
        })

      html =
        render_component(&AdminShell.admin_shell/1,
          admin_scope: %{mode: :global, platform_admin?: true},
          current_scope: %Scope{user: target, impersonating_from: admin},
          inner_block: [%{inner_block: fn _, _ -> "Body" end}]
        )

      assert html =~ "Impersonating Impersonated User"
      assert html =~ "Signed in as Real Admin"
      assert html =~ "End impersonation"
      assert html =~ "action=\"/impersonation\""
      assert html =~ "method=\"post\""
      assert html =~ "name=\"_method\""
      assert html =~ "value=\"delete\""
      refute html =~ "Special session"
    end

    test "impersonation chrome remains visible while active and does not expose a dismiss-only control" do
      admin =
        AccountsFixtures.user_fixture(%{
          email: "platform-admin+#{System.unique_integer([:positive])}@example.com",
          display_name: "Real Admin"
        })

      target =
        AccountsFixtures.user_fixture(%{
          email: "impersonated+#{System.unique_integer([:positive])}@example.com",
          display_name: "Impersonated User"
        })

      html =
        render_component(&Layouts.app/1,
          flash: %{},
          current_scope: %Scope{user: target, impersonating_from: admin},
          user_organizations: [],
          inner_block: [%{inner_block: fn _, _ -> "Body" end}]
        )

      assert html =~ "Impersonating Impersonated User"
      assert html =~ "Signed in as Real Admin"
      assert html =~ "End impersonation"
      assert html =~ "action=\"/impersonation\""
      refute html =~ "Dismiss"
      refute html =~ "Hide banner"
    end

    test "hides both preference switches in a catalog preview and keeps them in the app shell" do
      preview =
        render_component(&AdminShell.admin_shell/1,
          admin_scope: %{mode: :global, platform_admin?: true},
          current_scope: nil,
          storybook_preview: true,
          inner_block: [%{inner_block: fn _, _ -> "Body" end}]
        )

      refute preview =~ ~s(id="admin-time-switch")
      refute preview =~ ~s(id="admin-theme-switch")
      refute preview =~ "sg-time-switch"
      refute preview =~ "sg-theme-switch"
      refute preview =~ ~s(phx-hook="TimeSwitch")
      refute preview =~ ~s(phx-hook="ThemeSwitch")

      in_app =
        render_component(&AdminShell.admin_shell/1,
          admin_scope: %{mode: :global, platform_admin?: true},
          current_scope: nil,
          inner_block: [%{inner_block: fn _, _ -> "Body" end}]
        )

      assert in_app =~ ~s(id="admin-time-switch")
      assert in_app =~ ~s(id="admin-theme-switch")
      assert in_app =~ "sg-time-switch"
      assert in_app =~ "sg-theme-switch"
    end
  end

  defp flat_admin_navigation?(html) do
    navigation = admin_navigation_fragment(html)
    overview = html_offset(navigation, "Overview")
    users = html_offset(navigation, "Users")
    audit = html_offset(navigation, "Audit")

    not String.contains?(navigation, "sg-nav-title") and is_integer(overview) and
      is_integer(users) and is_integer(audit) and overview < users and users < audit
  end

  defp bottom_nav_overview_first?(html) do
    case :binary.match(html, "aria-label=\"Admin bottom nav\"") do
      {start, _} ->
        len = min(2500, byte_size(html) - start)
        fragment = binary_part(html, start, len)

        case {:binary.match(fragment, "<span>Global</span>"),
              :binary.match(fragment, "<span>Users</span>")} do
          {{g0, _}, {u0, _}} when g0 < u0 -> true
          _ -> false
        end

      :nomatch ->
        false
    end
  end

  defp assert_live_nav_link(html, href) do
    fragment = anchor_fragment(html, href)

    assert fragment =~ ~s(data-phx-link="redirect")
    assert fragment =~ ~s(data-phx-link-state="push")
  end

  defp assert_current_nav_link(html, href) do
    fragment = html |> admin_navigation_fragment() |> anchor_fragment(href)

    assert fragment =~ ~s(aria-current="page")
    assert fragment =~ "active"
  end

  defp admin_navigation_fragment(html) do
    [_before, after_nav] = String.split(html, ~s(<nav aria-label="Admin navigation"), parts: 2)
    [fragment | _] = String.split(after_nav, "</nav>", parts: 2)
    fragment
  end

  defp time_switch_markup(html) do
    case :binary.match(html, ~s(id="admin-time-switch")) do
      {start, _} ->
        fragment = binary_part(html, start, min(1_200, byte_size(html) - start))

        case :binary.match(fragment, "</div>") do
          {stop, length} -> binary_part(fragment, 0, stop + length)
          :nomatch -> fragment
        end

      :nomatch ->
        ""
    end
  end

  defp refute_live_nav_link(html, href) do
    fragment = anchor_fragment(html, href)

    refute fragment =~ ~s(data-phx-link="redirect")
    refute fragment =~ ~s(data-phx-link-state="push")
  end

  defp anchor_fragment(html, href) do
    href_attr = ~s(href="#{href}")

    fragment =
      html
      |> String.split("<a", trim: true)
      |> Enum.map(&("<a" <> &1))
      |> Enum.find("", &String.contains?(&1, href_attr))

    assert fragment != "", "expected an anchor with #{href_attr}"

    case :binary.match(fragment, "</a>") do
      {stop, length} -> binary_part(fragment, 0, stop + length)
      :nomatch -> binary_part(fragment, 0, min(1_200, byte_size(fragment)))
    end
  end

  defp breadcrumb_fragment(html) do
    case :binary.match(html, ~s(aria-label="Breadcrumb")) do
      {start, _} ->
        fragment = binary_part(html, start, min(1_600, byte_size(html) - start))

        case :binary.match(fragment, "</nav>") do
          {stop, length} -> binary_part(fragment, 0, stop + length)
          :nomatch -> fragment
        end

      :nomatch ->
        ""
    end
  end

  defp html_offset(html, needle) do
    case :binary.match(html, needle) do
      {offset, _length} -> offset
      :nomatch -> nil
    end
  end

  describe "Phase 157 Overview redesign" do
    test "global overview disconnected mount (GET) renders data, not skeleton" do
      platform_admin =
        AccountsFixtures.user_fixture(%{
          email:
            "platform-admin+157-global-skel-#{System.unique_integer([:positive])}@example.com"
        })

      conn = build_conn() |> log_in_user(platform_admin) |> get(~p"/admin")
      html = html_response(conn, 200)

      refute html =~ "sg-skeleton"
      refute html =~ ~s(aria-busy="true")
      assert html =~ "sg-notice"
      assert html =~ "Find a user"
      assert html =~ "Investigate an event"
      assert html =~ "Review users"
      refute html =~ ~s(role="status")
      refute html =~ ~s(data-phx-id=)
      refute html =~ "sg-metric-link__value"
      refute html =~ "sg-card sg-posture-strip"
      refute html =~ "sg-posture-strip__risk"
      refute html =~ "What Sigra can do"
    end

    test "global overview connected mount (live/2) renders data, not skeleton" do
      AccountsFixtures.user_fixture(%{
        email: "needs-review+157-global-live-#{System.unique_integer([:positive])}@example.com"
      })
      |> AccountsFixtures.locked_user_fixture()

      platform_admin =
        AccountsFixtures.user_fixture(%{
          email:
            "platform-admin+157-global-live-#{System.unique_integer([:positive])}@example.com"
        })

      {:ok, _view, html} = build_conn() |> log_in_user(platform_admin) |> live(~p"/admin")

      refute html =~ "sg-skeleton"
      refute html =~ ~s(aria-busy="true")
      assert html =~ "sg-notice"
      assert html =~ "users need review"
      assert html =~ "sg-notice__action"
      assert html =~ "Review users"
      assert html =~ ~s(href="/admin/users?needs_review=true")
      refute html =~ ~s(role="status")
      refute html =~ "sg-metric-link__value"
      refute html =~ "sg-card sg-posture-strip"
      refute html =~ "sg-posture-strip__risk"
      refute html =~ "What Sigra can do"

      assert html_offset(html, "sg-notice") < html_offset(html, "sg-grid sg-grid--3")
    end

    test "org overview disconnected mount (GET) renders skeleton, not stat values" do
      org_admin =
        AccountsFixtures.user_fixture(%{
          email: "org-admin+157-org-skel-#{System.unique_integer([:positive])}@example.com"
        })

      organization =
        AccountsFixtures.create_organization(%{
          name: "Test Org 157",
          slug: "test-org-157-skel-#{System.unique_integer([:positive])}"
        })

      AccountsFixtures.create_membership(org_admin, organization, :admin)

      conn =
        build_conn()
        |> log_in_user(org_admin)
        |> get(~p"/admin/organizations/#{organization.slug}")

      html = html_response(conn, 200)

      assert html =~ "sg-skeleton"
      assert html =~ "Support members"
      assert html =~ "Investigate organization events"
      refute html =~ "sg-metric-link__value"
      refute html =~ "sg-card sg-posture-strip"
      refute html =~ "sg-posture-strip__risk"
      refute html =~ "Scoped attention"
    end

    test "org overview connected mount (live/2) renders data, not skeleton" do
      org_admin =
        AccountsFixtures.user_fixture(%{
          email: "org-admin+157-org-live-#{System.unique_integer([:positive])}@example.com"
        })

      locked_member =
        AccountsFixtures.user_fixture(%{
          email: "needs-review+157-org-live-#{System.unique_integer([:positive])}@example.com"
        })
        |> AccountsFixtures.locked_user_fixture()

      organization =
        AccountsFixtures.create_organization(%{
          name: "Test Org 157",
          slug: "test-org-157-live-#{System.unique_integer([:positive])}"
        })

      AccountsFixtures.create_membership(org_admin, organization, :admin)
      AccountsFixtures.create_membership(locked_member, organization, :member)

      {:ok, _view, html} =
        build_conn()
        |> log_in_user(org_admin)
        |> live(~p"/admin/organizations/#{organization.slug}")

      refute html =~ "sg-skeleton"
      refute html =~ ~s(aria-busy="true")
      assert html =~ "sg-notice"
      assert html =~ "member needs review"
      assert html =~ "sg-notice__action"
      assert html =~ "Review members"
      assert html =~ ~s(href="/admin/organizations/#{organization.slug}/users?needs_review=true")
      assert html =~ ~s(role="status")
      refute html =~ "sg-metric-link__value"
      refute html =~ "sg-card sg-posture-strip"
      refute html =~ "sg-posture-strip__risk"
      refute html =~ "Scoped attention"

      assert html_offset(html, "sg-notice") < html_offset(html, "sg-grid sg-grid--2")

      assert html_offset(html, "sg-grid sg-grid--2") <
               html_offset(html, "Members</h2>")

      assert html =~ "Members"
      assert html =~ "Pending invitations"
    end
  end

  describe "denied states are not blank pages" do
    test "access denied renders explicit copy for insufficient scope" do
      conn =
        build_conn()
        |> AuthErrorHandler.auth_error(:insufficient_scope, [])

      assert conn.status == 403
      assert conn.resp_body =~ "Access denied"
      refute String.trim(conn.resp_body) == ""
    end

    test "organization not found renders explicit copy instead of a blank page" do
      conn =
        build_conn()
        |> AuthErrorHandler.auth_error(:not_found, [])

      assert conn.status == 404
      assert conn.resp_body =~ "organization admin scope"
      refute String.trim(conn.resp_body) == ""
    end
  end
end
