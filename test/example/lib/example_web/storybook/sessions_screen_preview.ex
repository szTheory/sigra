if Application.compile_env(:example, :storybook_review, false) do
  defmodule ExampleWeb.Storybook.SessionsScreenPreview do
    @moduledoc false

    use ExampleWeb, :html

    import ExampleWeb.Components.AdminShell, only: [admin_shell: 1]

    alias ExampleWeb.Storybook.Tasklane
    alias Sigra.Admin.Live.UserSessionsLive

    defmacro __using__(opts) do
      title = Keyword.fetch!(opts, :title)
      scenario = Keyword.fetch!(opts, :scenario)

      quote do
        use PhoenixStorybook.Story, :example

        alias ExampleWeb.Storybook.SessionsScreenPreview

        @impl true
        def container, do: {:iframe, title: unquote(title)}

        @impl true
        def mount(_params, _session, socket),
          do: SessionsScreenPreview.mount(socket, unquote(scenario))

        @impl true
        defdelegate render(assigns), to: SessionsScreenPreview

        @impl true
        def handle_event(event, params, socket),
          do: SessionsScreenPreview.handle_event(event, params, socket)
      end
    end

    def mount(socket, scenario) do
      case Tasklane.preview_case(preview_case(scenario)) do
        {:ok, preview} ->
          {:ok,
           assign(socket,
             preview: preview,
             confirm_action: initial_confirm(preview, scenario),
             page_title: "#{preview.detail.display_name} sessions"
           )}

        {:error, :seed_unavailable} ->
          {:ok, assign(socket, preview: nil, confirm_action: nil, page_title: "Sessions")}
      end
    end

    def render(assigns) do
      ~H"""
      <.admin_shell
        :if={@preview}
        storybook_preview
        admin_scope={@preview.admin_scope}
        current_scope={@preview.current_scope}
        page_title={@page_title}
        admin_breadcrumbs={Tasklane.sessions_breadcrumbs(@preview)}
      >
        {Tasklane.sessions_render(@preview, @confirm_action)}
      </.admin_shell>

      <main
        :if={!@preview}
        id="tasklane-user-sessions-story"
        data-testid="tasklane-user-sessions-story"
        class="sg-container sg-admin-content sg-stack sg-stack--4"
      >
        <section data-testid="tasklane-fixture-unavailable">
          <h1>Preview unavailable</h1>
          <p>
            This preview couldn't load its sample data, not an empty session list.
          </p>
          <a href="/storybook/user_flows/support_investigations/suspected_compromise" target="_top">
            Return to the investigation
          </a>
        </section>
      </main>
      """
    end

    # Preview interactions are local-only: the fixture assigns are edited in this
    # LiveView and never reach Sigra.Admin.Users.Actions, Sigra.Auth, or a repo
    # write. The mounted /admin/users/:id/sessions route performs real revocation.
    def handle_event(
          "open_revoke_session",
          %{"token" => _encoded},
          %{assigns: %{preview: nil}} = socket
        ),
        do: {:noreply, socket}

    def handle_event("open_revoke_session", %{"token" => encoded}, socket) do
      preview = socket.assigns.preview

      case Base.url_decode64(encoded, padding: false) do
        {:ok, token} ->
          {:noreply,
           assign(
             socket,
             :confirm_action,
             UserSessionsLive.confirm_action(preview.detail, :revoke_session, token)
           )}

        :error ->
          {:noreply, socket}
      end
    end

    def handle_event("open_revoke_all_sessions", _params, %{assigns: %{preview: nil}} = socket),
      do: {:noreply, socket}

    def handle_event("open_revoke_all_sessions", _params, socket) do
      preview = socket.assigns.preview

      {:noreply,
       assign(
         socket,
         :confirm_action,
         UserSessionsLive.confirm_action(preview.detail, :revoke_all_sessions)
       )}
    end

    def handle_event("cancel_confirm", _params, socket),
      do: {:noreply, assign(socket, :confirm_action, nil)}

    def handle_event("confirm_action", _params, %{assigns: %{preview: nil}} = socket),
      do: {:noreply, socket}

    def handle_event("confirm_action", _params, socket) do
      preview = socket.assigns.preview

      case socket.assigns.confirm_action do
        %{type: :revoke_session, token: token} ->
          sessions = Enum.reject(preview.detail.sessions, &(&1.hashed_token == token))

          {:noreply,
           assign(socket, preview: put_sessions(preview, sessions), confirm_action: nil)}

        %{type: :revoke_all_sessions} ->
          {:noreply, assign(socket, preview: put_sessions(preview, []), confirm_action: nil)}

        _ ->
          {:noreply, socket}
      end
    end

    def handle_event(_event, _params, socket), do: {:noreply, socket}

    defp preview_case(:after_revocation), do: :alice_sessions_after_revocation
    defp preview_case(_scenario), do: :alice_sessions

    defp initial_confirm(_preview, :sessions), do: nil
    defp initial_confirm(_preview, :after_revocation), do: nil

    defp initial_confirm(preview, :revoke_session),
      do: Tasklane.sessions_confirm_action(preview, :revoke_session)

    defp initial_confirm(preview, :revoke_all),
      do: Tasklane.sessions_confirm_action(preview, :revoke_all_sessions)

    defp put_sessions(preview, sessions) do
      detail = %{
        preview.detail
        | sessions: sessions,
          danger_zone: %{preview.detail.danger_zone | revoke_all_sessions?: sessions != []}
      }

      %{preview | detail: detail}
    end
  end
end
