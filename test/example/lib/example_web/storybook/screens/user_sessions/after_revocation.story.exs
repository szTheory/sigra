defmodule ExampleWeb.Storybook.UserSessionsAfterRevocation do
  @moduledoc false

  use ExampleWeb.Storybook.SessionsScreenPreview,
    scenario: :after_revocation,
    title: "Tasklane sessions after revocation preview"

  @impl true
  def doc,
    do:
      "The production empty-session state once the unrecognized device has been removed. This preview is local: the mounted /admin/users/:id/sessions route performs real revocation."
end
