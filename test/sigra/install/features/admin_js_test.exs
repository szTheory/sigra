defmodule Sigra.Install.Features.AdminJsTest do
  use ExUnit.Case, async: false

  alias Sigra.Test.InstallFixture

  @moduletag timeout: 180_000
  @moduletag :scaffold

  @admin_start_marker "// Sigra admin hooks:start"
  @admin_end_marker "// Sigra admin hooks:end"
  @admin_import ~s(import "./admin_hooks")
  @admin_spread "...(window.SigraAdminHooks || {})"
  @passkey_hooks_spread "...PasskeyHooks"
  @passkey_start_marker "// Sigra passkeys:start"
  @standard_app_js """
  import "phoenix_html"
  import { Socket } from "phoenix"
  import { LiveSocket } from "phoenix_live_view"
  import topbar from "../vendor/topbar"
  import { hooks as colocatedHooks } from "phoenix-colocated/my_app"

  const csrfToken = document.querySelector("meta[name='csrf-token']").getAttribute("content")
  const liveSocket = new LiveSocket("/live", Socket, {
    longPollFallbackMs: 2500,
    params: { _csrf_token: csrfToken },
    hooks: { ...colocatedHooks },
  })

  topbar.config({ barColors: { 0: "#29d" }, shadowColor: "rgba(0, 0, 0, .3)" })
  window.addEventListener("phx:page-loading-start", _info => topbar.show(300))
  window.addEventListener("phx:page-loading-stop", _info => topbar.hide())
  liveSocket.connect()
  window.liveSocket = liveSocket
  """

  describe "mix sigra.install admin app.js wiring" do
    test "ships the hook file and merges the admin spread into the standard app.js" do
      %{app_dir: app_dir} = setup_tmp_app_with_standard_app_js!()

      assert {:ok, _stdout} = InstallFixture.run_sigra_install(app_dir, ["--no-passkeys"])

      app_js = InstallFixture.read_asset_file(app_dir, "js/app.js")
      admin_hooks = InstallFixture.read_asset_file(app_dir, "js/admin_hooks.js")

      assert count_occurrences(app_js, @admin_start_marker) == 1
      assert count_occurrences(app_js, @admin_end_marker) == 1
      assert count_occurrences(app_js, @admin_import) == 1
      assert count_occurrences(app_js, @admin_spread) == 1
      assert count_occurrences(app_js, "hooks: {") == 1

      # The spread is not undefined: the copied module assigns ThemeSwitch onto
      # window.SigraAdminHooks, so the spread value carries it.
      assert admin_hooks =~ "window.SigraAdminHooks = {"
      assert admin_hooks =~ "ThemeSwitch: ThemeSwitch"
    end

    test "rerunning install keeps a single admin marker block and one hooks key" do
      %{app_dir: app_dir} = setup_tmp_app_with_standard_app_js!()

      assert {:ok, _stdout} = InstallFixture.run_sigra_install(app_dir, ["--no-passkeys"])
      assert {:ok, _stdout} = InstallFixture.run_sigra_install(app_dir, ["--no-passkeys"])

      app_js = InstallFixture.read_asset_file(app_dir, "js/app.js")

      assert count_occurrences(app_js, @admin_start_marker) == 1
      assert count_occurrences(app_js, @admin_end_marker) == 1
      assert count_occurrences(app_js, @admin_import) == 1
      assert count_occurrences(app_js, @admin_spread) == 1
      assert count_occurrences(app_js, "hooks: {") == 1
    end

    test "default install carries both admin and passkey spreads with exactly one hooks key" do
      %{app_dir: app_dir} = setup_tmp_app_with_standard_app_js!()

      assert {:ok, _stdout} = InstallFixture.run_sigra_install(app_dir, [])

      app_js = InstallFixture.read_asset_file(app_dir, "js/app.js")

      assert app_js =~ @passkey_hooks_spread
      assert app_js =~ @admin_spread
      assert count_occurrences(app_js, "hooks: {") == 1
      assert count_occurrences(app_js, @passkey_start_marker) == 1
      assert count_occurrences(app_js, @admin_start_marker) == 1
    end

    test "a later passkeys install on an admin-only host auto-injects and keeps the admin spread" do
      %{app_dir: app_dir} = setup_tmp_app_with_standard_app_js!()

      assert {:ok, _stdout} = InstallFixture.run_sigra_install(app_dir, ["--no-passkeys"])

      app_js_before = InstallFixture.read_asset_file(app_dir, "js/app.js")
      assert app_js_before =~ @admin_spread
      refute app_js_before =~ @passkey_start_marker

      assert {:ok, stdout} = InstallFixture.run_sigra_install(app_dir, ["--passkeys"])

      app_js = InstallFixture.read_asset_file(app_dir, "js/app.js")

      refute stdout =~ "could not safely edit `assets/js/app.js`"
      assert app_js =~ @passkey_hooks_spread
      assert app_js =~ @admin_spread
      assert count_occurrences(app_js, "hooks: {") == 1
      assert count_occurrences(app_js, @passkey_start_marker) == 1
    end

    test "leaves a non-standard app.js untouched and prints exact manual instructions" do
      %{app_dir: app_dir} = setup_tmp_app!()

      custom_app_js = """
      import "phoenix_html"
      import { Socket } from "phoenix"
      import topbar from "../vendor/topbar"

      const socket = new Socket("/socket", {})
      socket.connect()

      window.topbar = topbar
      """

      :ok = InstallFixture.write_asset_file(app_dir, "js/app.js", custom_app_js)

      assert {:ok, stdout} = InstallFixture.run_sigra_install(app_dir, ["--no-passkeys"])

      assert InstallFixture.read_asset_file(app_dir, "js/app.js") == custom_app_js
      assert stdout =~ @admin_import
      assert stdout =~ @admin_spread
    end
  end

  defp setup_tmp_app! do
    {:ok, fixture} = InstallFixture.setup_tmp_app_without_install(app_name: unique_app_name())
    fixture
  end

  defp setup_tmp_app_with_standard_app_js! do
    fixture = setup_tmp_app!()
    :ok = InstallFixture.write_asset_file(fixture.app_dir, "js/app.js", @standard_app_js)
    fixture
  end

  defp unique_app_name do
    "sigra_admin_js_#{System.unique_integer([:positive])}"
  end

  defp count_occurrences(contents, needle) do
    contents
    |> String.split(needle)
    |> length()
    |> Kernel.-(1)
  end
end
