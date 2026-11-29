defmodule ExampleWeb.Storybook.SixOrganizationsTopBar do
  @moduledoc false

  use ExampleWeb.Storybook.TopBarPreview, scenario: :six, title: "Six organizations top bar"

  @impl true
  def doc,
    do:
      "A new customer joins. The support team can now search for a name or slug in the scope menu."
end
