defmodule ExampleWeb.Storybook.InvalidUsersLink do
  @moduledoc false

  use PhoenixStorybook.Story, :example
  use ExampleWeb, :html

  import ExampleWeb.Components.AdminShell, only: [admin_shell: 1]

  alias ExampleWeb.Storybook.Tasklane

  @impl true
  def doc do
    "A support admin opens a saved Users URL requesting 101 users per page. Tasklane accepts up to 100. The health summary still reflects the directory, and the results offer a reset to the default search."
  end

  @impl true
  def container, do: {:iframe, title: "Tasklane invalid Users link preview"}

  @impl true
  def mount(_params, _session, socket) do
    case Tasklane.preview_users(:no_matches) do
      {:ok, preview} ->
        users = %{
          preview.users_assigns
          | meta: nil,
            current_params: %{},
            list_error: :invalid_link
        }

        {:ok, assign(socket, preview: %{preview | users_assigns: users})}

      {:error, _reason} ->
        {:ok, assign(socket, preview: nil)}
    end
  end

  @impl true
  def handle_event("toggle_filters", _params, %{assigns: %{preview: nil}} = socket),
    do: {:noreply, socket}

  def handle_event("toggle_filters", _params, socket) do
    {:noreply,
     update(socket, :preview, &update_in(&1.users_assigns.filters_open?, fn open? -> !open? end))}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <.admin_shell
      :if={@preview}
      storybook_preview
      admin_scope={@preview.admin_scope}
      current_scope={@preview.current_scope}
      page_title="Users"
    >
      {Tasklane.users_render(@preview.users_assigns)}
    </.admin_shell>
    <p :if={!@preview} class="sg-container">This preview couldn't load its sample data.</p>
    """
  end
end
