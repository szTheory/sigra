defmodule Sigra.Admin.ScopeSwitcher do
  @moduledoc false

  use Phoenix.LiveComponent

  alias Sigra.Admin.OrganizationDirectory

  @search_min 6
  @recent_limit 3

  @impl true
  def update(assigns, socket) do
    reset? = socket.assigns[:directory] != assigns.directory
    socket = assign(socket, assigns)

    {:ok,
     if(reset? or not Map.has_key?(socket.assigns, :results), do: reset(socket), else: socket)}
  end

  defp reset(socket) do
    assign(socket,
      query: "",
      results: initial_results(socket),
      recent_slugs: preview_recents(socket.assigns.directory),
      open?: false,
      searchable?: false
    )
  end

  defp initial_results(%{assigns: %{directory: {:preview, []}}}), do: {:ok, [], false}

  defp initial_results(
         %{assigns: %{directory: {context, _policy} = directory, admin_scope: scope}} = socket
       )
       when context != :preview do
    if connected?(socket) and picker?(scope, directory) do
      config = context.__sigra_org_config__()

      query =
        if scope.platform_admin?,
          do: OrganizationDirectory.active_organizations(config),
          else:
            OrganizationDirectory.restrict_organizations(
              OrganizationDirectory.active_organizations(config),
              scope.admin_org_ids
            )

      if config.repo.exists?(query), do: :unloaded, else: {:ok, [], false}
    else
      :unloaded
    end
  rescue
    DBConnection.ConnectionError -> :unavailable
  end

  defp initial_results(_socket), do: :unloaded

  @impl true
  def handle_event("toggle", _params, %{assigns: %{directory: {_, _}, open?: false}} = socket) do
    {:noreply, socket |> assign(open?: true, searchable?: false) |> load("")}
  end

  def handle_event("toggle", _params, socket), do: {:noreply, assign(socket, open?: false)}

  def handle_event("retry", _params, %{assigns: %{directory: {_, _}, query: query}} = socket),
    do: {:noreply, load(socket, query)}

  def handle_event("search", %{"query" => query}, %{assigns: %{searchable?: true}} = socket)
      when is_binary(query),
      do: {:noreply, load(socket, String.slice(query, 0, 255))}

  def handle_event("scope_history", %{"slugs" => encoded}, socket)
      when byte_size(encoded) <= 1024 do
    with key when is_binary(key) <-
           history_key(socket.assigns.directory, socket.assigns.admin_scope),
         {:ok, slugs} when is_list(slugs) <- Jason.decode(encoded) do
      slugs =
        slugs
        |> Enum.take(@recent_limit)
        |> Enum.filter(&(is_binary(&1) and byte_size(&1) <= 255))
        |> Enum.uniq()

      socket = assign(socket, :recent_slugs, slugs)

      if socket.assigns.open? and socket.assigns.searchable? and
           String.trim(socket.assigns.query) == "" do
        {:noreply, assign(socket, :results, recent_results(socket))}
      else
        {:noreply, socket}
      end
    else
      _ -> {:noreply, socket}
    end
  end

  def handle_event(_event, _params, socket), do: {:noreply, socket}

  defp load(socket, query) do
    %{directory: directory, admin_scope: scope} = socket.assigns
    term = String.trim(query)
    results = OrganizationDirectory.search(directory, scope, term)
    socket = assign(socket, query: query, results: results)

    case {term, results} do
      {"", {:ok, orgs, _more?}} when length(orgs) >= @search_min ->
        assign(socket, searchable?: true, results: recent_results(socket))

      {"", {:ok, _orgs, _more?}} ->
        assign(socket, searchable?: false)

      _ ->
        socket
    end
  end

  defp recent_results(%{assigns: %{recent_slugs: []}}), do: {:recent, []}

  defp recent_results(%{
         assigns: %{directory: directory, admin_scope: scope, recent_slugs: slugs}
       }) do
    case OrganizationDirectory.search(directory, scope, {:recent, slugs}) do
      {:ok, orgs, _more?} ->
        by_slug = Map.new(orgs, &{&1.slug, &1})
        {:recent, Enum.flat_map(slugs, &List.wrap(by_slug[&1]))}

      :unavailable ->
        :unavailable
    end
  end

  @impl true
  def render(assigns) do
    assigns =
      assigns
      |> assign(:picker?, picker?(assigns.admin_scope, assigns.directory))
      |> assign(:history_key, history_key(assigns.directory, assigns.admin_scope))
      |> assign(:label, scope_label(assigns.admin_scope))
      |> assign(:global?, assigns.admin_scope.mode == :global)
      |> assign(
        :show_global?,
        assigns.admin_scope.platform_admin? || assigns.admin_scope.mode == :global
      )

    ~H"""
    <div
      id={@id}
      class="sg-scope-control"
      data-sg-scope-history-key={@history_key}
      data-sg-current-organization={@history_key && @admin_scope.organization_slug}
      phx-mounted={@history_key && Phoenix.LiveView.JS.dispatch("sg:scope-history")}
    >
      <script :if={@history_key}>
        if (!window.sgScopeHistoryInstalled) {
          window.sgScopeHistoryInstalled = true;
          window.addEventListener("sg:scope-history", function (event) {
            const root = event.target;
            const key = root.dataset.sgScopeHistoryKey;
            if (!key) return;
            try {
              const stored = JSON.parse(sessionStorage.getItem(key) || "[]");
              let slugs = Array.isArray(stored) ? stored : [];
              const current = root.dataset.sgCurrentOrganization;
              if (current) {
                slugs = [current, ...slugs.filter((slug) => slug !== current)].slice(0, 3);
                sessionStorage.setItem(key, JSON.stringify(slugs));
              }
              if (slugs.length) {
                const input = root.querySelector("input[data-sg-scope-history]");
                input.value = JSON.stringify(slugs);
                input.dispatchEvent(new Event("input", { bubbles: true }));
              }
            } catch (_) {
              // The picker can still search when browser storage is unavailable.
            }
          });
        }
      </script>
      <form :if={@history_key} hidden phx-change="scope_history" phx-target={@myself}>
        <input type="hidden" name="slugs" data-sg-scope-history />
      </form>
      <details :if={@picker?} class="sg-scope-switch" open={@open?}>
        <summary class="sg-scope-pill" phx-click={if @directory, do: "toggle"} phx-target={@myself}>
          <span>{@label}</span>
          <svg
            class="sg-scope-pill__chevron"
            width="14"
            height="14"
            viewBox="0 0 16 16"
            aria-hidden="true"
          >
            <path d="m4 6 4 4 4-4" fill="none" stroke="currentColor" stroke-width="1.5" />
          </svg>
        </summary>
        <nav class="sg-scope-switch__menu" aria-label="Admin scope">
          <.link :if={@show_global?} navigate={if @global?, do: "/admin"} href="/admin" class="sg-scope-switch__item" aria-current={to_string(@global?)}>
            Global overview
          </.link>
          <.organization_link :if={is_nil(@directory)} org={@admin_scope.organization} current? />
          <form
            :if={@searchable?}
            class="sg-scope-switch__search"
            phx-change="search"
            phx-submit="search"
            phx-target={@myself}
          >
            <label for={"#{@id}-query"}>Find an organization</label>
            <input id={"#{@id}-query"} type="search" name="query" value={@query} maxlength="255" phx-debounce="200" class="sg-input" />
          </form>
          <div :if={@directory && @open?} class="sg-scope-switch__results">
            <%= case @results do %>
              <% :unloaded -> %>
                <p class="sg-scope-switch__message" role="status">Loading organizations…</p>
              <% :unavailable -> %>
                <p class="sg-scope-switch__message" role="status">Couldn’t load organizations.</p>
                <button type="button" class="sg-btn sg-btn--ghost sg-btn--sm" phx-click="retry" phx-target={@myself}>
                  Try again
                </button>
              <% {:ok, [], false} -> %>
                <p class="sg-scope-switch__message" role="status">
                  {if String.trim(@query) == "", do: "No organizations available.", else: "No organizations match your search."}
                </p>
              <% {:recent, organizations} -> %>
                <p :if={organizations != []} class="sg-scope-switch__message">Recent organizations</p>
                <.organization_link :for={org <- organizations} org={org} current?={org.slug == @admin_scope.organization_slug} />
              <% {:ok, organizations, more?} -> %>
                <.organization_link
                  :for={org <- organizations}
                  org={org}
                  current?={org.slug == @admin_scope.organization_slug}
                />
                <p :if={more?} class="sg-scope-switch__message" role="status">Keep typing to narrow the results.</p>
            <% end %>
          </div>
        </nav>
      </details>
      <span :if={!@picker?} class="sg-scope-pill">{@label}</span>
    </div>
    """
  end

  defp organization_link(assigns) do
    assigns = assign(assigns, :path, assigns.org && organization_path(assigns.org.slug))

    ~H"""
    <.link
      :if={@org}
      navigate={if @current?, do: @path}
      href={@path}
      class="sg-scope-switch__item"
      aria-current={to_string(@current?)}
    >
      <span><bdi>{@org.name}</bdi> overview</span>
    </.link>
    """
  end

  defp organization_path(slug),
    do: "/admin/organizations/#{URI.encode(slug, &URI.char_unreserved?/1)}"

  defp picker?(scope, nil), do: scope.mode == :organization and scope.platform_admin?
  defp picker?(%{platform_admin?: true}, _directory), do: true

  defp picker?(scope, _directory),
    do: Enum.any?(scope.admin_org_ids, &(&1 != scope.organization_id))

  defp scope_label(%{mode: :global}), do: "Global"
  defp scope_label(%{organization: %{name: name}}), do: "Org · " <> name
  defp scope_label(%{organization_slug: slug}) when is_binary(slug), do: "Org · " <> slug
  defp scope_label(_), do: "Unknown scope"

  defp history_key({context, _policy}, %{scope: %{user: %{id: id}}})
       when context != :preview and (is_binary(id) or is_integer(id)),
       do: "sigra.admin.recent-organizations.#{id}"

  defp history_key(_directory, _scope), do: nil

  defp preview_recents({:preview, %{recent_slugs: slugs}}), do: slugs
  defp preview_recents(_directory), do: []
end
