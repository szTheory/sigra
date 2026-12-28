defmodule ExampleWeb.Storybook.RecentOrganizationsTopBar do
  @moduledoc false

  use ExampleWeb.Storybook.TopBarPreview, scenario: :recent, title: "Recent organizations top bar"

  @impl true
  def doc,
    do:
      "A support operator returns to Global after reviewing Beta Labs, Acme Corp, and the Leeds warehouse."
end
