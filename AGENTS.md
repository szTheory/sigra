# Agent Notes

For admin UI work, follow `guides/reference/admin-ui-principles.md` and `guides/reference/admin-design-contract.md`.

Key constraints:

- Preserve the `sg-*` cascade-layer/BEM design system.
- Use the current Kiln brand book in `brand/` (`brand/BRAND.md` and `brand/tokens.json`). Preserve public `--sg-*` token names.
- Support Light, Dark, and System modes.
- Keep Playwright/admin UI tests deterministic: role selectors, stable hooks, LiveView readiness, no sleeps.
- When planning or reviewing a UI change, use the [v1.52 review lessons](.planning/notes/2026-11-22-ui-review-lessons.md). Rehearse the changed task as a first-time user and address likely repeat feedback before presenting it.

## Milestone direction and review

- For material direction decisions that call for fan-out, use [the project fan-out prompt](prompts/fan-out-prompt.txt). Review distinct questions through the relevant lenses, check primary sources and sibling claims, challenge the combined recommendation, and stop when another pass would leave the decision unchanged. Record the outcome and provenance in `.planning/`.
- Prefer existing code or a small local implementation for bounded needs. Add a dependency when its demonstrated benefit outweighs its tree, security and maintenance costs, with a clear boundary for adopters.
- Execute the approved milestone in OpenGSD autonomous mode when the owner selects it. At every milestone end, follow [Milestone-end product review](.planning/METHODOLOGY.md#milestone-end-product-review) and open the verified Storybook for feedback.

## Automation-first verification

- Within explicitly authorized work, replace human verification and UAT with deterministic tests, browser automation, CI polling, and committed machine-readable evidence.
- Before a long test suite, build, server boot, or CI run, run the cheapest relevant consistency checks first: diff/format and static parsing, generated-copy parity, focused contract checks, live-spec ownership reconciliation, and browser-runner `--list` when applicable. Fix preflight failures before starting the long gate; record material bottleneck findings with phase evidence.
- Agents may create or update scoped evidence branches and pull requests, dispatch CI workflows, inspect run logs, and enable auto-merge when those actions are required by the authorized delivery workflow.
- Retry transient failures once and automatically diagnose and repair deterministic failures. Never waive, auto-approve, or mark missing evidence as passed; block with durable diagnostics when a requirement cannot be proven automatically.
- Do not use automation-first verification as authority to start unrelated phases or expand product scope.
- Before starting hosted CI or release/CD gates, run the closest relevant local checks first. Use `act` for jobs its local Docker/runtime setup can reproduce; otherwise run the exact repository commands and record any hosted-only gap. A local pass never substitutes for a required GitHub status.
- Whenever CI is running or finishes, review measured job durations, the critical path, repeated work, and cache misses for evidence-backed speed or cost improvements that preserve coverage and security. Avoid speculative caches, concurrency, or weaker gates.
- When using Docker, give project-owned containers, networks, and volumes descriptive project/purpose names or labels; track the resources created by the task and remove those resources when done. Remove an image only when it is uniquely owned by the task. Never use global prune commands or remove pre-existing/shared resources.
- Track and clean up task-owned background processes and temporary resources after their last use. Inspect process identity and ownership before stopping anything; leave shared or unclear processes alone. See the [canonical verification policy](.planning/VERIFICATION-POLICY.md#ci-and-release-efficiency) and [process cleanup guidance](.planning/VERIFICATION-POLICY.md#task-owned-process-and-resource-cleanup).
- Put disposable output in a per-task temporary directory. Before pausing or finishing, close task-owned test processes, retain required evidence, remove obsolete scratch files, test reports, traces, caches, and disposable resources, then verify cleanup. Preserve user files, active services, and shared caches across projects and sessions.

## GitHub API usage

- Use at most one CI watcher per workflow run. Never use the three-second `gh run watch` default; use `gh run watch <run-id> --repo szTheory/sigra --compact --interval 60 --exit-status`.
- Do not poll the same run from multiple agents. Reuse the active watcher's result.
- After a run completes, fetch its structured summary once. Fetch failed logs only when the conclusion is a failure.
- Before a long watch, inspect `gh api rate_limit`. If the REST `core` budget has 250 or fewer requests remaining, make no further CI polling requests until its reported reset time.
- Treat HTTP 403 or 429 rate-limit responses as a hard stop until GitHub's reported reset or retry time; do not retry them immediately.
