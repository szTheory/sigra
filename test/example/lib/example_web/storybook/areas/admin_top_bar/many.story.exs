defmodule ExampleWeb.Storybook.ManyOrganizationsTopBar do
  @moduledoc false

  use ExampleWeb.Storybook.TopBarPreview, scenario: :many, title: "Many organizations top bar"

  @impl true
  def doc,
    do:
      "A support operator looks up a warehouse among 19 customer organizations. Search for Atlas to distinguish two branches, Westgate to reach an entry beyond the first page, or a name that’s missing."
end
