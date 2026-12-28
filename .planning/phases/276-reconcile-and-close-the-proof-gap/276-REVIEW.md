---
phase: 276-reconcile-and-close-the-proof-gap
reviewed: 2026-12-22T03:35:11Z
depth: standard
files_reviewed: 11
files_reviewed_list:
  - test/sigra/install/generated_token_journeys_ci_contract_test.exs
  - scripts/ci/generated-public-auth-smoke.sh
  - test/sigra/install/generated_passkey_sign_in_ci_contract_test.exs
  - test/sigra/install/auth_ui_contract_test.exs
  - test/sigra/brand/css_contract_test.exs
  - test/example/lib/example_web/storybook/tasklane.ex
  - test/example/lib/example_web/storybook/areas/audit_filter_panel/applied.story.exs
  - test/example/lib/example_web/storybook/areas/user_detail/zoe_empty.story.exs
  - test/example/lib/example_web/storybook/areas/users_filter_panel/long_search.story.exs
  - test/example/lib/example_web/storybook/screens/user_detail.story.exs
  - test/example/lib/example_web/storybook/screens/users/no_matches.story.exs
findings:
  critical: 0
  warning: 2
  info: 2
  total: 4
  necessity: 0
status: issues_found
---

# Phase 276: Code Review Report

**Reviewed:** 2026-12-22T03:35:11Z
**Depth:** standard
**Files Reviewed:** 11
**Status:** issues_found

## Summary

This is a provenance/CI/hygiene phase. Two files carry logic; the other nine are
`mix format` churn.

**`scripts/ci/generated-public-auth-smoke.sh` — the `rg` → `grep` substitution is
correct.** I reviewed all four replaced invocations against the actual failure mode
and found no semantic drift:

- `grep -c 'warning:'` on a no-match file prints `0` and exits `1`; piped through
  `awk -F: '{sum += $NF} END {print sum + 0}'` it yields `0`, and the `|| true`
  guards the non-zero grep status under `set -euo pipefail`. Same outcome as the
  `rg -c` form (verified empirically).
- `grep -n 'warning:' … | tail -n 20 || true` only runs when warnings `!= 0`, so
  grep exits `0`; display-only, no behavior change.
- `grep -q 'Create an account'` has identical `0`/`1` exit semantics to `rg -q`.
  This is the call that was actually breaking every composition: `rg -q` returning
  `127` (command-not-found) made the readiness `if` permanently false, so the loop
  always hit the 60s deadline. The fix restores the gate.
- `grep -oE 'fixture_setup_seconds=[0-9]+'` is the ERE equivalent of `rg -o` for
  this pattern; `tail -n 1 | cut -d= -f2` is unchanged.

No replaced call depended on `rg` smart-case or `.gitignore` filtering: ripgrep is
case-sensitive by default (smart-case is opt-in), every target is an explicit file
path (which `rg` searches even when gitignored), and all patterns are case-stable
(`warning:`, `Create an account`, digits only). The readiness loop terminates on
every path: each iteration either `break`s, `return 1`s, or `sleep 1`s, and the
recovery/invitation branch also `continue`s after a `sleep 1`, all bounded by the
`SECONDS < deadline` (60s) condition.

**`test/sigra/install/generated_token_journeys_ci_contract_test.exs` — assertions
are non-vacuous, but two of the new guards are incomplete.** I confirmed by
mutation that the pull-request trigger regex, the `id:`/`run:`/artifact-name
assertions, and the step extraction all fail on the regressions they target. Two
gaps remain: the "unconditioned job" refutation can be evaded by placing a
job-level `if:` after the `services:` block, and the "fail-closed gate" pin does
not assert the `failed=true` accumulation that is the actual fail-closed
mechanism. Both are recorded as warnings below.

**The other nine files are formatting-only.** I diffed every one against the base
commit; the changes are line-wrapping, blank-line insertion, and one map-entry
reflow. No semantic change.

I could read the necessity reference, so `necessity:` is reported (0 — no reviewed
guard defends against a state that cannot occur; each new assertion targets a real,
reachable CI regression). This is not a CI/CD-workflow file set (no `.github/
workflows` or Dockerfile in scope), so the CI/CD pattern reference was not applied.

## Warnings

### WR-01: `job_header/1` truncates at `services:`, so a job-level `if:` placed after it evades the "unconditioned job" guard

**File:** `test/sigra/install/generated_token_journeys_ci_contract_test.exs:67-69`, `:219`
**Issue:** The test `the generated-host auth job is unconditioned and its failure gate stays fail-closed` guards against reintroducing a job-level condition via `refute job_header(job) =~ "if:"`. `job_header/1` returns only the text before `    services:\n`. A GitHub Actions job-level `if:` is a normal job-mapping key and may legally appear *after* the `services:` block (e.g. immediately before `steps:`). I proved this: inserting `    if: github.event_name != 'pull_request'` after `services:` leaves `job_header` free of `if:` (probe returned `false`), while the same insertion before `services:` is caught. So the exact regression this test exists to prevent — Phase 231 GATE-02 / D-06 restated — can be reintroduced after `services:` and the test stays green. The substring match also false-positives on any comment in the header containing `if:`.
**Fix:** Match the job's 4-space property directly over the whole job body, which is position-independent and does not collide with the 8-space step-level `if:` lines:
```elixir
refute job =~ ~r/^    if:/m,
       "the job must run on every event including pull requests; a reintroduced " <>
         "job-level condition is the Phase 231 GATE-02 / D-06 defect restated"
```
(Verified: `~r/^    if:/m` matches the after-`services:` insertion and does not match the current 8-space step conditions.) `job_header/1` can then be removed.

### WR-02: The "fail-closed" gate pin does not assert the `failed=true` accumulation, so a fail-open regression passes

**File:** `test/sigra/install/generated_token_journeys_ci_contract_test.exs:71-78`
**Issue:** The test asserts `gate =~ "if: always()"`, both `steps.*.outcome` references, and the final `[ "$failed" = "false" ]` exit test. But the fail-closed behavior comes from the two `failed=true` assignments inside the step body; those are never asserted. I demonstrated that removing both `failed=true` lines keeps every one of the four assertions true (probe printed `true` for all), yet the gate would then always exit `0` and the job would never fail on a smoke failure — a fail-open gate under a test named "stays fail-closed". A regression that rewrites the gate to stop setting `failed` slips through.
**Fix:** Pin the accumulation, e.g.:
```elixir
assert length(Regex.scan(~r/failed=true/, gate)) == 2,
       "each smoke step must set failed=true on a non-success outcome, or the gate is fail-open"
```

## Info

### IN-01: `section/3` and `named_step!/2` hardcode exact indentation and fail loudly on reindent

**File:** `test/sigra/install/generated_token_journeys_ci_contract_test.exs:221-240`
**Issue:** `section/3` splits on literal markers that include leading indentation and a trailing newline (e.g. `"  generated_admin_playwright_smoke:\n"`, `"  ci-gate:\n"`), and `named_step!/2` requires exactly six spaces before `- name:`. Any reindentation of the job key or step list (e.g. wrapping under a reusable-workflow or `defaults:` block) makes `section/3` raise on `String.split(nil, …)` and `named_step!/2` raise `missing workflow step`. This is brittle, but it fails loudly rather than passing vacuously, so it is not a correctness risk — just maintenance friction. The `ci-gate:`/job-name markers are currently unique in `ci.yml` (verified), so the split picks the right block today.
**Fix:** Acceptable as-is for a contract test. If brittleness bites, anchor on the job key with a regex (`~r/^  generated_admin_playwright_smoke:\n(.*?)^  \S/m`) rather than a fixed-indent literal, or derive step boundaries from `    steps:`.

### IN-02: Incomplete ripgrep removal — `scripts/ci/install-smoke.sh` still shells out to `rg` on the same `ubuntu-24.04` runner

**File:** `scripts/ci/install-smoke.sh:239`, `:242` (adjacent file, not in this phase's changed set)
**Issue:** Commit `e4efa28a1` removed `rg` from the auth smoke because it is absent on the hosted `ubuntu-24.04` runner, but the identical pattern survives in the sibling `install_smoke` job (also `runs-on: ubuntu-24.04`): `compile_warnings="$(rg -c 'warning:' "${compile_log}" | … || true)"`. There it is guarded by `|| true`, so a missing `rg` does not hard-fail the job — instead `compile_warnings` silently becomes `0` and real controller-compile warnings are never reported. This is the same latent under-reporting the auth-smoke fix addressed; it just does not break the lane outright.
**Fix:** Apply the same `grep -c` / `grep -n` substitution in `install-smoke.sh` for parity with the auth smoke, so warning reporting is real on the hosted runner.

---

_Reviewed: 2026-12-22T03:35:11Z_
_Reviewer: Claude (gsd-code-reviewer)_
_Depth: standard_
