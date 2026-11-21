defmodule StorybookRouteContract do
  @routes [
    "/admin/storybook/assets/js-:md5",
    "/admin/storybook/assets/iframejs-:md5",
    "/admin/storybook/assets/*asset",
    "/admin/storybook/iframe/*story",
    "/admin/storybook",
    "/admin/storybook/*story"
  ]

  @synthetic_id "00000000-0000-4000-8000-000000000001"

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
    assert_actual_root_layouts!()
    assert_production_status_mark_story!()
    assert_global_admin_mount!()
    assert_unauthenticated_redirect!()
    assert_organization_admin_redirect!()
  end

  defp assert_disabled! do
    storybook_paths =
      ExampleWeb.Router.__routes__()
      |> Enum.filter(&String.starts_with?(&1.path, "/admin/storybook"))
      |> Enum.map(& &1.path)

    assert!(
      Application.get_env(:example, :storybook_review, false) == false,
      "Storybook review must be disabled"
    )

    assert!(storybook_paths == [], "disabled build registered Storybook review routes")

    assert!(
      !Code.ensure_loaded?(ExampleWeb.Storybook.Review),
      "disabled build loaded Storybook review hooks"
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
      |> Enum.filter(&String.starts_with?(&1.path, "/admin/storybook"))
      |> Enum.map(& &1.path)

    assert!(paths == @routes, "Storybook routes are missing, out of order, or include extras")
  end

  defp assert_package_contract! do
    {:admin_storybook, session_options, route_options} =
      apply(ExampleWeb.Storybook.Review, :route_contract!, [])

    {:admin_storybook_iframe, iframe_session_options, iframe_route_options} =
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

  defp assert_actual_root_layouts! do
    iframe_route =
      ExampleWeb.Router.__routes__()
      |> Enum.find(&(&1.path == "/admin/storybook/iframe/*story"))
      |> required_route!()

    catalog_route =
      ExampleWeb.Router.__routes__()
      |> Enum.find(&(&1.path == "/admin/storybook"))
      |> required_route!()

    {PhoenixStorybook.Story.ComponentIframeLive, :story_iframe, _route_opts, iframe_metadata} =
      get_in(iframe_route, [:metadata, :phoenix_live_view])

    {_catalog_module, _catalog_action, _route_opts, catalog_metadata} =
      get_in(catalog_route, [:metadata, :phoenix_live_view])

    assert!(
      get_in(iframe_metadata, [:extra, :root_layout]) == {ExampleWeb.Layouts, :root},
      "the Users iframe must use the product root layout"
    )

    assert!(
      get_in(catalog_metadata, [:extra, :root_layout]) ==
        {PhoenixStorybook.LayoutView, :root},
      "the native Storybook catalog root layout must remain unchanged"
    )

    expected_mounts = [
      {ExampleWeb.UserAuth, :ensure_authenticated},
      {ExampleWeb.Storybook.Review, :ensure_global_admin},
      {PhoenixStorybook.Mount, :default}
    ]

    actual_mounts =
      get_in(iframe_metadata, [:extra, :on_mount])
      |> Enum.map(& &1.id)

    assert!(actual_mounts == expected_mounts, "the iframe mount order changed")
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

  defp assert_global_admin_mount! do
    socket = socket(current_scope("platform-admin+storybook@demo.tasklane.test"))

    {:cont, socket} =
      apply(ExampleWeb.Storybook.Review, :on_mount, [:ensure_global_admin, %{}, %{}, socket])

    %Sigra.Admin.Scope{mode: :global} = socket.assigns.admin_scope
    assert_no_sentinels!(socket)
  end

  defp assert_unauthenticated_redirect! do
    socket = socket(nil)

    {:halt, socket} =
      apply(ExampleWeb.Storybook.Review, :on_mount, [:ensure_global_admin, %{}, %{}, socket])

    assert_redirect!(socket, "/users/log_in")
    assert_no_sentinels!(socket)
  end

  defp assert_organization_admin_redirect! do
    socket = socket(current_scope("morgan@demo.tasklane.test"))

    {:halt, socket} =
      apply(ExampleWeb.Storybook.Review, :on_mount, [:ensure_global_admin, %{}, %{}, socket])

    assert_redirect!(socket, "/app")
    assert_no_sentinels!(socket)
  end

  defp current_scope(email) do
    %Example.Accounts.Scope{
      user: %Example.Accounts.User{id: @synthetic_id, email: email}
    }
  end

  defp socket(current_scope) do
    %Phoenix.LiveView.Socket{
      assigns: %{current_scope: current_scope, flash: %{}, __changed__: %{}}
    }
  end

  defp assert_redirect!(socket, destination) do
    assert!(
      match?({:redirect, %{to: ^destination}}, socket.redirected),
      "expected a generic redirect to #{destination}, received #{inspect(socket.redirected)}"
    )
  end

  defp assert_no_sentinels!(socket) do
    sentinel_keys = [:sigra_redirect_to, :sigra_admin_forbidden, :sigra_not_found]

    assert!(
      Enum.all?(sentinel_keys, &(not Map.has_key?(socket.assigns, &1))),
      "Sigra authorization sentinels leaked into the halted socket"
    )
  end

  defp assert!(true, _message), do: :ok
  defp assert!(_condition, message), do: raise(ArgumentError, message)
end

:ok = StorybookRouteContract.run!()
IO.puts("Storybook route contract passed")
