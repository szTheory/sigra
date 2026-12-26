---
phase: "276"
slug: "reconcile-and-close-the-proof-gap"
review: "276-REVIEW.md"
dispositioned: "2026-12-21"
open: 0
fixed: 3
deferred: 0
rejected: 1
---

# Phase 276 — Review Disposition

One row per finding from `276-REVIEW.md`. A triaged finding is distinguishable here from a forgotten one.

| Finding | Severity | Summary | Disposition | Evidence |
|---------|----------|---------|-------------|----------|
| WR-01 | warning | `job_header/1` truncation meant a job-level `if:` placed after `services:` slipped past the unconditioned-job guard — the exact GATE-02 regression the test exists to prevent | **fixed** | `e6713e64c` asserts `refute job =~ ~r/^    if:/m` over the whole job body. Control: inserting `if: github.event_name != 'pull_request'` after `services:` now fails the test (proven, then restored). |
| WR-02 | warning | The fail-closed gate pin asserted the exit test and both outcome refs but never the two `failed=true` accumulations, so deleting them left the gate fail-open while the test stayed green | **fixed** | `e6713e64c` pins `failed=true` presence and its exact count (2, one per guarded step). Control: removing both accumulations now fails the test with "must accumulate a failure" (proven, then restored). |
| IN-01 | info | `section/3` and `named_step!/2` hardcode 2/4/6-space indentation; a reindent makes them raise rather than silently pass | **rejected — no action** | Fails loudly, which is the desired behaviour for a structural extractor. Markers are currently unique. Not a correctness risk. |
| IN-02 | info | `scripts/ci/install-smoke.sh:239,242` retained the same `rg -c` / `rg -n 'warning:'` pattern on the same `ubuntu-24.04` runner; `\|\| true` hides a missing binary, silently reporting 0 warnings | **fixed** | Initially deferred to a todo, then fixed in place: filing it would itself have left an open audit item — the exact category this phase exists to eliminate. Both calls now use `grep`; `bash -n` clean; no `rg` remains in the script; no-match semantics verified (`grep -c` prints `0`). |

## Notes

- The reviewer independently verified the phase's two real concerns as correct: the `rg`→`grep` substitution in `scripts/ci/generated-public-auth-smoke.sh` has no semantic drift across all four replaced calls (including the `grep -q` exit-status path that was the actual hosted breaker), and the nine other changed files are `mix format` only.
- After the fixes: `mix test test/sigra/install/generated_token_journeys_ci_contract_test.exs` → 7 tests, 0 failures; `.github/workflows/ci.yml` restored byte-identically (`git status --porcelain` empty for that path).
