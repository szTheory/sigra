#!/usr/bin/env bash
# scripts/ci/passkeys-default-smoke.sh
#
# Verifies the assets-enabled default install path with passkeys enabled.
#
# This script scaffolds a fresh Phoenix app with assets enabled, patches in the
# local Sigra path dep, runs `mix sigra.install` without `--no-passkeys`, and
# proves the passkey summary, files, deps, config, and routes are present while
# the app still compiles, builds assets, migrates, and boots.
#
# Local reproduction:
#   GITHUB_WORKSPACE=$(pwd) scripts/ci/passkeys-default-smoke.sh
#   GITHUB_WORKSPACE=$(pwd) scripts/ci/passkeys-default-smoke.sh --browser

set -euo pipefail

_ci_here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/ci/lib/free-port.sh
source "${_ci_here}/lib/free-port.sh"

SIGRA_REPO="${GITHUB_WORKSPACE:-$(pwd)}"
BROWSER_MODE=false
case "$#" in
  0) ;;
  1)
    if [[ "$1" == "--browser" ]]; then
      BROWSER_MODE=true
    else
      echo "unknown arg: $1" >&2
      exit 1
    fi
    ;;
  *)
    echo "usage: $0 [--browser]" >&2
    exit 1
    ;;
esac

if [[ "${BROWSER_MODE}" == "true" ]]; then
  TMP_ROOT="$(mktemp -d "${TMPDIR:-/tmp}/sigra-passkeys-default.XXXXXX")"
  RUN_ROOT="${TMP_ROOT}"
  RUN_ID="$(basename "${TMP_ROOT}" | tr -cd '[:alnum:]')"
  DB_NAME="sigra_passkeys_${RUN_ID}"
  DB_CONFIGURED=false
else
  TMP_ROOT="${TMP_ROOT:-/tmp/sigra-passkeys-default}"
  mkdir -p -- "${TMP_ROOT}"
  TMP_ROOT="$(cd -- "${TMP_ROOT}" && pwd -P)"
  RUN_ROOT="$(mktemp -d "${TMP_ROOT%/}/run.XXXXXX")"
fi
if [[ "${BROWSER_MODE}" == "true" ]]; then
  npm_config_cache="${TMP_ROOT}/.npm"
  export npm_config_cache
fi

APP_NAME="sigra_passkeys_default"
APP_DIR="${RUN_ROOT}/${APP_NAME}"
PLAYWRIGHT_DIR="${SIGRA_REPO}/test/example/priv/playwright"
PLAYWRIGHT_BIN="${PLAYWRIGHT_DIR}/node_modules/.bin/playwright"
PORT=""
SERVER_PID=""
SERVER_LOG="${RUN_ROOT}/${APP_NAME}-server.log"
PLAYWRIGHT_LOG="${RUN_ROOT}/playwright.log"

export PGUSER="${PGUSER:-postgres}"
export PGPASSWORD="${PGPASSWORD:-postgres}"
export PGHOST="${PGHOST:-localhost}"
export CLOAK_KEY="${CLOAK_KEY:-MDEyMzQ1Njc4OWFiY2RlZjAxMjM0NTY3ODlhYmNkZWY=}"

# The disposable host is outside the repository's asdf lookup path. Preserve
# the repository-pinned Beam versions after changing cwd.
if command -v asdf >/dev/null 2>&1 && [[ -f "${SIGRA_REPO}/.tool-versions" ]]; then
  pinned_erlang_version=$(awk '$1 == "erlang" { print $2; exit }' "${SIGRA_REPO}/.tool-versions")
  pinned_elixir_version=$(awk '$1 == "elixir" { print $2; exit }' "${SIGRA_REPO}/.tool-versions")
  [[ -z "${ASDF_ERLANG_VERSION:-}" && -n "${pinned_erlang_version}" ]] && export ASDF_ERLANG_VERSION="${pinned_erlang_version}"
  [[ -z "${ASDF_ELIXIR_VERSION:-}" && -n "${pinned_elixir_version}" ]] && export ASDF_ELIXIR_VERSION="${pinned_elixir_version}"
fi

assert_file_exists() {
  local path="$1"

  if [[ ! -e "${path}" ]]; then
    echo "FAIL: expected file to exist: ${path}"
    exit 1
  fi
}

assert_match() {
  local pattern="$1"
  local path="$2"

  if ! rg -n "${pattern}" "${path}" >/dev/null 2>&1; then
    echo "FAIL: expected match for pattern ${pattern} in ${path}"
    exit 1
  fi
}

patch_browser_dev_config() {
  export SIGRA_PASSKEYS_DB_NAME="${DB_NAME}"
  export SIGRA_PASSKEYS_ORIGIN="http://localhost:${PORT}"

  elixir -e '
    path = "config/dev.exs"
    content = File.read!(path)
    database = System.fetch_env!("SIGRA_PASSKEYS_DB_NAME")
    origin = System.fetch_env!("SIGRA_PASSKEYS_ORIGIN")
    old_database = "database: \"sigra_passkeys_default_dev\""

    unless String.contains?(content, old_database) do
      IO.puts(:stderr, "FAIL: expected generated dev Repo database setting was not found")
      System.halt(1)
    end

    content = String.replace(content, old_database, "database: \"#{database}\"", global: false)
    origin_override =
      "\nconfig :sigra_passkeys_default, :sigra_config, passkeys: [origin: \"#{origin}\"]\n"

    File.write!(path, content <> origin_override)
  '
  DB_CONFIGURED=true
}

stop_browser_host() {
  if [[ -n "${SERVER_PID}" ]]; then
    kill "${SERVER_PID}" 2>/dev/null || true
    wait "${SERVER_PID}" 2>/dev/null || true
    SERVER_PID=""
  fi
}

cleanup_browser_run() {
  local exit_code=$?
  trap - EXIT
  stop_browser_host

  if [[ -d "${APP_DIR}" && "${DB_CONFIGURED:-false}" == "true" ]]; then
    (cd "${APP_DIR}" && MIX_ENV=dev mix ecto.drop) >/dev/null 2>&1 || true
  fi

  rm -rf -- "${RUN_ROOT}"
  return "${exit_code}"
}

run_generated_passkey_browser() {
  local readiness_url="http://localhost:${PORT}/users/log_in"
  local test_output="test-results/generated-passkeys-on-${RUN_ID}"
  local html_output="playwright-report/generated-passkeys-on-${RUN_ID}"
  local junit_output="${SIGRA_PASSKEYS_JUNIT_OUTPUT_FILE:-${PLAYWRIGHT_DIR}/playwright-report/generated-passkeys-on-${RUN_ID}.xml}"
  local reporter="${PLAYWRIGHT_REPORTER:-list,html,junit}"

  echo "==> passkeys-default: configuration=passkeys-on; playwright=--project=admin-generated --grep @generated-passkeys-on"
  echo "==> passkeys-default: using generated-host URL ${readiness_url}"
  mkdir -p "${PLAYWRIGHT_DIR}/test-results" "${PLAYWRIGHT_DIR}/playwright-report"

  set +e
  (
    cd "${PLAYWRIGHT_DIR}"
    CI=true \
    SIGRA_EXAMPLE_URL="http://localhost:${PORT}" \
    SIGRA_GENERATED_AUTH_EMAIL="generated-passkey-${RUN_ID}@example.test" \
    SIGRA_GENERATED_AUTH_PASSWORD="CorrectHorseBatteryStaple123!" \
    PLAYWRIGHT_JUNIT_OUTPUT_FILE="${junit_output}" \
    PLAYWRIGHT_HTML_OUTPUT_DIR="${html_output}" \
    PLAYWRIGHT_HTML_OPEN=never \
      "${PLAYWRIGHT_BIN}" test \
        --config playwright.config.ts \
        --project=admin-generated \
        --reporter="${reporter}" \
        --output "${test_output}" \
        tests/admin-generated.spec.ts \
        --grep @generated-passkeys-on
  ) 2>&1 | tee "${PLAYWRIGHT_LOG}"
  local browser_status=${PIPESTATUS[0]}
  set -e

  if [[ "${browser_status}" -ne 0 ]]; then
    echo "FAIL: generated passkey browser selection exited with status ${browser_status}" >&2
    echo "==> passkeys-default: bounded browser diagnostics" >&2
    tail -n 100 "${PLAYWRIGHT_LOG}" >&2 || true
    echo "==> passkeys-default: bounded server diagnostics" >&2
    tail -n 100 "${SERVER_LOG}" >&2 || true
    return "${browser_status}"
  fi
}

patch_mix_exs() {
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
}

run_smoke() {
  local label="${APP_NAME}"
  local app_dir="${APP_DIR}"
  local install_log="${RUN_ROOT}/${label}-install.log"

  echo "==> passkeys-default: preparing ${label}"

  cd "${RUN_ROOT}"

  mix phx.new "${label}" \
    --no-install \
    --no-dashboard \
    --database postgres

  cd "${app_dir}"
  export HEX_HOME="${RUN_ROOT}/.hex"

  echo "==> passkeys-default: patching mix.exs with local Sigra path dep"
  patch_mix_exs

  echo "==> passkeys-default: fetching deps"
  mix deps.get

  echo "==> passkeys-default: running mix sigra.install for ${label}"
  MIX_ENV=dev mix sigra.install Accounts User users --yes | tee "${install_log}"

  if [[ "${BROWSER_MODE}" == "true" ]]; then
    PORT="${SIGRA_PASSKEYS_DEFAULT_PORT:-$(find_free_port)}"
    patch_browser_dev_config
  fi

  echo "==> passkeys-default: asserting enabled summary, files, deps, config, routes, and assets"
  assert_match 'Passkeys: enabled \(default\)' "${install_log}"
  assert_file_exists "assets/js/passkey_hooks.js"
  assert_file_exists "assets/js/passkey_browser.js"
  assert_match '\{:wax_, "~> 0\.7"\}' "mix.exs"
  assert_match '^[[:space:]]*passkeys:\s*\[' "config/config.exs"
  assert_match 'scope "/users"' "lib/${label}_web/router.ex"
  assert_match 'post "/log_in/passkey"' "lib/${label}_web/router.ex"
  assert_match 'post "/settings/mfa/passkeys"' "lib/${label}_web/router.ex"
  assert_match 'post "/mfa/passkey"' "lib/${label}_web/router.ex"
  assert_match 'import \{ PasskeyHooks \} from "\./passkey_hooks"' "assets/js/app.js"
  # Both features share the generated LiveSocket hooks object. Require every
  # spread on that object while allowing either installer injection order.
  assert_match 'hooks: \{ \.\.\.colocatedHooks, (\.\.\.PasskeyHooks, \.\.\.\(window\.SigraAdminHooks \|\| \{\}\)|\.\.\.\(window\.SigraAdminHooks \|\| \{\}\), \.\.\.PasskeyHooks) \}' "assets/js/app.js"
  assert_match '@simplewebauthn/browser' "assets/js/passkey_browser.js"

  if [[ -f "assets/package.json" ]]; then
    assert_match '@simplewebauthn/browser' "assets/package.json"
  fi

  echo "==> passkeys-default: compiling and building assets"
  MIX_ENV=dev mix compile --warnings-as-errors
  MIX_ENV=dev mix assets.setup
  MIX_ENV=dev mix assets.deploy

  echo "==> passkeys-default: creating + migrating DB"
  MIX_ENV=dev mix ecto.drop || true
  MIX_ENV=dev mix ecto.create
  MIX_ENV=dev mix ecto.migrate

  if [[ "${BROWSER_MODE}" == "true" ]]; then
    echo "==> passkeys-default: seeding the disposable confirmed auth fixture"
    SIGRA_GENERATED_AUTH_EMAIL="generated-passkey-${RUN_ID}@example.test" \
    SIGRA_GENERATED_AUTH_PASSWORD="CorrectHorseBatteryStaple123!" \
    MIX_ENV=dev mix run "${SIGRA_REPO}/scripts/ci/generated-auth-passkey-seed.exs"
  fi

  echo "==> passkeys-default: booting app and checking root responds"
  if [[ "${BROWSER_MODE}" == "true" ]]; then
    PHX_SERVER=true MIX_ENV=dev PORT="${PORT}" mix phx.server > "${SERVER_LOG}" 2>&1 &
    SERVER_PID=$!
    local deadline=$((SECONDS + 60))

    while (( SECONDS < deadline )); do
      if curl --connect-timeout 1 --max-time 2 -sf "http://localhost:${PORT}/users/log_in" > /dev/null; then
        echo "==> passkeys-default: ${label} responded at http://localhost:${PORT}/users/log_in"
        return 0
      fi

      if ! kill -0 "${SERVER_PID}" 2>/dev/null; then
        echo "FAIL: ${label} exited before /users/log_in became ready" >&2
        tail -n 100 "${SERVER_LOG}" >&2 || true
        return 1
      fi

      sleep 1
    done

    echo "FAIL: ${label} did not serve /users/log_in within 60 seconds" >&2
    tail -n 100 "${SERVER_LOG}" >&2 || true
    return 1
  else
    local port="${SIGRA_PASSKEYS_DEFAULT_PORT:-$(find_free_port)}"
    PHX_SERVER=true MIX_ENV=dev PORT="${port}" mix phx.server > "${SERVER_LOG}" 2>&1 &
    local server_pid=$!
    trap 'kill ${server_pid} 2>/dev/null || true' RETURN

    for i in $(seq 1 30); do
      if curl -sf "http://127.0.0.1:${port}/" > /dev/null; then
        echo "==> passkeys-default: ${label} responded at http://127.0.0.1:${port}/ after ${i}s"
        kill "${server_pid}" 2>/dev/null || true
        wait "${server_pid}" 2>/dev/null || true
        trap - RETURN
        return 0
      fi

      if [[ "${i}" -eq 30 ]]; then
        echo "FAIL: ${label} did not boot within 30 seconds"
        tail -n 100 "${SERVER_LOG}" >&2 || true
        exit 1
      fi

      sleep 1
    done
  fi
}

echo "==> passkeys-default: using Sigra repo at ${SIGRA_REPO}"
if [[ "${BROWSER_MODE}" == "true" ]]; then
  trap cleanup_browser_run EXIT
  if [[ ! -x "${PLAYWRIGHT_BIN}" ]]; then
    echo "FAIL: installed Playwright binary is required at ${PLAYWRIGHT_BIN}" >&2
    exit 1
  fi
fi

run_smoke

if [[ "${BROWSER_MODE}" == "true" ]]; then
  run_generated_passkey_browser
fi

echo "==> passkeys-default: success"
