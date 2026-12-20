defmodule ExampleWeb.Storybook.BlockedSignIn do
  @moduledoc false

  use PhoenixStorybook.Story, :example

  alias ExampleWeb.Storybook.FlowDraft

  @impl true
  def doc,
    do:
      "Dave can’t sign in after repeated attempts. A support operator needs to tell him what will happen when the lockout ends and whether he still needs to confirm his email."

  @impl true
  def render(assigns) do
    FlowDraft.render(
      assigns,
      [
        "Find Dave and confirm the account.",
        "Check the lockout and email confirmation states.",
        "Review the reported attempts against the audit history.",
        "Work out what Dave needs to do once the lockout ends."
      ],
      "Reuse Dave’s locked case. Show how support distinguishes an active lockout from an unconfirmed email, and check what guidance the detail screen gives for each."
    )
  end
end
