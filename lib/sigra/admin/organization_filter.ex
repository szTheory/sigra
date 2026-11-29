defmodule Sigra.Admin.OrganizationFilter do
  @moduledoc false

  use Phoenix.LiveComponent

  alias Phoenix.LiveView.JS
  alias Sigra.Admin.OrganizationDirectory

  @suggestion_limit 5

  @impl true
  def update(assigns, socket) do
    reset? =
      socket.assigns[:value] != assigns.value or socket.assigns[:directory] != assigns.directory

    socket = assign(socket, assigns)

    {:ok,
     if(reset?,
       do: assign(socket, draft: assigns.value, suggestions: nil, restore_focus?: false),
       else: socket
     )}
  end

  @impl true
  def handle_event("open", _, %{assigns: %{restore_focus?: true}} = socket),
    do: {:noreply, assign(socket, :restore_focus?, false)}

  def handle_event("open", _, %{assigns: %{suggestions: nil, draft: draft}} = socket),
    do: {:noreply, load_suggestions(socket, draft)}

  def handle_event("suggest", %{"organization" => draft}, socket) when is_binary(draft) do
    {:noreply, load_suggestions(socket, String.slice(draft, 0, 255))}
  end

  def handle_event(
        "choose",
        %{"slug" => slug},
        %{assigns: %{suggestions: {:ok, matches, _}}} = socket
      ) do
    case Enum.find(matches, &(&1.slug == slug)) do
      nil ->
        {:noreply, socket}

      organization ->
        {:noreply,
         assign(socket, draft: organization.slug, suggestions: nil, restore_focus?: true)}
    end
  end

  def handle_event("dismiss", _, socket),
    do: {:noreply, assign(socket, suggestions: nil, restore_focus?: false)}

  def handle_event(_, _, socket), do: {:noreply, socket}

  defp load_suggestions(socket, draft) do
    %{directory: directory, admin_scope: scope} = socket.assigns
    only_slug = if match?(%{mode: :organization}, scope), do: scope.organization_slug
    suggestions = OrganizationDirectory.search(directory, scope, String.trim(draft), only_slug)
    assign(socket, draft: draft, suggestions: suggestions, restore_focus?: false)
  end

  @impl true
  def render(assigns) do
    assigns = assign(assigns, :suggestion_limit, @suggestion_limit)

    ~H"""
    <div id={@id} class="sg-field sg-organization-filter">
      <label for={"#{@id}-input"} class="sg-field-label">Organization</label>
      <input
        id={"#{@id}-input"}
        name="organization"
        type="text"
        value={@draft}
        placeholder="Name or slug"
        maxlength="255"
        autocomplete="off"
        class="sg-input"
        phx-focus="open"
        phx-click="open"
        phx-change="suggest"
        phx-debounce="200"
        phx-keydown="dismiss"
        phx-key="Escape"
        phx-target={@myself}
      />
      <div :if={@suggestions} class="sg-organization-filter__suggestions">
        <%= case @suggestions do %>
          <% {:ok, [], _} -> %>
            <p role="status" class="sg-muted sg-text-sm">
              {if String.trim(@draft) == "", do: "No organizations available.", else: "No organizations match."}
            </p>
          <% {:ok, matches, more?} -> %>
            <ul aria-label="Organization suggestions">
              <li :for={organization <- Enum.take(matches, @suggestion_limit)}>
                <button
                  type="button"
                  class="sg-organization-filter__option"
                  phx-click="choose"
                  phx-value-slug={organization.slug}
                  phx-target={@myself}
                >
                  <bdi>{organization.name}</bdi>
                  <bdi class="sg-organization-filter__slug">{organization.slug}</bdi>
                </button>
              </li>
            </ul>
            <p :if={more? or length(matches) > @suggestion_limit} role="status" class="sg-muted sg-text-sm">
              Type to narrow the list.
            </p>
          <% :unavailable -> %>
            <p role="status" class="sg-muted sg-text-sm">
              Suggestions are unavailable. You can still search by name or slug.
            </p>
        <% end %>
      </div>
      <span :if={@restore_focus?} id={"#{@id}-focus"} hidden phx-mounted={JS.focus(to: "##{@id}-input")} />
    </div>
    """
  end
end
