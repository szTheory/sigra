#!/usr/bin/env bash
# scripts/ci/install-smoke.sh
#
# Installs a fresh Phoenix app, points it at the local Sigra dep, runs
# `mix sigra.install`, and compiles the result under --warnings-as-errors.
# Run from the repo root OR from any directory with GITHUB_WORKSPACE set.
#
# Used by the install_smoke CI job. Locally reproducible:
#     GITHUB_WORKSPACE=$(pwd) scripts/ci/install-smoke.sh
#
# Requires: elixir 1.18+, mix archive.install hex phx_new, postgres on
# localhost:5432 with user=postgres password=postgres.

set -euo pipefail

_ci_here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/ci/lib/mix-deps-get-retry.sh
source "${_ci_here}/lib/mix-deps-get-retry.sh"

SIGRA_REPO="${GITHUB_WORKSPACE:-$(pwd)}"
TMP_APP_DIR="${TMP_APP_DIR:-/tmp/tmp_app}"
CORE_MODE="${SIGRA_INSTALL_SMOKE_CORE:-live}"
SMOKE_FOCUS="${SIGRA_INSTALL_SMOKE_FOCUS:-full}"
export SIGRA_INSTALL_SMOKE_CORE="${CORE_MODE}"

case "${CORE_MODE}" in
  live|controller) ;;
  *)
    echo "FAIL: SIGRA_INSTALL_SMOKE_CORE must be live or controller"
    exit 1
    ;;
esac

case "${SMOKE_FOCUS}" in
  full|confirmation) ;;
  *)
    echo "FAIL: SIGRA_INSTALL_SMOKE_FOCUS must be full or confirmation"
    exit 1
    ;;
esac

if [[ "${SMOKE_FOCUS}" == "confirmation" && "${CORE_MODE}" != "controller" ]]; then
  echo "FAIL: confirmation-only install smoke requires SIGRA_INSTALL_SMOKE_CORE=controller"
  exit 1
fi

if [[ "${SMOKE_FOCUS}" == "confirmation" && ! "$(basename "${TMP_APP_DIR}")" =~ ^sigra_controller_confirmation_[a-zA-Z0-9_-]+$ ]]; then
  echo "FAIL: confirmation-only install smoke requires a unique sigra_controller_confirmation_* TMP_APP_DIR"
  exit 1
fi

# mix phx.new infers the OTP app name from the path basename. Reject invalid
# names and unsafe cleanup targets before the script removes an old temp app.
case "${TMP_APP_DIR}" in
  /tmp/*|/private/tmp/*) ;;
  *)
    echo "FAIL: TMP_APP_DIR must be an absolute path under /tmp"
    exit 1
    ;;
esac

if [[ "${TMP_APP_DIR}" == *"/../"* || "${TMP_APP_DIR}" == */.. ]]; then
  echo "FAIL: TMP_APP_DIR must not contain parent-directory traversal"
  exit 1
fi

TMP_APP_NAME="$(basename "${TMP_APP_DIR}")"
if [[ ! "${TMP_APP_NAME}" =~ ^[a-z][a-z0-9_]*$ ]]; then
  echo "FAIL: TMP_APP_DIR basename must be a valid Phoenix app name (lowercase letters, numbers, and underscores)"
  exit 1
fi

TMP_APP_PARENT="$(dirname "${TMP_APP_DIR}")"
SIGRA_REPO="$(cd "${SIGRA_REPO}" && pwd -P)"
TMP_PARENT_PROBE="${TMP_APP_PARENT}"
while [[ ! -d "${TMP_PARENT_PROBE}" ]]; do
  if [[ -L "${TMP_PARENT_PROBE}" ]]; then
    echo "FAIL: TMP_APP_DIR parent contains an unresolved symlink"
    exit 1
  fi

  TMP_PARENT_PROBE="$(dirname "${TMP_PARENT_PROBE}")"
done

TMP_EXISTING_PARENT="$(cd "${TMP_PARENT_PROBE}" && pwd -P)"
case "${TMP_EXISTING_PARENT}" in
  "${SIGRA_REPO}"|"${SIGRA_REPO}"/*)
    echo "FAIL: TMP_APP_DIR parent resolves inside the Sigra checkout"
    exit 1
    ;;
esac

case "${TMP_EXISTING_PARENT}" in
  /tmp|/tmp/*|/private/tmp|/private/tmp/*) ;;
  *)
    echo "FAIL: TMP_APP_DIR parent resolves outside the system temp directory"
    exit 1
    ;;
esac

mkdir -p "${TMP_APP_PARENT}"
TMP_APP_PARENT="$(cd "${TMP_APP_PARENT}" && pwd -P)"
TMP_APP_DIR="${TMP_APP_PARENT}/${TMP_APP_NAME}"

case "${TMP_APP_PARENT}" in
  /tmp|/tmp/*|/private/tmp|/private/tmp/*) ;;
  *)
    echo "FAIL: TMP_APP_DIR resolves outside the system temp directory"
    exit 1
    ;;
esac

if [[ "${TMP_APP_DIR}" == "${SIGRA_REPO}" || "${TMP_APP_DIR}" == "${SIGRA_REPO}/"* ]]; then
  echo "FAIL: TMP_APP_DIR must not be inside the Sigra checkout"
  exit 1
fi

DIAGNOSTICS_DIR="$(mktemp -d "${TMP_APP_PARENT}/sigra-install-smoke-${TMP_APP_NAME}.XXXXXX")"
cleanup_install_smoke() {
  local cleanup_status=$?
  trap - EXIT
  rm -rf -- "${DIAGNOSTICS_DIR}"
  if [[ "${SMOKE_FOCUS}" == "confirmation" && -d "${TMP_APP_DIR}" ]]; then
    (cd "${TMP_APP_DIR}" && MIX_ENV=test mix ecto.drop >/dev/null 2>&1) || true
    (cd "${TMP_APP_DIR}" && MIX_ENV=dev mix ecto.drop >/dev/null 2>&1) || true
    rm -rf -- "${TMP_APP_DIR}"
  fi
  return "${cleanup_status}"
}
trap cleanup_install_smoke EXIT

if [[ "${SMOKE_FOCUS}" == "confirmation" ]]; then
  if [[ -e "${TMP_APP_DIR}" ]]; then
    echo "FAIL: confirmation-only TMP_APP_DIR already exists; refusing to reuse or remove it"
    exit 1
  fi
fi

export PGUSER="${PGUSER:-postgres}"
export PGPASSWORD="${PGPASSWORD:-postgres}"
export PGHOST="${PGHOST:-localhost}"

# The disposable host lives under /tmp, outside the repository's .tool-versions
# lookup path. Preserve this checkout's pinned Erlang/Elixir for the whole smoke.
if command -v asdf >/dev/null 2>&1 && [[ -f "${SIGRA_REPO}/.tool-versions" ]]; then
  pinned_erlang_version=$(awk '$1 == "erlang" { print $2; exit }' "${SIGRA_REPO}/.tool-versions")
  pinned_elixir_version=$(awk '$1 == "elixir" { print $2; exit }' "${SIGRA_REPO}/.tool-versions")
  [[ -z "${ASDF_ERLANG_VERSION:-}" && -n "${pinned_erlang_version}" ]] && export ASDF_ERLANG_VERSION="${pinned_erlang_version}"
  [[ -z "${ASDF_ELIXIR_VERSION:-}" && -n "${pinned_elixir_version}" ]] && export ASDF_ELIXIR_VERSION="${pinned_elixir_version}"
fi

echo "==> install-smoke: using Sigra repo at ${SIGRA_REPO}"

# D-11: assert the resolved phx.new version matches the pin target before
# scaffolding. A stale cached 1.8.7 archive on a reused CI runner would
# otherwise produce a false-green against the wrong generator version.
PHX_NEW_PIN="1.8.8"
PHX_NEW_RESOLVED=$(mix phx.new --version 2>&1 || true)
if ! echo "${PHX_NEW_RESOLVED}" | grep -q "${PHX_NEW_PIN}"; then
  echo "FAIL: resolved phx.new version does not match pin target ${PHX_NEW_PIN}"
  echo "  resolved: ${PHX_NEW_RESOLVED}"
  echo "  expected: Phoenix installer v${PHX_NEW_PIN}"
  echo "  Fix: mix archive.install --force hex phx_new ${PHX_NEW_PIN}"
  exit 1
fi
echo "==> install-smoke: phx.new version OK (${PHX_NEW_RESOLVED})"

echo "==> install-smoke: generating fresh Phoenix app at ${TMP_APP_DIR}"

if [[ "${SMOKE_FOCUS}" == "full" ]]; then
  rm -rf "${TMP_APP_DIR}"
fi
cd "$(dirname "${TMP_APP_DIR}")"

# mix archive.install phx_new MUST already be in place (installed by the CI
# step before this script runs).
mix phx.new "${TMP_APP_NAME}" \
  --no-install \
  --no-dashboard \
  --database postgres

cd "${TMP_APP_DIR}"

# Phoenix's generated Repo config omits `port`, so it ignores PGPORT when the
# local project database uses a non-default port. Keep both smoke environments
# pointed at the same task-owned PostgreSQL service; hosted CI defaults to 5432.
elixir -e '
  [app_name] = System.argv()
  app_atom = String.to_atom(app_name)
  app_module = Macro.camelize(app_name)
  port_config = """

  # Keep install-smoke connections on the configured local PostgreSQL port.
  config #{inspect(app_atom)}, #{app_module}.Repo,
    port: String.to_integer(System.get_env("PGPORT", "5432"))
  """

  for env <- ["dev", "test"] do
    path = Path.join(["config", "#{env}.exs"])
    File.write!(path, File.read!(path) <> port_config)
  end
' "${TMP_APP_NAME}"

# Keep generated-host dependency writes inside the disposable app instead of
# relying on a shared user cache that may have different ownership.
export HEX_HOME="${TMP_APP_DIR}/.hex"

echo "==> install-smoke: patching mix.exs to add {:sigra, path: \"${SIGRA_REPO}\"}"
export SIGRA_REPO
elixir -e '
  path = "mix.exs"
  content = File.read!(path)
  sigra_dep = "      {:sigra, path: System.get_env(\"SIGRA_REPO\")},\n      {:phoenix,"
  new_content = String.replace(content, "      {:phoenix,", sigra_dep, global: false)
  if new_content == content do
    IO.puts(:stderr, "FAIL: anchor '"'"'      {:phoenix,'"'"' not found in mix.exs; mix phx.new output shape changed")
    System.halt(1)
  end
  File.write!(path, new_content)
'

echo "==> install-smoke: fetching deps (hex + path dep; retries for transient GitHub git deps)"
mix_deps_get_with_retry

install_flags=()
if [[ "${CORE_MODE}" == "controller" ]]; then install_flags+=(--no-live); fi

echo "==> install-smoke: running mix sigra.install --yes Accounts User users (${CORE_MODE} Core)"
mix sigra.install --yes Accounts User users "${install_flags[@]}"

if [[ "${CORE_MODE}" == "live" ]]; then
  echo "==> install-smoke: compiling with --warnings-as-errors"
  mix compile --warnings-as-errors
else
  echo "==> install-smoke: compiling controller host; retaining known route-reference warnings"
  compile_log="${TMP_APP_DIR}/controller-compile.log"
  if ! mix compile >"${compile_log}" 2>&1; then
    tail -n 100 "${compile_log}" >&2 || true
    exit 1
  fi
  compile_warnings="$(rg -c 'warning:' "${compile_log}" | awk -F: '{sum += $NF} END {print sum + 0}' || true)"
  compile_warnings="${compile_warnings:-0}"
  echo "==> install-smoke: controller compile passed; warnings=${compile_warnings}"
  if [[ "${compile_warnings}" != "0" ]]; then rg -n 'warning:' "${compile_log}" | tail -n 20 || true; fi
fi

echo "==> install-smoke: creating + migrating fresh DB"
mix ecto.drop || true
mix ecto.create
mix ecto.migrate

if [[ "${SMOKE_FOCUS}" == "confirmation" ]]; then
  echo "==> install-smoke: running the focused generated controller confirmation probe"
  APP="$(basename "$(pwd)")"
  APP_MODULE="$(elixir -e 'IO.write(Macro.camelize(hd(System.argv())))' "${APP}")"
  CLOAK_KEY="${CLOAK_KEY:-AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=}"
  export CLOAK_KEY
  MIX_ENV=test mix ecto.drop || true
  elixir -e '
    [probe_path, app_name] = System.argv()
    app_module = Macro.camelize(app_name)
    source = File.read!(probe_path)
    rendered = EEx.eval_string(source,
      app_module: app_module,
      app_atom: inspect(String.to_atom(app_name)),
      core_mode: System.fetch_env!("SIGRA_INSTALL_SMOKE_CORE")
    )
    File.write!("test/generated_confirmation_probe_test.exs", rendered)
  ' "${SIGRA_REPO}/scripts/ci/generated-confirmation-probe.exs" "${APP}"
  probe_log="${DIAGNOSTICS_DIR}/generated-confirmation-probe.log"
  if MIX_ENV=test mix test test/generated_confirmation_probe_test.exs >"${probe_log}" 2>&1; then
    echo "==> install-smoke: focused controller confirmation probe passed"
  else
    probe_status=$?
    echo "FAIL: generated controller confirmation probe failed; CI diagnostics are withheld because they can contain live credentials." >&2
    if [[ "${CI:-false}" != "true" && "${SIGRA_INSTALL_SMOKE_SHOW_RAW_DIAGNOSTICS:-0}" == "1" ]]; then
      cat "${probe_log}" >&2
    else
      echo "For local debugging, rerun with SIGRA_INSTALL_SMOKE_SHOW_RAW_DIAGNOSTICS=1." >&2
    fi
    exit "${probe_status}"
  fi
  exit 0
fi

APP="$(basename "$(pwd)")"
WEB_LIB="lib/${APP}_web"
CTX="lib/${APP}/accounts"

# mix sigra.gen.oauth checks direct deps only — add cloak_ecto even though
# Sigra pulls it transitively, so the generator's check_cloak_ecto!/0 passes.
if [[ "${CORE_MODE}" == "live" ]]; then
if ! grep -q '{:cloak_ecto' mix.exs; then
  echo "==> install-smoke: injecting {:cloak_ecto, \"~> 1.3\"} for mix sigra.gen.oauth"
  elixir -e '
    path = "mix.exs"
    content = File.read!(path)
    anchor = "      {:sigra, path: System.get_env(\"SIGRA_REPO\")},\n"
    unless String.contains?(content, anchor) do
      IO.puts(:stderr, "FAIL: expected sigra path dep anchor in mix.exs")
      System.halt(1)
    end
    cloak = "      {:cloak_ecto, \"~> 1.3\"},\n"
    new = String.replace(content, anchor, anchor <> cloak, global: false)
    File.write!(path, new)
  '
  mix_deps_get_with_retry
  mix compile --warnings-as-errors
fi

echo "==> install-smoke: mix sigra.gen.oauth (greenfield generator contract)"
mix sigra.gen.oauth --providers google,github

# The standalone OAuth generator and the installer both use second-resolution
# filenames. Keep this disposable proof deterministic when they happen to run
# in the same second by moving only the just-generated OAuth migration after
# every existing migration version.
oauth_migration=$(find priv/repo/migrations -type f -name '*_create_user_identities.exs' -print -quit)
oauth_version=$(basename "${oauth_migration}" | cut -d_ -f1)
same_version_count=$(find priv/repo/migrations -type f -name "${oauth_version}_*.exs" | wc -l | tr -d ' ')

if [[ "${same_version_count}" -gt 1 ]]; then
  latest_version=$(find priv/repo/migrations -type f -name '*.exs' -exec basename {} \; | cut -d_ -f1 | sort -n | tail -1)
  next_version=$((latest_version + 1))
  mv "${oauth_migration}" "priv/repo/migrations/${next_version}_create_user_identities.exs"
fi

mix ecto.migrate
mix compile --warnings-as-errors

oauth_paths=(
  "${CTX}/user_identity.ex"
  "${WEB_LIB}/controllers/oauth_controller.ex"
  "${WEB_LIB}/controllers/oauth_html.ex"
  "${WEB_LIB}/controllers/oauth_buttons.html.heex"
  "${CTX}/emails/provider_linked.ex"
  "${CTX}/emails/provider_unlinked.ex"
  "lib/${APP}/vault.ex"
  "lib/${APP}/encrypted/binary.ex"
  "${WEB_LIB}/controllers/oauth_settings.html.heex"
  "test/support/oauth_test_helpers.ex"
)

missing=0
for f in "${oauth_paths[@]}"; do
  if [[ ! -f "${f}" ]]; then
    echo "FAIL: expected generated file missing: ${f}"
    missing=1
  fi
done
[[ "${missing}" -eq 0 ]] || exit 1

shopt -s nullglob
migs=(priv/repo/migrations/*create_user_identities*.exs)
shopt -u nullglob
if [[ ${#migs[@]} -lt 1 ]]; then
  echo "FAIL: expected create_user_identities migration under priv/repo/migrations/"
  exit 1
fi

grep -q "# Sigra OAuth" "${WEB_LIB}/router.ex" || {
  echo "FAIL: OAuth route marker missing in router"
  exit 1
}

echo "==> install-smoke: oauth generator contract OK (>=11 generated paths + migration + router inject)"
fi

echo "==> install-smoke: proving disabled auth capabilities against the generated app"
APP_MODULE=$(elixir -e 'IO.write(Macro.camelize(hd(System.argv())))' "${APP}")

# Both Core modes run the reset probe, which exercises durable public recovery
# without coupling the generated host to Oban. Keep its small dispatcher
# fixture available in controller-only installs too.
elixir -e '
  [template_path, app_name] = System.argv()
  app_module = Macro.camelize(app_name)
  rendered = EEx.eval_file(template_path, app_module: app_module)
  File.write!("lib/#{app_name}/generated_recovery_dispatcher.ex", rendered)
' "${SIGRA_REPO}/scripts/ci/generated-recovery-dispatcher.ex.eex" "${APP}"

cat >> config/test.exs <<EOF

# Generated consumer-host capability proof. OAuth remains configured
# independently under :sigra by mix sigra.gen.oauth.
config :${APP}, :sigra_config,
  mfa: [enabled: false],
  passkeys: [enabled: false],
  enterprise: [enabled: false]

# This generated-host suite runs serial request probes; keep the sandbox pool
# small so high-core CI runners do not exceed PostgreSQL's connection limit.
config :${APP}, ${APP_MODULE}.Repo,
  pool_size: 5
EOF

cat > test/generated_capability_gate_probe_test.exs <<EOF
defmodule ${APP_MODULE}.GeneratedCapabilityGateProbeTest do
  use ${APP_MODULE}Web.ConnCase, async: false

  test "consumer login hides enterprise, passkey, and MFA affordances", %{conn: conn} do
    html = conn |> get("/users/log_in") |> html_response(200)

    assert html =~ ~s(id="login_form")
    assert html =~ ~s(id="magic_link_form")
    refute html =~ ~s(id="enterprise_login_form")
    refute html =~ ~s(id="passkey_login_form")
    refute html =~ "Work sign-in"
    refute html =~ "Continue with passkey"
    refute html =~ "Two-factor authentication"
  end

  test "disabled generated endpoints fail closed", %{conn: conn} do
    assert conn |> get("/users/mfa") |> response(404) == "Not Found"
    assert conn |> get("/users/settings/mfa") |> response(404) == "Not Found"

    assert conn
           |> post("/users/log_in/passkey/options", %{"user" => %{"email" => "person@example.test"}})
           |> response(404) == "Not Found"

    assert conn
           |> post("/users/log_in", %{
             "_action" => "enterprise",
             "user" => %{"email" => "person@example.test"}
           })
           |> response(404) == "Not Found"
  end

  test "OAuth stays independently configurable" do
    config = ${APP_MODULE}.Accounts.sigra_config()

    assert Sigra.Config.oauth_enabled?(config)
    assert Keyword.has_key?(Sigra.Config.oauth_providers(config), :google)
  end
end
EOF

# Generated migration versions change on every run, so reset the disposable
# test database as well as the development database before Mix's test alias
# creates and migrates it.
CLOAK_KEY="${CLOAK_KEY:-AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=}"
export CLOAK_KEY
MIX_ENV=test mix ecto.drop || true
elixir -e '
  [probe_path, app_name] = System.argv()
  app_module = Macro.camelize(app_name)
  source = File.read!(probe_path)
  rendered = EEx.eval_string(source, app_module: app_module, app_atom: inspect(String.to_atom(app_name)), core_mode: System.fetch_env!("SIGRA_INSTALL_SMOKE_CORE"))
  File.write!("test/generated_confirmation_probe_test.exs", rendered)
' "${SIGRA_REPO}/scripts/ci/generated-confirmation-probe.exs" "${APP}"
elixir -e '
  [probe_path, app_name] = System.argv()
  app_module = Macro.camelize(app_name)
  source = File.read!(probe_path)
  rendered =
    EEx.eval_string(source,
      app_module: app_module,
      core_mode: System.fetch_env!("SIGRA_INSTALL_SMOKE_CORE")
    )
  File.write!("test/generated_reset_password_probe_test.exs", rendered)
' "${SIGRA_REPO}/scripts/ci/generated-reset-password-probe.exs" "${APP}"
probe_log="${DIAGNOSTICS_DIR}/generated-auth-probes.log"
if [[ "${CORE_MODE}" == "controller" ]]; then
  if MIX_ENV=test mix test test/generated_confirmation_probe_test.exs test/generated_reset_password_probe_test.exs >"${probe_log}" 2>&1; then
    echo "==> install-smoke: generated confirmation and reset probes passed"
  else
    probe_status=$?
    echo "FAIL: generated confirmation or reset probe failed; CI diagnostics are withheld because they can contain live credentials." >&2
    if [[ "${CI:-false}" != "true" && "${SIGRA_INSTALL_SMOKE_SHOW_RAW_DIAGNOSTICS:-0}" == "1" ]]; then
      cat "${probe_log}" >&2
    else
      echo "For local debugging, rerun with SIGRA_INSTALL_SMOKE_SHOW_RAW_DIAGNOSTICS=1." >&2
    fi
    exit "${probe_status}"
  fi
else
  if MIX_ENV=test mix test test/generated_capability_gate_probe_test.exs test/generated_confirmation_probe_test.exs test/generated_reset_password_probe_test.exs >"${probe_log}" 2>&1; then
    echo "==> install-smoke: generated capability, confirmation, and reset probes passed"
  else
    probe_status=$?
    echo "FAIL: generated capability, confirmation, or reset probe failed; CI diagnostics are withheld because they can contain live credentials." >&2
    if [[ "${CI:-false}" != "true" && "${SIGRA_INSTALL_SMOKE_SHOW_RAW_DIAGNOSTICS:-0}" == "1" ]]; then
      cat "${probe_log}" >&2
    else
      echo "For local debugging, rerun with SIGRA_INSTALL_SMOKE_SHOW_RAW_DIAGNOSTICS=1." >&2
    fi
    exit "${probe_status}"
  fi
fi

echo "==> install-smoke: done; tmp_app generated + sigra-installed + compiled clean"
