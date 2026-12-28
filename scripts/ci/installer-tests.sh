#!/usr/bin/env bash
set -euo pipefail

# A fresh Mix VM is required after the broad suite. Do not inherit interactive
# input, and name each test as it runs so the CI job timeout leaves a useful
# last-progress marker if a generated-host subprocess stalls.
echo "==> installer tests: starting noninteractive traced Mix process"
exec mix test --trace "$@" </dev/null
