defmodule ExampleWeb.Storybook.SupportControls do
  @moduledoc false

  use PhoenixStorybook.Story, :example

  alias ExampleWeb.Storybook.Tasklane

  @impl true
  def doc, do: "Dense production Users results with one clearly labeled display-only long name."

  @impl true
  def mount(_params, _session, socket) do
    case Tasklane.preview_users(:dense) do
      {:ok, preview} -> {:ok, Phoenix.Component.assign(socket, :preview, preview)}
      {:error, _reason} -> {:ok, Phoenix.Component.assign(socket, :preview, nil)}
    end
  end

  @impl true
  def handle_event("toggle_filters", _params, %{assigns: %{preview: nil}} = socket),
    do: {:noreply, socket}

  def handle_event("toggle_filters", _params, socket) do
    {:noreply,
     Phoenix.Component.update(socket, :preview, fn preview ->
       update_in(preview.users_assigns.filters_open?, &(!&1))
     end)}
  end

  @impl true
  def render(assigns) do
    case assigns.preview do
      %{users_assigns: user_assigns} ->
        rendered = Tasklane.users_render(user_assigns)
        assigns = Phoenix.Component.assign(assigns, :users_rendered, rendered)

        ~H"""
        <main
          id="tasklane-support-controls-story"
          data-testid="tasklane-support-controls-story"
          class="sg-stack sg-stack--4"
        >
          <h1>Support controls and results</h1>
          <p>
            Dense results use nine real allowlisted demo accounts. Alice's display name is lengthened only in this preview to check wrapping; her stored identity and mounted route stay unchanged.
          </p>
          <nav class="sg-cluster sg-cluster--2" aria-label="Support control specimens">
            <a href={Tasklane.story_path(:status)}>Review the production status mark</a>
            <a href={Tasklane.story_path(:users)}>Return to Alice's filtered Users preview</a>
            <a href="#tasklane-dense-results">Dense results</a>
            <a href="#tasklane-long-identity">Long identity</a>
            <a href={Tasklane.story_path(:zoe)} target="_top">Sparse activity</a>
          </nav>
          <section id="tasklane-dense-results" data-testid="tasklane-dense-results">
            <h2>Dense results</h2>
            <h3 id="tasklane-long-identity">Long identity</h3>
            <p>
              Alice's display name is lengthened only here to check wrapping; her stored identity and mounted route stay unchanged.
            </p>
            {@users_rendered}
          </section>
        </main>
        """

      _ ->
        ~H"""
        <main data-testid="tasklane-fixture-unavailable">
          <h1>Support controls data unavailable</h1>
          <p>
            The allowlisted demo accounts could not be loaded. This is a preview data issue, not an empty search.
          </p>
          <a href="/admin/storybook/support_investigation">Return to the investigation</a>
        </main>
        """
    end
  end
end
