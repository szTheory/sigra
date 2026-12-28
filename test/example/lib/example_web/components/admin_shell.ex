defmodule ExampleWeb.Components.AdminShell do
  @moduledoc """
  Host-owned admin shell seam.
  """

  use ExampleWeb, :html

  attr :admin_scope_directory, :any, default: nil
  attr :admin_scope, :map, required: true
  attr :current_scope, :map, default: nil
  attr :page_title, :string, default: nil
  attr :admin_breadcrumbs, :list, default: nil
  attr :storybook_preview, :boolean, default: false
  slot :special_session
  slot :inner_block, required: true

  def admin_shell(assigns) do
    breadcrumb_items =
      breadcrumb_items(assigns.admin_scope, assigns.page_title, assigns.admin_breadcrumbs)

    admin_nav_title = navigation_title(assigns.page_title, breadcrumb_items)

    assigns =
      assigns
      |> assign(:breadcrumb_items, breadcrumb_items)
      |> assign(:show_admin_breadcrumb?, show_admin_breadcrumb?(breadcrumb_items))
      |> assign(:admin_nav_title, admin_nav_title)

    ~H"""
    <script :if={!@storybook_preview}>
      (function () {
        try {
          var value = window.localStorage && window.localStorage.getItem("sigra.admin.theme");
          var preference = value === "light" || value === "dark" ? value : "system";
          document.documentElement.setAttribute("data-sg-admin-js", "true");
          document.documentElement.setAttribute("data-sg-admin-theme-preference", preference);
          if (preference === "system") {
            document.documentElement.removeAttribute("data-sg-admin-theme");
          } else {
            document.documentElement.setAttribute("data-sg-admin-theme", preference);
          }
          var storedTime = window.localStorage && window.localStorage.getItem("sigra.admin.timestamps");
          document.documentElement.setAttribute(
            "data-sg-admin-time-preference",
            storedTime === "local" ? "local" : "utc"
          );
          // Failsafe deadline: the Local-mode suppression rule is bounded by
          // this attribute, so a hooks bundle that never executes cannot leave
          // timestamps hidden. data-sg-admin-js is never removed — it also
          // gates the theme switch.
          document.documentElement.setAttribute("data-sg-admin-time-js", "true");
          window.setTimeout(function () {
            document.documentElement.removeAttribute("data-sg-admin-time-js");
          }, 1500);
        } catch (err) {
          document.documentElement.setAttribute("data-sg-admin-js", "true");
          document.documentElement.setAttribute("data-sg-admin-theme-preference", "system");
          document.documentElement.removeAttribute("data-sg-admin-theme");
          document.documentElement.setAttribute("data-sg-admin-time-preference", "utc");
        }
      })();
    </script>
    <section class="sg-admin-shell" data-scope={scope_mode(@admin_scope)}>
      <span id="sg-timestamp-copy-hint" class="sr-only">Copies the timestamp in UTC</span>
      <.admin_topbar
        admin_scope={@admin_scope}
        admin_scope_directory={@admin_scope_directory}
        current_scope={@current_scope}
        storybook_preview={@storybook_preview}
      />

      <div class="sg-container sg-admin-content">
        <div class="sg-admin-body">
          <aside class="sg-admin-sidebar">
            <.admin_navigation admin_scope={@admin_scope} page_title={@admin_nav_title} />
          </aside>

          <main class="sg-admin-main sg-stack sg-stack--5">
            <nav :if={@show_admin_breadcrumb?} class="sg-admin-crumbs" aria-label="Breadcrumb">
              <ol class="sg-breadcrumb">
                <li :for={{item, index} <- Enum.with_index(@breadcrumb_items)}>
                  <span class="sg-breadcrumb__segment">
                    <.admin_link
                      :if={breadcrumb_link?(item, index, @breadcrumb_items)}
                      class="sg-breadcrumb__item"
                      href={item.href}
                      live={same_admin_session?(@admin_scope, item.href)}
                    >
                      {item.label}
                    </.admin_link>
                    <span
                      :if={!breadcrumb_link?(item, index, @breadcrumb_items)}
                      class="sg-breadcrumb__item"
                      aria-current={if breadcrumb_current?(index, @breadcrumb_items), do: "page"}
                    >
                      {item.label}
                    </span>
                    <span
                      :if={!breadcrumb_current?(index, @breadcrumb_items)}
                      class="sg-breadcrumb__sep"
                      aria-hidden="true"
                    >
                      /
                    </span>
                  </span>
                </li>
              </ol>
            </nav>

            {render_slot(@inner_block)}
          </main>
        </div>
      </div>

      <nav aria-label="Admin bottom nav" class="sg-bottom-nav sg-show-mobile">
        <.admin_link
          href={overview_link(@admin_scope)}
          live={same_admin_session?(@admin_scope, overview_link(@admin_scope))}
          class={["sg-bottom-nav__item", bottom_nav_class(overview_active?(@admin_nav_title))]}
          aria-current={if overview_active?(@admin_nav_title), do: "page"}
        >
          <span>{scope_label(@admin_scope)}</span>
        </.admin_link>
        <.admin_link
          href={users_link(@admin_scope)}
          live={same_admin_session?(@admin_scope, users_link(@admin_scope))}
          class={["sg-bottom-nav__item", bottom_nav_class(users_active?(@admin_nav_title))]}
          aria-current={if users_active?(@admin_nav_title), do: "page"}
        >
          <span>Users</span>
        </.admin_link>
        <.admin_link
          href={audit_link(@admin_scope)}
          live={same_admin_session?(@admin_scope, audit_link(@admin_scope))}
          class={["sg-bottom-nav__item", bottom_nav_class(audit_active?(@admin_nav_title))]}
          aria-current={if audit_active?(@admin_nav_title), do: "page"}
        >
          <span>Audit</span>
        </.admin_link>
        <.admin_link
          :if={show_global_link?(@admin_scope)}
          href={branding_link(@admin_scope)}
          live={same_admin_session?(@admin_scope, branding_link(@admin_scope))}
          class={["sg-bottom-nav__item", bottom_nav_class(branding_active?(@admin_nav_title))]}
          aria-current={if branding_active?(@admin_nav_title), do: "page"}
        >
          <span>Brand</span>
        </.admin_link>
      </nav>
    </section>
    """
  end

  attr :admin_scope_directory, :any, default: nil
  attr :admin_scope, :map, required: true
  attr :current_scope, :map, required: true
  attr :storybook_preview, :boolean, default: false

  def admin_topbar(assigns) do
    ~H"""
    <header class="sg-admin-topbar">
      <div class="sg-admin-topbar-inner sg-container sg-cluster sg-cluster--between sg-cluster--3">
        <div class="sg-admin-topbar__identity sg-cluster">
          <.admin_link
            href={overview_link(@admin_scope)}
            live={same_admin_session?(@admin_scope, overview_link(@admin_scope))}
            class="sg-brand-mark"
            aria-label="Sigra admin overview"
          >
            <span class="sg-brand-mark__lockup" aria-hidden="true">
              <img
                class="sg-brand-mark__image sg-brand-mark__image--light"
                src={~p"/images/sigra-logo-primary.svg"}
                alt=""
                width="96"
                height="39"
                decoding="async"
              />
              <img
                class="sg-brand-mark__image sg-brand-mark__image--dark"
                src={~p"/images/sigra-logo-primary-dark.svg"}
                alt=""
                width="96"
                height="39"
                decoding="async"
              />
            </span>
          </.admin_link>
          <.live_component
            module={Sigra.Admin.ScopeSwitcher}
            id="admin-scope-switcher"
            admin_scope={@admin_scope}
            directory={@admin_scope_directory}
          />
        </div>

        <div class="sg-cluster sg-cluster--2">
          <div
            :if={!@storybook_preview}
            id="admin-time-switch"
            class="sg-time-switch"
            phx-hook="TimeSwitch"
            role="radiogroup"
            aria-label="Timestamps"
          >
            <button
              type="button"
              class="sg-time-switch__button"
              role="radio"
              data-time-value="utc"
              aria-checked="true"
              tabindex="0"
            >
              UTC
            </button>
            <button
              type="button"
              class="sg-time-switch__button"
              role="radio"
              data-time-value="local"
              aria-checked="false"
              tabindex="-1"
            >
              Local
            </button>
          </div>

          <div
            :if={!@storybook_preview}
            id="admin-theme-switch"
            class="sg-theme-switch"
            phx-hook="ThemeSwitch"
            role="radiogroup"
            aria-label="Theme"
          >
            <button
              type="button"
              class="sg-theme-switch__button"
              role="radio"
              data-theme-value="light"
              aria-checked="false"
              tabindex="-1"
            >
              Light
            </button>
            <button
              type="button"
              class="sg-theme-switch__button"
              role="radio"
              data-theme-value="dark"
              aria-checked="false"
              tabindex="-1"
            >
              Dark
            </button>
            <button
              type="button"
              class="sg-theme-switch__button"
              role="radio"
              data-theme-value="system"
              aria-checked="true"
              tabindex="0"
            >
              System
            </button>
          </div>

          <button
            id="admin-cmdk"
            type="button"
            phx-hook="CmdK"
            class="sg-cmdk__trigger"
            aria-label="Open command palette"
            data-users-href={users_link(@admin_scope)}
            data-audit-href={audit_link(@admin_scope)}
            data-overview-href={overview_link(@admin_scope)}
            data-overview-label={scope_label(@admin_scope)}
          >
            <span>Jump to…</span>
            <span class="sg-cmdk__trigger-kbd" aria-hidden="true">⌘K</span>
          </button>

          <.admin_link
            :if={show_global_link?(@admin_scope) and not global_active?(@admin_scope)}
            href={~p"/admin"}
            live={same_admin_session?(@admin_scope, ~p"/admin")}
            class="sg-btn sg-btn--ghost sg-btn--sm"
          >
            Exit to global
          </.admin_link>
        </div>
      </div>

      <.impersonation_banner :if={impersonating?(@current_scope)} current_scope={@current_scope} />
      <span
        class="sg-admin-loading-bar"
        data-sg-admin-loading-bar
        aria-hidden="true"
      />
    </header>
    """
  end

  attr :admin_scope, :map, required: true
  attr :page_title, :string, default: nil

  def admin_navigation(assigns) do
    ~H"""
    <nav aria-label="Admin navigation" class="sg-admin-nav">
      <ul class="sg-admin-nav__links">
        <li :if={show_global_link?(@admin_scope)}>
          <.admin_link
            class={nav_item_class(overview_active?(@page_title) and global_active?(@admin_scope))}
            href={~p"/admin"}
            live={same_admin_session?(@admin_scope, ~p"/admin")}
            aria-current={if overview_active?(@page_title) and global_active?(@admin_scope), do: "page"}
          >
            Overview
          </.admin_link>
        </li>
        <li :if={organization_link(@admin_scope)}>
          <.admin_link
            class={nav_item_class(overview_active?(@page_title) and organization_active?(@admin_scope))}
            href={organization_link(@admin_scope)}
            live={same_admin_session?(@admin_scope, organization_link(@admin_scope))}
            aria-current={if overview_active?(@page_title) and organization_active?(@admin_scope), do: "page"}
          >
            Overview
          </.admin_link>
        </li>
        <li>
          <.admin_link
            class={nav_item_class(users_active?(@page_title))}
            href={users_link(@admin_scope)}
            live={same_admin_session?(@admin_scope, users_link(@admin_scope))}
            aria-current={if users_active?(@page_title), do: "page"}
          >
            Users
          </.admin_link>
        </li>
        <li>
          <.admin_link
            class={nav_item_class(audit_active?(@page_title))}
            href={audit_link(@admin_scope)}
            live={same_admin_session?(@admin_scope, audit_link(@admin_scope))}
            aria-current={if audit_active?(@page_title), do: "page"}
          >
            Audit
          </.admin_link>
        </li>
        <li :if={show_global_link?(@admin_scope)}>
          <.admin_link
            class={nav_item_class(branding_active?(@page_title))}
            href={branding_link(@admin_scope)}
            live={same_admin_session?(@admin_scope, branding_link(@admin_scope))}
            aria-current={if branding_active?(@page_title), do: "page"}
          >
            Branding
          </.admin_link>
        </li>
      </ul>
    </nav>
    """
  end

  attr :href, :string, required: true
  attr :class, :any, default: nil
  attr :live, :boolean, default: false
  attr :rest, :global
  slot :inner_block, required: true

  defp admin_link(assigns) do
    ~H"""
    <.link :if={@live} navigate={@href} class={@class} {@rest}>
      {render_slot(@inner_block)}
    </.link>
    <a :if={!@live} href={@href} class={@class} {@rest}>
      {render_slot(@inner_block)}
    </a>
    """
  end

  attr :current_scope, :map, required: true

  def impersonation_banner(assigns) do
    ~H"""
    <section class="sg-impersonation">
      <div class="sg-impersonation__inner sg-container sg-cluster sg-cluster--between sg-cluster--3">
        <div class="sg-stack sg-stack--2">
          <p class="sg-impersonation__primary">Impersonating {user_label(@current_scope.user)}</p>
          <p>Signed in as {user_label(@current_scope.impersonating_from)}</p>
        </div>

        <form method="post" action={~p"/impersonation"}>
          <input type="hidden" name="_method" value="delete" />
          <input type="hidden" name="_csrf_token" value={Phoenix.Controller.get_csrf_token()} />
          <button type="submit" class="sg-btn sg-btn--danger sg-btn--sm">End impersonation</button>
        </form>
      </div>
    </section>
    """
  end

  defp scope_label(%{mode: :global}), do: "Global"
  defp scope_label(%{mode: :organization, organization: %{name: name}}), do: name
  defp scope_label(%{mode: :organization, organization_slug: slug}) when is_binary(slug), do: slug
  defp scope_label(_), do: "Unknown scope"

  defp scope_mode(%{mode: :organization}), do: "organization"
  defp scope_mode(_), do: "global"

  defp breadcrumb_items(admin_scope, page_title, admin_breadcrumbs)
       when is_list(admin_breadcrumbs) do
    admin_breadcrumbs
    |> Enum.map(&normalize_breadcrumb/1)
    |> Enum.reject(&is_nil/1)
    |> case do
      [] -> fallback_breadcrumb_items(admin_scope, page_title)
      items -> items
    end
  end

  defp breadcrumb_items(admin_scope, page_title, _admin_breadcrumbs) do
    fallback_breadcrumb_items(admin_scope, page_title)
  end

  defp show_admin_breadcrumb?([%{label: "Overview"}, _]), do: false
  defp show_admin_breadcrumb?([_, _ | _]), do: true
  defp show_admin_breadcrumb?(_), do: false

  defp fallback_breadcrumb_items(admin_scope, page_title) do
    if overview_active?(page_title) do
      [%{label: breadcrumb_label(page_title), href: nil}]
    else
      [
        %{label: "Overview", href: overview_link(admin_scope)},
        %{label: page_title || "Page", href: nil}
      ]
    end
  end

  defp normalize_breadcrumb(%{} = breadcrumb) do
    label = Map.get(breadcrumb, :label) || Map.get(breadcrumb, "label")
    href = Map.get(breadcrumb, :href) || Map.get(breadcrumb, "href")

    cond do
      not is_binary(label) or label == "" -> nil
      is_binary(href) and href != "" -> %{label: label, href: href}
      true -> %{label: label, href: nil}
    end
  end

  defp normalize_breadcrumb(_breadcrumb), do: nil

  defp breadcrumb_link?(%{href: href}, index, items) when is_binary(href) do
    not breadcrumb_current?(index, items)
  end

  defp breadcrumb_link?(_item, _index, _items), do: false

  defp breadcrumb_current?(index, items), do: index == length(items) - 1

  defp navigation_title(page_title, breadcrumb_items) do
    case List.last(breadcrumb_items) do
      %{label: "Audit"} -> "Audit"
      _ -> if Enum.any?(breadcrumb_items, &(&1.label == "Users")), do: "Users", else: page_title
    end
  end

  defp breadcrumb_label(title) when is_binary(title) do
    if overview_active?(title), do: "Overview", else: title
  end

  defp breadcrumb_label(_), do: "Overview"

  defp same_admin_session?(%{mode: :global}, href) when is_binary(href) do
    (href == "/admin" or String.starts_with?(href, "/admin/")) and
      not String.starts_with?(href, "/admin/organizations/")
  end

  defp same_admin_session?(%{mode: :organization, organization_slug: slug}, href)
       when is_binary(slug) and is_binary(href) do
    prefix = "/admin/organizations/#{slug}"
    href == prefix or String.starts_with?(href, prefix <> "/")
  end

  defp same_admin_session?(_admin_scope, _href), do: false

  defp impersonating?(%{impersonating_from: %_{}}), do: true
  defp impersonating?(_), do: false

  defp user_label(%{display_name: name}) when is_binary(name) and name != "", do: name
  defp user_label(%{email: email}) when is_binary(email), do: email
  defp user_label(%{id: id}) when is_binary(id), do: id
  defp user_label(_user), do: "Unknown user"

  defp show_global_link?(%{mode: :global}), do: true
  defp show_global_link?(%{platform_admin?: true}), do: true
  defp show_global_link?(_), do: false

  defp overview_link(%{mode: :organization, organization_slug: slug}) when is_binary(slug) do
    ~p"/admin/organizations/#{slug}"
  end

  defp overview_link(_), do: ~p"/admin"

  defp organization_link(%{mode: :organization, organization_slug: slug}) when is_binary(slug) do
    ~p"/admin/organizations/#{slug}"
  end

  defp organization_link(_), do: nil

  defp users_link(%{mode: :organization, organization_slug: slug}) when is_binary(slug),
    do: ~p"/admin/organizations/#{slug}/users"

  defp users_link(_admin_scope), do: ~p"/admin/users"

  defp audit_link(%{mode: :organization, organization_slug: slug}) when is_binary(slug),
    do: "/admin/organizations/#{slug}/audit"

  defp audit_link(_admin_scope), do: "/admin/audit"

  defp branding_link(_admin_scope), do: ~p"/admin/auth-branding"

  defp users_active?(title) when is_binary(title) do
    title = String.downcase(title)
    String.contains?(title, "user") and not String.contains?(title, "audit")
  end

  defp users_active?(_), do: false

  defp audit_active?(title) when is_binary(title),
    do: String.contains?(String.downcase(title), "audit")

  defp audit_active?(_), do: false

  defp branding_active?(title) when is_binary(title),
    do: String.contains?(String.downcase(title), "brand")

  defp branding_active?(_), do: false

  defp overview_active?(title) when is_binary(title),
    do: String.contains?(String.downcase(title), "overview")

  defp overview_active?(_), do: false

  defp global_active?(%{mode: :global}), do: true
  defp global_active?(_), do: false

  defp organization_active?(%{mode: :organization}), do: true
  defp organization_active?(_), do: false

  defp nav_item_class(true), do: "sg-nav-link active"
  defp nav_item_class(false), do: "sg-nav-link"

  defp bottom_nav_class(true), do: "active"
  defp bottom_nav_class(false), do: ""
end
