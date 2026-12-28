#!/usr/bin/env bash
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
task_tmp="$(mktemp -d "${TMPDIR:-/tmp}/sigra-installer-runner.XXXXXX")"
trap 'rm -rf -- "$task_tmp"' EXIT
printf '%s\n' '#!/usr/bin/env bash' 'printf "%s\n" "$@" > "$SIGRA_ARGS"' 'if IFS= read -r _; then exit 99; fi' 'exit "${SIGRA_EXIT:-0}"' > "$task_tmp/mix"
chmod +x "$task_tmp/mix"
export SIGRA_ARGS="$task_tmp/args"
PATH="$task_tmp:$PATH" bash "$here/installer-tests.sh" first_test.exs second_test.exs <<< 'unexpected input'
printf '%s\n' test --trace first_test.exs second_test.exs > "$task_tmp/expected"
cmp "$task_tmp/expected" "$task_tmp/args"
if PATH="$task_tmp:$PATH" SIGRA_EXIT=7 bash "$here/installer-tests.sh" first_test.exs; then exit 1; else status=$?; fi
[[ "$status" -eq 7 ]]
echo 'installer runner controls passed'
