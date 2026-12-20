defmodule ExampleWeb.Storybook.UserSessionsScreen do
  @moduledoc false

  use ExampleWeb.Storybook.SessionsScreenPreview,
    scenario: :sessions,
    title: "Tasklane active sessions preview"

  @impl true
  def doc,
    do:
      "Alice's three active sessions rendered by the production User Sessions screen, including both revoke controls. This preview is local: the mounted /admin/users/:id/sessions route performs real revocation."
end
