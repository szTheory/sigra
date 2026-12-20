defmodule ExampleWeb.Storybook.ReproduceUserIssue do
  @moduledoc false

  use PhoenixStorybook.Story, :example

  alias ExampleWeb.Storybook.FlowDraft

  @impl true
  def doc,
    do:
      "Alice reports a problem that only occurs in her account. An authorized support operator needs to reproduce it in her view and return to the investigation."

  # Build note: show verification, the impersonation indicator and exit, and the
  # restored investigation. Include the recovery path when recent verification
  # expires.
  @impl true
  def render(assigns) do
    FlowDraft.render(
      assigns,
      [
        "Confirm Alice’s account and the issue she reported.",
        "Verify your identity and start impersonation.",
        "Follow Alice’s steps while the impersonation indicator is visible.",
        "End impersonation and return to the investigation.",
        "Check that the audit history shows the start and end of the session."
      ]
    )
  end
end
