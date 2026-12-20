defmodule Sigra.Admin.Live.UsersIndexLive do
  @moduledoc """
  Admin user index for global and organization-scoped user operations.
  """

  use Phoenix.LiveView

  import Sigra.Admin.Components

  alias Sigra.Admin.OrganizationFilter
  alias Sigra.Admin.Scope
  alias Sigra.Admin.Users.Hooks
  alias Sigra.Admin.Users.Query

  @quick_filter_keys ~w(confirmed mfa passkeys locked deleted needs_review)
  @more_filter_keys ~w(provider registered_from registered_to organization)

  @impl true
  def mount(_params, _session, socket) do
    config = runtime_config!()
    hooks = Hooks.resolve(config)

    {:ok,
     socket
     |> assign(:sigra_config, config)
     |> assign(:hooks_module, hooks)
     |> assign(:more_filter_keys, @more_filter_keys)
     |> assign(:filters_open?, false)
     |> assign(:page_title, "Users")
     |> assign(:rows, [])
     |> assign(:summary_stats, %{})
     |> assign(:list_error, nil)
     |> assign(:lockout_options, [])
     |> assign(:meta, nil)
     |> assign(:current_params, %{})}
  end

  @impl true
  def handle_params(params, _uri, socket) do
    admin_scope = socket.assigns.admin_scope
    config = socket.assigns.sigra_config
    now = DateTime.utc_now()

    socket =
      assign(socket,
        summary_stats: Query.summary_stats(config, admin_scope, now: now),
        lockout_options: lockout_options(config, now),
        page_title: page_title(admin_scope)
      )

    with {:ok, {rows, meta, normalized}} <-
           Query.list_users(config, admin_scope, params, now: now) do
      {:noreply,
       socket
       |> assign(:rows, rows)
       |> assign(:meta, meta)
       |> assign(:list_error, nil)
       |> assign(:current_params, normalized)
       |> assign(:filters_open?, filters_open?(normalized))}
    else
      {:error, _meta} ->
        {:noreply,
         socket
         |> assign(:list_error, :invalid_link)
         |> assign(:rows, [])
         |> assign(:meta, nil)
         |> assign(:filters_open?, false)
         |> assign(:current_params, %{})}
    end
  end

  @impl true
  def handle_event("toggle_filters", _params, socket) do
    {:noreply, update(socket, :filters_open?, &(!&1))}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <section class="sg-stack sg-stack--6">
      <header class="sg-page-header sg-page-header--users">
        <h1 class="sg-page-title sg-visually-hidden">{page_heading(@admin_scope)}</h1>
        <.user_health summary_stats={@summary_stats} compact />
      </header>

      <.scope_ribbon :if={@admin_scope.mode == :organization} copy={scope_copy(@admin_scope)} />

      <.filter_panel
        admin_scope={@admin_scope}
        current_params={@current_params}
        filters_open?={@filters_open?}
        organization_directory={assigns[:admin_scope_directory]}
      />

      <.user_results
        admin_scope={@admin_scope}
        rows={@rows}
        current_params={@current_params}
        lockout_options={@lockout_options}
        meta={@meta}
        list_error={@list_error}
      />
    </section>
    """
  end

  @doc false
  attr :summary_stats, :map, required: true
  attr :compact, :boolean, default: false

  def user_health(assigns) do
    assigns = assign(assigns, :summary_posture, summary_group(assigns.summary_stats, :posture))

    ~H"""
    <% total_users = summary_count(@summary_posture, :total) %>
    <% locked_users = summary_count(@summary_posture, :locked_out) %>
    <% deletion_scheduled_users = summary_count(@summary_posture, :deletion_scheduled) %>
    <section
      class={[
        "sg-stack sg-stack--3",
        @compact && "sg-user-health--compact"
      ]}
      aria-label={@compact && "User health summary"}
      aria-labelledby={!@compact && "users-health-heading"}
    >
      <h2
        :if={!@compact}
        id="users-health-heading"
        class="sg-section-heading"
      >
        User health
      </h2>
      <.empty_state :if={total_users == 0 and not @compact} title="No users to monitor yet">
        <p class="sg-muted sg-text-sm">Account health, lockouts, and scheduled deletions will appear here once there are users in this directory.</p>
      </.empty_state>
      <dl
        :if={total_users > 0}
        class={[
          "sg-metric-grid",
          @compact && "sg-metric-grid--compact"
        ]}
      >
        <.summary_chip
          id="users-metric-total"
          icon="users"
          label="Total users"
          value={total_users}
          group_digits
          value_suffix="total users"
        />
        <.summary_chip
          id="users-metric-locked"
          icon="lock"
          label="Locked users"
          value={locked_users}
          group_digits
          value_suffix="locked out"
          subvalue={if(@compact, do: nil, else: summary_percent(locked_users, total_users))}
          help="These users are locked out after failed sign-in attempts. The lock clears automatically after its configured duration."
          tone={summary_tone(locked_users, "risk")}
        />
        <.summary_chip
          id="users-metric-deletion"
          icon="clock"
          label="Deletion scheduled"
          value={deletion_scheduled_users}
          group_digits
          value_suffix="pending deletion"
          subvalue={if(@compact, do: nil, else: summary_percent(deletion_scheduled_users, total_users))}
          help="These users are scheduled for deletion. Access is disabled and active sessions are revoked."
          tone={summary_tone(deletion_scheduled_users, "warn")}
        />
      </dl>
    </section>
    """
  end

  @doc false
  attr :admin_scope, :map, required: true
  attr :rows, :list, required: true
  attr :current_params, :map, required: true
  attr :lockout_options, :list, required: true
  attr :meta, :map, default: nil
  attr :list_error, :atom, default: nil

  def user_results(assigns) do
    ~H"""
    <.notice :if={@list_error == :invalid_link} tone={:warn} role="alert">
      <p><strong>We couldn’t open this search.</strong></p>
      <p>This link uses unsupported search settings. <.notice_link href={index_path(@admin_scope)}>Start a new search</.notice_link>.</p>
    </.notice>
    <div
      :if={@rows != []}
      id="admin-users-desktop-results"
      data-testid="admin-users-desktop-results"
      class="sg-table-panel sg-show-desktop"
    >
      <table class="sg-table">
        <thead>
          <tr>
            <th><a href={sort_path(@admin_scope, @current_params, "inserted_at")}>User</a></th>
            <th>Status</th>
            <th>Organizations</th>
            <th>Activity</th>
            <th class="sg-cell-right">Action</th>
          </tr>
        </thead>
        <tbody>
          <tr :for={row <- @rows}>
            <td>
              <.user_name_stack row={row} />
            </td>
            <td>
              <.user_status_cluster row={row} lockout_options={@lockout_options} />
            </td>
            <td>
              <div class="sg-stack sg-stack--1 sg-text-sm">
                <span class="sg-truncate" title={row.organization_summary}>{row.organization_summary}</span>
                <span class="sg-muted">{pluralize(row.organization_count, "organization")}</span>
              </div>
            </td>
            <td>
              <div class="sg-stack sg-stack--1 sg-text-sm">
                <span>Last activity: <span :if={activity_date(row)} class="sg-nowrap">{activity_date(row)}</span><span :if={is_nil(activity_date(row))}>None recorded</span></span>
                <span class="sg-muted">Registered: <span class="sg-nowrap">{registered_date(row)}</span></span>
                <span :for={column <- row.extra_columns} class="sg-muted">{column_text(column, row.user)}</span>
              </div>
            </td>
            <td class="sg-cell-right">
              <a class="sg-btn sg-btn--secondary sg-btn--sm" href={open_user_path(@admin_scope, row.user.id, @current_params)}>
                Open user
              </a>
            </td>
          </tr>
        </tbody>
      </table>
    </div>

    <div
      :if={@rows != []}
      id="admin-users-mobile-results"
      data-testid="admin-users-mobile-results"
      class="sg-stack sg-stack--3 sg-show-mobile"
    >
      <article :for={row <- @rows} class="sg-card sg-stack sg-stack--3">
        <.user_name_stack row={row} />

        <.user_status_cluster row={row} lockout_options={@lockout_options} />

        <dl class="sg-kv">
          <div>
            <dt class="sg-meta-label">Organizations</dt>
            <dd class="sg-meta-value sg-truncate" title={row.organization_summary}>
              {row.organization_summary}
            </dd>
            <dd class="sg-muted sg-text-sm">{pluralize(row.organization_count, "organization")}</dd>
          </div>
          <div>
            <dt class="sg-meta-label">Activity</dt>
            <dd class="sg-meta-value"><span>Last activity: <span :if={activity_date(row)} class="sg-nowrap">{activity_date(row)}</span><span :if={is_nil(activity_date(row))}>None recorded</span></span></dd>
          </div>
          <div>
            <dt class="sg-meta-label">Registered</dt>
            <dd class="sg-meta-value"><span>Registered: <span class="sg-nowrap">{registered_date(row)}</span></span></dd>
          </div>
          <div :for={column <- row.extra_columns}>
            <dd class="sg-muted sg-text-sm">{column_text(column, row.user)}</dd>
          </div>
        </dl>

        <div class="sg-cluster">
          <a class="sg-btn sg-btn--secondary sg-btn--block" href={open_user_path(@admin_scope, row.user.id, @current_params)}>
            Open user
          </a>
        </div>
      </article>
    </div>

    <.empty_state
      :if={@rows == [] and is_nil(@list_error)}
      title={if any_filter_active?(@current_params), do: "No users match this view", else: "No users yet"}
    >
      <%= if any_filter_active?(@current_params) do %>
        <p class="sg-muted sg-text-sm">Adjust or clear the filters above.</p>
      <% else %>
        <p :if={@admin_scope.mode == :global} class="sg-muted sg-text-sm">Users appear here as people register and sign in. Once users exist, you can search, filter, and open any user.</p>
        <p :if={@admin_scope.mode == :organization} class="sg-muted sg-text-sm">Users appear here after they join this organization.</p>
      <% end %>
    </.empty_state>

    <nav :if={@meta && multi_page?(@meta)} class="sg-cluster sg-cluster--between">
      <a
        class={["sg-btn sg-btn--secondary sg-btn--icon", if(@meta.previous_page, do: "", else: "is-disabled")]}
        href={page_path(@admin_scope, @current_params, @meta.previous_page)}
        aria-disabled={to_string(is_nil(@meta.previous_page))}
        aria-label="Previous page"
      >
        <span aria-hidden="true">&larr;</span>
        <span class="sr-only">Previous page</span>
      </a>
      <% {x, y, z} = showing_range(@meta, @rows) %>
      <span class="sg-muted sg-text-sm sg-tabular">
        Showing {x}&ndash;{y} of {z} users
        <span class="sg-muted">&middot; Page {@meta.current_page || 1} of {@meta.total_pages || 1}</span>
      </span>
      <a
        class={["sg-btn sg-btn--secondary sg-btn--icon", if(@meta.next_page, do: "", else: "is-disabled")]}
        href={page_path(@admin_scope, @current_params, @meta.next_page)}
        aria-disabled={to_string(is_nil(@meta.next_page))}
        aria-label="Next page"
      >
        <span aria-hidden="true">&rarr;</span>
        <span class="sr-only">Next page</span>
      </a>
    </nav>
    """
  end

  @doc false
  attr :admin_scope, :map, required: true
  attr :current_params, :map, required: true
  attr :filters_open?, :boolean, required: true
  attr :organization_directory, :any, default: nil

  def filter_panel(assigns) do
    ~H"""
    <form
      method="get"
      action={index_path(@admin_scope)}
      role="search"
      aria-label="User search"
      class="sg-stack sg-stack--3"
    >
      <.search_actions admin_scope={@admin_scope} current_params={@current_params}>
        <:clear>
          <a
            :if={any_filter_active?(@current_params)}
            href={index_path(@admin_scope)}
            class="sg-btn sg-btn--ghost"
          >
            Clear filters
          </a>
        </:clear>
      </.search_actions>

      <div :if={applied_chips(@current_params) != []} class="sg-cluster sg-cluster--start">
        <.applied_chip
          :for={chip <- applied_chips(@current_params)}
          label={chip.label}
          remove_href={remove_chip_path(@admin_scope, @current_params, chip.key)}
        />
      </div>

      <div class="sg-stack sg-stack--3">
        <button
          type="button"
          phx-click="toggle_filters"
          class="sg-btn sg-btn--ghost sg-btn--sm sg-self-start sg-filter-disclosure"
          aria-expanded={to_string(@filters_open?)}
          aria-controls="users-more-filters"
        >
          <svg class="sg-filter-disclosure__chevron" width="16" height="16" viewBox="0 0 16 16" aria-hidden="true" focusable="false">
            <path d="m4 6 4 4 4-4" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" />
          </svg>
          More filters
        </button>

        <div id="users-more-filters" hidden={!@filters_open?}>
          <div :if={@filters_open?} class="sg-stack sg-stack--4">
            <div class="sg-stack sg-stack--2">
              <span class="sg-meta-label">Status</span>
              <.quick_filters params={@current_params} />
            </div>

            <div class="sg-form-grid sg-form-grid--cols">
              <.live_component
                :if={@organization_directory}
                module={OrganizationFilter}
                id="users-organization-filter"
                directory={@organization_directory}
                admin_scope={@admin_scope}
                value={param_value(@current_params, "organization")}
              />
              <.filter_input
                :if={!@organization_directory}
                label="Organization"
                name="organization"
                value={param_value(@current_params, "organization")}
              />
              <.filter_select
                label="Provider"
                name="provider"
                value={param_value(@current_params, "provider")}
                options={[{"Any", ""}, {"Local", "local"}, {"Google", "google"}, {"GitHub", "github"}]}
              />
              <.filter_input
                label="Registered from"
                name="registered_from"
                type="date"
                value={param_value(@current_params, "registered_from")}
              />
              <.filter_input
                label="Registered to"
                name="registered_to"
                type="date"
                value={param_value(@current_params, "registered_to")}
              />
            </div>
          </div>
        </div>
      </div>

      <input type="hidden" name="page_size" value={param_value(@current_params, "page_size", "25")} />
      <input type="hidden" name="order_by" value={param_value(@current_params, "order_by", "inserted_at")} />
      <input type="hidden" name="order_direction" value={param_value(@current_params, "order_direction", "desc")} />
    </form>
    """
  end

  @doc false
  attr :admin_scope, :map, required: true
  attr :current_params, :map, required: true
  slot :clear

  def search_actions(assigns) do
    ~H"""
    <div class="sg-search-row">
      <.filter_input
        label="Search"
        name="q"
        value={param_value(@current_params, "q")}
        placeholder="Email, user id, or name"
      />
      <.filter_submit>Search</.filter_submit>
      <%= if @clear == [] do %>
        <a href={index_path(@admin_scope)} class="sg-btn sg-btn--ghost">Clear</a>
      <% else %>
        {render_slot(@clear)}
      <% end %>
    </div>
    """
  end

  @doc false
  attr :params, :map, required: true

  def quick_filters(assigns) do
    assigns = assign(assigns, :keys, @quick_filter_keys)

    ~H"""
    <div class="sg-cluster" role="group" aria-label="Quick filters">
      <.filter_checkbox
        :for={key <- @keys}
        label={chip_label(key, nil)}
        name={key}
        checked={param_true?(@params, key)}
      />
    </div>
    """
  end

  # Shared field-slice: name / email / id identity stack.
  # Rendered in both the desktop <td> (User column) and the mobile <article> header.
  attr :row, :map, required: true

  defp user_name_stack(assigns) do
    ~H"""
    <div class="sg-stack sg-stack--1">
      <span class="sg-strong">{primary_name(@row)}</span>
      <span class="sg-muted sg-text-sm sg-truncate" title={@row.user.email}>{@row.user.email}</span>
      <code class="sg-code">{@row.user.id}</code>
    </div>
    """
  end

  # Shared field-slice: reduced status pills + host extra_badges cluster.
  # Rendered in both the desktop <td> (Status column) and the mobile <article> badge area.
  # extra_badges seam (D-07) is preserved in both desktop and mobile via this shared component.
  attr :row, :map, required: true
  attr :lockout_options, :list, required: true

  defp user_status_cluster(assigns) do
    ~H"""
    <div class="sg-cluster sg-cluster--2">
      <.status_mark status={status_for_user(@row.user, @lockout_options)} />
      <span
        :for={{label, tone} <- status_pills(@row, @lockout_options)}
        class="sg-status-pill"
        data-tone={tone}
      >
        {label}
      </span>
      <span :for={badge <- @row.extra_badges} class="sg-status-pill">{badge_text(badge)}</span>
    </div>
    """
  end

  # Compact, scannable status as tone pills. Only decision-bearing signals are surfaced.
  # Confirmed is dropped (absence of Unconfirmed implies confirmed — green pills are noise).
  # Security cond is collapsed: only No MFA (warn) when unsecured; secured rows show no security pill.
  defp status_pills(row, lockout_options) do
    []
    |> maybe_append(is_nil(row.user.confirmed_at), {"Unconfirmed", "warn"})
    |> maybe_append(no_security?(row), {"No MFA", "warn"})
    |> maybe_append(status_for_user(row.user, lockout_options) == :locked, {"Locked", "risk"})
    |> maybe_append(
      row.user.deleted_at && Map.get(row.user, :scheduled_deletion_at),
      {"Deletion scheduled", "warn"}
    )
  end

  # True when the row has neither MFA nor any passkeys — the only unsecured state worth surfacing.
  defp no_security?(row), do: not row.has_mfa and row.passkey_count == 0

  defp maybe_append(pills, nil, _pill), do: pills
  defp maybe_append(pills, false, _pill), do: pills
  defp maybe_append(pills, _present, pill), do: pills ++ [pill]

  defp runtime_config! do
    otp_app =
      Application.get_env(:sigra, :otp_app) ||
        raise ArgumentError, "Sigra admin users requires Application.get_env(:sigra, :otp_app)"

    host_config =
      Application.get_env(otp_app, :sigra_config) ||
        raise ArgumentError,
              "Sigra admin users requires Application.get_env(#{inspect(otp_app)}, :sigra_config)"

    host_config
    |> Keyword.put_new(:otp_app, otp_app)
    |> Sigra.Config.new!()
  end

  defp lockout_options(config, now) do
    lockout = Map.get(config, :lockout, []) || []

    [
      threshold: Keyword.get(lockout, :threshold, 5),
      duration: Keyword.get(lockout, :duration, 900),
      now: now
    ]
  end

  defp page_title(%Scope{mode: :global}), do: "Users"
  defp page_title(%Scope{organization: %{name: name}}), do: "#{name} Users"
  defp page_title(_), do: "Users"

  defp page_heading(%Scope{mode: :global}), do: "Users"
  defp page_heading(_), do: "Users"

  defp scope_copy(%Scope{organization: %{name: name}}),
    do: "Organization-scoped user operations for #{name}"

  defp summary_group(stats, key) when is_map(stats), do: Map.get(stats, key, %{})
  defp summary_group(_stats, _key), do: %{}

  defp summary_count(counts, key) when is_map(counts), do: Map.get(counts, key, 0)
  defp summary_count(_counts, _key), do: 0

  defp summary_percent(count, total) when count > 0 and count * 1_000 < total,
    do: "<0.1% of total users"

  defp summary_percent(count, total) do
    percent =
      (count / total * 100)
      |> :erlang.float_to_binary(decimals: 1)
      |> String.trim_trailing(".0")

    "#{percent}% of total users"
  end

  defp summary_tone(count, tone) when count > 0, do: tone
  defp summary_tone(_count, _tone), do: nil

  defp filters_open?(params) do
    Enum.any?(@quick_filter_keys, &param_true?(params, &1)) or
      Enum.any?(@more_filter_keys, &present_param?(params, &1))
  end

  # {x, y, z} pagination readout derived from Flop.Meta. Zero case guarded.
  defp showing_range(meta, rows) do
    z = meta.total_count || 0

    if z > 0 do
      offset = meta.current_offset || 0
      {offset + 1, offset + length(rows), z}
    else
      {0, 0, 0}
    end
  end

  defp multi_page?(nil), do: false

  defp multi_page?(meta) do
    (meta.total_pages || 1) > 1 or not is_nil(meta.previous_page) or not is_nil(meta.next_page)
  end

  defp any_filter_active?(params) do
    present_param?(params, "q") or
      Enum.any?(@quick_filter_keys, &param_true?(params, &1)) or
      Enum.any?(@more_filter_keys, &present_param?(params, &1))
  end

  # Ordered list of active-filter chips; the query stays visible in the search field.
  defp applied_chips(params) do
    quick_chips =
      for key <- @quick_filter_keys, param_true?(params, key) do
        %{key: key, label: chip_label(key, nil)}
      end

    more_chips =
      for key <- @more_filter_keys, present_param?(params, key) do
        %{key: key, label: chip_label(key, param_value(params, key))}
      end

    quick_chips ++ more_chips
  end

  # Humanized chip labels. Quick keys are flag chips (value ignored);
  # more keys read "Label: value".
  defp chip_label("mfa", nil), do: "MFA"
  defp chip_label("passkeys", nil), do: "Passkeys"
  defp chip_label("needs_review", nil), do: "Needs review"
  defp chip_label("deleted", nil), do: "Deletion scheduled"
  defp chip_label(key, nil), do: String.capitalize(key)
  defp chip_label("provider", value), do: "Provider: " <> value
  defp chip_label("registered_from", value), do: "Registered from: " <> value
  defp chip_label("registered_to", value), do: "Registered to: " <> value
  defp chip_label("organization", value), do: "Organization: " <> value
  defp chip_label(key, value), do: String.capitalize(key) <> ": " <> value

  # Drop a single filter key, preserve the rest, reset to page 1.
  defp remove_chip_path(admin_scope, params, key) do
    admin_scope
    |> index_path()
    |> append_query(
      params
      |> Map.delete(key)
      |> Map.put("page", "1")
    )
  end

  defp present_param?(params, key), do: param_value(params, key) not in [nil, ""]

  defp param_value(params, key, default \\ ""), do: Map.get(params, key, default)

  defp param_true?(params, key), do: Map.get(params, key) == "true"

  defp sort_path(admin_scope, params, field) do
    next_direction =
      if Map.get(params, "order_by") == field and Map.get(params, "order_direction") == "asc",
        do: "desc",
        else: "asc"

    admin_scope
    |> index_path()
    |> append_query(
      params
      |> Map.put("order_by", field)
      |> Map.put("order_direction", next_direction)
      |> Map.put("page", "1")
    )
  end

  defp page_path(_admin_scope, _params, nil), do: "#"

  defp page_path(admin_scope, params, page) do
    admin_scope
    |> index_path()
    |> append_query(Map.put(params, "page", to_string(page)))
  end

  defp open_user_path(admin_scope, user_id, params) do
    base =
      case admin_scope do
        %Scope{mode: :organization, organization_slug: slug} when is_binary(slug) ->
          "/admin/organizations/#{slug}/users/#{user_id}"

        _ ->
          "/admin/users/#{user_id}"
      end

    return_to =
      admin_scope
      |> index_path()
      |> append_query(params)

    base <> "?return_to=" <> URI.encode_www_form(return_to)
  end

  defp index_path(%Scope{mode: :organization, organization_slug: slug}) when is_binary(slug),
    do: "/admin/organizations/#{slug}/users"

  defp index_path(_admin_scope), do: "/admin/users"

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

  defp primary_name(row) do
    Map.get(row.user, :display_name) || row.display_name || row.user.email
  end

  defp activity_date(row) do
    case row.last_active_at do
      %DateTime{} = at -> Calendar.strftime(at, "%Y-%m-%d %H:%M")
      _ -> nil
    end
  end

  defp registered_date(row) do
    Calendar.strftime(row.user.inserted_at, "%Y-%m-%d")
  end

  defp badge_text(%{label: label}) when is_binary(label), do: label
  defp badge_text(badge) when is_binary(badge), do: badge
  defp badge_text(_badge), do: ""

  defp column_text(%{label: label, value: value}, _user)
       when is_binary(label) and is_binary(value),
       do: "#{label}: #{value}"

  defp column_text(%{label: label, field: field}, user) when is_binary(label) and is_atom(field),
    do: "#{label}: #{Map.get(user, field)}"

  defp column_text(_column, _user), do: ""
end
