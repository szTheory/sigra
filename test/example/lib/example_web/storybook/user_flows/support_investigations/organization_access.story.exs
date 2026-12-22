defmodule ExampleWeb.Storybook.OrganizationAccess do
  @moduledoc false

  use PhoenixStorybook.Story, :example

  alias ExampleWeb.Storybook.FlowDraft
  alias ExampleWeb.Storybook.Flows

  @impl true
  def doc, do: Flows.pointer(:flow_org_admin)

  # Build note: show the member detail and audit in Acme scope, plus the generic
  # access-denied state for a global link.
  @impl true
  def render(assigns) do
    FlowDraft.render(assigns, Flows.step_instructions(:flow_org_admin))
  end
end
