defmodule ExampleWeb.Storybook.DaveLocked do
  @moduledoc false

  use PhoenixStorybook.Story, :example

  alias ExampleWeb.Storybook.Tasklane

  @impl true
  def container, do: {:iframe, title: "Tasklane locked account preview"}

  @impl true
  def doc, do: "Dave's account, locked after failed sign-ins, with his email still unconfirmed."

  @impl true
  def mount(_params, _session, socket) do
    case Tasklane.preview_case(:dave) do
      {:ok, preview} -> {:ok, Phoenix.Component.assign(socket, :preview, preview)}
      {:error, _reason} -> {:ok, Phoenix.Component.assign(socket, :preview, nil)}
    end
  end

  @impl true
  def render(assigns), do: Tasklane.named_detail_story(assigns, :dave)
end
