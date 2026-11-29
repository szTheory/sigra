defmodule ExampleWeb.Storybook.UsersFilterPanelApplied do
  @moduledoc false

  use ExampleWeb.Storybook.AreaStory,
    area: :users_filter_panel,
    scenario: :applied,
    title: "Tasklane users filter panel · Several Filters Applied"

  @impl true
  def doc,
    do:
      "Alice’s email, confirmed status, Acme membership and a registration date range all constrain the search."
end
