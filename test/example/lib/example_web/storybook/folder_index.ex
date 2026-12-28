if Application.compile_env(:example, :storybook_review, false) do
  defmodule ExampleWeb.Storybook.FolderIndex do
    @moduledoc false

    use ExampleWeb, :html

    import Phoenix.LiveView, only: [attach_hook: 4, push_event: 3, render_with: 2]

    alias PhoenixStorybook.{FolderEntry, StoryLive}

    def on_mount(:default, _params, _session, socket) do
      {:cont, attach_hook(socket, :folder_index, :handle_params, &handle_folder/3)}
    end

    defp handle_folder(params, _uri, socket) do
      folder =
        case params do
          %{"story" => parts} ->
            socket.assigns.backend_module.find_entry_by_path("/" <> Enum.join(parts, "/"))

          _ ->
            nil
        end

      case folder do
        %FolderEntry{} ->
          {:halt,
           socket
           |> assign(story: nil, story_path: folder.path, page_title: folder.name)
           |> assign(folder_index: folder, folder_entries: ordered_entries(folder), theme: nil)
           |> push_event("psb:close-sidebar", %{"id" => "#psb-sidebar"})
           |> render_with(&render/1)}

        _ ->
          if socket.assigns[:folder_index] do
            {:cont, socket |> assign(:folder_index, nil) |> render_with(&StoryLive.render/1)}
          else
            {:cont, socket}
          end
      end
    end

    defp ordered_entries(folder),
      do: Enum.sort_by(folder.entries, &{is_nil(&1.index), &1.index, &1.name})

    defp render(assigns) do
      ~H"""
      <section id="psb-story-live" class="sigra-folder-index" aria-labelledby="sigra-folder-title">
        <h1 id="sigra-folder-title">{@folder_index.name}</h1>
        <nav aria-label={"Browse #{@folder_index.name}"}>
          <ul>
            <li :for={entry <- @folder_entries}>
              <.link patch={@root_path <> entry.path}>
                {entry.name}
                <span :if={is_struct(entry, FolderEntry)}>Folder</span>
              </.link>
            </li>
          </ul>
        </nav>
      </section>
      """
    end
  end
end
