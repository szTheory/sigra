defmodule ExampleWeb.Storybook.UserSessionsRevokeAllConfirmation do
  @moduledoc false

  use ExampleWeb.Storybook.SessionsScreenPreview,
    scenario: :revoke_all,
    title: "Tasklane revoke all sessions confirmation preview"

  @impl true
  def doc,
    do:
      "The confirmation for ending every session. Cancel leaves them alone; confirming ends them all. Trying them here changes only this preview."
end
