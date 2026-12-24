defmodule Sigra.Admin.Live.AuditUserLive do
  @moduledoc """
  Per-user admin audit explorer for global and organization-scoped routes.
  """

  use Phoenix.LiveView

  import Sigra.Admin.Components

  alias Sigra.Admin.Audit.Explorer
  alias Sigra.Admin.Scope
  alias Sigra.Admin.Users.Detail

  @impl true
  def mount(_params, _session, socket) do
    {:ok,
     socket
     |> assign(:sigra_config, runtime_config!())
     |> assign(:detail, nil)
     |> assign(:rows, [])
     |> assign(:meta, nil)
     |> assign(:current_params, %{})
     |> assign(:return_to, nil)
     |> assign(:admin_breadcrumbs, nil)
     |> assign(:page_title, "User audit")}
  end

  @impl true
  def handle_params(%{"id" => user_id} = params, _uri, socket) do
    admin_scope = socket.assigns.admin_scope
    config = socket.assigns.sigra_config
    detail = Detail.load!(config, admin_scope, user_id)
    return_to = sanitize_return_to(Map.get(params, "return_to"), admin_scope, user_id)

    case Explorer.list_subject_events(config, admin_scope, user_id, params) do
      {:ok, {rows, meta, current_params}} ->
        {:noreply,
         socket
         |> assign(:detail, detail)
         |> assign(:rows, rows)
         |> assign(:meta, meta)
         |> assign(:current_params, current_params)
         |> assign(:return_to, return_to)
         |> assign(:admin_breadcrumbs, audit_breadcrumbs(admin_scope, detail, return_to))
         |> assign(:page_title, "#{detail.display_name || detail.user.email} audit")}

      {:error, _reason} ->
        {:noreply,
         socket
         |> put_flash(
           :error,
           "We couldn't load this user's audit history. Refresh the page, then try again."
         )
         |> assign(:detail, detail)
         |> assign(:rows, [])
         |> assign(:meta, nil)
         |> assign(:current_params, %{})
         |> assign(:return_to, return_to)
         |> assign(:admin_breadcrumbs, audit_breadcrumbs(admin_scope, detail, return_to))}
    end
  end

  @impl true
  def render(assigns) do
    ~H"""
    <section :if={@detail} class="sg-stack sg-stack--6">
      <.scope_ribbon :if={@admin_scope.mode == :organization} copy={scope_copy(@admin_scope)} />

      <header class="sg-page-header sg-page-header--user-detail">
        <h1 class="sg-page-title">Audit for {@detail.display_name || @detail.user.email}</h1>
        <dl class="sg-user-identity">
          <div>
            <dt class="sg-kv__term">Email</dt>
            <dd class="sg-user-identity__value">{@detail.user.email}</dd>
          </div>
          <div>
            <dt class="sg-kv__term">User ID</dt>
            <dd><code class="sg-code" data-copy={@detail.user.id} title="Click to copy">{@detail.user.id}</code></dd>
          </div>
        </dl>
      </header>

      <nav class="sg-cluster" aria-label="User audit filter presets">
        <a
          href={preset_path(@admin_scope, @detail.user.id, @current_params, @return_to, "outcome", "failure")}
          class="sg-btn sg-btn--secondary sg-btn--sm"
          aria-current={param_value(@current_params, "outcome") == "failure" && "page"}
        >
          Failures
        </a>
        <a
          href={preset_path(@admin_scope, @detail.user.id, @current_params, @return_to, "action_prefix", "admin.impersonation")}
          class="sg-btn sg-btn--secondary sg-btn--sm"
          aria-current={param_value(@current_params, "action_prefix") == "admin.impersonation" && "page"}
        >
          Impersonation
        </a>
      </nav>

      <.filter_panel
        admin_scope={@admin_scope}
        user_id={@detail.user.id}
        current_params={@current_params}
        return_to={@return_to}
      />

      <section
        :if={any_filter_active?(@current_params)}
        class="sg-stack sg-stack--2"
        aria-labelledby="admin-audit-user-active-filters"
      >
        <h2 id="admin-audit-user-active-filters" class="sg-field-label">Active filters</h2>
        <div class="sg-cluster sg-cluster--start">
          <.applied_chip
            :for={chip <- applied_chips(@current_params)}
            label={chip.label}
            remove_href={remove_chip_path(@admin_scope, @detail.user.id, @current_params, @return_to, chip.key)}
          />
          <a href={clear_path(@admin_scope, @detail.user.id, @return_to)} class="sg-btn sg-btn--ghost sg-btn--sm">
            Clear all
          </a>
        </div>
      </section>

      <div
        :if={@rows != []}
        id="admin-audit-user-desktop-results"
        data-testid="admin-audit-user-desktop-results"
        class="sg-table-panel sg-show-desktop"
      >
        <table class="sg-table">
          <thead>
            <tr>
              <th><a href={sort_path(@admin_scope, @detail.user.id, @current_params, "inserted_at")}>Occurred</a></th>
              <th>Event</th>
              <th>Actor</th>
              <th class="sg-show-desktop">Outcome</th>
            </tr>
          </thead>
          <tbody>
            <.audit_table_row :for={row <- @rows} row={row} />
          </tbody>
        </table>
      </div>

      <div
        :if={@rows != []}
        id="admin-audit-user-mobile-results"
        data-testid="admin-audit-user-mobile-results"
        class="sg-stack sg-stack--3 sg-show-mobile"
      >
        <.audit_row :for={row <- @rows} row={row} show_detail show_codes />
      </div>

      <.audit_empty_state
        :if={@rows == []}
        title={if(any_filter_active?(@current_params), do: "No audit events match these filters for this user", else: "No audit events for this user")}
      >
        <p class="sg-muted sg-text-sm">
          {if(any_filter_active?(@current_params), do: "Adjust or clear the filters to review recorded activity for this user.", else: "No scoped events are currently tied to this user.")}
        </p>
        <div :if={any_filter_active?(@current_params)} class="sg-cluster sg-cluster--center">
          <a
            href={clear_path(@admin_scope, @detail.user.id, @return_to)}
            class="sg-btn sg-btn--secondary sg-btn--sm"
          >
            Clear all filters
          </a>
        </div>
      </.audit_empty_state>

      <.audit_pagination_nav
        meta={@meta}
        prev_href={page_path(@admin_scope, @detail.user.id, @current_params, @meta && @meta.previous_page)}
        next_href={page_path(@admin_scope, @detail.user.id, @current_params, @meta && @meta.next_page)}
      />
    </section>
    """
  end

  defp runtime_config! do
    otp_app =
      Application.get_env(:sigra, :otp_app) ||
        raise ArgumentError,
              "Sigra admin user audit explorer requires Application.get_env(:sigra, :otp_app)"

    host_config =
      Application.get_env(otp_app, :sigra_config) ||
        raise ArgumentError,
              "Sigra admin user audit explorer requires Application.get_env(#{inspect(otp_app)}, :sigra_config)"

    host_config
    |> Keyword.put_new(:otp_app, otp_app)
    |> Sigra.Config.new!()
  end

  defp sanitize_return_to(path, admin_scope, user_id) when is_binary(path) do
    if String.starts_with?(path, ["/admin/users", "/admin/organizations/"]) do
      path
    else
      default_return_to(admin_scope, user_id)
    end
  end

  defp sanitize_return_to(_path, admin_scope, user_id),
    do: default_return_to(admin_scope, user_id)

  defp default_return_to(%Scope{mode: :organization, organization_slug: slug}, user_id)
       when is_binary(slug),
       do: "/admin/organizations/#{slug}/users/#{user_id}"

  defp default_return_to(_admin_scope, user_id), do: "/admin/users/#{user_id}"

  defp audit_breadcrumbs(admin_scope, detail, return_to) do
    users_return_to = users_index_return_to(return_to, admin_scope)

    [
      %{label: "Users", href: users_return_to},
      %{
        label: detail.user.email,
        href: user_detail_path(admin_scope, detail.user.id, users_return_to)
      },
      %{label: "Audit"}
    ]
  end

  defp users_index_return_to(return_to, admin_scope) do
    if users_index_path?(return_to, admin_scope) do
      return_to
    else
      default_users_return_to(admin_scope)
    end
  end

  defp users_index_path?(path, %Scope{mode: :organization, organization_slug: slug})
       when is_binary(path) and is_binary(slug) do
    URI.parse(path).path == "/admin/organizations/#{slug}/users"
  end

  defp users_index_path?(path, _admin_scope) when is_binary(path),
    do: URI.parse(path).path == "/admin/users"

  defp users_index_path?(_path, _admin_scope), do: false

  defp default_users_return_to(%Scope{mode: :organization, organization_slug: slug})
       when is_binary(slug),
       do: "/admin/organizations/#{slug}/users"

  defp default_users_return_to(_admin_scope), do: "/admin/users"

  defp user_detail_path(%Scope{mode: :organization, organization_slug: slug}, user_id, return_to)
       when is_binary(slug) do
    with_return_to("/admin/organizations/#{slug}/users/#{user_id}", return_to)
  end

  defp user_detail_path(_admin_scope, user_id, return_to) do
    with_return_to("/admin/users/#{user_id}", return_to)
  end

  defp with_return_to(path, return_to) when is_binary(return_to) and return_to != "" do
    path <> "?return_to=" <> URI.encode_www_form(return_to)
  end

  defp with_return_to(path, _return_to), do: path

  @doc false
  attr :admin_scope, :map, required: true
  attr :user_id, :any, required: true
  attr :current_params, :map, required: true
  attr :return_to, :string, default: nil

  def filter_panel(assigns) do
    ~H"""
    <form
      method="get"
      action={index_path(@admin_scope, @user_id)}
      role="search"
      aria-label="Audit filters"
      class="sg-stack sg-stack--3"
    >
      <div class="sg-search-row">
        <.filter_input
          label="Action prefix"
          name="action_prefix"
          value={param_value(@current_params, "action_prefix")}
          placeholder="e.g. session or admin.impersonation"
        />
        <.filter_submit>Apply filters</.filter_submit>
        <a href={clear_path(@admin_scope, @user_id, @return_to)} class="sg-btn sg-btn--ghost">Clear</a>
      </div>

      <details class="sg-stack sg-stack--3">
        <summary class="sg-btn sg-btn--ghost sg-btn--sm sg-self-start sg-filter-disclosure">
          <svg class="sg-filter-disclosure__chevron" width="16" height="16" viewBox="0 0 16 16" aria-hidden="true" focusable="false">
            <path d="m4 6 4 4 4-4" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" />
          </svg>
          More filters
        </summary>

        <div class="sg-form-grid sg-form-grid--cols">
          <.filter_select
            label="Outcome"
            name="outcome"
            value={param_value(@current_params, "outcome")}
            options={[{"Any", ""}, {"Success", "success"}, {"Failure", "failure"}]}
          />
          <.filter_input label="Actor" name="actor" value={param_value(@current_params, "actor")} />
          <.filter_input label="Occurred from" name="from" type="date" value={param_value(@current_params, "from")} />
          <.filter_input label="Occurred to" name="to" type="date" value={param_value(@current_params, "to")} />
        </div>
      </details>

      <div class="sg-cluster">
        <a href={export_path(@admin_scope, @user_id, export_params(@current_params, @return_to))} class="sg-btn sg-btn--secondary">
          Export CSV
        </a>
      </div>

      <input :if={@return_to} type="hidden" name="return_to" value={@return_to} />
      <input type="hidden" name="page_size" value={param_value(@current_params, "page_size", "25")} />
      <input type="hidden" name="order_by" value={param_value(@current_params, "order_by", "inserted_at")} />
      <input type="hidden" name="order_direction" value={param_value(@current_params, "order_direction", "desc")} />
    </form>
    """
  end

  defp index_path(%Scope{mode: :organization, organization_slug: slug}, user_id)
       when is_binary(slug),
       do: "/admin/organizations/#{slug}/users/#{user_id}/audit"

  defp index_path(_admin_scope, user_id), do: "/admin/users/#{user_id}/audit"

  defp clear_path(admin_scope, user_id, return_to) do
    append_query(index_path(admin_scope, user_id), %{"return_to" => return_to})
  end

  defp export_path(%Scope{mode: :organization, organization_slug: slug}, user_id, params)
       when is_binary(slug) do
    append_query("/admin/organizations/#{slug}/users/#{user_id}/audit/export.csv", params)
  end

  defp export_path(_admin_scope, user_id, params) do
    append_query("/admin/users/#{user_id}/audit/export.csv", params)
  end

  defp sort_path(admin_scope, user_id, params, field) do
    next_direction =
      if Map.get(params, "order_by") == field and Map.get(params, "order_direction") == "desc",
        do: "asc",
        else: "desc"

    admin_scope
    |> index_path(user_id)
    |> append_query(
      params
      |> Map.put("order_by", field)
      |> Map.put("order_direction", next_direction)
      |> Map.delete("cursor")
    )
  end

  defp page_path(_admin_scope, _user_id, _params, nil), do: "#"

  defp page_path(admin_scope, user_id, params, cursor) do
    admin_scope
    |> index_path(user_id)
    |> append_query(Map.put(params, "cursor", cursor))
  end

  defp append_query(path, params) do
    cleaned =
      params
      |> Enum.reject(fn {_key, value} -> value in [nil, "", false] end)
      |> Enum.into(%{})

    case cleaned do
      empty when map_size(empty) == 0 -> path
      _ -> path <> "?" <> URI.encode_query(cleaned)
    end
  end

  defp scope_copy(%Scope{mode: :organization, organization: %{name: name}}),
    do: "Organization-scoped audit explorer for #{name}"

  defp export_params(current_params, return_to) do
    current_params
    |> Map.put_new("return_to", return_to)
  end

  defp param_value(params, key, default \\ ""), do: Map.get(params, key, default)

  @chip_keys ~w(actor action_prefix outcome from to)

  defp any_filter_active?(params), do: Enum.any?(@chip_keys, &present_param?(params, &1))

  defp applied_chips(params) do
    for key <- @chip_keys, present_param?(params, key) do
      %{key: key, label: chip_label(key, param_value(params, key))}
    end
  end

  defp chip_label("outcome", value), do: "Outcome: " <> humanize_outcome(value)
  defp chip_label("action_prefix", value), do: "Action: " <> value
  defp chip_label("from", value), do: "From: " <> value
  defp chip_label("to", value), do: "To: " <> value
  defp chip_label("actor", value), do: "Actor: " <> value

  defp humanize_outcome("success"), do: "Success"
  defp humanize_outcome("failure"), do: "Failure"
  defp humanize_outcome(value), do: value

  # Drop one filter key, preserve the rest + return_to, reset cursor pagination.
  defp remove_chip_path(admin_scope, user_id, params, return_to, key) do
    admin_scope
    |> index_path(user_id)
    |> append_query(
      params
      |> Map.delete(key)
      |> Map.delete("cursor")
      |> Map.put("return_to", return_to)
    )
  end

  defp preset_path(admin_scope, user_id, params, return_to, key, value) do
    next_params =
      if param_value(params, key) == value,
        do: Map.delete(params, key),
        else: Map.put(params, key, value)

    admin_scope
    |> index_path(user_id)
    |> append_query(
      next_params
      |> Map.delete("cursor")
      |> Map.put("return_to", return_to)
    )
  end

  defp present_param?(params, key), do: param_value(params, key) not in [nil, ""]
end
