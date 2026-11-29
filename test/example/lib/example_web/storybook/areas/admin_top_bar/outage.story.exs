defmodule ExampleWeb.Storybook.UnavailableOrganizationDirectoryTopBar do
  @moduledoc false

  use ExampleWeb.Storybook.TopBarPreview,
    scenario: :outage,
    title: "Organization directory unavailable top bar"

  @impl true
  def doc,
    do:
      "Tasklane stays in Global while organization lookup is unavailable. Open the scope control to see the error and retry action."
end
