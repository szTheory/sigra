# Phase 261 Deferred Items

Out-of-scope discoveries logged by executors. Each is pre-existing and was not fixed by the plan that found it.

## 261-02

- `test/example/lib/example_web/components/layouts.ex` (the `<img src={~p"/images/tasklane-mark.svg"} ... />` line in `app/1`): the example project's own formatter, which includes the HEEx plugin, wants that long tag wrapped. It fails identically on the file at the plan's base commit. The root `mix format --check-formatted` (the CI and plan gate) does not load the HEEx plugin for `test/example/` and passes. Left untouched.
