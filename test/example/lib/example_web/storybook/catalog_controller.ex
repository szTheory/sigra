if Application.compile_env(:example, :storybook_review, false) do
  defmodule ExampleWeb.Storybook.CatalogController do
    @moduledoc false

    use ExampleWeb, :controller

    alias ExampleWeb.Storybook.Review
    alias PhoenixStorybook.StoryEntry

    def index(conn, _params) do
      catalog =
        for %{path: path, name: name, index: index} = entry <- Review.flat_list(),
            path != "" do
          %{path: path, name: name, index: index, story: is_struct(entry, StoryEntry)}
        end

      json(conn, catalog)
    end
  end
end
