#!/usr/bin/env bash
# Self-test for snapshot-canary-guard.sh (quick-261228-l8j).
#
# The drift guard is the zero-human safety tripwire that lets the recapture
# jobs commit baseline PNGs without a human eyeballing `git status`. Its
# canary rules (D-06) are the whole reason that is safe, so they need a
# hermetic proof that does not depend on the real Playwright snapshots or a
# live CI run.
#
# Each case builds a throwaway git repository, points the real guard at it
# with --root, and asserts BOTH the exit status and a message token:
#   1. an undeclared added PNG fails and names the slug;
#   2. the same PNG passes once its slug is in the allowlist;
#   3. --require-all fails on a declared slug that did not change, naming it;
#   4. the canary in the allowlist file fails (D-06);
#   5. the canary passed via --allow fails (D-06);
#   6. a modified tracked canary fails;
#   7. a newly added canary is tolerated (the documented one-time birth path);
#   8. a clean tree passes with zero changed slugs.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
GUARD="${SCRIPT_DIR}/snapshot-canary-guard.sh"
CANARY="canary"

if [[ ! -f "$GUARD" ]]; then
  echo "FATAL: guard script not found at ${GUARD}" >&2
  exit 2
fi

PASS=0
FAIL=0

pass() { echo "  PASS: $*"; PASS=$((PASS + 1)); }
fail() { echo "  FAIL: $*" >&2; FAIL=$((FAIL + 1)); }

TMPDIR_ROOT=""
cleanup() {
  if [[ -n "$TMPDIR_ROOT" && -d "$TMPDIR_ROOT" ]]; then
    rm -rf "$TMPDIR_ROOT"
  fi
}
trap cleanup EXIT

TMPDIR_ROOT="$(mktemp -d)"
WORK="${TMPDIR_ROOT}/work"

# Build a fresh throwaway repo with one committed baseline and the canary.
# $1 = "with-canary" (default) or "no-canary" (for the birth-path case).
new_repo() {
  local mode="${1:-with-canary}"
  rm -rf "$WORK"
  mkdir -p "$WORK/snap"
  git -C "$WORK" init -q
  git -C "$WORK" config user.email "selftest@example.invalid"
  git -C "$WORK" config user.name "snapshot guard self-test"
  : > "$WORK/allowlist"
  printf 'base\n' > "$WORK/snap/base-admin-checkpoints-chromium.png"
  if [[ "$mode" == "with-canary" ]]; then
    printf 'canary\n' > "$WORK/snap/${CANARY}-admin-checkpoints-chromium.png"
  fi
  git -C "$WORK" add -A
  git -C "$WORK" commit -qm "init ${mode}"
}

# Run the real guard against the throwaway repo. Captures combined output in
# OUT and the exit status in RC without tripping `set -e`.
run_guard() {
  set +e
  OUT="$(SNAP_DIR=snap bash "$GUARD" --root "$WORK" --allowlist "$WORK/allowlist" --canary "$CANARY" "$@" 2>&1)"
  RC=$?
  set -e
}

# ---- 1: undeclared added PNG fails and names the slug ----------------------
echo "Test 1: undeclared added PNG fails and names the slug"
new_repo
printf 'new\n' > "$WORK/snap/newslug-admin-checkpoints-chromium.png"
run_guard
if [[ "$RC" -ne 0 ]] && printf '%s' "$OUT" | grep -q 'newslug'; then
  pass "undeclared added PNG failed (rc=$RC) and named the slug"
else
  fail "expected non-zero exit naming 'newslug'; rc=$RC out=$OUT"
fi

# ---- 2: the same PNG passes once its slug is allowlisted -------------------
echo "Test 2: the same PNG passes once its slug is in the allowlist"
new_repo
printf 'new\n' > "$WORK/snap/newslug-admin-checkpoints-chromium.png"
printf 'newslug\n' > "$WORK/allowlist"
run_guard
if [[ "$RC" -eq 0 ]] && printf '%s' "$OUT" | grep -q 'PASS'; then
  pass "allowlisted added PNG passed (rc=0)"
else
  fail "expected exit 0; rc=$RC out=$OUT"
fi

# ---- 3: --require-all fails a declared slug that did not change ------------
echo "Test 3: --require-all fails a declared slug that did not change"
new_repo
printf 'ghost\n' > "$WORK/allowlist"
run_guard --require-all
if [[ "$RC" -ne 0 ]] && printf '%s' "$OUT" | grep -q "ghost"; then
  pass "--require-all failed the stale declaration and named 'ghost'"
else
  fail "expected non-zero exit naming 'ghost'; rc=$RC out=$OUT"
fi

# ---- 4: the canary in the allowlist file fails (D-06) ----------------------
echo "Test 4: the canary in the allowlist file fails (D-06)"
new_repo
printf '%s\n' "$CANARY" > "$WORK/allowlist"
run_guard
if [[ "$RC" -ne 0 ]] && printf '%s' "$OUT" | grep -q 'never be allowlisted'; then
  pass "an allowlisted canary was refused (D-06)"
else
  fail "expected D-06 refusal; rc=$RC out=$OUT"
fi

# ---- 5: the canary passed via --allow fails (D-06) -------------------------
echo "Test 5: the canary passed via --allow fails (D-06)"
new_repo
run_guard --allow "$CANARY"
if [[ "$RC" -ne 0 ]] && printf '%s' "$OUT" | grep -q 'never be allowlisted'; then
  pass "a --allow canary was refused (D-06)"
else
  fail "expected D-06 refusal via --allow; rc=$RC out=$OUT"
fi

# ---- 6: a modified tracked canary fails ------------------------------------
echo "Test 6: a modified tracked canary fails"
new_repo
printf 'changed\n' > "$WORK/snap/${CANARY}-admin-checkpoints-chromium.png"
run_guard
if [[ "$RC" -ne 0 ]] && printf '%s' "$OUT" | grep -q 'must stay byte-green'; then
  pass "a modified canary was refused"
else
  fail "expected modified-canary refusal; rc=$RC out=$OUT"
fi

# ---- 7: a newly added canary is tolerated (birth path) ---------------------
echo "Test 7: a newly added canary is tolerated (one-time birth path)"
new_repo no-canary
printf 'canary\n' > "$WORK/snap/${CANARY}-admin-checkpoints-chromium.png"
run_guard
if [[ "$RC" -eq 0 ]] && printf '%s' "$OUT" | grep -q 'first-established'; then
  pass "a newly added canary was tolerated (birth path)"
else
  fail "expected a tolerated newly-added canary; rc=$RC out=$OUT"
fi

# ---- 8: a clean tree passes with zero changed slugs ------------------------
echo "Test 8: a clean tree passes with zero changed slugs"
new_repo
run_guard
if [[ "$RC" -eq 0 ]] && printf '%s' "$OUT" | grep -q '0 changed'; then
  pass "a clean tree passed with zero changed slugs"
else
  fail "expected a clean pass; rc=$RC out=$OUT"
fi

echo
echo "Results: ${PASS} passed, ${FAIL} failed"
if [[ "$FAIL" -ne 0 ]]; then
  exit 1
fi
echo "snapshot-canary-guard.test: PASS"
