defmodule ExampleWeb.Storybook.OrganizationAccess do
  @moduledoc false

  use PhoenixStorybook.Story, :example

  alias ExampleWeb.Storybook.FlowDraft

  @impl true
  def doc,
    do:
      "Alice asks why she can’t access Acme Corp. Morgan, an Acme admin, checks her membership and decides whether to hand the issue off to platform support."

  # Build note: show the member detail and audit in Acme scope, plus the generic
  # access-denied state for a global link.
  @impl true
  def render(assigns) do
    FlowDraft.render(
      assigns,
      [
        "Start in Acme Corp and find Alice in Users.",
        "Check her membership and role.",
        "Review the audit history available within Acme.",
        "Check the permission boundary on a global link and identify what to hand off."
      ]
    )
  end
end
