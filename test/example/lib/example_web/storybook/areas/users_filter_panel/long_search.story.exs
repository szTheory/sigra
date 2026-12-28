defmodule ExampleWeb.Storybook.UsersFilterPanelLongSearch do
  @moduledoc false

  use ExampleWeb.Storybook.AreaStory,
    area: :users_filter_panel,
    scenario: :long_search,
    title: "Tasklane users filter panel · Long Email Search"

  @impl true
  def doc,
    do:
      "A long, plus-addressed email fills the Search field and shows its removable active filter."
end
