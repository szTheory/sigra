#!/usr/bin/env bash

# grep is available on the hosted runner; distinguish a mismatch from an I/O
# or regex error so an unavailable input cannot masquerade as missing output.
assert_match() {
  local pattern="$1" path="$2" status
  if grep -En -- "$pattern" "$path" >/dev/null; then
    return 0
  else
    status=$?
  fi
  if [[ "$status" -eq 1 ]]; then
    echo "FAIL: expected match for pattern ${pattern} in ${path}" >&2
  else
    echo "FAIL: could not search ${path} (grep exit ${status})" >&2
  fi
  return "$status"
}
