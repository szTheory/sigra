defmodule ExampleWeb.Storybook.DenseUsers do
  @moduledoc false

  use PhoenixStorybook.Story, :example

  alias ExampleWeb.Components.AdminShell
  alias ExampleWeb.Storybook.Tasklane

  @impl true
  def doc do
    "A full Users screen with nine demo accounts. Alice’s longer display name exercises wrapping at narrow widths."
  end

  @impl true
  def container, do: {:iframe, title: "Tasklane dense Users preview"}

  @impl true
  def mount(_params, _session, socket) do
    case Tasklane.preview_users(:dense) do
      {:ok, preview} -> {:ok, Phoenix.Component.assign(socket, :preview, preview)}
      {:error, :seed_unavailable} -> {:ok, Phoenix.Component.assign(socket, :preview, nil)}
    end
  end

  @impl true
  def handle_event("toggle_filters", _params, socket) do
    {:noreply,
     Phoenix.Component.update(socket, :preview, fn preview ->
       update_in(preview.users_assigns.filters_open?, &(!&1))
     end)}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div :if={@preview} style="inline-size: 100%">
      <AdminShell.admin_shell
        admin_scope={@preview.admin_scope}
        current_scope={@preview.current_scope}
        page_title="Users"
        storybook_preview
      >
        {Tasklane.users_render(@preview.users_assigns)}
      </AdminShell.admin_shell>
    </div>
    <p :if={!@preview} class="sg-container">The Tasklane fixture is unavailable.</p>
    """
  end
end
