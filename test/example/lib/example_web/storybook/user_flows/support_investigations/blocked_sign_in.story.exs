defmodule ExampleWeb.Storybook.BlockedSignIn do
  @moduledoc false

  use PhoenixStorybook.Story, :example

  alias ExampleWeb.Storybook.FlowDraft
  alias ExampleWeb.Storybook.Flows

  @impl true
  def doc, do: Flows.pointer(:flow_blocked_sign_in)

  # Build note: reuse Dave's locked case and show how support separates an active
  # lockout from an unconfirmed email, and check what guidance the detail screen
  # gives for each.
  @impl true
  def render(assigns) do
    FlowDraft.render(assigns, Flows.step_instructions(:flow_blocked_sign_in))
  end
end
