defmodule Sigra.Install.UpgradeRepoTargetTest do
  use ExUnit.Case, async: true

  alias Sigra.Test.InstallFixture

  @tag :tmp_dir
  test "explicit target overrides both generated configurations and detects drift", %{
    tmp_dir: tmp
  } do
    app = Path.join(tmp, "upg_target")
    config = Path.join(app, "config")
    File.mkdir_p!(config)

    File.write!(
      Path.join(config, "config.exs"),
      "import Config\nimport_config \"\#{config_env()}.exs\"\n"
    )

    for env <- ~w(dev test),
        do:
          File.write!(
            Path.join(config, "#{env}.exs"),
            "import Config\nconfig :upg_target, UpgTarget.Repo, hostname: \"localhost\"\n"
          )

    target = [hostname: "127.0.0.1", port: 55482]
    assert :ok = InstallFixture.configure_upgrade_repo!(app, target)
    assert :ok = InstallFixture.verify_upgrade_repo!(app, target)

    File.write!(
      Path.join(config, "test.exs"),
      "\nconfig :upg_target, UpgTarget.Repo, port: 5432\n",
      [:append]
    )

    assert_raise RuntimeError, ~r/does not match/, fn ->
      InstallFixture.verify_upgrade_repo!(app, target)
    end
  end

  test "invalid and absent targets fail before touching files" do
    for target <- [
          nil,
          [],
          [hostname: "", port: 55482],
          [hostname: "localhost", port: 0],
          [hostname: "localhost", port: "55482"]
        ] do
      assert_raise ArgumentError, fn ->
        InstallFixture.configure_upgrade_repo!("/nonexistent", target)
      end
    end
  end
end
