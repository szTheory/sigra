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
    assert_route_order!()
    assert_package_contract!()
    assert_global_admin_mount!()
    assert_unauthenticated_redirect!()
    assert_organization_admin_redirect!()
    :ok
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
      ExampleWeb.Storybook.Review.route_contract!()

    {:admin_storybook_iframe, iframe_session_options, iframe_route_options} =
      ExampleWeb.Storybook.Review.iframe_route_contract!()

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

  defp assert_global_admin_mount! do
    socket = socket(current_scope("platform-admin+storybook@demo.tasklane.test"))

    {:cont, socket} =
      ExampleWeb.Storybook.Review.on_mount(:ensure_global_admin, %{}, %{}, socket)

    %Sigra.Admin.Scope{mode: :global} = socket.assigns.admin_scope
    assert_no_sentinels!(socket)
  end

  defp assert_unauthenticated_redirect! do
    socket = socket(nil)

    {:halt, socket} =
      ExampleWeb.Storybook.Review.on_mount(:ensure_global_admin, %{}, %{}, socket)

    assert_redirect!(socket, "/users/log_in")
    assert_no_sentinels!(socket)
  end

  defp assert_organization_admin_redirect! do
    socket = socket(current_scope("morgan@demo.tasklane.test"))

    {:halt, socket} =
      ExampleWeb.Storybook.Review.on_mount(:ensure_global_admin, %{}, %{}, socket)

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
