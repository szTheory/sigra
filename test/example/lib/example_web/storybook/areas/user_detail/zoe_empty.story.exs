defmodule ExampleWeb.Storybook.ZoeEmpty do
  @moduledoc false

  use PhoenixStorybook.Story, :example

  alias ExampleWeb.Storybook.Tasklane

  @impl true
  def container, do: {:iframe, title: "Tasklane empty user detail preview"}

  @impl true
  def doc,
    do:
      "Zoe's account with nothing recorded yet: no sessions, identities, or activity. Compare with a search that finds nobody."

  @impl true
  def mount(_params, _session, socket) do
    case Tasklane.preview_case(:zoe) do
      {:ok, preview} -> {:ok, Phoenix.Component.assign(socket, :preview, preview)}
      {:error, _reason} -> {:ok, Phoenix.Component.assign(socket, :preview, nil)}
    end
  end

  @impl true
  def render(assigns), do: Tasklane.named_detail_story(assigns, :zoe)
end
