defmodule ExampleWeb.Storybook.SuspectedCompromise do
  @moduledoc false

  use PhoenixStorybook.Story, :example

  alias ExampleWeb.Storybook.FlowDraft

  @impl true
  def doc,
    do:
      "Alice reports a sign-in she doesn’t recognize. A platform support operator checks what the account activity can explain and ends the sessions that may be compromised."

  @impl true
  def render(assigns) do
    FlowDraft.render(
      assigns,
      [
        "Find Alice and confirm the account.",
        "Compare recent sign-ins with what Alice reported.",
        "Review active sessions and decide whether to revoke one or all.",
        "Confirm which sessions will end.",
        "Verify which sessions remain."
      ],
      "Reuse Users and User Audit. Add a fixture with multiple sessions, the revoke confirmations, and the session list after revocation."
    )
  end
end
