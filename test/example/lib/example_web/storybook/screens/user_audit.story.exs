defmodule ExampleWeb.Storybook.UserAudit do
  @moduledoc false

  use PhoenixStorybook.Story, :example

  import ExampleWeb.Components.AdminShell, only: [admin_shell: 1]

  alias ExampleWeb.Storybook.Tasklane

  @impl true
  def container, do: {:iframe, title: "Tasklane user audit preview"}

  @impl true
  def doc,
    do:
      "Alice's audit history: her two recent sign-ins, the suspicious sign-in from 203.0.113.47, and the support activity that followed."

  @impl true
  def mount(_params, _session, socket) do
    case Tasklane.preview_case(:alice) do
      {:ok, preview} -> {:ok, Phoenix.Component.assign(socket, :preview, preview)}
      {:error, _reason} -> {:ok, Phoenix.Component.assign(socket, :preview, nil)}
    end
  end

  @impl true
  def render(assigns) do
    excerpt =
      case assigns.preview do
        nil -> nil
        preview -> Tasklane.audit_render(preview)
      end

    assigns = Phoenix.Component.assign(assigns, :excerpt, excerpt)

    ~H"""
    <.admin_shell
      :if={@excerpt}
      storybook_preview
      admin_scope={@preview.admin_scope}
      current_scope={@preview.current_scope}
      page_title={"#{@preview.page_title} audit"}
      admin_breadcrumbs={Tasklane.user_audit_breadcrumbs(@preview)}
    >
      {@excerpt}
    </.admin_shell>

    <main
      :if={!@excerpt}
      id="tasklane-user-audit-story"
      data-testid="tasklane-user-audit-story"
      class="sg-container sg-admin-content sg-stack sg-stack--4"
    >
      <section :if={!@excerpt} data-testid="tasklane-fixture-unavailable">
        <h1>Preview unavailable</h1>
        <p>
          This preview couldn't load its sample data, not an empty result.
        </p>
        <a href="/storybook/user_flows/support_investigations/sign_in_investigation" target="_top">
          Return to the investigation
        </a>
      </section>
    </main>
    """
  end
end
