#!/usr/bin/env bash
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${here}/lib/assert-match.sh"
task_tmp="$(mktemp -d "${TMPDIR:-/tmp}/sigra-assert-match.XXXXXX")"
trap 'rm -rf -- "$task_tmp"' EXIT
printf '%s\n' '  Passkeys: enabled (default)' '  passkeys: [enabled: true]' > "$task_tmp/input"
assert_match 'Passkeys: enabled \(default\)' "$task_tmp/input"
assert_match '^[[:space:]]*passkeys:[[:space:]]*\[' "$task_tmp/input"
if assert_match 'not present' "$task_tmp/input" 2>"$task_tmp/missing"; then exit 1; else status=$?; fi
[[ "$status" -eq 1 ]] && grep -q 'expected match' "$task_tmp/missing"
if assert_match 'present' "$task_tmp/no-file" 2>"$task_tmp/error"; then exit 1; else status=$?; fi
[[ "$status" -eq 2 ]] && grep -q 'could not search' "$task_tmp/error"
if assert_match '[' "$task_tmp/input" 2>"$task_tmp/regex"; then exit 1; else status=$?; fi
[[ "$status" -eq 2 ]] && grep -q 'could not search' "$task_tmp/regex"
echo 'assert-match controls passed'
