defmodule ExampleWeb.Storybook.ScheduledDeletion do
  @moduledoc false

  use PhoenixStorybook.Story, :example

  alias ExampleWeb.Storybook.FlowDraft
  alias ExampleWeb.Storybook.Flows

  @impl true
  def doc, do: Flows.pointer(:flow_scheduled_deletion)

  # Build note: start with Frank's scheduled-deletion case. Check whether the
  # detail screen gives enough information to explain timing and next steps.
  @impl true
  def render(assigns) do
    FlowDraft.render(assigns, Flows.step_instructions(:flow_scheduled_deletion))
  end
end
