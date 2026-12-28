defmodule ExampleWeb.Storybook.QuickFilters do
  @moduledoc false

  use PhoenixStorybook.Story, :example

  alias Sigra.Admin.Live.UsersIndexLive

  @impl true
  def doc, do: "The Users filters for account and sign-in states."

  @impl true
  def container, do: {:iframe, title: "Tasklane quick filters preview"}

  @impl true
  def render(assigns) do
    ~H"""
    <div class="sg-container sg-admin-content">
      <UsersIndexLive.quick_filters params={%{"mfa" => "true", "needs_review" => "true"}} />
    </div>
    """
  end
end
