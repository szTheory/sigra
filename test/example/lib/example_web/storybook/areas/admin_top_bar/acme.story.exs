defmodule ExampleWeb.Storybook.AcmeTopBar do
  @moduledoc false

  use ExampleWeb.Storybook.TopBarPreview,
    scenario: :organization,
    title: "Tasklane Acme top bar preview"

  @impl true
  def doc,
    do:
      "A platform admin investigating Acme Corp can return to Global or switch directly to Beta Labs."
end
