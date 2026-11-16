# Phase 261 Deferred Items

Out-of-scope discoveries logged by executors. Each is pre-existing and was not fixed by the plan that found it.

## 261-02

- `test/example/lib/example_web/components/layouts.ex` (the `<img src={~p"/images/tasklane-mark.svg"} ... />` line in `app/1`): the example project's own formatter, which includes the HEEx plugin, wants that long tag wrapped. It fails identically on the file at the plan's base commit. The root `mix format --check-formatted` (the CI and plan gate) does not load the HEEx plugin for `test/example/` and passes. Left untouched.

## 261-12

- `test/example/lib/example_web/live/settings_live.ex:133` (`<a href={~p"/dev/mailbox"} ...>`): a verified route to `/dev/mailbox`, which `router.ex` defines only under `Application.compile_env(:example, :dev_routes)` (set in `config/dev.exs` only). Every `MIX_ENV=test` compile of that file therefore prints `no route path for ExampleWeb.Router matches "/dev/mailbox"`, so `MIX_ENV=test mix compile --warnings-as-errors` fails in `test/example` independent of any plan. CI's example compile step runs in the dev env and passes. Plan 261-12's compile verify was amended to `MIX_ENV=dev`. A real fix (a plain string href, or a dev-only branch) is a separate change to an unrelated file; left untouched.

## 261-03

- `test/example/priv/static/assets/css/app.css` `.sg-nav-link:focus-visible` and `.sg-scope-switch__item:focus-visible`: both set `outline: none` and show only the hover tint (`--sg-color-brand-soft` ground, `--sg-color-brand-strong` text), not `--sg-focus-ring`. Every other `:focus-visible` consumer in the template and in `app.css` reads `var(--sg-focus-ring)`, so they inherited the new two-layer ring with no edit. These two set no ring colour of their own (so the plan's "change a consumer that sets its own ring colour" rule did not apply) and a tint-only focus state is existing behaviour that belongs to the layout phase (Phase 262). Left untouched.
