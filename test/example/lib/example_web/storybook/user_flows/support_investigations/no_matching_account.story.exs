defmodule ExampleWeb.Storybook.NoMatchingAccount do
  @moduledoc false

  use PhoenixStorybook.Story, :example

  alias ExampleWeb.Storybook.FlowDraft

  @impl true
  def doc,
    do:
      "Support searches for Alice after a sign-in report and gets no results. The operator needs to rule out a typo or an active filter before asking for a different address."

  # Build note: use No Matches and Filtered Results to show the recovery as a
  # short branch of Sign-in Investigation.
  @impl true
  def render(assigns) do
    FlowDraft.render(
      assigns,
      [
        "Search for the address Alice provided.",
        "Check the current organization, query, and active filters.",
        "Correct the search and confirm the recovered result."
      ]
    )
  end
end
