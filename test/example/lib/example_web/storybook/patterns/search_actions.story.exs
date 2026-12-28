defmodule ExampleWeb.Storybook.SearchActions do
  @moduledoc false

  use PhoenixStorybook.Story, :example

  alias ExampleWeb.Storybook.Tasklane
  alias Sigra.Admin.Live.UsersIndexLive

  @impl true
  def doc, do: "Edit or clear Alice’s email in the search field."

  @impl true
  def container, do: {:iframe, title: "Tasklane search actions preview"}

  @impl true
  def mount(_params, _session, socket) do
    preview =
      case Tasklane.preview_users(:alice) do
        {:ok, preview} -> preview
        {:error, _reason} -> nil
      end

    {:ok, Phoenix.Component.assign(socket, :preview, preview)}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div :if={@preview} class="sg-container sg-admin-content">
      <form id="storybook-search-actions" phx-update="ignore">
        <UsersIndexLive.search_actions
          admin_scope={@preview.admin_scope}
          current_params={@preview.users_assigns.current_params}
        >
          <:clear>
            <button type="reset" class="sg-btn sg-btn--ghost">Clear</button>
          </:clear>
        </UsersIndexLive.search_actions>
        <script>
          {
            const form = document.currentScript.closest("form");
            const query = form.elements.namedItem("q");
            const initialQuery = query.value;
            // Display the example query on load. Clear resets to the empty default.
            query.defaultValue = "";
            query.value = initialQuery;
            form.addEventListener("submit", (event) => event.preventDefault());
          }
        </script>
      </form>
    </div>
    <p :if={!@preview} class="sg-container">This preview couldn't load its sample data.</p>
    """
  end
end
