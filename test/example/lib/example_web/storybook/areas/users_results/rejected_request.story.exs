defmodule ExampleWeb.Storybook.UsersResultsRejectedRequest do
  @moduledoc false

  use ExampleWeb.Storybook.AreaStory,
    area: :users_results,
    scenario: :rejected_request,
    title: "Tasklane users results · Request Rejected"

  @impl true
  def doc do
    "A saved Users link specifies an invalid page size. The results area explains the problem and offers a reset."
  end
end
