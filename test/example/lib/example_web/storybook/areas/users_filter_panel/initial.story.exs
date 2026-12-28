defmodule ExampleWeb.Storybook.UsersFilterPanelInitial do
  @moduledoc false

  use ExampleWeb.Storybook.AreaStory,
    area: :users_filter_panel,
    scenario: :initial,
    title: "Tasklane users filter panel preview"

  @impl true
  def doc, do: "Users search with no filters and the advanced fields collapsed."
end
