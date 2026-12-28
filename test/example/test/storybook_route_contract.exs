defmodule StorybookRouteContract do
  @routes [
    "/storybook/assets/js-:md5",
    "/storybook/assets/iframejs-:md5",
    "/storybook/assets/catalog.json",
    "/storybook/assets/*asset",
    "/storybook/iframe/*story",
    "/storybook",
    "/storybook/*story"
  ]

  def run! do
    case expected_state!() do
      :enabled ->
        assert_enabled!()

      :disabled ->
        assert_disabled!()
    end

    :ok
  end

  defp expected_state! do
    case System.get_env("SIGRA_STORYBOOK_EXPECT_ENABLED") do
      "1" ->
        :enabled

      "0" ->
        :disabled

      nil ->
        if(Application.get_env(:example, :storybook_review, false), do: :enabled, else: :disabled)

      value ->
        raise ArgumentError,
              "SIGRA_STORYBOOK_EXPECT_ENABLED must be 0 or 1, got #{inspect(value)}"
    end
  end

  defp assert_enabled! do
    assert_route_order!()
    assert_package_contract!()
    assert_compiled_live_route_metadata!()
    assert_production_status_mark_story!()

    assert!(
      Code.ensure_loaded?(ExampleWeb.Storybook.Tasklane),
      "enabled build did not compile the guarded Tasklane fixture module"
    )
  end

  defp assert_disabled! do
    storybook_paths =
      ExampleWeb.Router.__routes__()
      |> Enum.filter(&String.starts_with?(&1.path, "/storybook"))
      |> Enum.map(& &1.path)

    assert!(
      Application.get_env(:example, :storybook_review, false) == false,
      "Storybook review must be disabled"
    )

    assert!(storybook_paths == [], "disabled build registered Storybook review routes")

    assert!(
      !Code.ensure_loaded?(ExampleWeb.Storybook.Review),
      "disabled build loaded the Storybook backend"
    )

    assert!(
      !Code.ensure_loaded?(ExampleWeb.Storybook.Tasklane),
      "disabled build compiled the guarded Tasklane fixture module"
    )

    product_users_route =
      ExampleWeb.Router.__routes__()
      |> Enum.find(&(&1.path == "/admin/users"))

    assert!(
      not is_nil(product_users_route),
      "disabled build lost the mounted product Users route"
    )
  end

  defp assert_route_order! do
    paths =
      ExampleWeb.Router.__routes__()
      |> Enum.filter(&String.starts_with?(&1.path, "/storybook"))
      |> Enum.map(& &1.path)

    assert!(paths == @routes, "Storybook routes are missing, out of order, or include extras")
  end

  defp assert_package_contract! do
    {:storybook_review, session_options, route_options} =
      apply(ExampleWeb.Storybook.Review, :route_contract!, [])

    {:storybook_review_iframe, iframe_session_options, iframe_route_options} =
      apply(ExampleWeb.Storybook.Review, :iframe_route_contract!, [])

    assert!(
      Keyword.get(session_options, :root_layout) == {PhoenixStorybook.LayoutView, :root},
      "Storybook must preserve the package root layout"
    )

    assert!(Keyword.get(route_options, :as) == :storybook, "Storybook route helper changed")

    assert!(
      Keyword.get(iframe_session_options, :root_layout) ==
        {PhoenixStorybook.LayoutView, :root_iframe},
      "Storybook must preserve the package iframe layout"
    )

    assert!(
      Keyword.get(iframe_route_options, :as) == :storybook,
      "Storybook iframe helper changed"
    )
  end

  defp assert_compiled_live_route_metadata! do
    expected_session =
      {PhoenixStorybook.Router, :__session__,
       [
         ExampleWeb.Storybook.Review,
         "/live",
         "/storybook/assets",
         "/storybook",
         nil,
         true
       ]}

    routes = [
      {
        "/storybook",
        PhoenixStorybook.StoryLive,
        :root,
        :storybook_review,
        {PhoenixStorybook.LayoutView, :root}
      },
      {
        "/storybook/*story",
        PhoenixStorybook.StoryLive,
        :story,
        :storybook_review,
        {PhoenixStorybook.LayoutView, :root}
      },
      {
        "/storybook/iframe/*story",
        PhoenixStorybook.Story.ComponentIframeLive,
        :story_iframe,
        :storybook_review_iframe,
        {ExampleWeb.Layouts, :storybook_root}
      }
    ]

    Enum.each(routes, fn {path, expected_view, expected_action, expected_name, expected_layout} ->
      route =
        ExampleWeb.Router.__routes__()
        |> Enum.find(&(&1.path == path))
        |> required_route!()

      assert!(
        route.plug == Phoenix.LiveView.Plug and route.plug_opts == expected_action,
        "compiled route plug/action mismatch for #{path}"
      )

      {actual_view, actual_action, route_options, live_view_metadata} =
        get_in(route, [:metadata, :phoenix_live_view])

      assert!(
        {actual_view, actual_action} == {expected_view, expected_action},
        "compiled LiveView module/action mismatch for #{path}"
      )

      assert!(
        route_options ==
          [action: expected_action, router: ExampleWeb.Router, as: :storybook],
        "compiled LiveView route options changed for #{path}"
      )

      assert!(
        live_view_metadata.name == expected_name,
        "compiled LiveView session name changed for #{path}"
      )

      extra = live_view_metadata.extra

      assert!(
        extra.root_layout == expected_layout,
        "compiled root layout changed for #{path}"
      )

      assert!(
        extra.session == expected_session,
        "stock signed-compatible Phoenix Storybook session MFA/options changed for #{path}"
      )

      actual_mounts = Enum.map(extra.on_mount, & &1.id)

      expected_mounts =
        case expected_name do
          :storybook_review ->
            [{PhoenixStorybook.Mount, :default}, {ExampleWeb.Storybook.FolderIndex, :default}]

          :storybook_review_iframe ->
            [{PhoenixStorybook.Mount, :default}]
        end

      assert!(
        actual_mounts == expected_mounts,
        "catalog must mount without user or admin authentication for #{path}"
      )
    end)
  end

  defp assert_production_status_mark_story! do
    {module, name, 1} =
      apply(ExampleWeb.Storybook.StatusMark, :function, [])
      |> Function.info()
      |> Keyword.take([:module, :name, :arity])
      |> then(&{&1[:module], &1[:name], &1[:arity]})

    assert!(
      module == Sigra.Admin.Components and name == :status_mark,
      "the component story must call the production status_mark/1 function"
    )
  end

  defp required_route!(nil), do: raise(ArgumentError, "required Storybook route is absent")
  defp required_route!(route), do: route

  defp assert!(true, _message), do: :ok
  defp assert!(_condition, message), do: raise(ArgumentError, message)
end

:ok = StorybookRouteContract.run!()
IO.puts("Storybook route contract passed")
