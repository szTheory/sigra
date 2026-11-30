defmodule ExampleWeb.Storybook.UserDetailScreen do
  @moduledoc false

  use PhoenixStorybook.Story, :example

  import ExampleWeb.Components.AdminShell, only: [admin_shell: 1]

  alias ExampleWeb.Storybook.Tasklane

  @impl true
  def container, do: {:iframe, title: "Tasklane user detail screen preview"}

  @impl true
  def doc,
    do:
      "Alice's full production-rendered user detail screen, including account security and recent activity."

  @impl true
  def mount(_params, _session, socket) do
    case Tasklane.preview_case(:alice) do
      {:ok, preview} -> {:ok, Phoenix.Component.assign(socket, :preview, preview)}
      {:error, _reason} -> {:ok, Phoenix.Component.assign(socket, :preview, nil)}
    end
  end

  @impl true
  def render(assigns) do
    ~H"""
    <.admin_shell
      :if={@preview}
      storybook_preview
      admin_scope={@preview.admin_scope}
      current_scope={@preview.current_scope}
      page_title={@preview.page_title}
    >
      <nav class="sg-cluster sg-cluster--2" aria-label="Alice user detail destinations">
        <a href={@preview.projection.users_path} target="_top">
          Return to Alice's filtered Users search
        </a>
        <a href={@preview.projection.audit_path} target="_top">
          Review Alice's audit in Tasklane
        </a>
      </nav>
      {Tasklane.detail_render(@preview)}
    </.admin_shell>
    <p :if={!@preview} class="sg-container" data-testid="tasklane-fixture-unavailable">
      The Alice user detail preview is unavailable.
      <a href="/storybook/user_flows/support_investigation" target="_top">
        Return to the Support Investigation flow
      </a>
    </p>
    """
  end
end
