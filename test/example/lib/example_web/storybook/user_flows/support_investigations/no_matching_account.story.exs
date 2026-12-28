defmodule ExampleWeb.Storybook.NoMatchingAccount do
  @moduledoc false

  use PhoenixStorybook.Story, :example

  alias ExampleWeb.Storybook.FlowDraft
  alias ExampleWeb.Storybook.Flows

  @impl true
  def doc, do: Flows.pointer(:flow_no_matching_account)

  # Build note: use No Matches and Filtered Results to show the recovery as a
  # short branch of Sign-in Investigation.
  @impl true
  def render(assigns) do
    FlowDraft.render(assigns, Flows.step_instructions(:flow_no_matching_account))
  end
end
