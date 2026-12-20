defmodule ExampleWeb.Storybook.UserDetail do
  @moduledoc false

  use PhoenixStorybook.Story, :example

  alias ExampleWeb.Storybook.Tasklane

  @impl true
  def container, do: {:iframe, title: "Tasklane identity and activity preview"}

  @impl true
  def doc, do: "Alice's production-rendered identity, state and recent audit excerpt."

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
        preview -> Tasklane.detail_excerpt(Map.put(preview, :__changed__, nil))
      end

    assigns = Phoenix.Component.assign(assigns, :excerpt, excerpt)

    ~H"""
    <main
      id="tasklane-user-detail-story"
      data-testid="tasklane-user-detail-story"
      class="sg-container sg-admin-content sg-stack sg-stack--4"
    >
      <h1 class="sg-page-title">Alice: user detail</h1>
      <p>
        This read-only excerpt uses the seeded Alice identity, current Acme membership and production status/audit components.
      </p>

      <nav :if={@preview} class="sg-cluster sg-cluster--2" aria-label="Alice detail destinations">
        <a id="tasklane-detail-return" href={@preview && @preview.projection.users_path} target="_top">
          Return to Alice's filtered Users result
        </a>
        <a
          id="tasklane-detail-open-mounted"
          href={@preview && @preview.projection.detail_path}
          target="_top"
        >
          Open Alice's mounted detail in Tasklane
        </a>
        <a
          id="tasklane-detail-open-audit"
          href={@preview && @preview.projection.audit_path}
          target="_top"
        >
          Open Alice's mounted audit in Tasklane
        </a>
      </nav>

      <section :if={@excerpt}>
        {@excerpt}
      </section>

      <section :if={!@excerpt} data-testid="tasklane-fixture-unavailable">
        <h2>Tasklane detail data unavailable</h2>
        <p>
          The known Alice seed could not be loaded. The mounted route remains the place to review access.
        </p>
        <a href="/storybook/user_flows/support_investigations/sign_in_investigation" target="_top">
          Return to the investigation
        </a>
      </section>
    </main>
    """
  end
end
