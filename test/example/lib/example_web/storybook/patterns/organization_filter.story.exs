defmodule ExampleWeb.Storybook.OrganizationFilter do
  @moduledoc false

  use PhoenixStorybook.Story, :example

  alias ExampleWeb.Storybook.Tasklane
  alias Sigra.Admin.OrganizationFilter

  @impl true
  def doc, do: "Focus the field to see organizations. Type a name or slug to narrow the list."

  @impl true
  def container, do: {:iframe, title: "Tasklane organization filter preview"}

  @impl true
  def mount(_params, _session, socket) do
    {:ok, Phoenix.Component.assign(socket, :directory, Tasklane.organization_directory())}
  end

  @impl true
  def handle_event("preview", _params, socket), do: {:noreply, socket}

  @impl true
  def render(assigns) do
    ~H"""
    <form
      id="storybook-organization-filter"
      phx-submit="preview"
      class="sg-container sg-admin-content"
    >
      <.live_component
        module={OrganizationFilter}
        id="organization-filter-example"
        admin_scope={nil}
        directory={@directory}
        value=""
      />
    </form>
    """
  end
end
