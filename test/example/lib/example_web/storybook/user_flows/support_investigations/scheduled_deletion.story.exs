defmodule ExampleWeb.Storybook.ScheduledDeletion do
  @moduledoc false

  use PhoenixStorybook.Story, :example

  alias ExampleWeb.Storybook.FlowDraft

  @impl true
  def doc,
    do:
      "Frank asks why his account is marked for deletion. A support operator needs to confirm what was scheduled and explain what happens next."

  # Build note: start with Frank's scheduled-deletion case. Check whether the
  # detail screen gives enough information to explain timing and next steps.
  @impl true
  def render(assigns) do
    FlowDraft.render(
      assigns,
      [
        "Find Frank and confirm the deletion state.",
        "Check whether the scheduled date and audit history answer his question.",
        "Identify the appropriate next step or handoff."
      ]
    )
  end
end
