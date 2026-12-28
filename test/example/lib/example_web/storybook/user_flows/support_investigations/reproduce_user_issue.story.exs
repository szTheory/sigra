defmodule ExampleWeb.Storybook.ReproduceUserIssue do
  @moduledoc false

  use PhoenixStorybook.Story, :example

  alias ExampleWeb.Storybook.FlowDraft
  alias ExampleWeb.Storybook.Flows

  @impl true
  def doc, do: Flows.pointer(:flow_reproduce_user_issue)

  # Build note: show verification, the impersonation indicator and exit, and the
  # restored investigation. Include the recovery path when recent verification
  # expires.
  @impl true
  def render(assigns) do
    FlowDraft.render(assigns, Flows.step_instructions(:flow_reproduce_user_issue))
  end
end
