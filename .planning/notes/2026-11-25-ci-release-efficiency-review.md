# CI and Release Efficiency Review — 2026-11-25

## Outcome

Keep the existing CI and release gates and cadence. Do not add broad `act` execution as a
prerequisite or change the CI graph based on the available measurement. Use fresh per-job duration
and cache data before proposing a workflow optimization. Run cheap consistency checks before long
jobs, use the closest faithful local command, and record any hosted-only evidence gap.

The repository already has local parity for `mix ci`, dep-off, installer/upgrade/HTTP smokes, and
generated-host Playwright checks. The four-leg installer matrix has its own `act` runner at
`scripts/ci/install-matrix-local.sh`. GitHub event delivery, required-check behavior, protected
environments and secrets, artifact retention, and real Hex/Pages publishing still need hosted
evidence.

## Measurement

The latest recorded comparison in the [Phase 267 validation](../milestones/v1.51-phases/267-ci-integrity-and-iteration-efficiency/267-VALIDATION.md:84)
shows run `44829535493` at 450 seconds wall time and 2,423 runner-seconds versus baseline run
`44747019875` at 459 seconds and 2,420 runner-seconds. This is within measurement noise; it does
not support a savings claim. The longest required seams were admin behavior at 413 seconds,
design gallery at 373 seconds, and install golden at 298 seconds. Re-measure a current run before
changing these jobs.

## Follow-up

- Keep the post-run review of measured duration, critical path, duplicate setup, and cache results
  as a standing CI/release step.
- Keep the dedicated install-matrix runner's fresh-container behavior. It intentionally avoids
  `--reuse` because reused containers can retain stale BEAM file handles and fail a later run with
  `ETXTBSY`.
- Treat `.actrc` as a local compatibility mapping: its Ubuntu 20.04 image does not prove parity
  with a GitHub Ubuntu 22.04 or 24.04 runner.
- Track task-owned processes and temporary resources, inspect ownership before stopping processes,
  and clean up after their last use. Preserve shared and ambiguous resources.

## Provenance

This review combined a policy/discoverability audit with a read-only CI/release-flow audit. The
recommendation was checked against the local parity commands, `scripts/ci/install-matrix-local.sh`,
`.actrc`, and the Phase 267 recorded run metrics. The corresponding policy and entry-point changes
are in [Verification Policy](../VERIFICATION-POLICY.md#ci-and-release-efficiency),
[`CONTRIBUTING.md`](../../CONTRIBUTING.md#ci-overview),
[`MAINTAINING.md`](../../MAINTAINING.md#ci-efficiency-and-release-preflight), and the local
[`act` runbook](../../scripts/uat/RUNBOOK.md#running-ci-locally-with-act-phase-1011).

No hosted CI/release run or Docker resource was started for this documentation review.
