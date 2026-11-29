defmodule ExampleWeb.Storybook.AuditActivity do
  @moduledoc false

  use PhoenixStorybook.Story, :example

  alias ExampleWeb.Storybook.Tasklane

  @impl true
  def doc,
    do: "Production audit rows showing actor, subject and outcome in Alice’s investigation."

  @impl true
  def container, do: {:iframe, title: "Tasklane audit activity preview"}

  @impl true
  def mount(_params, _session, socket) do
    preview =
      case Tasklane.preview_case(:alice) do
        {:ok, preview} -> preview
        {:error, _reason} -> nil
      end

    {:ok, Phoenix.Component.assign(socket, :preview, preview)}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <main class="sg-container sg-admin-content sg-stack sg-stack--4">
      <Tasklane.audit_excerpt :if={@preview} {Map.take(@preview, [:projection])} />
      <p :if={!@preview} data-testid="tasklane-fixture-unavailable">Audit fixture unavailable.</p>
      <a class="sg-btn sg-btn--secondary sg-btn--sm" href={Tasklane.story_path(:audit)} target="_top">
        Open the User Audit screen preview
      </a>
    </main>
    """
  end
end
