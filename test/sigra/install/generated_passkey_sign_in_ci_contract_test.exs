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

    assert script =~
             ~S|CONFIRMATION_OUTPUT="$(mktemp -d "${TMPDIR:-/tmp}/sigra-admin-confirmation-playwright.XXXXXX")"|

    assert script =~ ~S|--output "${CONFIRMATION_OUTPUT}/test-results"|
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

  test "passkeys smoke uses a unique run directory without recursive setup cleanup" do
    smoke = read("scripts/ci/passkeys-default-smoke.sh")

    setup =
      section(
        smoke,
        ~S(if [[ "${BROWSER_MODE}" == "true" ]]; then),
        ~S(if [[ "${BROWSER_MODE}" == "true" ]]; then
  npm_config_cache)
      )

    assert setup =~ ~S|TMP_ROOT="$(mktemp -d "${TMPDIR:-/tmp}/sigra-passkeys-default.XXXXXX")"|
    assert setup =~ ~S|RUN_ROOT="${TMP_ROOT}"|
    assert setup =~ ~S|mkdir -p -- "${TMP_ROOT}"|
    assert setup =~ ~S|RUN_ROOT="$(mktemp -d "${TMP_ROOT%/}/run.XXXXXX")"|
    assert smoke =~ ~S|APP_DIR="${RUN_ROOT}/${APP_NAME}"|
    assert smoke =~ ~S|SERVER_LOG="${RUN_ROOT}/${APP_NAME}-server.log"|
    assert smoke =~ ~S|PLAYWRIGHT_LOG="${RUN_ROOT}/playwright.log"|
    refute setup =~ ~r/\brm\b/

    launch_setup =
      section(
        smoke,
        ~S(echo "==> passkeys-default: using Sigra repo at ${SIGRA_REPO}"),
        "\nrun_smoke\n"
      )

    refute launch_setup =~ ~r/\brm\b/

    cleanup = section(smoke, "cleanup_browser_run() {", "\n}\n\nrun_generated_passkey_browser")
    assert cleanup =~ ~S|rm -rf -- "${RUN_ROOT}"|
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
