# Phase 267: CI Integrity and Iteration Efficiency - Context

**Gathered:** 2026-11-20
**Status:** Ready for planning

<domain>
## Phase Boundary

Close the actionable CI findings carried by the v1.51 audit: ensure the Phoenix upgrade tests really run when CI requires them, prevent new maintainer identity/home-path and oversized one-use evidence from entering tracked files, and remove repeated admin-eval registration where session reuse is safe. Preserve all current test assertions, the zero-retry rule, and the admin-eval job's non-gating status. Add cheap deterministic preflights before expensive suites and record measured evidence; do not claim savings without comparable measurements.

</domain>

<decisions>
## Implementation Decisions

### Upgrade-test integrity
- Replace the nonexistent `mix archive.list` check with the supported Mix archive listing and verify the actual `phx_new` archive.
- Local developers may get an explicit skip when the archive is absent; `SIGRA_CI_REQUIRED=1` must fail loudly before the upgrade tag can exclude those tests.
- Preserve all upgrade behavior assertions and prove both archive-present and required-but-missing paths with deterministic controls.

### Tracked-tree privacy guard
- Add a deterministic scan of tracked text and binary metadata paths, with planted failure controls and a shrink-only baseline for existing exceptions. Keep `scripts/brand/check-public-diff-privacy.pl` intact and wire the new guard into existing `fast_checks`.
- Treat `Users directory: <name>/` and `home directory: <name>/` paths as sensitive for any username. The repository already contains `$HOME/`; use only that evidence-backed existing identity token for plain-name checks, and do not add other inferred personal names.
- Define the one-use evidence-ledger file class narrowly. Set the smallest documented size cap that accepts the currently legitimate tracked artifacts; reject growth beyond it and test both sides of the limit.
- Do not add a GitHub secret, repository variable, or other settings dependency for identity detection.

### Admin-eval setup cost
- Reuse the repository's existing Playwright `storageState` setup-project pattern to authenticate once per project if the test matrix is safe to share.
- Before reusing state, inspect the suite for mutations that require per-test isolation. If shared auth is unsafe, optimize only the independent setup work and record the remaining cost rather than weakening assertions.
- Keep the full render and probe matrix, zero retries, and the existing non-gating workflow status. Do not move the job into `ci-gate`.

### Validation and delivery
- Run diff/format, script syntax, archive-detection controls, baseline monotonicity, privacy planted-failure checks, and Playwright test discovery before focused tests or full suites.
- Use local checks and `act` only where they can reproduce the relevant job without duplicating required hosted browser or fresh-host evidence.
- Preserve current CI concurrency, cache, and retry behavior unless measured evidence proves a safe improvement. Record setup and suite timings before claiming a reduction.
- Keep PR #384 open; this phase does not authorize merging, changing repository settings, tagging, or releasing.

</decisions>

<code_context>
## Existing Code Insights

### Reusable Assets
- `scripts/brand/check-public-diff-privacy.pl` already guards product diffs; this phase adds a whole tracked-tree safety net without replacing it.
- Playwright design tests already use setup projects and `storageState`; admin-eval can reuse that established pattern.
- `test/test_helper.exs` owns archive detection and upgrade-tag exclusion; `.github/workflows/ci.yml` already has a fast-check job and the library test shard.

### Established Patterns
- CI failures must be surfaced rather than hidden by test exclusions, retries, or new non-gating exceptions.
- Regression guards use planted positive controls and shrink-only baselines for reviewed legacy findings.
- The project prefers deterministic role selectors, stable hooks, and explicit readiness checks in Playwright.

### Integration Points
- Archive presence and `SIGRA_CI_REQUIRED` connect test-helper discovery to the CI library shard.
- The privacy scanner and its self-test connect to the existing `fast_checks` lane.
- Admin-eval setup dependencies and per-project storage state connect through `playwright.config.ts` and `admin-eval.spec.ts`.

</code_context>

<specifics>
## Specific Ideas

- The stale WebKit diagnosis about a 10-second `waitForURL` race is already repaired in the current source branch. Verify that fact before planning; target repeated registration, not the obsolete race.
- Use Playwright `--list` and one authenticated eval smoke before running the full render/probe harness.
- Reconcile actual runner time including retries, rather than relying only on the final logical-job summary.

</specifics>

<deferred>
## Deferred Ideas

- Do not remove or demote the existing UI-process jobs, snapshot baselines, or shared-cache writer in this phase. The UI-process decision requires a replacement catalog plan; the shared-cache decision requires at least five comparable hosted runs.
- Do not change hosted concurrency, cache keys, retries, or gating policy without the evidence required by the existing audit TODOs.

</deferred>
