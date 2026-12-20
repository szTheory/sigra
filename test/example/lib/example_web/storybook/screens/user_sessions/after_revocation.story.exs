defmodule ExampleWeb.Storybook.UserSessionsAfterRevocation do
  @moduledoc false

  use ExampleWeb.Storybook.SessionsScreenPreview,
    scenario: :after_revocation,
    title: "Tasklane sessions after revocation preview"

  @impl true
  def doc,
    do:
      "What Alice sees once the sessions have ended: no active sessions, and every device has to sign in again."
end
