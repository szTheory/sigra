defmodule ExampleWeb.Storybook.UserAudit do
  @moduledoc false

  use PhoenixStorybook.Story, :example

  alias ExampleWeb.Storybook.Tasklane

  @impl true
  def container, do: {:iframe, title: "Tasklane user audit preview"}

  @impl true
  def doc,
    do: "The production User Audit screen with Alice’s three seeded audit events."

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
    <main
      id="tasklane-user-audit-story"
      data-testid="tasklane-user-audit-story"
      class="sg-container sg-admin-content sg-stack sg-stack--4"
    >
      <nav :if={@preview} class="sg-cluster sg-cluster--2" aria-label="Alice audit destinations">
        <a id="tasklane-audit-return" href={@preview && @preview.projection.users_path} target="_top">
          Return to Alice's filtered Users result
        </a>
        <a
          id="tasklane-audit-open-mounted"
          href={@preview && @preview.projection.audit_path}
          target="_top"
        >
          Open Alice's audit in Tasklane
        </a>
        <a
          id="tasklane-audit-open-detail"
          href={@preview && @preview.projection.detail_path}
          target="_top"
        >
          Open Alice's detail in Tasklane
        </a>
      </nav>

      <section :if={@excerpt}>
        {@excerpt}
      </section>

      <section :if={!@excerpt} data-testid="tasklane-fixture-unavailable">
        <h1>Tasklane audit data unavailable</h1>
        <p>
          The known Alice seed could not be loaded. This is a preview data issue, not an empty audit result.
        </p>
        <a href="/storybook/user_flows/support_investigation" target="_top">
          Return to the investigation
        </a>
      </section>
    </main>
    """
  end
end
