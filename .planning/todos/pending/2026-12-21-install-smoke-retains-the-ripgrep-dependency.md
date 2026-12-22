---
created: "2026-12-21"
source: phase-276-code-review
severity: info
resolves_phase: ""
---

# install-smoke.sh keeps the ripgrep dependency the auth smoke just removed

## What

`scripts/ci/install-smoke.sh:239,242` uses `rg -c 'warning:'` and `rg -n 'warning:' | tail -n 20`
inside the `install_smoke` job, which runs on `runs-on: ubuntu-24.04`.

`rg` (ripgrep) is not installed on the hosted Ubuntu runner. Phase 276 found and fixed exactly this
in `scripts/ci/generated-public-auth-smoke.sh` (commit `e4efa28a1`): the readiness loop called `rg -q`,
returned 127, and every generated-host auth composition failed before any spec ran — which is why
PROOF-05 sat unproved for a whole milestone.

## Why it has not broken yet

The install-smoke calls are guarded by `|| true`, so a missing `rg` does not fail the job. It
silently reports zero warnings instead. That is the more dangerous shape: an under-reporting
compilation-warning counter that reads green forever.

## Fix

Apply the same substitution already proven in the auth smoke: `grep -c` for the count (prints `0`
and exits 1 on no match — the `|| true` already handles the status), `grep -n` for the display list.
Add a contract test pinning the script against a `rg ` invocation so the dependency cannot return.

## Evidence

- `scripts/ci/generated-public-auth-smoke.sh` — the fixed pattern (commit `e4efa28a1`)
- `.planning/phases/276-reconcile-and-close-the-proof-gap/276-REVIEW-DISPOSITION.md` — IN-02
