defmodule ExampleWeb.Storybook.FiveOrganizationsTopBar do
  @moduledoc false

  use ExampleWeb.Storybook.TopBarPreview, scenario: :five, title: "Five organizations top bar"

  @impl true
  def doc, do: "The support team can scan all five customer organizations in the scope menu."
end
