# Phase 261 Deferred Items

Out-of-scope discoveries logged by executors. Each is pre-existing and was not fixed by the plan that found it.

## 261-02

- **Status:** resolved
- **Resolution:** The HEEx image tag was wrapped to satisfy the example formatter; the touched example file's formatter check passes.

- `test/example/lib/example_web/components/layouts.ex` (the `<img src={~p"/images/tasklane-mark.svg"} ... />` line in `app/1`): the example project's own formatter, which includes the HEEx plugin, wants that long tag wrapped. It fails identically on the file at the plan's base commit. The root `mix format --check-formatted` (the CI and plan gate) does not load the HEEx plugin for `test/example/` and passes. Left untouched.

## 261-12

- **Status:** resolved
- **Resolution:** The dev-only mailbox link is isolated behind a helper, and the example compiles in test with warnings treated as errors.

- `test/example/lib/example_web/live/settings_live.ex:133` (`<a href={~p"/dev/mailbox"} ...>`): a verified route to `/dev/mailbox`, which `router.ex` defines only under `Application.compile_env(:example, :dev_routes)` (set in `config/dev.exs` only). Every `MIX_ENV=test` compile of that file therefore prints `no route path for ExampleWeb.Router matches "/dev/mailbox"`, so `MIX_ENV=test mix compile --warnings-as-errors` fails in `test/example` independent of any plan. CI's example compile step runs in the dev env and passes. Plan 261-12's compile verify was amended to `MIX_ENV=dev`. A real fix (a plain string href, or a dev-only branch) is a separate change to an unrelated file; left untouched.

## 261-07

- **Status:** resolved
- **Resolution:** The live admin design guides and panel lenses cite the canonical v2 brand book. Stale example CSS and Playwright comments now describe the host/admin font ownership accurately. Space Grotesk remains intentionally scoped to Tasklane host chrome.

- `guides/reference/admin-fractal-scorecard.md` (D2 row), `guides/reference/admin-graphic-design-lens.md` (lines ~44, 125, 203, 424) and `scripts/panel/lenses.mjs` (lines ~104, 184): still describe Space Grotesk, `#c2410c` / `#fdba74` and the old logo as the admin identity. Documentation and panel-prompt text only, no runtime dependency; the same three files are already named by the pending todo `2026-11-13-residual-brandbook-pointers.md` and sit outside the BPOL-06 approval. Left untouched.
- `test/example/priv/static/assets/css/app.css` comments at ~54, ~91 and ~2413 say the `sg-*` admin chrome keeps Space Grotesk via `--font-sans`; since plan 261-04 the admin shell reads its opt-in Instrument Sans. Comment wording only; app.css has a stray-comment hazard and plan 261-07 forbids editing it, so they are left stale. `demo-showcase.spec.ts:332` carries the same stale phrase in a comment.
- Space Grotesk itself (woff2, `@font-face`, `--font-sans` override) is KEPT for the Tasklane host chrome (`default.css` feeds the override to the `html` font); see the "Retired suite face disposition" in `261-07-SUMMARY.md`. Retiring it needs a host typeface decision.
