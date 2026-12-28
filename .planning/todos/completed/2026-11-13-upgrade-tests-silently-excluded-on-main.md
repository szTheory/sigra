---
created: 2026-11-13T00:00:00.000Z
status: completed
title: Upgrade tests are silently excluded on main because test_helper runs a non-existent `mix archive.list`
area: ci
severity: major
resolves_phase: 267
source: v1.50 branch triage (CI-machinery review); confirmed error on Elixir 1.19.5
files:
  - test/test_helper.exs
  - test/upgrade_test.exs
---

`test/test_helper.exs` decides whether the `phx_new` archive is installed by running `mix archive.list`, which is not a Mix task, so the check always fails and `test/upgrade_test.exs` (`:upgrade`, 600 s timeout) is excluded even though CI installs the archive.

Fix: detect the archive with a real check (e.g. `Mix.Tasks.Archive` path lookup or `mix archive` output), and under `SIGRA_CI_REQUIRED=1` fail loudly instead of excluding. Expect extra CI minutes and possibly latent failures. Land on its own PR; positive control: a run where the archive is deliberately absent must go red under `SIGRA_CI_REQUIRED=1`.

## Phase 267 completion — 2026-11-20

The helper now uses supported `mix archive` output and matches only `phx_new-1.8.8`. With `SIGRA_CI_REQUIRED=1`, missing archive discovery fails before ExUnit starts; the local absence controls and exact-version tests pass. The required Library tests shard runs `MIX_ENV=test mix ci` with the flag enabled. Plan 04 passed the complete local alias and PR #384 required CI on `fd809fffe464ad21831e6b100b4ccaad74335a36`; the full local test run reported 3,584 total tests, including archive-gated upgrade tests, with 0 failures. The separate published-source `Upgrade smoke` job is intentionally skipped for pull requests; that does not skip the required archive upgrade tests in the Library shard.
