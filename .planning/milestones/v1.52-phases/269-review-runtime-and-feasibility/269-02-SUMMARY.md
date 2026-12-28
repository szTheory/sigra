---
phase: 269-review-runtime-and-feasibility
plan: "02"
subsystem: ui
tags: [phoenix, phoenix-storybook, liveview, playwright, hex, installer]

# Dependency graph
requires:
  - phase: 269-review-runtime-and-feasibility
    provides: "269-01 guarded Storybook route, accepted dependency resolution, and native/asset measurements"
provides:
  - "Production Users and status_mark specimens rendered in the native Phoenix Storybook catalog"
  - "Focused browser proof for preview fidelity, real authorization boundaries, and default-off runtime isolation"
  - "Production, Hex package, and generated-host feasibility verdict"
affects: [270-tasklane]

actuals:
  tokens: 16623
  tasks: 3
  commits: 6

tech-stack:
  added: []
  patterns:
    - "Synthetic fixed Storybook fixture assigns remain separate from real product authorization and data."
    - "Focused Playwright checks prove enabled and disabled runtime boundaries through ordinary browser navigation."

key-files:
  created:
    - test/example/lib/example_web/storybook/status_mark.story.exs
    - .planning/phases/269-review-runtime-and-feasibility/269-EVIDENCE.json
  modified:
    - test/example/lib/example_web/storybook/review.ex
    - test/example/lib/example_web/storybook/users.story.exs
    - test/example/priv/playwright/storybook/review.spec.ts
    - test/example/test/storybook_route_contract.exs
    - test/example/README.md

key-decisions:
  - "Keep phoenix_storybook 1.5.0 and example phoenix_live_view 1.1.34; the accepted example lock digest is unchanged."
  - "Keep the preview child synthetic and fixed while both stock parents enforce real session and global-admin authorization."
  - "Continue past the Phase 269 cut line with all eight scoped feasibility checks passing; carry the known false status-pill issue to Phase 270 without claiming truthful state semantics."

patterns-established:
  - "The production Users renderer and shipped status_mark/1 primitive are the sources for the review specimens."
  - "Review asset routes and iframe parents use the existing enabled-only authenticated example boundary."

requirements-completed: [STORY-01, STORY-02, STORY-03]

coverage:
  - id: D1
    description: "The native catalog renders the production Users specimen and status_mark/1 with product styles, theme modes, keyboard focus, responsive reflow, and a working mounted product link."
    requirement: STORY-01
    verification:
      - kind: automated_ui
        ref: "review tracer and review fidelity Playwright checks"
        status: pass
      - kind: unit
        ref: "test/example/test/storybook_route_contract.exs enabled mode"
        status: pass
    human_judgment: false
  - id: D2
    description: "Real session and global-admin checks protect the catalog and iframe; disabled loopback and Docker launches keep review routes, assets, and LiveViews absent while product LiveView remains connected."
    requirement: STORY-02
    verification:
      - kind: automated_ui
        ref: "review access and review disabled Playwright checks"
        status: pass
      - kind: integration
        ref: "test/example/test/storybook_route_contract.exs enabled, disabled, and production modes"
        status: pass
    human_judgment: false
  - id: D3
    description: "Production compilation, the unpacked Hex package, and a fresh generated host exclude Phoenix Storybook and MDEx; feasibility evidence records the passing cut line."
    requirement: STORY-03
    verification:
      - kind: integration
        ref: "production route contract, mix hex.build --unpack, and scripts/ci/install-smoke.sh"
        status: pass
      - kind: other
        ref: ".planning/phases/269-review-runtime-and-feasibility/269-EVIDENCE.json"
        status: pass
    human_judgment: false

commits: 6
plan_head_before: ec44867dd5e4d3848985fb04331162e27727a613
plan_head_after: 41f7ceca3a09576a1a011abe27be6bac65cf1146

duration: 143min
completed: 2026-11-21
status: complete
---

# Phase 269 Plan 02: Runtime Feasibility Summary

**Production-faithful Phoenix Storybook Users and status_mark specimens pass preview, access-boundary, default-off, package, and generated-host checks.**

## Performance

- **Recorded window:** 2h 23m, measured from the plan base commit at 16:57 EST through the final scoped code commit at 19:20 EST; this is a commit window, not active coding time.
- **Completed:** 2026-11-21
- **Tasks:** 3
- **Files changed:** 7 across the three plan commits

## Accomplishments

- Rendered the real production Users LiveView and `status_mark/1` primitive in the native catalog. The authenticated iframe inherits product styles, fonts and marks, supports Light, Dark and System, shows keyboard focus, reflows at 1280/1024/1023/390 pixels, and links to the mounted Users route.
- Proved the access distinction through normal behavior: both stock parents enforce real session and global-admin authorization; the child uses fixed synthetic presentation assigns with no real session, token, or scope. Normal logout closed the existing Storybook LiveView, fresh iframe navigation redirected to login, the scope-hook contract covered allowed/missing/denied scope, and the product route mounted through ordinary authorization.
- Verified disabled loopback and Docker launches expose no review routes, assets, or review LiveView while the product LiveView connects. Production compilation, the built Hex package, and a fresh generated host all excluded Phoenix Storybook and MDEx. The machine-readable verdict is in [269-EVIDENCE.json](./269-EVIDENCE.json).

## Task Commits

1. **Task 1: Render and exercise the production preview in the native catalog** — `746ef87a5c3e3c4402bca4018a5b24a965f1e5a4`
2. **Task 2: Prove the enabled and disabled access boundaries** — `5a9ba378a919535b9e91e5470a9b7acb84c42ce0`
3. **Task 3: Verify adopter isolation and record the feasibility decision** — `70f3bc39066b3e4ccd6c89cf7334a47bfb8df4fc`

## Independent Security Review Follow-up Commits

- `5b1e94e05eccfd384aabb47da1ff7ed5813c1e6b` — added delayed ordinary-client and actual compiled-route metadata assertions.
- `41f7ceca3a09576a1a011abe27be6bac65cf1146` — observed the socket before the pre-release check and emitted the outcome only after denial and disconnected assertions passed.

## Files Created/Modified

- `test/example/lib/example_web/storybook/review.ex` — production-backed iframe renderer and theme integration.
- `test/example/lib/example_web/storybook/users.story.exs` — fixed synthetic Users presentation fixture and mounted route link.
- `test/example/lib/example_web/storybook/status_mark.story.exs` — real production primitive story.
- `test/example/priv/playwright/storybook/review.spec.ts` — focused fidelity, access, disabled-runtime, and product-mount assertions.
- `test/example/test/storybook_route_contract.exs` — enabled/disabled/production route and mount contract.
- `test/example/README.md` — opt-in runtime and repeatable local verification instructions.
- `269-EVIDENCE.json` — source-pinned measurements, scoped check outcomes, and cut-line verdict.

## Verification

- Enabled development compile with warnings as errors and enabled route contract passed.
- Focused browser checks passed for tracer, preview fidelity, authorization, logout/reconnect/navigation denial, and normal product mounting. The fixture was checked at wide and narrow widths with Light, Dark, and System themes, keyboard focus, accessibility scanning, product assets, and its mounted route link.
- Disabled loopback and named Docker launch checks passed; non-loopback enabled configuration was rejected before endpoint startup.
- Root isolation/inventory checks passed (7 tests, 0 failures); the example suite passed (274 tests, 0 failures, 198 excluded). Plan-owned Elixir files passed formatting.
- Production compile and route contract passed with Storybook explicitly enabled in the environment but absent from the production graph. The unpacked Sigra 1.7.2 package (2,884,898 bytes) contained no Storybook/MDEx code, dependency, installer reference, or review assets. The pinned Phoenix installer 1.8.8 smoke passed, including generated-host compile, migrations, OAuth generation, and 14 tests; its dependencies, routes, source and static assets excluded Storybook/MDEx.
- The example lock SHA-256 remained `5d10c2e3e87afd197b89631fd22316c54f59346a02f07d21359dd8b7d536042c`. The 269-01 native and asset measurements were reused; no hosted CI run or hosted status is claimed.

## Open Product Finding

Wave 1 observed false status pills because the shared production renderer's `maybe_append/3` only checks for nil. Status truthfulness remains unproven and is carried to Phase 270; this plan did not change the renderer or count status semantics as a passing criterion.

## Issues Encountered

- The full example formatter check reports pre-existing drift, including `test/example/lib/example_web/live/admin/design_gallery_live.ex` and `test/example/lib/example_web/components/demo_bar.ex`. The phase’s files pass the focused formatter check.
- The route contract file is outside the normal ExUnit discovery filter, so it was invoked explicitly in enabled, disabled, and production modes.
- Buildx's shared default config was not writable in the sandbox; the scoped build passed with a task-owned `BUILDX_CONFIG`. The generated-host smoke was rerun once using its documented PostgreSQL port after the first attempt used a mismatched port; the corrected run passed.

## Deviations from Plan

No implementation or scope deviations. These were bounded environment adjustments; full-example formatting drift is recorded separately in the evidence artifact.

## Independent Security Review Addendum

- The route contract now checks the compiled catalog root, wildcard story, and iframe route records themselves: LiveView module/action, router plug/action, session names, exact route options, root layouts, ordered authentication/global-admin/package hooks, and the stock `PhoenixStorybook.Router.__session__/7` MFA (the connection plus six expected arguments).
- The focused browser case fetched the authorized regular catalog JavaScript with `route.fetch` before logout and held delivery. A second page in the same context logged out and a fresh protected request redirected to login. Releasing the original script produced the recorded result `login_redirect`, `websocket_attempts=1`, `protected_connected=0`. The test first proves the authorized catalog/product mount and prints its structured outcome only after the denial and disconnected assertions pass.
- The warnings-as-errors compile, enabled route contract, and single focused Playwright case passed on the unchanged lock. Exact outputs are retained at `/private/tmp/sigra-storybook-269-02/security-compile.log`, `/private/tmp/sigra-storybook-269-02/security-route-contract.log`, and `/private/tmp/sigra-storybook-269-02/security-browser-final.log`. The uniquely named database, server, and generated Playwright results were removed after the run.

## Next Phase Readiness

The Phase 269 cut line is clear: all eight required feasibility checks passed. Phase 270 can proceed with the false-status-pill finding explicitly unresolved.

## Self-Check: PASSED

The plan/evidence files exist, and all six commits counted from the recorded plan base are ancestors of the review follow-up source revision. The structured verdict records both review findings as passing.
