#!/usr/bin/env bash
# Run focused public-auth browser proof against one or four fresh Sigra hosts.
#
# Single mode:
#   scripts/ci/generated-public-auth-smoke.sh --core live --passkeys off \
#     --journey registration tests/generated-public-auth.spec.ts
# Matrix mode:
#   scripts/ci/generated-public-auth-smoke.sh --matrix tests/generated-public-auth.spec.ts

set -uo pipefail

_ci_here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/ci/lib/free-port.sh
source "${_ci_here}/lib/free-port.sh"

SIGRA_REPO="${GITHUB_WORKSPACE:-$(cd "${_ci_here}/../.." && pwd)}"
export SIGRA_REPO
PLAYWRIGHT_DIR="${SIGRA_REPO}/test/example/priv/playwright"
PLAYWRIGHT_BIN="${PLAYWRIGHT_DIR}/node_modules/.bin/playwright"
SPEC=""
MATRIX=false
CORE=""
PASSKEYS=""
JOURNEY=""
ORGANIZATIONS="on"

usage() {
  cat >&2 <<'USAGE'
usage:
  generated-public-auth-smoke.sh --matrix [--journey registration|confirmation|reset|password-change|reactivation|invitation|settings-email|settings-password|settings-sessions|settings-deletion|passwordless-step-up|first-password] tests/generated-public-auth.spec.ts
  generated-public-auth-smoke.sh --core live|controller --passkeys on|off [--organizations on|off] [--journey registration|confirmation|reset|password-change|reactivation|invitation|settings-email|settings-password|settings-sessions|settings-deletion|passwordless-step-up|first-password|no-organizations] tests/generated-public-auth.spec.ts
USAGE
}

while (($#)); do
  case "$1" in
    --matrix)
      MATRIX=true
      shift
      ;;
    --core)
      (($# >= 2)) || { usage; exit 2; }
      CORE="$2"
      shift 2
      ;;
    --passkeys)
      (($# >= 2)) || { usage; exit 2; }
      PASSKEYS="$2"
      shift 2
      ;;
    --organizations)
      (($# >= 2)) || { usage; exit 2; }
      ORGANIZATIONS="$2"
      shift 2
      ;;
    --journey)
      (($# >= 2)) || { usage; exit 2; }
      JOURNEY="$2"
      shift 2
      ;;
    *)
      if [[ -z "${SPEC}" && "$1" == "tests/generated-public-auth.spec.ts" ]]; then
        SPEC="$1"
        shift
      else
        echo "FAIL: unsupported or contradictory argument: $1" >&2
        usage
        exit 2
      fi
      ;;
  esac
done

if [[ "${SPEC}" != "tests/generated-public-auth.spec.ts" ]]; then
  echo "FAIL: the direct spec argument must be tests/generated-public-auth.spec.ts" >&2
  usage
  exit 2
fi
if [[ -n "${JOURNEY}" && ! "${JOURNEY}" =~ ^(registration|confirmation|reset|password-change|reactivation|invitation|settings-email|settings-password|settings-sessions|settings-deletion|passwordless-step-up|first-password|no-organizations)$ ]]; then
  echo "FAIL: unsupported journey: ${JOURNEY}" >&2
  usage
  exit 2
fi
if [[ "${ORGANIZATIONS}" != "on" && "${ORGANIZATIONS}" != "off" ]]; then
  echo "FAIL: --organizations must be on or off" >&2
  usage
  exit 2
fi
if [[ "${MATRIX}" == "true" ]]; then
  if [[ -n "${CORE}" || -n "${PASSKEYS}" || "${ORGANIZATIONS}" != "on" || "${JOURNEY}" == "no-organizations" ]]; then
    echo "FAIL: --matrix cannot be combined with --core, --passkeys, --organizations off, or --journey no-organizations" >&2
    usage
    exit 2
  fi
else
  if [[ "${CORE}" != "live" && "${CORE}" != "controller" ]]; then
    echo "FAIL: --core must be live or controller" >&2
    usage
    exit 2
  fi
  if [[ "${PASSKEYS}" != "on" && "${PASSKEYS}" != "off" ]]; then
    echo "FAIL: --passkeys must be on or off" >&2
    usage
    exit 2
  fi
fi
if [[ -n "${JOURNEY}" && "${JOURNEY}" == "reactivation" && "${CORE}" == "controller" ]]; then
  echo "FAIL: reactivation is emitted only for LiveView installs" >&2
  exit 2
fi
if [[ "${JOURNEY}" =~ ^(settings-email|settings-password|settings-sessions|settings-deletion|passwordless-step-up|first-password)$ && "${CORE}" != "live" ]]; then
  echo "FAIL: signed-in settings journeys are emitted only for LiveView installs" >&2
  exit 2
fi
if [[ "${ORGANIZATIONS}" == "off" && "${JOURNEY}" != "no-organizations" ]]; then
  echo "FAIL: --organizations off is supported only for --journey no-organizations" >&2
  exit 2
fi
if [[ "${JOURNEY}" == "no-organizations" && ( "${MATRIX}" == "true" || "${CORE}" != "controller" || "${PASSKEYS}" != "off" || "${ORGANIZATIONS}" != "off" ) ]]; then
  echo "FAIL: no-organizations is verified only with --core controller --passkeys off --organizations off" >&2
  exit 2
fi
if [[ "${JOURNEY}" == "invitation" && "${ORGANIZATIONS}" != "on" ]]; then
  echo "FAIL: invitation requires --organizations on" >&2
  exit 2
fi

if [[ ! -x "${PLAYWRIGHT_BIN}" ]]; then
  echo "FAIL: installed local Playwright is required at ${PLAYWRIGHT_BIN}" >&2
  exit 1
fi

export PGUSER="${PGUSER:-postgres}"
export PGPASSWORD="${PGPASSWORD:-postgres}"
export PGHOST="${PGHOST:-localhost}"
export PGPORT="${PGPORT:-5432}"
export CLOAK_KEY="${CLOAK_KEY:-MDEyMzQ1Njc4OWFiY2RlZjAxMjM0NTY3ODlhYmNkZWY=}"

# Preserve the repository's pinned Beam toolchain after changing into a fresh
# Phoenix application outside the asdf lookup path.
if command -v asdf >/dev/null 2>&1 && [[ -f "${SIGRA_REPO}/.tool-versions" ]]; then
  pinned_erlang_version=$(awk '$1 == "erlang" { print $2; exit }' "${SIGRA_REPO}/.tool-versions")
  pinned_elixir_version=$(awk '$1 == "elixir" { print $2; exit }' "${SIGRA_REPO}/.tool-versions")
  [[ -z "${ASDF_ERLANG_VERSION:-}" && -n "${pinned_erlang_version}" ]] && export ASDF_ERLANG_VERSION="${pinned_erlang_version}"
  [[ -z "${ASDF_ELIXIR_VERSION:-}" && -n "${pinned_elixir_version}" ]] && export ASDF_ELIXIR_VERSION="${pinned_elixir_version}"
fi

run_mode() (
  set -euo pipefail
  local core="$1"
  local passkeys="$2"
  local journey="$3"
  local organizations="$4"
  local config_id="${core}-${passkeys}-organizations-${organizations}"
  local run_root
  run_root="$(mktemp -d "${TMPDIR:-/tmp}/sigra-public-auth-${config_id}.XXXXXX")"
  local run_id
  run_id="$(basename "${run_root}" | tr '[:upper:]' '[:lower:]' | tr -cd 'a-z0-9')"
  local app_name="sigra_public_auth"
  local app_dir="${run_root}/${app_name}"
  local fixture_email="reset-${run_id}@example.test"
  local fixture_password="CorrectHorseBatteryStaple123!"
  local reset_completion_email="reset-completion-${run_id}@example.test"
  local passwordless_email="passwordless-${run_id}@example.test"
  local reactivation_keep_email="keep-${run_id}@example.test"
  local reactivation_signout_email="signout-${run_id}@example.test"
  local reactivation_active_email="active-${run_id}@example.test"
  local invitation_email="invitation-${run_id}-accessibility-review@example.test"
  local existing_invitation_email="existing-invitation-${run_id}@example.test"
  local accepted_invitation_email="accepted-invitation-${run_id}@example.test"
  local expired_invitation_email="expired-invitation-${run_id}@example.test"
  local revoked_invitation_email="revoked-invitation-${run_id}@example.test"
  local inviter_email="inviter-${run_id}@example.test"
  local reactivation_date_file="${run_root}/reactivation-date.txt"
  local fixture_started_at=""
  local fixture_elapsed=""
  local stage_started_at=""
  local dependency_fetch_elapsed=0
  local dependency_install_elapsed=0
  local generated_compile_elapsed=0
  local assets_elapsed=0
  local migrate_elapsed=0
  local fixtures_elapsed=0
  local seed_elapsed=0
  local host_ready_elapsed=0
  local browser_started_at=""
  local browser_elapsed=""
  local recovery_ready_file="${run_root}/recovery-ready"
  local recovery_enabled=false
  local invitation_enabled=false
  local recovery_log="${run_root}/recovery.log"
  local db_name="sigra_pa_${run_id}"
  local port
  port="$(find_free_port)"
  local server_pid=""
  local server_log="${run_root}/server.log"
  local browser_log="${run_root}/browser.log"
  local compile_log="${run_root}/compile.log"
  local db_configured=false
  local base_url="http://127.0.0.1:${port}"
  local result_key="${config_id}-${run_id}"
  local test_output="${run_root}/playwright/test-results/generated-public-auth-${result_key}"
  local junit_output="${run_root}/playwright/generated-public-auth-${result_key}.xml"
  local default_results_root="${RUNNER_TEMP:-${TMPDIR:-/tmp}/sigra-generated-public-auth-results-${UID:-local}-$$}"
  local result_dir="${SIGRA_GENERATED_AUTH_RESULTS_DIR:-${default_results_root}/sigra-generated-public-auth-results}"
  local sanitized_output="${result_dir}/generated-public-auth-${result_key}.json"
  local npm_config_cache="${run_root}/.npm"
  local install_log="${run_root}/install.log"
  local -a install_flags=()
  local -a grep_args=()
  local run_status=0

  export SIGRA_GENERATED_AUTH_RUN_ID="${run_id}"
  export SIGRA_GENERATED_AUTH_DB="${db_name}"
  export SIGRA_GENERATED_AUTH_EMAIL="${fixture_email}"
  export SIGRA_GENERATED_AUTH_PASSWORD="${fixture_password}"
  export SIGRA_GENERATED_AUTH_RESET_COMPLETION_EMAIL="${reset_completion_email}"
  export SIGRA_GENERATED_AUTH_RESET_COMPLETION_PASSWORD="${fixture_password}"
  export SIGRA_GENERATED_AUTH_PASSWORDLESS_EMAIL="${passwordless_email}"
  export SIGRA_GENERATED_AUTH_RUN_ROOT="${run_root}"
  export SIGRA_GENERATED_AUTH_READY_FILE="${recovery_ready_file}"
  export SIGRA_GENERATED_AUTH_REACTIVATION_KEEP_EMAIL="${reactivation_keep_email}"
  export SIGRA_GENERATED_AUTH_REACTIVATION_SIGNOUT_EMAIL="${reactivation_signout_email}"
  export SIGRA_GENERATED_AUTH_REACTIVATION_ACTIVE_EMAIL="${reactivation_active_email}"
  export SIGRA_GENERATED_AUTH_REACTIVATION_DATE_FILE="${reactivation_date_file}"
  export SIGRA_GENERATED_AUTH_REACTIVATION_PASSWORD="${fixture_password}"
  export SIGRA_GENERATED_AUTH_INVITATION_EMAIL="${invitation_email}"
  export SIGRA_GENERATED_AUTH_EXISTING_INVITATION_EMAIL="${existing_invitation_email}"
  export SIGRA_GENERATED_AUTH_ACCEPTED_INVITATION_EMAIL="${accepted_invitation_email}"
  export SIGRA_GENERATED_AUTH_EXPIRED_INVITATION_EMAIL="${expired_invitation_email}"
  export SIGRA_GENERATED_AUTH_REVOKED_INVITATION_EMAIL="${revoked_invitation_email}"
  export SIGRA_GENERATED_AUTH_INVITER_EMAIL="${inviter_email}"
  export SIGRA_GENERATED_AUTH_INVITATION_PASSWORD="${fixture_password}"

  if [[ "${core}" == "live" && ( -z "${journey}" || "${journey}" == "reactivation" || "${journey}" == "settings-deletion" ) ]]; then
    export SIGRA_GENERATED_AUTH_REACTIVATION="enabled"
  else
    export SIGRA_GENERATED_AUTH_REACTIVATION="disabled"
  fi

  if [[ -z "${journey}" || "${journey}" == "confirmation" || "${journey}" == "reset" || "${journey}" == "password-change" || "${journey}" == "settings-email" || "${journey}" == "settings-password" || "${journey}" == "settings-sessions" || "${journey}" == "settings-deletion" || "${journey}" == "passwordless-step-up" || "${journey}" == "first-password" ]]; then
    recovery_enabled=true
  fi
  if [[ "${organizations}" == "on" && ( -z "${journey}" || "${journey}" == "invitation" ) ]]; then
    invitation_enabled=true
  fi
  if [[ "${invitation_enabled}" == "true" ]]; then
    export SIGRA_GENERATED_AUTH_INVITATION="enabled"
  else
    export SIGRA_GENERATED_AUTH_INVITATION="disabled"
  fi
  export SIGRA_GENERATED_AUTH_ORGANIZATIONS="${organizations}"

  export npm_config_cache
  if [[ "${core}" == "controller" ]]; then install_flags+=(--no-live); fi
  if [[ "${passkeys}" == "off" ]]; then install_flags+=(--no-passkeys); fi
  if [[ "${organizations}" == "off" ]]; then install_flags+=(--no-organizations); fi
  if [[ -n "${journey}" ]]; then
    grep_args+=(--grep "@${journey}")
  elif [[ "${core}" == "live" ]]; then
    grep_args+=(--grep '@confirmation|@registration|@reset|@password-change|@reactivation|@invitation|@settings-email|@settings-password|@settings-sessions|@settings-deletion|@passwordless-step-up|@first-password')
  else
    grep_args+=(--grep '@confirmation|@registration|@reset|@password-change|@invitation')
  fi

  stop_host() {
    if [[ -n "${server_pid}" ]]; then
      kill "${server_pid}" 2>/dev/null || true
      wait "${server_pid}" 2>/dev/null || true
      server_pid=""
    fi
  }

  cleanup_run() {
    local exit_code=$?
    trap - EXIT
    stop_host
    if [[ -d "${app_dir}" && "${db_configured}" == "true" ]]; then
      # app_dir and db_name were derived from this mktemp run. No other DB or
      # process is addressed by cleanup.
      (cd "${app_dir}" && MIX_ENV=dev mix ecto.drop) >/dev/null 2>&1 || true
    fi
    rm -rf -- "${run_root}"
    return "${exit_code}"
  }
  trap cleanup_run EXIT

  echo "==> generated-public-auth: core=${core}; passkeys=${passkeys}; organizations=${organizations}; journey=${journey:-all-applicable}"
  echo "==> generated-public-auth: run=${run_id}; db=${db_name}; port=${port}; app=${app_name}"
  echo "==> generated-public-auth: disposable workdir=${app_dir}"
  mkdir -p "${result_dir}" "${run_root}/playwright"
  rm -f -- "${sanitized_output}"

  (
    cd "${run_root}"
    mix phx.new "${app_name}" --no-install --no-dashboard --database postgres
  )
  export HEX_HOME="${run_root}/.hex"
  (
    cd "${app_dir}"
    export SIGRA_REPO
    elixir -e '
      path = "mix.exs"
      content = File.read!(path)
      updated = String.replace(content, "      {:phoenix,", "      {:sigra, path: System.get_env(\"SIGRA_REPO\")},\n      {:phoenix,", global: false)
      if updated == content, do: (IO.puts(:stderr, "FAIL: Phoenix dependency anchor missing"); System.halt(1))
      File.write!(path, updated)
    '
    stage_started_at="$(date +%s)"
    mix deps.get
    dependency_fetch_elapsed=$(( $(date +%s) - stage_started_at ))
    printf '%s\n' "${dependency_fetch_elapsed}" >"${run_root}/dependency_fetch_seconds"
    echo "==> generated-public-auth: dependency_fetch_seconds=${dependency_fetch_elapsed}"
    stage_started_at="$(date +%s)"
    MIX_ENV=dev mix sigra.install Accounts User users --yes "${install_flags[@]}" | tee "${install_log}"
    dependency_install_elapsed=$(( $(date +%s) - stage_started_at ))
    printf '%s\n' "${dependency_install_elapsed}" >"${run_root}/dependency_compile_and_install_seconds"
    echo "==> generated-public-auth: dependency_compile_and_install_seconds=${dependency_install_elapsed}"
    elixir -e '
      [template_path, app_name] = System.argv()
      app_module = Macro.camelize(app_name)
      rendered = EEx.eval_file(template_path, app_module: app_module)
      File.write!("lib/#{app_name}/generated_recovery_dispatcher.ex", rendered)
    ' "${SIGRA_REPO}/scripts/ci/generated-recovery-dispatcher.ex.eex" "${app_name}"
    export SIGRA_PUBLIC_AUTH_DB="${db_name}"
    export SIGRA_PUBLIC_AUTH_PORT="${port}"
    export SIGRA_PUBLIC_AUTH_PASSKEYS="${passkeys}"
    export SIGRA_GENERATED_AUTH_RUN_ID="${run_id}"
    export SIGRA_GENERATED_AUTH_REACTIVATION="${SIGRA_GENERATED_AUTH_REACTIVATION}"
    export SIGRA_GENERATED_AUTH_REACTIVATION_KEEP_EMAIL="${reactivation_keep_email}"
    export SIGRA_GENERATED_AUTH_REACTIVATION_SIGNOUT_EMAIL="${reactivation_signout_email}"
    export SIGRA_GENERATED_AUTH_REACTIVATION_ACTIVE_EMAIL="${reactivation_active_email}"
    export SIGRA_GENERATED_AUTH_REACTIVATION_DATE_FILE="${reactivation_date_file}"
    export SIGRA_GENERATED_AUTH_REACTIVATION_PASSWORD="${fixture_password}"
    export SIGRA_GENERATED_AUTH_INVITATION="$(if [[ "${invitation_enabled}" == "true" ]]; then printf enabled; else printf disabled; fi)"
    export SIGRA_GENERATED_AUTH_ORGANIZATIONS="${organizations}"
    if [[ "${recovery_enabled}" == "true" ]]; then
      export SIGRA_GENERATED_AUTH_RECOVERY="enabled"
    else
      export SIGRA_GENERATED_AUTH_RECOVERY="disabled"
    fi
    elixir -e '
      path = "config/dev.exs"
      content = File.read!(path)
      old_database = "database: \"sigra_public_auth_dev\""
      old_hostname = "hostname: \"localhost\","
      unless String.contains?(content, old_database) do
        IO.puts(:stderr, "FAIL: generated dev Repo database setting was not found")
        System.halt(1)
      end
      unless String.contains?(content, old_hostname) do
        IO.puts(:stderr, "FAIL: generated dev Repo hostname setting was not found")
        System.halt(1)
      end
      database = System.fetch_env!("SIGRA_PUBLIC_AUTH_DB")
      unless Regex.match?(~r/\Asigra_pa_[a-z0-9]+\z/, database) do
        IO.puts(:stderr, "FAIL: generated database name is outside the run-owned namespace")
        System.halt(1)
      end
      content = String.replace(content, old_database, "database: \"#{database}\"", global: false)
      content =
        String.replace(
          content,
          old_hostname,
          "hostname: System.get_env(\"PGHOST\", \"localhost\"),\n  port: String.to_integer(System.get_env(\"PGPORT\", \"5432\")),",
          global: false
        )
      content =
        if System.fetch_env!("SIGRA_PUBLIC_AUTH_PASSKEYS") == "on" do
          content <> "\nconfig :sigra_public_auth, :passkey_primary_enabled, true\n"
        else
          content
        end
      content =
        if System.fetch_env!("SIGRA_GENERATED_AUTH_RECOVERY") == "enabled" do
          run_id = System.fetch_env!("SIGRA_GENERATED_AUTH_RUN_ID")
          host_id = "generated-#{run_id}"
          recovery = "\nconfig :sigra_public_auth, :sigra_recovery,\n  host_id: #{inspect(host_id)},\n  dispatcher: SigraPublicAuth.GeneratedRecoveryDispatcher,\n  dispatch_opts: []\n"
          endpoint = "config :sigra_public_auth, SigraPublicAuthWeb.Endpoint, server: true\n"
          content <> recovery <> endpoint
        else
          if System.fetch_env!("SIGRA_GENERATED_AUTH_INVITATION") == "enabled" do
            content <> "\nconfig :sigra_public_auth, SigraPublicAuthWeb.Endpoint, server: true\n"
          else
            content
          end
        end
      File.write!(path, content)

      endpoint_path = "config/config.exs"
      endpoint_content = File.read!(endpoint_path)
      old_endpoint_url = "url: [host: \"localhost\"]"
      generated_endpoint_url = "url: [host: \"127.0.0.1\"]"
      endpoint_content =
        cond do
          String.contains?(endpoint_content, old_endpoint_url) ->
            String.replace(endpoint_content, old_endpoint_url, generated_endpoint_url, global: false)

          String.contains?(endpoint_content, generated_endpoint_url) ->
            endpoint_content

          true ->
            IO.puts(:stderr, "FAIL: generated Endpoint URL host setting was not found")
            System.halt(1)
        end
      File.write!(endpoint_path, endpoint_content)
    '
  )
  dependency_fetch_elapsed="$(cat "${run_root}/dependency_fetch_seconds")"
  dependency_install_elapsed="$(cat "${run_root}/dependency_compile_and_install_seconds")"
  db_configured=true

  echo "==> generated-public-auth: compiling and building assets"
  stage_started_at="$(date +%s)"
  if [[ "${core}" == "live" ]]; then
    if ! (cd "${app_dir}" && MIX_ENV=dev mix compile --warnings-as-errors) >"${compile_log}" 2>&1; then
      echo "FAIL: generated LiveView host compile failed" >&2
      tail -n 100 "${compile_log}" >&2 || true
      return 1
    fi
    echo "==> generated-public-auth: LiveView compile passed with warnings as errors"
  else
    # --no-live currently has route-reference warnings for intentionally
    # absent later-phase LiveView screens (including reactivation). Keep those
    # out of this public registration check; report them while still requiring
    # the generated controller host to compile successfully.
    if ! (cd "${app_dir}" && MIX_ENV=dev mix compile) >"${compile_log}" 2>&1; then
      echo "FAIL: generated controller host compile failed" >&2
      tail -n 100 "${compile_log}" >&2 || true
      return 1
    fi
    local compile_warnings
    compile_warnings="$(rg -c 'warning:' "${compile_log}" | awk -F: '{sum += $NF} END {print sum + 0}' || true)"
    compile_warnings="${compile_warnings:-0}"
    echo "==> generated-public-auth: controller compile passed; warnings=${compile_warnings} (controller-only route references)"
    if [[ "${compile_warnings}" != "0" ]]; then
      rg -n 'warning:' "${compile_log}" | tail -n 20 || true
    fi
  fi
  generated_compile_elapsed=$(( $(date +%s) - stage_started_at ))
  echo "==> generated-public-auth: generated_compile_seconds=${generated_compile_elapsed}"
  stage_started_at="$(date +%s)"
  (cd "${app_dir}" && MIX_ENV=dev mix assets.setup && MIX_ENV=dev mix assets.deploy)
  assets_elapsed=$(( $(date +%s) - stage_started_at ))
  echo "==> generated-public-auth: assets_seconds=${assets_elapsed}"
  stage_started_at="$(date +%s)"
  echo "==> generated-public-auth: creating and migrating run-owned database"
  (cd "${app_dir}" && MIX_ENV=dev mix ecto.create && MIX_ENV=dev mix ecto.migrate)
  migrate_elapsed=$(( $(date +%s) - stage_started_at ))
  echo "==> generated-public-auth: migrate_seconds=${migrate_elapsed}"

  if [[ "${SIGRA_GENERATED_AUTH_REACTIVATION}" == "enabled" ]]; then
    echo "==> generated-public-auth: seeding independent run-owned reactivation fixtures"
    fixture_started_at="$(date +%s)"
    (cd "${app_dir}" && MIX_ENV=dev mix run "${SIGRA_REPO}/scripts/ci/generated-public-auth-reactivation-seed.exs")
    fixture_elapsed="$(( $(date +%s) - fixture_started_at ))"
    seed_elapsed="${fixture_elapsed}"
    local scheduled_date
    scheduled_date="$(cat "${reactivation_date_file}")"
    echo "==> generated-public-auth: reactivation fixtures ready; scheduled_date=${scheduled_date}; seed_seconds=${fixture_elapsed}"
  fi

  local passwordless_seed_elapsed=0
  if [[ "${core}" == "live" && ( -z "${journey}" || "${journey}" == "passwordless-step-up" || "${journey}" == "first-password" || "${journey}" == "settings-deletion" ) ]]; then
    echo "==> generated-public-auth: seeding a confirmed passwordless account"
    fixture_started_at="$(date +%s)"
    (
      cd "${app_dir}"
      MIX_ENV=dev mix run -e '
        alias SigraPublicAuth.Accounts
        alias SigraPublicAuth.Accounts.User
        alias SigraPublicAuth.Repo

        email = System.fetch_env!("SIGRA_GENERATED_AUTH_PASSWORDLESS_EMAIL")
        password = System.fetch_env!("SIGRA_GENERATED_AUTH_PASSWORD")
        {:ok, user} = Accounts.register_user(%{"email" => email, "password" => password}, [])
        confirmed_user = Repo.update!(User.confirm_changeset(user))
        passwordless_user = Repo.update!(Ecto.Changeset.change(confirmed_user, hashed_password: nil))

        unless passwordless_user.email == email and is_nil(passwordless_user.hashed_password) and not is_nil(passwordless_user.confirmed_at) do
          raise "passwordless generated-host fixture was not confirmed"
        end
      '
    )
    passwordless_seed_elapsed="$(( $(date +%s) - fixture_started_at ))"
    echo "==> generated-public-auth: passwordless fixture ready; seed_seconds=${passwordless_seed_elapsed}"
  fi

  local active_host_log="${server_log}"
  if [[ "${recovery_enabled}" == "true" ]]; then
    echo "==> generated-public-auth: starting disposable host with local recovery fixture"
    active_host_log="${recovery_log}"
    (cd "${app_dir}" && MIX_ENV=dev PORT="${port}" SIGRA_PUBLIC_AUTH_PORT="${port}" mix run --no-halt "${SIGRA_REPO}/scripts/ci/generated-public-auth-recovery.exs") >"${recovery_log}" 2>&1 &
    server_pid=$!
  elif [[ "${invitation_enabled}" == "true" ]]; then
    echo "==> generated-public-auth: starting disposable host with real invitation fixture"
    active_host_log="${recovery_log}"
    (cd "${app_dir}" && MIX_ENV=dev PORT="${port}" SIGRA_PUBLIC_AUTH_PORT="${port}" mix run --no-halt "${SIGRA_REPO}/scripts/ci/generated-public-auth-invitations.exs") >"${recovery_log}" 2>&1 &
    server_pid=$!
  else
    echo "==> generated-public-auth: starting fresh host"
    (cd "${app_dir}" && PHX_SERVER=true MIX_ENV=dev PORT="${port}" mix phx.server) >"${server_log}" 2>&1 &
    server_pid=$!
  fi
  local deadline=$((SECONDS + 60))
  local host_started_at="$(date +%s)"
  local ready=false
  while ((SECONDS < deadline)); do
    if [[ ( "${recovery_enabled}" == "true" || "${invitation_enabled}" == "true" ) && ! -f "${recovery_ready_file}" ]]; then
      if ! kill -0 "${server_pid}" 2>/dev/null; then
        echo "FAIL: generated public-auth fixture exited before initialization" >&2
        echo "Raw fixture logs remain only in the disposable run directory and will be removed during cleanup." >&2
        return 1
      fi
      sleep 1
      continue
    fi
    if curl --connect-timeout 1 --max-time 2 -fsS "${base_url}/users/log_in" -o "${run_root}/sign-in.html" \
      && rg -q 'Create an account' "${run_root}/sign-in.html"; then
      ready=true
      break
    fi
    if ! kill -0 "${server_pid}" 2>/dev/null; then
      echo "FAIL: generated host exited before its sign-in surface was ready" >&2
      echo "Raw host logs remain only in the disposable run directory and will be removed during cleanup." >&2
      return 1
    fi
    sleep 1
  done
  if [[ "${ready}" != "true" ]]; then
    echo "FAIL: generated sign-in surface did not become ready within 60 seconds" >&2
    echo "Raw host logs remain only in the disposable run directory and will be removed during cleanup." >&2
    return 1
  fi
  host_ready_elapsed=$(( $(date +%s) - host_started_at ))
  if [[ -f "${active_host_log}" ]]; then
    fixtures_elapsed="$(rg -o 'fixture_setup_seconds=[0-9]+' "${active_host_log}" | tail -n 1 | cut -d= -f2 || true)"
    fixtures_elapsed="${fixtures_elapsed:-0}"
  fi
  echo "==> generated-public-auth: actual generated sign-in surface is ready at ${base_url}/users/log_in"
  echo "==> generated-public-auth: fixture_setup_seconds=${fixtures_elapsed}; host_ready_seconds=${host_ready_elapsed}"

  local reporter="${PLAYWRIGHT_REPORTER:-junit}"
  browser_started_at="$(date +%s)"
  set +e
  (
    cd "${PLAYWRIGHT_DIR}"
    CI=true \
    SIGRA_EXAMPLE_URL="${base_url}" \
    SIGRA_GENERATED_ENDPOINT_URL="${base_url}" \
    SIGRA_GENERATED_AUTH_CORE_MODE="${core}" \
    SIGRA_GENERATED_AUTH_PASSKEYS="${passkeys}" \
    SIGRA_GENERATED_AUTH_EMAIL="${fixture_email}" \
    SIGRA_GENERATED_AUTH_PASSWORD="${fixture_password}" \
    SIGRA_GENERATED_AUTH_RESET_COMPLETION_EMAIL="${reset_completion_email}" \
    SIGRA_GENERATED_AUTH_RESET_COMPLETION_PASSWORD="${fixture_password}" \
    SIGRA_GENERATED_AUTH_PASSWORDLESS_EMAIL="${passwordless_email}" \
    SIGRA_GENERATED_AUTH_RUN_ID="${run_id}" \
    SIGRA_GENERATED_AUTH_JOURNEY="${journey}" \
    SIGRA_GENERATED_AUTH_REACTIVATION="${SIGRA_GENERATED_AUTH_REACTIVATION}" \
    SIGRA_GENERATED_AUTH_REACTIVATION_KEEP_EMAIL="${reactivation_keep_email}" \
    SIGRA_GENERATED_AUTH_REACTIVATION_SIGNOUT_EMAIL="${reactivation_signout_email}" \
    SIGRA_GENERATED_AUTH_REACTIVATION_ACTIVE_EMAIL="${reactivation_active_email}" \
    SIGRA_GENERATED_AUTH_REACTIVATION_PASSWORD="${fixture_password}" \
    SIGRA_GENERATED_AUTH_INVITATION_EMAIL="${invitation_email}" \
    SIGRA_GENERATED_AUTH_EXISTING_INVITATION_EMAIL="${existing_invitation_email}" \
    SIGRA_GENERATED_AUTH_ACCEPTED_INVITATION_EMAIL="${accepted_invitation_email}" \
    SIGRA_GENERATED_AUTH_EXPIRED_INVITATION_EMAIL="${expired_invitation_email}" \
    SIGRA_GENERATED_AUTH_REVOKED_INVITATION_EMAIL="${revoked_invitation_email}" \
    SIGRA_GENERATED_AUTH_INVITER_EMAIL="${inviter_email}" \
    SIGRA_GENERATED_AUTH_INVITATION_PASSWORD="${fixture_password}" \
    SIGRA_GENERATED_AUTH_INVITATION="$(if [[ "${invitation_enabled}" == "true" ]]; then printf enabled; else printf disabled; fi)" \
    SIGRA_GENERATED_AUTH_ORGANIZATIONS="${organizations}" \
    SIGRA_GENERATED_AUTH_REACTIVATION_DATE="$(if [[ -f "${reactivation_date_file}" ]]; then cat "${reactivation_date_file}"; fi)" \
    PLAYWRIGHT_JUNIT_OUTPUT_FILE="${junit_output}" \
      "${PLAYWRIGHT_BIN}" test \
        --config playwright.config.ts \
        --project=generated-public-auth-chromium \
        --reporter="${reporter}" \
        --output "${test_output}" \
        "${SPEC}" \
        "${grep_args[@]}"
  ) >"${browser_log}" 2>&1
  run_status=$?
  browser_elapsed="$(( $(date +%s) - browser_started_at ))"
  set -e
  local result_gate_status=0
  set +e
  python3 "${SIGRA_REPO}/scripts/ci/generated-public-auth-results.py" \
    --junit "${junit_output}" \
    --output "${sanitized_output}" \
    --source-root "${SIGRA_REPO}" \
    --core "${core}" \
    --passkeys "${passkeys}" \
    --organizations "${organizations}" \
    --journey "${journey}" \
    --run-id "${run_id}" \
    --timing "dependency_fetch_seconds=${dependency_fetch_elapsed}" \
    --timing "dependency_compile_and_install_seconds=${dependency_install_elapsed}" \
    --timing "generated_compile_seconds=${generated_compile_elapsed}" \
    --timing "assets_seconds=${assets_elapsed}" \
    --timing "migrate_seconds=${migrate_elapsed}" \
    --timing "fixture_setup_seconds=${fixtures_elapsed}" \
    --timing "reactivation_seed_seconds=${seed_elapsed}" \
    --timing "passwordless_seed_seconds=${passwordless_seed_elapsed}" \
    --timing "host_ready_seconds=${host_ready_elapsed}" \
    --timing "browser_seconds=${browser_elapsed}"
  result_gate_status=$?
  set -e
  if [[ "${run_status}" -ne 0 ]]; then
    echo "FAIL: browser selection core=${core}, passkeys=${passkeys} exited ${run_status}" >&2
    echo "Raw browser and host logs remain only in the disposable run directory; sanitized scenario results are at ${sanitized_output}." >&2
    return "${run_status}"
  fi
  if [[ "${result_gate_status}" -ne 0 ]]; then
    echo "FAIL: browser selection result gate core=${core}, passkeys=${passkeys} failed (${result_gate_status})" >&2
    return "${result_gate_status}"
  fi
  echo "==> generated-public-auth: PASS; browser_seconds=${browser_elapsed}; sanitized=${sanitized_output}"
)

if [[ "${MATRIX}" == "true" ]]; then
  overall_status=0
  for core in live controller; do
    for passkeys in off on; do
      if run_mode "${core}" "${passkeys}" "${JOURNEY}" on; then
        :
      else
        mode_status=$?
        echo "FAIL: continuing matrix after core=${core}, passkeys=${passkeys} failure (${mode_status})" >&2
        overall_status=1
      fi
    done
  done
  if [[ -z "${JOURNEY}" ]]; then
    if run_mode controller off no-organizations off; then
      :
    else
      mode_status=$?
      echo "FAIL: route-absence composition failed (${mode_status})" >&2
      overall_status=1
    fi
  fi
  exit "${overall_status}"
fi

run_mode "${CORE}" "${PASSKEYS}" "${JOURNEY}" "${ORGANIZATIONS}"
