defmodule ExampleWeb.Storybook.ReviewRoutes do
  @moduledoc false
  @storybook_review_enabled Application.compile_env(:example, :storybook_review, false)

  defmacro routes do
    if @storybook_review_enabled do
      {session_name, session_options, route_options} =
        apply(ExampleWeb.Storybook.Review, :route_contract!, [])

      {iframe_session_name, iframe_session_options, iframe_route_options} =
        apply(ExampleWeb.Storybook.Review, :iframe_route_contract!, [])

      iframe_session_options =
        Keyword.put(iframe_session_options, :root_layout, {ExampleWeb.Layouts, :storybook_root})

      quote do
        @support_investigation_path "/storybook/user_flows/support_investigations"
        @storybook_review_redirects %{
          ["storybook", "support_investigation"] =>
            "#{@support_investigation_path}/sign_in_investigation",
          ["storybook", "user_flows", "support_investigation"] =>
            "#{@support_investigation_path}/sign_in_investigation",
          ["storybook", "user_flows", "suspected_compromise"] =>
            "#{@support_investigation_path}/suspected_compromise",
          ["storybook", "user_flows", "blocked_sign_in"] =>
            "#{@support_investigation_path}/blocked_sign_in",
          ["storybook", "user_flows", "organization_access"] =>
            "#{@support_investigation_path}/organization_access",
          ["storybook", "user_flows", "reproduce_user_issue"] =>
            "#{@support_investigation_path}/reproduce_user_issue",
          ["storybook", "user_flows", "no_matching_account"] =>
            "#{@support_investigation_path}/no_matching_account",
          ["storybook", "user_flows", "scheduled_deletion"] =>
            "#{@support_investigation_path}/scheduled_deletion",
          ["storybook", "areas", "support_controls"] => "/storybook/screens/users/dense_results",
          ["storybook", "areas", "user_health", "rejected_request"] =>
            "/storybook/screens/users/invalid_link",
          ["storybook", "areas", "users_filter_panel", "rejected_request"] =>
            "/storybook/screens/users/invalid_link"
        }

        defp redirect_old_storybook_review(%{method: "GET", path_info: path} = conn, _opts) do
          case Map.fetch(@storybook_review_redirects, path) do
            {:ok, destination} ->
              destination =
                if conn.query_string == "",
                  do: destination,
                  else: destination <> "?" <> conn.query_string

              conn
              |> Phoenix.Controller.redirect(to: destination)
              |> Plug.Conn.halt()

            :error ->
              conn
          end
        end

        defp redirect_old_storybook_review(conn, _opts), do: conn

        pipeline :storybook_browser do
          plug :fetch_session
          plug :fetch_live_flash
          plug :protect_from_forgery
          plug :put_secure_browser_headers
          plug :redirect_old_storybook_review
        end

        pipeline :storybook_review_static do
          plug Plug.Static,
            at: "/storybook/assets",
            from: {:example, "priv/static/storybook/assets"},
            only: ~w(review.css review.js workbench.css),
            headers: [{"cross-origin-resource-policy", "same-origin"}]
        end

        pipeline :storybook_assets_static do
          plug Plug.Static,
            at: "/storybook/assets",
            from: :phoenix_storybook,
            only: ~w(css fonts favicon),
            gzip: true
        end

        scope "/storybook", alias: false, as: false do
          pipe_through [:storybook_review_static, :storybook_browser, :storybook_assets_static]

          get "/assets/js-:md5", PhoenixStorybook.JSAssets, :js, as: :storybook_asset
          get "/assets/iframejs-:md5", PhoenixStorybook.JSAssets, :iframejs, as: :storybook_asset
          get "/assets/catalog.json", ExampleWeb.Storybook.CatalogController, :index

          get "/assets/*asset",
              PhoenixStorybook.AssetNotFoundController,
              :asset,
              as: :storybook_asset
        end

        scope "/storybook", alias: false, as: false do
          pipe_through :storybook_browser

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
    @root_path "/storybook"
    @assets_path "#{@root_path}/assets"
    @live_socket_path "/live"
    @session_name :storybook_review
    @iframe_session_name :storybook_review_iframe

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

    require ExampleWeb.Storybook.AreaStory
    require ExampleWeb.Storybook.PrimitiveFrame
    require ExampleWeb.Storybook.TopBarPreview

    use PhoenixStorybook,
      otp_app: :example,
      content_path: Path.dirname(__ENV__.file),
      css_path: "/storybook/assets/review.css",
      js_path: "/storybook/assets/review.js",
      theme_path: "/storybook/assets/workbench.css",
      title: "Sigra Admin",
      color_mode: true,
      color_mode_sandbox_light_class: "sg-storybook-light",
      color_mode_sandbox_dark_class: "sg-storybook-dark",
      compilation_mode: :eager

    @doc false
    def route_contract! do
      {name, session, route} = route_options_contract!(@session_name, :root)

      session =
        Keyword.update!(session, :on_mount, &[&1, ExampleWeb.Storybook.FolderIndex])

      {name, session, route}
    end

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
  end
end
