defmodule ExampleWeb.Storybook.ReviewRoutes do
  @moduledoc false
  @storybook_review_enabled Application.compile_env(:example, :storybook_review, false)

  defmacro routes do
    if @storybook_review_enabled do
      {session_name, session_options, route_options} =
        apply(ExampleWeb.Storybook.Review, :route_contract!, [])

      {iframe_session_name, iframe_session_options, iframe_route_options} =
        apply(ExampleWeb.Storybook.Review, :iframe_route_contract!, [])

      session_options =
        Keyword.put(session_options, :on_mount, [
          {ExampleWeb.UserAuth, :ensure_authenticated},
          {ExampleWeb.Storybook.Review, :ensure_global_admin},
          PhoenixStorybook.Mount
        ])

      iframe_session_options =
        iframe_session_options
        |> Keyword.put(:root_layout, {ExampleWeb.Layouts, :root})
        |> Keyword.put(:on_mount, [
          {ExampleWeb.UserAuth, :ensure_authenticated},
          {ExampleWeb.Storybook.Review, :ensure_global_admin},
          PhoenixStorybook.Mount
        ])

      quote do
        pipeline :storybook_assets_browser do
          plug :fetch_session
          plug :fetch_live_flash
          plug :protect_from_forgery
          plug :put_secure_browser_headers
          plug :fetch_current_scope
        end

        pipeline :storybook_assets_static do
          plug Plug.Static,
            at: "/admin/storybook/assets",
            from: :phoenix_storybook,
            only: ~w(css fonts favicon),
            gzip: true
        end

        scope "/admin/storybook", alias: false, as: false do
          pipe_through [
            :storybook_assets_browser,
            :require_authenticated,
            :admin_global,
            :storybook_assets_static
          ]

          get "/assets/js-:md5", PhoenixStorybook.JSAssets, :js, as: :storybook_asset
          get "/assets/iframejs-:md5", PhoenixStorybook.JSAssets, :iframejs, as: :storybook_asset

          get "/assets/*asset",
              PhoenixStorybook.AssetNotFoundController,
              :asset,
              as: :storybook_asset
        end

        scope "/admin/storybook", alias: false, as: false do
          pipe_through [:browser, :require_authenticated, :admin_global]

          live_session unquote(iframe_session_name),
                       unquote(Macro.escape(iframe_session_options)) do
            live "/iframe/*story",
                 PhoenixStorybook.Story.ComponentIframeLive,
                 :story_iframe,
                 unquote(Macro.escape(iframe_route_options))
          end

          live_session unquote(session_name), unquote(Macro.escape(session_options)) do
            live "/", PhoenixStorybook.StoryLive, :root, unquote(Macro.escape(route_options))

            live "/*story",
                 PhoenixStorybook.StoryLive,
                 :story,
                 unquote(Macro.escape(route_options))
          end
        end
      end
    else
      quote do
        :ok
      end
    end
  end
end

if Application.compile_env(:example, :storybook_review, false) do
  defmodule ExampleWeb.Storybook.Review do
    @moduledoc false

    @expected_version "1.5.0"
    @root_path "/admin/storybook"
    @assets_path "#{@root_path}/assets"
    @live_socket_path "/live"
    @session_name :admin_storybook
    @iframe_session_name :admin_storybook_iframe

    Code.ensure_loaded!(PhoenixStorybook.Router)

    case Application.ensure_loaded(:phoenix_storybook) do
      :ok ->
        :ok

      {:error, reason} ->
        raise "Phoenix Storybook route contract mismatch: could not load package application: #{inspect(reason)}"
    end

    @storybook_version Application.spec(:phoenix_storybook, :vsn) |> to_string()

    if @storybook_version != @expected_version do
      raise "Phoenix Storybook route contract mismatch: expected version #{@expected_version}, found #{@storybook_version}"
    end

    unless function_exported?(PhoenixStorybook.Router, :__options__, 4) do
      raise "Phoenix Storybook route contract mismatch: Router.__options__/4 is unavailable"
    end

    use PhoenixStorybook,
      otp_app: :example,
      content_path: Path.dirname(__ENV__.file),
      compilation_mode: :eager

    @doc false
    def route_contract!, do: route_options_contract!(@session_name, :root)

    @doc false
    def iframe_route_contract!,
      do: route_options_contract!(@iframe_session_name, :root_iframe)

    defp route_options_contract!(session_name, root_layout) do
      options = [
        application_router: ExampleWeb.Router,
        backend_module: __MODULE__,
        as: :storybook,
        csrf: true,
        live_socket_path: @live_socket_path,
        assets_path: @assets_path
      ]

      result =
        apply(PhoenixStorybook.Router, :__options__, [
          options,
          @root_path,
          session_name,
          root_layout
        ])

      validate_route_options!(result, session_name, root_layout)
    rescue
      error ->
        raise "Phoenix Storybook route contract mismatch for #{@expected_version}: #{Exception.message(error)}"
    end

    @doc false
    def on_mount(:ensure_global_admin, params, session, socket) do
      case Sigra.LiveView.AdminScope.on_mount(
             [mode: :global, policy: Example.SigraAdminPolicy, login_path: "/users/log_in"],
             params,
             session,
             socket
           ) do
        {:cont, socket} ->
          {:cont, socket}

        {:halt, socket} ->
          redirect_for_denial(socket)
      end
    end

    defp validate_route_options!(
           {session_name, session_options, route_options} = result,
           session_name,
           root_layout
         )
         when is_list(session_options) and is_list(route_options) do
      expected_session =
        {PhoenixStorybook.Router, :__session__,
         [
           __MODULE__,
           @live_socket_path,
           @assets_path,
           @root_path,
           nil,
           true
         ]}

      expected_private = %{
        live_socket_path: @live_socket_path,
        backend_module: __MODULE__,
        application_router: ExampleWeb.Router,
        assets_path: @assets_path,
        csp_nonce_assign_key: nil,
        csrf: true
      }

      valid_session? =
        Keyword.get(session_options, :root_layout) == {PhoenixStorybook.LayoutView, root_layout} and
          Keyword.get(session_options, :on_mount) == PhoenixStorybook.Mount and
          Keyword.get(session_options, :session) == expected_session

      valid_routes? =
        Keyword.get(route_options, :private) == expected_private and
          Keyword.get(route_options, :as) == :storybook

      if valid_session? and valid_routes? do
        {elem(result, 0), session_options, route_options}
      else
        raise_contract_error!("Router.__options__/4 output shape changed")
      end
    end

    defp validate_route_options!(_result, _session_name, _root_layout) do
      raise_contract_error!("Router.__options__/4 output shape changed")
    end

    defp raise_contract_error!(message) do
      raise "Phoenix Storybook route contract mismatch for #{@expected_version}: #{message}"
    end

    defp redirect_for_denial(socket) do
      if socket.assigns[:sigra_redirect_to] do
        socket = clear_admin_sentinels(socket)
        {:halt, Phoenix.LiveView.redirect(socket, to: "/users/log_in")}
      else
        socket =
          socket
          |> clear_admin_sentinels()
          |> Phoenix.LiveView.put_flash(:error, "You don't have access to that admin area.")
          |> Phoenix.LiveView.redirect(to: "/app")

        {:halt, socket}
      end
    end

    defp clear_admin_sentinels(socket) do
      assigns =
        Map.drop(socket.assigns, [
          :sigra_redirect_to,
          :sigra_admin_forbidden,
          :sigra_not_found
        ])

      %{socket | assigns: assigns}
    end
  end
end
