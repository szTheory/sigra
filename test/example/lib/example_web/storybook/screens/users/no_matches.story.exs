defmodule ExampleWeb.Storybook.NoMatches do
  @moduledoc false

  use PhoenixStorybook.Story, :example

  import ExampleWeb.Components.AdminShell, only: [admin_shell: 1]

  alias ExampleWeb.Storybook.Tasklane

  @impl true
  def doc, do: "A search that matches nobody, with the query still in the field and a clear way back."

  @impl true
  def container, do: {:iframe, title: "Tasklane no-match Users preview"}

  @impl true
  def mount(_params, _session, socket) do
    case Tasklane.preview_users(:no_matches) do
      {:ok, preview} -> {:ok, Phoenix.Component.assign(socket, :preview, preview)}
      {:error, _reason} -> {:ok, Phoenix.Component.assign(socket, :preview, nil)}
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
          admin_scope={@preview.admin_scope}
          current_scope={@preview.current_scope}
          page_title="No-match Users preview"
        >
          <nav class="sg-cluster sg-cluster--end" aria-label="Tasklane no-match destination">
            <a
              id="tasklane-open-no-match"
              data-testid="tasklane-open-no-match"
              class="sg-btn sg-btn--secondary sg-btn--sm"
              href={@preview.projection.users_path}
              target="_top"
            >
              Open no-match search in Tasklane
            </a>
          </nav>
          <section data-testid="tasklane-no-match-preview">
            {@users_rendered}
          </section>
        </.admin_shell>
        """

      _ ->
        ~H"""
        <main data-testid="tasklane-fixture-unavailable">
          <h1>Tasklane search preview unavailable</h1>
          <p>The fixed no-match search could not be loaded. This is a preview data issue.</p>
          <a href="/storybook/user_flows/support_investigations/sign_in_investigation" target="_top">
            Return to the investigation
          </a>
        </main>
        """
    end
  end
end
