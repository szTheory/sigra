# Contributing to Sigra

## Developing

- Elixir/OTP versions are pinned in `.tool-versions`; use `asdf` or your preferred version manager.
- Library tests require PostgreSQL (`PGUSER` / `PGPASSWORD` / `PGHOST`); see `CLAUDE.md` for a Docker one-liner.
- The `test/example` app is the generated-host fixture used by installer drift tests and Playwright smoke runs.

**Releases:** Hex + GitHub releases are automated via **Release Please** on `main` (see [`MAINTAINING.md`](MAINTAINING.md)). Use **conventional commits** (`feat:`, `fix:`, …) so the Release PR gets the right semver bump; routine `mix test` and CI do not require Node.js or external planning audit tooling.

## Reproducing the PR gate locally (mix ci)

Run `mix ci` to reproduce the locally-faithful library gate without leaving your terminal. It chains exactly nine legs in the same order as CI:

1. `format --check-formatted` — committed Elixir sources are formatted.
2. `deps.get --check-locked` — `mix.lock` matches the declared dependencies.
3. `deps.unlock --check-unused` — the lock contains no unused dependency entries.
4. `compile --warnings-as-errors` — library compiles with zero warnings.
5. `cmd bash scripts/ci/admin-css-conformance.sh` — shipped admin CSS values follow the token and interaction constraints.
6. `cmd bash scripts/ci/admin-token-completeness.sh` — every shipped admin token is documented.
7. `test --exclude scaffold` — the ordinary library suite; scaffold-tagged modules are deliberately excluded so no receiver runs twice.
8. `ci.install_golden` — the one explicit `mix test` receiver for all six scaffold modules: upgrade, generator passkeys opt-out, passkeys JS, golden diff, idempotency, and vault promotion. This leg owns those modules exactly once, including golden diff and idempotency.
9. `sigra.dep_off` — dep-off guard: unlocks `:threadline`, re-compiles without it (`--warnings-as-errors`), then runs the tagged `--only threadline_guard` subset.

CI's `library_tests_shard` job is the sole library-suite owner and calls the same command directly with `MIX_ENV=test mix ci`. The byte-stable `Library tests` job remains the protected aggregation of that owner. Local parity is retry-free: retries are not part of `mix ci`.

If `mix ci` is red, your PR will be red. If `mix ci` is green, the locally-faithful portion of the gate is green (CI-only lanes may still fail; see below).

### Prerequisites

**Live Postgres** — every test leg except the planning contract-lock tests requires a live PostgreSQL instance. See `CLAUDE.md` ("Local development prerequisites") for full instructions. Quick path:

```
scripts/db/up.sh        # boots ephemeral Dockerized test PG, writes tmp/db.env
source tmp/db.env       # exports SIGRA_TEST_PG_* into the current shell
```

Without `direnv`, you must `source tmp/db.env` in every new shell before running `mix test` or `mix ci`. If you run a local Postgres on port 5432, the fallback defaults apply automatically.

**phx_new 1.8.8 archive** — the `ci.install_golden` leg generates a Phoenix app via `phx_new` and diffs it against a committed fixture. A different local archive version produces spurious byte-diffs and a red gate. Install the pinned version:

```
mix archive.install --force hex phx_new 1.8.8
```

The fixture is reblessed against 1.8.8 — use this version locally to keep your gate in sync with CI.

### CI lanes outside `mix ci`

These lanes are separate from the library-focused `mix ci` command. Some need hosted evidence; generated-host behavior checks also have local runners.

- **Ubuntu-baselined Playwright visual snapshots** (`admin-checkpoints-*`, `admin-design-*`): pixel baselines are captured on Ubuntu with specific system fonts. Local macOS runs produce sub-pixel font-metric diffs that diverge from the stored PNGs even when the UI is correct. Do **not** re-record baselines locally. Instead, download the `admin-example-report` artifact from the GitHub Actions run and open `playwright-report/index.html` in your browser.
- **Example-app Playwright lanes** — run the relevant example-app browser tests from `test/example/priv/playwright` with `npm test`; consult `playwright.config.ts` for their server and environment requirements.
- **Generated-host browser lanes** — these are locally runnable against fresh installed hosts. From the repository root, run the same helpers used by CI:
  ```bash
  GITHUB_WORKSPACE="$PWD" scripts/ci/admin-acceptance-smoke.sh --test all
  GITHUB_WORKSPACE="$PWD" scripts/ci/generated-public-auth-smoke.sh --matrix tests/generated-public-auth.spec.ts
  ```
  They need the local test Postgres (`scripts/db/up.sh`, then `source tmp/db.env`), the pinned `phx_new` 1.8.8 archive, Playwright npm dependencies, and Chromium. These runs prove generated-host behavior; they do not prove Ubuntu screenshot baselines, GitHub Actions expressions, required-check wiring, or artifact retention.
- **Heavy install and HTTP smokes** — these run the full `phx.new + sigra.install` scaffolding against a live dev server. You can run them manually:
  - `scripts/ci/install-smoke.sh` — scaffolds a new host app and boots it.
  - boot the example app + `scripts/ci/http-smoke.sh` — hits live HTTP endpoints.

### Optional local hygiene (not in the PR gate)

These are useful for code quality but are deliberately **not** part of `mix ci` because they are not required checks in the PR gate. Running them locally may produce reds that CI does not enforce:

- `mix credo --strict`
- `mix dialyzer`

`mix_audit` is also intentionally omitted from the PR gate.

### Known non-regression mix test failures (v1.40)

The following failures appear on a stock v1.40 checkout and are **not regressions** — do not investigate them as new failures:

- **golden_diff_test.exs** — red if your local phx_new archive differs from 1.8.8 (install 1.8.8 to fix).
- **UpgradeIntegrationTest** (3 tests) — require a specific database and environment configuration not present in a default dev setup.

## CI overview

Before dispatching or waiting on a hosted CI or release gate, use the [CI efficiency and release preflight](MAINTAINING.md#ci-efficiency-and-release-preflight) guidance for cheap local checks, suitable `act` runs, measured runtime review, and resource cleanup.

- **Library/scaffold/golden parity** — `MIX_ENV=test mix ci` remains the literal local parity command for the nine-leg library, scaffold, and golden gate. `library_tests_shard` is the direct executor; `library_tests / Library tests` is its byte-stable terminal aggregate and protected check, not a second executor.
- **Example + install matrix** — compiles the example app and runs installer smoke paths. The four-leg installer matrix has a dedicated local runner at `scripts/ci/install-matrix-local.sh`.
- **Milestone verification gate** — `scripts/ci/milestone-verification-gate.sh` ensures completed milestone phases keep a verification report on disk.
- **Installer milestone audit** — `scripts/ci/installer-milestone-audit.sh` (paths-filtered on pull requests) encodes critical installer integration checks (INT-01..INT-03).
- **Playwright** — `example_playwright_shard` is the direct five-seam executor for `admin_behavior`, `admin_checkpoints`, `design_gallery`, `non_admin_smoke`, and `demo_showcase`. `example_playwright_smoke / Example Playwright smoke (full lifecycle)` reads those seam results as the terminal aggregate; it does not execute the browser seams itself. Curated admin checkpoint PNGs are collected under `test/example/priv/playwright/artifacts/admin-checkpoints/`.
- **Intentional non-PR signal: admin eval** — `admin_eval_render` is intentionally non-PR and runs on push, schedule, and workflow_dispatch; it is a hard diagnostic signal rather than a PR executor or protected required check.
- **Intentional non-PR signal: design recapture** — `admin_design_recapture` is intentionally non-PR and runs on push, schedule, and workflow_dispatch for its guarded baseline-recapture conditions; it is likewise not a PR executor or protected required check.
- **Admin artifact bundle contract** — after a green Playwright admin run, `scripts/ci/admin-artifact-bundle-contract.sh` asserts the curated PNG bundle meets minimum count and file size.

## Reviewing admin Playwright artifacts

1. Open the GitHub Actions run for **Example Playwright smoke (full lifecycle)** (job id `example_playwright_smoke`) or the generated-host variant **`generated_admin_playwright_smoke`** when reviewing installer parity.
2. Download the **`admin-example-report`** artifact (HTML report plus bundled files).
3. In the extracted tree, open `playwright-report/index.html` and confirm the five checkpoint scenarios appear green for **admin-checkpoints-chromium**, **admin-checkpoints-mobile**, and **admin-checkpoints-dark**.
4. Under `artifacts/admin-checkpoints/`, confirm at least **15** non-trivial PNG files (curated reviewer bundle); the CI step `Admin artifact bundle contract` enforces count and a minimum size per file.
5. For template-only changes, confirm the **Installer milestone audit** job ran on your pull request (it skips when no files under `priv/templates/sigra.install/` or `lib/sigra/install/` changed).

## Playwright reports on GitHub Pages (optional)

This repo can host a browsable mirror of the Playwright HTML report (including **videos** on the checkpoint and generated-host lanes when published via the dedicated workflow).

1. Run **Playwright reports (GitHub Pages)** once on **`main`** (Actions → Run workflow, or wait for schedule / path-filtered push). The job pushes `gh-pages`, then calls the GitHub REST API (`scripts/ci/ensure-github-pages-legacy-branch.sh`) to **create or switch** the repo’s Pages source to **legacy build from branch `gh-pages` at `/`**, so you usually **do not** open **Settings → Pages** manually.
2. Project URL: `https://<owner>.github.io/<repository>/` (for example `https://szTheory.github.io/sigra/`). Private repositories may require a paid GitHub plan for Pages.
3. The site root lists each run under `runs/<YYYYMMDD-<run_id>>/` with a link into `playwright-report/index.html`. Older run folders are pruned (seven-day policy in the assemble script).

**If the API step fails with 403** (some orgs restrict `pages:write` on `GITHUB_TOKEN`), set Pages once in **Settings → Pages** → **Deploy from a branch** → **`gh-pages`** / **`/`**, then re-run the workflow.

**If Pages is already set to “GitHub Actions”** (`build_type: workflow`), the ensure script **does not** change it; use Settings or migrate the workflow to `deploy-pages` yourself.
