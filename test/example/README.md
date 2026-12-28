# Tasklane — Sigra Demo App

Tasklane is a fictional **project/work tracker** (the Linear/Asana/Jira space) whose
sign-in, organizations, MFA, sessions, and audit are all powered by Sigra — the
product itself (boards/tasks) is intentionally out of scope so the demo stays a focused
auth showcase. It is the runnable local companion for Sigra's canonical evaluator walkthrough:
[Demo Showcase](https://hexdocs.pm/sigra/demo-showcase.html).

## Try it locally

### Prerequisites

- Elixir 1.19+
- Erlang/OTP 27+
- Docker Desktop, or PostgreSQL reachable through `PG*` environment variables

Recommended Docker path from the repo root:

```bash
scripts/uat/up.sh
```

The script starts a project-scoped Postgres container on an available local
port, creates and migrates the demo database, seeds the evaluator personas,
and prints the exact server command and URLs. It also writes the current
runtime values to `tmp/uat.env`, which is ignored by git.

In a second terminal, run the server command printed by `scripts/uat/up.sh`.
It includes the discovered `PG*`, `PORT`, and `SIGRA_EXAMPLE_URL` values:

```bash
cd test/example && PGHOST=127.0.0.1 PGPORT=<printed-postgres-port> PORT=<printed-app-port> SIGRA_EXAMPLE_URL=<printed-app-url> iex -S mix phx.server
```

Then visit the printed `/demo/credentials` URL first.

For a stable `.localhost` URL, use the shared local Traefik proxy:

```bash
scripts/dev-proxy/up.sh
scripts/uat/up.sh --proxy
```

That route starts Tasklane as a Docker `web` service on the external Docker
network named `proxy` and lets the shared `dev_proxy-traefik-1` route
`http://sigra.localhost`. Sigra does not start its own port-80 Traefik in this
path. The proxy helper is a generic local-dev convenience shipped by Sigra;
any compatible Traefik attached to `proxy` works. If you need an isolated fallback proxy, use
`scripts/uat/up.sh --private-traefik`, which binds
`http://sigra.localhost:18080` by default.
Proxy mode recompiles the local Sigra path dependency on startup and refuses to
start if another running UAT web container already claims the same
`SIGRA_UAT_PROXY_HOST`. If the Dockerized app is already running and you change
Sigra library code, refresh the compiled dependency with:

```bash
scripts/uat/up.sh --refresh-code
```

### Everyday commands

```bash
scripts/uat/status.sh       # reprint URLs, ports, and the server command
scripts/uat/up.sh --refresh-code
scripts/uat/up.sh --print-env
scripts/uat/down.sh         # stop containers, keep the database volume
scripts/uat/down.sh --purge # stop containers and delete this stack's database volume
```

`scripts/uat/up.sh` chooses a Compose project name from your user, branch, and
checkout path. That lets multiple Sigra checkouts, or sibling Elixir libraries
with their own demo UIs, run side by side. Postgres and Phoenix use available
localhost ports by default, so the stack does not reserve `5432` or `4000`.

When you need fixed ports for external callbacks or a debugger, opt in:

```bash
SIGRA_UAT_PG_PORT=5432 SIGRA_EXAMPLE_PORT=4000 scripts/uat/up.sh
```

If a fixed port is already occupied, Docker or Phoenix will fail loudly. Drop
the override and rerun `scripts/uat/up.sh` to return to conflict-free dynamic
ports.

### Manual setup without Docker

If you already have PostgreSQL running locally, you can skip the UAT helper:

```bash
cd test/example
mix setup && mix phx.server
```

## Optional Storybook review catalog

The example's Phoenix Storybook catalog is an opt-in development tool. Set
`SIGRA_STORYBOOK=1` and bind `SIGRA_EXAMPLE_BIND=127.0.0.1`; the configuration
rejects review mode on any other bind address. The catalog is at
`/storybook` and opens without signing in. Phoenix Storybook is
pinned as a development-only example dependency; it is not part of the Sigra
package or the generated host.

To start a repeatable local review server, first run `scripts/uat/up.sh` from the
repository root to create and seed its disposable PostgreSQL database. Use the
Postgres port it prints in the commands below:

```bash
cd test/example
MIX_ENV=dev mix deps.get
MIX_ENV=dev PGHOST=127.0.0.1 PGPORT=<printed-postgres-port> PGUSER=postgres PGPASSWORD=postgres PGDATABASE=example_dev mix setup

MIX_ENV=dev SIGRA_STORYBOOK=1 SIGRA_EXAMPLE_BIND=127.0.0.1 PORT=4389 PGHOST=127.0.0.1 PGPORT=<printed-postgres-port> PGUSER=postgres PGPASSWORD=postgres PGDATABASE=example_dev mix compile --warnings-as-errors
nohup env MIX_ENV=dev SIGRA_STORYBOOK=1 SIGRA_EXAMPLE_BIND=127.0.0.1 PORT=4389 PGHOST=127.0.0.1 PGPORT=<printed-postgres-port> PGUSER=postgres PGPASSWORD=postgres PGDATABASE=example_dev mix phx.server > /tmp/tasklane-storybook.log 2>&1 < /dev/null &
```

Start with [Sign-in Investigation](http://127.0.0.1:4389/storybook/user_flows/support_investigations/sign_in_investigation).
The sidebar groups stories by User Flows, Screens, Areas, Patterns, and
Primitives. The Support Investigation folder contains the investigation flows.
Named cases appear under their owning screen or area.

The investigation is a guide in the Phoenix Storybook catalog. Product
previews load Sigra's styles and fonts in iframes. The toolbar keeps Light,
Dark, and System visible so a reviewer can select a mode directly.
The Users screen renders inside the example's real admin shell. The Dense
Results screen combines the User Health, Users Filter Panel, and Users
Results areas. The Admin Top Bar area covers empty and short directories,
searchable directories, recent organizations, long names, restricted access,
and an unavailable directory. Open the scope control in Six Organizations
to try search. The Admin Sidebar area shows the active route in both scopes.
Search actions and quick filters are Patterns, with the underlying
controls under Primitives.
The rows are synthetic fixtures. Links into `/admin` open the mounted example
and require the appropriate Tasklane admin session.

Each story shows its catalog location. The segmented links above a preview
jump to variations on primitive pages and open related stories elsewhere.
User Health, Users Results, and the Users and Audit filter panels have
separate cases for the real states each area displays.

Run the focused enabled checks from the repository root. The tracer records the
package's actual asset URLs for the access and disabled checks:

```bash
SIGRA_EXAMPLE_URL=http://127.0.0.1:4389 SIGRA_STORYBOOK_ASSET_RECORD=/tmp/tasklane-storybook-assets.json npm --prefix test/example/priv/playwright test -- --config=storybook/playwright.config.ts --grep 'review support flow|review fidelity|review navigation'
export SIGRA_STORYBOOK_ASSET_PATHS="$(jq -c . /tmp/tasklane-storybook-assets.json)"
SIGRA_EXAMPLE_URL=http://127.0.0.1:4389 npm --prefix test/example/priv/playwright test -- --config=storybook/playwright.config.ts --grep 'review access'
```

For a disabled loopback launch, compile with `SIGRA_STORYBOOK=0`, a distinct
`MIX_BUILD_PATH`, and `PORT=4390`; for the Docker bind check, build the example
with `scripts/uat/Dockerfile.example` and run it with `SIGRA_STORYBOOK=0` on an
isolated project network, publishing only `127.0.0.1:4391`. Point the same
browser check at each disabled URL:

```bash
SIGRA_EXAMPLE_URL=http://127.0.0.1:4390 npm --prefix test/example/priv/playwright test -- --config=storybook/playwright.config.ts --grep 'review disabled'
SIGRA_EXAMPLE_URL=http://127.0.0.1:4391 npm --prefix test/example/priv/playwright test -- --config=storybook/playwright.config.ts --grep 'review disabled'
```

After changing the pinned Phoenix Storybook version, rerun the route contract
and focused browser checks. The contract verifies the package's route helpers,
iframe metadata, and stock layout options that the isolated preview depends on.

## Demo Personas

All personas use the `@demo.tasklane.test` email domain. Passwords are public-by-design demo credentials — never use them in production.

| Email                  | Password               | Feature demonstrated                                                                               |
| ---------------------- | ---------------------- | -------------------------------------------------------------------------------------------------- |
| admin@demo.tasklane.test | DemoAdmin1!SecurePass  | Admin/operator coverage — TOTP MFA, passkey display row, multi-org ownership, and audit inspection |
| alice@demo.tasklane.test | AliceDemoPass1!        | Happy path confirmed user baseline                                                                 |
| bob@demo.tasklane.test   | BobDemoPass1!Beta      | TOTP MFA enrolled plus org-owner coverage                                                          |
| carol@demo.tasklane.test | CarolDemoPass1!Github  | Seeded GitHub OAuth-linked identity row for inspection                                             |
| dave@demo.tasklane.test  | DaveDemoPass1!Locked   | Locked and unconfirmed rough edge                                                                  |
| frank@demo.tasklane.test | FrankDemoPass1!Deleted | Scheduled deletion lifecycle (still active)                                                        |

## Rough Edges

**Dave — locked and unconfirmed:** Dave's account is locked AND unconfirmed. Try signing in — with the correct password or a wrong one — and look at the failure message. The message comparison Sigra tests for the sign-in screen is an existing versus an unknown address at a single attempt; the locked and unconfirmed states, repeated attempts and timing are not part of that comparison. Unlock via /admin/users as the admin persona.

**Frank — scheduled deletion:** Frank's `scheduled_deletion_at` is set — the account is still active and accessible. Inspect via /admin/users as the admin persona.

**Carol — seeded OAuth identity vs live provider flow:** Carol has a seeded GitHub identity row for inspection in admin detail views, but live GitHub OAuth still requires evaluator-supplied provider credentials.

## Dev Tools

- `/dev/mailbox` on the printed app URL — Swoosh local email inbox (confirmation emails, password reset links, magic links)
- `/demo/credentials` on the printed app URL — In-app credentials cheat-sheet (all personas listed while the server is running)

## Learn More About Sigra

- [Demo Showcase guide](https://hexdocs.pm/sigra/demo-showcase.html) — canonical evaluator path with screenshot grid and proof boundaries
- [Getting Started](https://hexdocs.pm/sigra/getting-started.html) guide
- [Full documentation](https://hexdocs.pm/sigra) on Hexdocs
