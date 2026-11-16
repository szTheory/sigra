# Phase 261 Deferred Items

Out-of-scope discoveries logged by executors. Each is pre-existing and was not fixed by the plan that found it.

## 261-02

- `test/example/lib/example_web/components/layouts.ex` (the `<img src={~p"/images/tasklane-mark.svg"} ... />` line in `app/1`): the example project's own formatter, which includes the HEEx plugin, wants that long tag wrapped. It fails identically on the file at the plan's base commit. The root `mix format --check-formatted` (the CI and plan gate) does not load the HEEx plugin for `test/example/` and passes. Left untouched.

## 261-12

- `test/example/lib/example_web/live/settings_live.ex:133` (`<a href={~p"/dev/mailbox"} ...>`): a verified route to `/dev/mailbox`, which `router.ex` defines only under `Application.compile_env(:example, :dev_routes)` (set in `config/dev.exs` only). Every `MIX_ENV=test` compile of that file therefore prints `no route path for ExampleWeb.Router matches "/dev/mailbox"`, so `MIX_ENV=test mix compile --warnings-as-errors` fails in `test/example` independent of any plan. CI's example compile step runs in the dev env and passes. Plan 261-12's compile verify was amended to `MIX_ENV=dev`. A real fix (a plain string href, or a dev-only branch) is a separate change to an unrelated file; left untouched.
