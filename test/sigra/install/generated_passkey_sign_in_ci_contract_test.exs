defmodule Sigra.Install.GeneratedPasskeySignInCIContractTest do
  use ExUnit.Case, async: true

  @root Path.expand("../../..", __DIR__)

  test "required generated-host workflows still call the all acceptance target" do
    workflow = read(".github/workflows/ci.yml")
    job = section(workflow, "  generated_admin_playwright_smoke:\n", "  ci-gate:\n")
    job_header = job |> String.split("    services:\n") |> hd()

    assert job =~ "run: scripts/ci/admin-acceptance-smoke.sh --test all"
    refute job_header =~ "if:"

    ci_gate = section(workflow, "  ci-gate:\n", nil)

    needs =
      ci_gate |> String.split("    needs:\n") |> Enum.at(1) |> String.split("    if:") |> hd()

    assert needs =~ "- generated_admin_playwright_smoke"

    evidence = read(".github/workflows/green-04-evidence.yml")
    assert evidence =~ "run: scripts/ci/admin-acceptance-smoke.sh --test all"
  end

  test "passkeys-off all selects the admin-generated project and excludes passkeys-on" do
    script = read("scripts/ci/admin-acceptance-smoke.sh")
    all_target = section(script, "  all)\n", "  chrome)\n")

    assert all_target =~ "--project=admin-generated"
    assert all_target =~ "--grep-invert"
    assert all_target =~ "@generated-passkeys-on"
    assert all_target =~ "RUN_CONFIRMATION=true"
    assert script =~ "configuration=passkeys-off; playwright=--project=admin-generated"

    auth_target = section(script, "  auth)\n", "  errors)\n")
    assert auth_target =~ "generated auth shell communicates hierarchy"
  end

  test "all retains confirmation and revocation before invoking passkeys-on" do
    script = read("scripts/ci/admin-acceptance-smoke.sh")

    assert script =~ "configuration=passkeys-off; playwright=--project=generated-host-chromium"
    assert script =~ "--output test-results/generated-confirmation"
    assert script =~ "tests/generated-confirmation.spec.ts"
    assert script =~ "mix sigra.admin.revoke --email"
    assert script =~ "SIGRA_EXPECT_PLATFORM_DENIED=1"
    assert script =~ "-g \"revoked platform admin is denied\""
    assert script =~ "configuration=passkeys-off; playwright=--output test-results/revocation"

    passkeys_on_handoff =
      script
      |> String.split("if [[ \"${TEST_TARGET}\" == \"all\" ]]; then", parts: 2)
      |> List.last()

    assert passkeys_on_handoff =~ "stop_server"
    assert passkeys_on_handoff =~ "cd \"${SIGRA_REPO}\""

    assert passkeys_on_handoff =~
             "GITHUB_WORKSPACE=\"${SIGRA_REPO}\" scripts/ci/passkeys-default-smoke.sh --browser"

    assert script =~ "set -euo pipefail"
  end

  test "the passkeys-on runner uses the default enabled installer mode and exact tagged selection" do
    smoke = read("scripts/ci/passkeys-default-smoke.sh")

    assert smoke =~ "MIX_ENV=dev mix sigra.install Accounts User users --yes"
    refute smoke =~ "mix sigra.install Accounts User users --yes --no-passkeys"

    assert smoke =~
             "configuration=passkeys-on; playwright=--project=admin-generated --grep @generated-passkeys-on"

    assert smoke =~ ~S(local reporter="${PLAYWRIGHT_REPORTER:-list,html,junit}")

    assert smoke =~
             ~S(local junit_output="${SIGRA_PASSKEYS_JUNIT_OUTPUT_FILE:-${PLAYWRIGHT_DIR}/playwright-report/generated-passkeys-on-${RUN_ID}.xml}")

    spec = read("test/example/priv/playwright/tests/admin-generated.spec.ts")
    assert spec =~ "test.describe(\"@generated-passkeys-on\""
    assert spec =~ "generated passkey sign-in tries the untouched primary action"
  end

  test "non-browser passkeys smoke cleanup is scoped to the generated app" do
    smoke = read("scripts/ci/passkeys-default-smoke.sh")

    setup =
      smoke
      |> String.split(
        ~S(echo "==> passkeys-default: using Sigra repo at ${SIGRA_REPO}") <> "\n",
        parts: 2
      )
      |> Enum.at(1)
      |> String.split("\nrun_smoke\n", parts: 2)
      |> hd()

    assert setup =~ "else\n  mkdir -p -- \"${TMP_ROOT}\"\n  rm -rf -- \"${APP_DIR}\"\nfi"
    refute setup =~ ~S(rm -rf "${TMP_ROOT}")
  end

  test "generated-auth reflow requires a visible focus indicator" do
    helper = read("test/example/priv/playwright/helpers/generatedAuthSignIn.ts")

    assert helper =~ "Number.parseFloat(activeStyle.outlineWidth) > 0"
    assert helper =~ "colorHasVisibleAlpha(activeStyle.outlineColor)"
    assert helper =~ "hasVisibleBoxShadow(activeStyle.boxShadow, activeStyle.color)"
    assert helper =~ "geometry.some((value) => value !== 0)"
    assert helper =~ "hasGeometry && colorHasVisibleAlpha(color)"
    assert helper =~ "focusRingVisible: outlineVisible || boxShadowVisible"
  end

  defp read(path), do: File.read!(Path.join(@root, path))

  defp section(source, start_marker, nil) do
    source |> String.split(start_marker) |> Enum.at(1)
  end

  defp section(source, start_marker, end_marker) do
    source
    |> String.split(start_marker)
    |> Enum.at(1)
    |> String.split(end_marker)
    |> hd()
  end
end
