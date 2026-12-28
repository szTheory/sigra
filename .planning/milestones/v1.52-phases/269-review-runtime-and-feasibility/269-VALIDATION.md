---
phase: "269"
slug: review-runtime-and-feasibility
status: validated
nyquist_compliant: true
wave_0_complete: true
created: 2026-11-21
---

# Phase 269 — Validation Strategy

The review launcher is default-off. The positive control uses the same approved loopback dev build, synthetic database and ordinary admin login as the review. Negative controls use independent launch modes and fresh browser contexts.

## Test Infrastructure

| Property | Value |
|---|---|
| Framework | Existing Elixir/Mix ExUnit, Playwright Chromium and `@axe-core/playwright`, PostgreSQL and example seeds |
| Main configuration | `test/example/config/dev.exs`, `test/example/mix.exs`, `test/example/priv/playwright/playwright.config.ts` and `.tool-versions` |
| Opt-in browser configuration | `test/example/priv/playwright/storybook/playwright.config.ts`, created by 269-01 Task 2 and limited to the dedicated review spec |
| Quick command | `git diff --check` and `(cd test/example && MIX_ENV=dev SIGRA_STORYBOOK=1 mix run --no-start test/storybook_route_contract.exs)` after the package is compiled |
| Browser discovery | `npm --prefix test/example/priv/playwright test -- --config=storybook/playwright.config.ts --list` |
| Enabled browser | `SIGRA_EXAMPLE_URL=http://127.0.0.1:4389 npm --prefix test/example/priv/playwright test -- --config=storybook/playwright.config.ts --grep 'review tracer|review fidelity|review access'` |
| Disabled browser | Same dedicated config with `--grep 'review disabled'`, one invocation each against default-off loopback and disabled Docker mode and the enabled runs' asset URLs |
| Existing ownership and installer seams | `MIX_ENV=test mix test test/sigra/install/design_gallery_isolation_test.exs test/sigra/planning/phase_234_playwright_inventory_contract_test.exs`, `scripts/ci/install-smoke.sh`, `mix hex.build --unpack --output` |
| Runtime | Cheap source and discovery checks precede measured cold/warm compile, isolated host boot and focused browser tests. Record wall time per command during execution. |

## Sampling Rate

- Before each dependency/build or browser gate, run formatting, source/fixture checks and browser discovery available at that task's point in the wave.
- After each task, run the exact targeted commands in its verification block. Run background servers and browser tests headless.
- At the end of Wave 1, require the exact accepted dependency/native build and an authorized connected catalog-to-mounted link. The next wave waits on this proof.
- At the end of Wave 2, require the full focused evidence set and exact candidate provenance in `269-EVIDENCE.json`. Keep local CI-equivalent observations distinct from actual hosted status.
- Use a short timeout on the first local HTTP readiness check and Playwright's readiness locators in place of delays.

## Per-Task Verification Map

| Task ID | Wave | Requirement | Threat Ref | Behavior and evidence | Automated check | File exists | Status |
|---|---:|---|---|---|---|---|---|
| 269-01-01 | 1 | STORY-01, STORY-02 | T-269-01, T-269-02, T-269-03, T-269-SC | Exact local and CI-target candidate resolves, advisory/asset/native checks complete, loopback opt-in reaches existing login, non-loopback opt-in fails and ordinary launch registers no route | Focused format/diff, `mix phx.routes ExampleWeb.Router`, HTTP response and measured candidate build per 269-01 | Existing Mix/router/HTTP tooling | Covered |
| 269-01-02 | 1 | STORY-01, STORY-02 | T-269-02, T-269-03 | Real seeded admin connects and follows mounted link; package metadata/hook, denial and synthetic fixture checks | Dev `mix run --no-start test/storybook_route_contract.exs`, exact `--list` and `--grep 'review tracer'` | Existing ExUnit/Playwright infrastructure, planned checks | Covered |
| 269-02-01 | 2 | STORY-01, STORY-03 | T-269-04, T-269-06 | Native shell and guarded Users iframe, mounted link, status mark, actual CSS/fonts/marks, theme, keyboard and axe, full-width breakpoints and long-text reflow | `--list --grep 'review fidelity'` then run the tracer and fidelity cases | Wave 1 config/spec and existing axe/helpers | Covered |
| 269-02-02 | 2 | STORY-02 | T-269-04, T-269-05 | Route inventory matches the boundary; authorized HTTP/mount pass, lower-scope HTTP and revoked connection denied, enabled asset URLs absent across disabled loopback and Docker modes | Dev contract plus `--grep 'review access'` and separate `--grep 'review disabled'` runs, each with an ordinary positive product mount | Wave 1 config/spec and existing UAT Docker files | Covered |
| 269-02-03 | 2 | STORY-01, STORY-02, STORY-03 | T-269-06, T-269-07, T-269-SC | Package, production compile and generated host stay independent; existing CI ownership holds; exact measurements and cut-line outcome are recorded | Root focused tests, `MIX_ENV=prod mix compile --warnings-as-errors`, route and dependency graph inspection, local Hex unpack, `scripts/ci/install-smoke.sh`, `jq -e` | Existing commands and files, planned evidence | Covered |

## Wave 0 Requirements

Existing Mix/ExUnit, PostgreSQL, example seeds, Playwright/axe and install-smoke infrastructure cover the test scaffolding. Plan 01 authors the new route/fixture/browser checks beside that infrastructure before executing their implementation gates. No additional test dependency or recurring CI workflow is needed.

## Manual-Only Verifications

All Phase 269 acceptance behavior has automated evidence. Owner feedback and opening the final catalog belong to the scheduled milestone review.

## Source Coverage

| Source | Item | Plan and task | Status |
|---|---|---|---|
| GOAL | Opt-in example reviewer can see a faithful Users screen and follow the mounted task | 269-01 Tasks 1–2, 269-02 Task 1 | Covered |
| GOAL | Roadmap success criteria 1–4 and the pre-expansion cut line | 269-01 Tasks 1–2, 269-02 Tasks 1–3 | Covered |
| REQ | STORY-01, native package, deterministic catalog and real mounted link | 269-01 Tasks 1–2, 269-02 Tasks 1 and 3 | Covered |
| REQ | STORY-02, real actor scope, disabled and adopter boundaries | 269-01 Tasks 1–2, 269-02 Tasks 2–3 | Covered |
| REQ | STORY-03, shipped visuals and browser fidelity | 269-02 Task 1 | Covered |
| RESEARCH | Exact Phoenix Storybook 1.5.0, advisory-safe MDEx/native resolution, pinned Phoenix/LiveView and runtime measurements, with disabled dev Docker dependency cost recorded | 269-01 Task 1, 269-02 Task 3 | Covered |
| RESEARCH | Small guarded adapter, authenticated stock session, private upgrade guard, shared socket, omitted visual-test routes | 269-01 Tasks 1–2, 269-02 Tasks 1–2 | Covered |
| RESEARCH | Inline primitive, real Users render seam and guarded native iframe with the shipped admin-prefixed product root | 269-01 Task 2, 269-02 Task 1 | Covered |
| RESEARCH | Existing test ownership, Docker/default-off isolation and production/installer/package proof | 269-02 Tasks 2–3 | Covered |
| CONTEXT | D-01, dev-only example host, loopback and synthetic records | 269-01 Tasks 1–2, 269-02 Task 2 | Covered |
| CONTEXT | D-02, exact dependency, compatibility and package boundaries | 269-01 Task 1, 269-02 Task 3 | Covered |
| CONTEXT | D-03, real HTTP/connected policy, disabled/Docker and stop conditions | 269-01 Tasks 1–2, 269-02 Task 2 | Covered |
| CONTEXT | D-04, production renderer, component, CSS/assets/tokens and isolation | 269-01 Task 2, 269-02 Task 1 | Covered |
| CONTEXT | D-05, deterministic Tasklane fixture and mounted link | 269-01 Task 2, 269-02 Task 1 | Covered |
| CONTEXT | D-06, cheap-first proof, cold/warm cost, presence/absence and cut line | 269-01 Task 1, 269-02 Tasks 1–3 | Covered |
| UI-SPEC | Native shell; actual renderer, link, focus, axe, theme, visuals and breakpoint contract | 269-01 Task 2, 269-02 Task 1 | Covered |

## Validation Sign-Off

- [x] Each task's automated checks ran against the recorded candidate.
- [x] Both positive and negative controls passed.
- [x] Native compile and asset observations include the actual platform and timing.
- [x] Route, package, production and installer evidence supports the recorded cut-line decision.

Audited against the two plan summaries and [the scoped evidence](269-EVIDENCE.json). The app source and lock match the measured candidate. The focused follow-up closed both [compiled-route and delayed-start authorization gaps](269-SECURITY.md). The false status pills remain an open product finding for the Tasklane phase.

## Validation Audit 2026-11-21

| Metric | Count |
|---|---|
| Gaps found | 0 |
| Resolved | 0 |
| Escalated | 0 |

## Validation Audit 2026-11-22

| Metric | Count |
|---|---|
| Gaps found | 2 |
| Resolved | 0 |
| Escalated | 0 |

## Validation Audit 2026-11-22

| Metric | Count |
|---|---|
| Gaps found | 2 |
| Resolved | 2 |
| Escalated | 0 |
