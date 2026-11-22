defmodule Sigra.Planning.Phase272GeneratedAuthInventoryTest do
  use ExUnit.Case, async: true

  @root Path.expand("../../..", __DIR__)
  @phase Path.join(@root, ".planning/phases/272-generated-auth-inventory-and-sign-in")
  @inventory Path.join(@phase, "272-AUTH-INVENTORY.md")
  @evidence_path Path.join(@phase, "272-AUTH-EVIDENCE.json")
  @golden_router Path.join(
                   @root,
                   "test/fixtures/install_golden/tree/lib/sigra_install_golden_tmp_web/router.ex"
                 )

  # Mirrors Mix.Tasks.Sigra.Install.build_binding/4 and the installer test
  # binding contract in test/sigra/install/features/core_test.exs.
  @binding [
    otp_app: :my_app,
    context_alias: "Accounts",
    context_module: "MyApp.Accounts",
    schema_module: "MyApp.Accounts.User",
    schema_alias: "User",
    table_name: "users",
    web_module: "MyAppWeb",
    app_module: "MyApp",
    app_name: "MyApp",
    from_email: "noreply@example.com",
    log_in_url: "/users/log_in",
    reset_password_url: "http://localhost:4000/users/reset-password",
    settings_url: "http://localhost:4000/users/settings",
    repo_module: "MyApp.Repo",
    binary_id: true,
    adapter: :postgres
  ]

  @installer_defaults [
    live: true,
    api: false,
    jwt: false,
    binary_id: true,
    organizations: true,
    passkeys: true,
    admin: true
  ]

  @tag :auth_inventory_topology
  test "passkey options topology matches the enabled injection and installed-host golden router" do
    evidence = evidence_for!("AUTH-SOURCE-PASSKEY-OPTIONS")
    inventory = File.read!(@inventory)
    enabled_opts = @installer_defaults

    passkey_routes = rendered_routes(enabled_opts, Sigra.Install.Features.Passkeys)
    golden_routes = @golden_router |> File.read!() |> routes_from_source()

    assert Sigra.Install.Features.Passkeys.enabled?(enabled_opts)

    assert route =
             Enum.find(
               passkey_routes,
               &(&1.method == "POST" and &1.path == "/users/log_in/passkey/options")
             )

    assert route.action == ":passkey_authentication_options"
    assert route.controller == "SessionController"
    assert route.scope_alias == "MyAppWeb"
    assert Enum.any?(golden_routes, &same_route?(&1, route))

    injection = passkeys_router_injection(enabled_opts)

    assert injection =~
             "pipe_through [:browser, :require_passkeys_capability, :redirect_if_user_is_authenticated]"

    assert evidence["type"] == "source_contract"
    assert inventory =~ "`POST /users/log_in/passkey/options`"
    assert inventory =~ "GH-PASSKEY-OPTIONS-27201"
    assert inventory =~ "EXAMPLE-PASSKEY-OPTIONS"
  end

  @tag :auth_inventory_topology
  test "passkeys-off omits the options route and mismatched evidence cannot qualify" do
    off_opts = Keyword.put(@installer_defaults, :passkeys, false)
    off_routes = rendered_routes(off_opts, Sigra.Install.Features.Passkeys)
    receipt = evidence_for!("GH-PASSKEY-OPTIONS-27201")
    expected_config = evidence_config(@installer_defaults)

    refute Sigra.Install.Features.Passkeys.enabled?(off_opts)

    refute Enum.any?(
             off_routes,
             &(&1.method == "POST" and &1.path == "/users/log_in/passkey/options")
           )

    assert qualifies_generated_host?(receipt, expected_config)

    wrong_config =
      Map.put(receipt, "configuration", Map.put(receipt["configuration"], "passkeys", false))

    wrong_type = Map.put(receipt, "type", "example_app")
    refute qualifies_generated_host?(wrong_config, expected_config)
    refute qualifies_generated_host?(wrong_type, expected_config)
  end

  defp rendered_routes(opts, feature) do
    if feature.enabled?(opts) do
      feature.injections(binding_for(opts))
      |> Enum.filter(&String.ends_with?(&1.target, "router.ex"))
      |> Enum.flat_map(&routes_from_source(&1.content))
    else
      []
    end
  end

  defp passkeys_router_injection(opts) do
    Sigra.Install.Features.Passkeys.injections(binding_for(opts))
    |> Enum.find(&(&1.marker == "# Sigra passkeys" and String.ends_with?(&1.target, "router.ex")))
    |> Map.fetch!(:content)
  end

  defp binding_for(opts) do
    opts = Keyword.merge(@installer_defaults, opts)

    @binding
    |> Keyword.put(:opts, opts)
    |> Keyword.put(:live, Keyword.fetch!(opts, :live))
    |> Keyword.put(:api, Keyword.fetch!(opts, :api) or Keyword.fetch!(opts, :jwt))
    |> Keyword.put(:jwt, Keyword.fetch!(opts, :jwt))
    |> Keyword.put(:organizations?, Keyword.fetch!(opts, :organizations))
    |> Keyword.put(:passkeys?, Keyword.fetch!(opts, :passkeys))
    |> Keyword.put(:admin?, Keyword.fetch!(opts, :admin))
  end

  defp routes_from_source(source) do
    source
    |> Code.string_to_quoted!()
    |> collect_routes([])
  end

  defp collect_routes({:scope, _, [path, scope_alias, options]}, scopes) when is_binary(path) do
    body = Keyword.fetch!(options, :do)
    collect_routes(body, scopes ++ [{path, scope_alias_name(scope_alias)}])
  end

  defp collect_routes({:scope, _, [path, options]}, scopes) when is_binary(path) do
    body = Keyword.fetch!(options, :do)
    collect_routes(body, scopes ++ [{path, nil}])
  end

  defp collect_routes({verb, _, [path, controller, action | _]}, scopes)
       when verb in [:get, :post, :put, :patch, :delete, :live] and is_binary(path) do
    [
      %{
        method: verb |> Atom.to_string() |> String.upcase(),
        path: normalize_route(scopes, path),
        controller: Macro.to_string(controller),
        action: Macro.to_string(action),
        scope_alias: scopes |> List.last() |> scope_name()
      }
    ]
  end

  defp collect_routes({_key, value}, scopes), do: collect_routes(value, scopes)

  defp collect_routes({_, _, args}, scopes) when is_list(args),
    do: Enum.flat_map(args, &collect_routes(&1, scopes))

  defp collect_routes(nodes, scopes) when is_list(nodes),
    do: Enum.flat_map(nodes, &collect_routes(&1, scopes))

  defp collect_routes(_, _scopes), do: []

  defp normalize_route(scopes, path) do
    parts = Enum.map(scopes, &elem(&1, 0)) ++ [path]
    "/" <> (parts |> Enum.flat_map(&String.split(&1, "/", trim: true)) |> Enum.join("/"))
  end

  defp scope_alias_name({:__aliases__, _, _} = alias_ast), do: Macro.to_string(alias_ast)
  defp scope_alias_name(_alias_or_options), do: nil

  defp scope_name(nil), do: nil
  defp scope_name({_path, name}), do: name

  defp same_route?(left, right) do
    Enum.all?(
      [:method, :path, :controller, :action],
      &(Map.fetch!(left, &1) == Map.fetch!(right, &1))
    )
  end

  defp evidence_config(opts) do
    Map.new([:live, :api, :jwt, :organizations, :passkeys, :admin], fn key ->
      {Atom.to_string(key), Keyword.fetch!(opts, key)}
    end)
  end

  defp evidence_for!(id) do
    @evidence_path
    |> File.read!()
    |> Jason.decode!()
    |> Map.fetch!("evidence")
    |> Enum.find(&(&1["id"] == id))
    |> case do
      nil -> flunk("missing evidence ID #{id}")
      evidence -> evidence
    end
  end

  defp qualifies_generated_host?(evidence, expected_config) do
    evidence["type"] == "generated_host_browser" and
      evidence["configuration"] == expected_config and
      evidence["fixture"]["kind"] == "fresh_generated_host" and
      evidence["result"]["status"] == "pass" and
      is_integer(evidence["result"]["exit_code"]) and
      String.match?(evidence["source"]["revision"] || "", ~r/^[0-9a-f]{40}$/) and
      evidence["proof_location"] != nil
  end
end
