defmodule ExampleWeb.Storybook.Users do
  @moduledoc false

  use PhoenixStorybook.Story, :example

  import ExampleWeb.Components.AdminShell, only: [admin_shell: 1]

  alias ExampleWeb.Storybook.Tasklane

  @impl true
  def doc, do: "Alice's real seeded Users result, rendered by the production LiveView."

  @impl true
  def container, do: {:iframe, title: "Tasklane Users preview"}

  @impl true
  def mount(_params, _session, socket) do
    case Tasklane.preview_users(:alice) do
      {:ok, preview} ->
        socket =
          socket
          |> Phoenix.Component.assign(:admin_scope, preview.admin_scope)
          |> Phoenix.Component.assign(:current_scope, preview.current_scope)
          |> Phoenix.Component.assign(:preview, preview)

        {:ok, socket}

      {:error, _reason} ->
        {:ok, Phoenix.Component.assign(socket, :preview, nil)}
    end
  end

  @impl true
  def handle_event("toggle_filters", _params, %{assigns: %{preview: nil}} = socket),
    do: {:noreply, socket}

  def handle_event("toggle_filters", _params, socket) do
    {:noreply,
     Phoenix.Component.update(socket, :preview, fn preview ->
       update_in(preview.users_assigns.filters_open?, &(!&1))
     end)}
  end

  @impl true
  def render(assigns) do
    case assigns.preview do
      %{users_assigns: user_assigns} ->
        rendered = Tasklane.users_render(user_assigns)
        assigns = Phoenix.Component.assign(assigns, :users_rendered, rendered)

        ~H"""
        <.admin_shell
          storybook_preview
          admin_scope={@admin_scope}
          current_scope={@current_scope}
          page_title="Users"
        >
          <nav class="sg-cluster sg-cluster--end" aria-label="Tasklane support investigation">
            <a
              id="storybook-open-users"
              data-testid="storybook-open-users"
              class="sg-btn sg-btn--secondary sg-btn--sm"
              href={@preview.projection.users_path}
              target="_top"
            >
              Open Alice in Tasklane
            </a>
          </nav>
          <section id="storybook-users-results" data-testid="storybook-users-results">
            {@users_rendered}
          </section>
        </.admin_shell>
        """

      _ ->
        ~H"""
        <main data-testid="tasklane-fixture-unavailable">
          <h1>Tasklane preview unavailable</h1>
          <p>
            The known Alice seed could not be loaded. This is a preview data issue, not an empty search result or an authorization result.
          </p>
          <a href="/storybook/user_flows/support_investigation" target="_top">
            Return to the Tasklane investigation
          </a>
        </main>
        """
    end
  end
end
