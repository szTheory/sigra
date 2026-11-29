defmodule Sigra.Install.TemplateRenderTest do
  @moduledoc """
  D-06.1 regression guard for Phase 24.

  Walks every `.ex` template under
  `priv/templates/sigra.install/organizations/` and verifies:

  1. `EEx.eval_file/2` renders the file without raising.
  2. The rendered content parses as valid Elixir via
     `Code.string_to_quoted/1`.

  This catches the DEF-18-01 bug class (HEEx inside EEx causing
  `CompileError: undefined variable "assigns"`) in a fast, narrow
  unit test that does NOT require the full `InstallFixture` harness.
  """
  use ExUnit.Case, async: true

  @moduletag :install

  # Fixture binding matches `lib/mix/tasks/sigra.install.ex:97-119` plus
  # `migration_timestamps: %{}` added by `lib/sigra/install/runner.ex:60`.
  @render_binding [
    web_module: "FixtureAppWeb",
    app_module: "FixtureApp",
    context_module: "FixtureApp.Accounts",
    context_alias: "Accounts",
    schema_module: "FixtureApp.Accounts.User",
    schema_alias: "User",
    table_name: "users",
    app_name: "FixtureApp",
    otp_app: :fixture_app,
    from_email: "noreply@example.com",
    log_in_url: "/users/log_in",
    repo_module: "FixtureApp.Repo",
    binary_id: true,
    live: true,
    api: false,
    jwt: false,
    organizations?: true,
    passkeys?: true,
    adapter: :postgres,
    auth_prefix: "auth",
    reset_password_url: "http://localhost:4000/users/reset-password",
    settings_url: "http://localhost:4000/users/settings",
    opts: [
      live: true,
      api: false,
      jwt: false,
      binary_id: true,
      organizations: true,
      passkeys: true
    ],
    migration_timestamps: %{}
  ]

  describe "organizations/**/*.ex templates" do
    for path <- Path.wildcard("priv/templates/sigra.install/organizations/**/*.ex") do
      @path path

      test "renders and parses: #{@path}" do
        content =
          try do
            EEx.eval_file(@path, @render_binding)
          rescue
            e ->
              flunk(
                "EEx.eval_file raised for #{@path}: #{inspect(e)}\n" <>
                  "Usual cause: HEEx `<%= ... %>` inside a `~H\"\"\"` heredoc where EEx sees `@assigns` first. " <>
                  "Fix by lifting the case into Elixir and using `{...}` curly-brace HEEx interpolation."
              )
          end

        assert is_binary(content), "expected binary, got #{inspect(content)}"

        assert {:ok, _ast} = Code.string_to_quoted(content, file: @path),
               "rendered content of #{@path} is not valid Elixir"
      end
    end
  end

  test "core auth renders the grace-period magic-link gate used by generated copies" do
    template_path = "priv/templates/sigra.install/core/auth.ex"
    rendered = EEx.eval_file(template_path, @render_binding)
    assert {:ok, _ast} = Code.string_to_quoted(rendered, file: template_path)

    eligibility = fn source ->
      Regex.run(
        ~r/^  defp recovery_account_eligible\?\(user, "magic_link"\) do.*?^  defp recovery_account_eligible\?\(user, _context\),\n    do: is_nil\(Map.get\(user, :deleted_at\)\)/ms,
        source
      )
    end

    rendered_gate = eligibility.(rendered)
    assert rendered_gate != nil

    assert rendered_gate ==
             eligibility.(File.read!("test/example/lib/example/accounts.ex"))

    assert rendered_gate ==
             eligibility.(
               File.read!(
                 "test/fixtures/install_golden/tree/lib/sigra_install_golden_tmp/accounts.ex"
               )
             )
  end

  test "passkey migration golden copy matches the current installer template" do
    template_path = "priv/templates/sigra.install/passkeys/create_user_passkeys.exs"

    rendered =
      EEx.eval_file(
        template_path,
        Keyword.put(@render_binding, :repo_module, "SigraInstallGoldenTmp.Repo")
      )

    golden_path =
      "test/fixtures/install_golden/tree/priv/repo/migrations/TIMESTAMP_create_user_passkeys.exs"

    assert File.read!(golden_path) == rendered
  end

  test "no-organizations core audit migration still includes the effective-user column" do
    template_path = "priv/templates/sigra.install/core/create_audit_events.exs"
    organizations_enabled = EEx.eval_file(template_path, @render_binding)

    organizations_disabled =
      EEx.eval_file(template_path, Keyword.put(@render_binding, :organizations?, false))

    refute organizations_enabled =~ "add :effective_user_id, :binary_id"
    assert organizations_disabled =~ "add :effective_user_id, :binary_id"
  end

  test "settings password forms clear submitted values after successful changes" do
    template_path = "priv/templates/sigra.install/core/settings_live.ex"
    rendered = EEx.eval_file(template_path, @render_binding)

    golden_path =
      "test/fixtures/install_golden/tree/lib/sigra_install_golden_tmp_web/live/settings_live.ex"

    assert {:ok, _ast} = Code.string_to_quoted(rendered, file: template_path)

    for source <- [rendered, File.read!(golden_path)] do
      assert source =~ ~s(phx-hook=".ClearPasswordForm")
      assert source =~ ~s(name=".ClearPasswordForm")
      assert source =~ ~s|this.handleEvent("sigra:clear-password-form", () => {|
      assert source =~ ~s|this.el.querySelector("form")|
      assert length(Regex.scan(~r/push_event\("sigra:clear-password-form"/, source)) == 2
    end
  end
end
