---
phase: "270"
slug: tasklane-support-investigation
status: validated
nyquist_compliant: true
wave_0_complete: true
created: 2026-11-21
---

# Phase 270 Validation Strategy

## Test infrastructure

| Gate | Existing seam |
|---|---|
| Cheap source checks | Scoped `git diff --check`, `mix format --check-formatted` over edited Elixir sources from their owning Mix root, and focused fixture, renderer and compiled-route checks. |
| Mounted behavior | `npm --prefix test/example/priv/playwright test -- --project=chromium` with the existing support-investigator and org-admin specs and the focused selectors in Plan 01. |
| Catalog rendering and links | `npm --prefix test/example/priv/playwright test -- --config=storybook/playwright.config.ts` with the existing dedicated review spec and the focused selectors in Plan 02. |
| Package and ownership | `git diff --check HEAD && MIX_ENV=test mix test test/sigra/install/design_gallery_isolation_test.exs test/sigra/planning/phase_234_playwright_inventory_contract_test.exs`. Review the exact lock and compiled route boundary against the verified Phase 269 baseline. |

Use the established Phase 269 background example launch on `127.0.0.1:4389`, with `MIX_ENV=dev`, `SIGRA_STORYBOOK=1`, `SIGRA_EXAMPLE_BIND=127.0.0.1`, `PORT=4389` and `SIGRA_EXAMPLE_URL=http://127.0.0.1:4389`. Confirm the port is available and give the task an owned build path and unique disposable `PGDATABASE`. Run example `mix ecto.setup` against that database before boot. Use the existing Phase 269 development client assets and a short readiness bound. Use the same development build context for review checks and the example test DB for ExUnit. Reuse the same owned instance across waves when practical and rebuild/restart the app against the current source when needed. If a fresh launch is needed, apply the corrected seed batch to a fresh DB. Stop and clean up only the resources created for the focused verification. Run browser tests headless with role locators and explicit mounted or embedded LiveView readiness. Incidental unrelated mounted mutations and Storybook package changes are outside these gates.

## Verification map

| Task | Requirement | Threat | Automated evidence | Status |
|---|---|---|---|---|
| 270-01 Task 1 | TASK-02, TASK-03 | T-270-02 | Example seed regression for occurrence timestamps and actor/subject/org. Separately check the exact seeded stop → start → login subset in persisted ingestion DESC order and on the mounted default feed. Verify the live, read-only breadcrumb and exact normalized return. | Covered |
| 270-01 Task 2 | TASK-02 | T-270-02 | Existing renderer ExUnit spec checks row-scoped positive and negative pills in both HTML layouts; first prove the original failure. | Covered |
| 270-01 Task 3 | TASK-03 | T-270-01 | Existing Chromium org-admin permit and deny cases. The target UUID comes from a real allowed org action and the global request withholds restricted details. | Covered |
| 270-02 Task 1 | TASK-01, TASK-02 | T-270-03, T-270-04 | Compiled route and pure fixture contracts, including fixed occurred_at values and exact Presenter action order from the fixture’s descending inserted_at. Reuse review tracer and fidelity for seeded preview, live result, assets, theme, keyboard and layout. | Covered |
| 270-02 Task 2 | TASK-01, TASK-02 | T-270-03 | Follow actual story links and assert the same exact seeded stop → start → login order in the rendered Storybook audit and the connected mounted audit. Check the story return and mounted breadcrumb independently. | Covered |
| 270-02 Task 3 | TASK-01, TASK-02 | T-270-03, T-270-04 | Dedicated browser case check exercises each named link, real Zoe detail, real no-match search and narrow/long variation. Focused root checks preserve isolation and spec ownership. | Covered |

## Sampling and ownership

- Existing ExUnit, example seed and Playwright runners cover Wave 0. Each new assertion belongs to one of the existing files or the small dev fixture contract declared in Plan 02. Start each browser gate with the matching `--list` and require every selected case to be exercised. Run cheap format, static and fixture checks before boot or focused browser runs.
- Record observed source, commands, results and stable review URLs in the plan summaries and keep useful Playwright attachments with the focused local results. Mark current execution separately from the exact pinned evidence inherited from Phase 269. Reuse the guarded route and access evidence where the underlying paths match; a change to a previously verified boundary requires current evidence at that seam.
- The existing product lane owns real auth, role policy and mounted return. The dedicated catalog lane owns story link reachability, rendered state and representative mounted destination checks. Keep status and assets assertions owned by the current fidelity spec. No additional recurring job or parallel test inventory is required.

## Source coverage

| Source | Item | Covered by |
|---|---|---|
| GOAL | Full Tasklane investigation with production controls and states at each stage | 270-01 Task 1, 270-02 Tasks 1–3 |
| GOAL | Correct ordinary facts, named cases, targeted layout and real role boundary | 270-01 Tasks 1–3, 270-02 Tasks 1–3 |
| REQ | TASK-01, stable five levels, real production output, connected links and restored search | 270-01 Task 1, 270-02 Tasks 1–3 |
| REQ | TASK-02, coherent seed and audit facts, fixed times, distinct cases and targeted layout | 270-01 Tasks 1–2, 270-02 Tasks 1–3 |
| REQ | TASK-03, read-only breadcrumb and real Morgan scope including withheld data | 270-01 Tasks 1 and 3 |
| RESEARCH | Approved milestone brief and verified Phase 269 handoff provide the discovery basis. Reuse the pinned package, guarded native shell and iframe, product render seam/assets, one small example fixture source and existing test owners. | 270-01 Tasks 1 and 3, 270-02 Tasks 1–3 |
| RESEARCH | Approved review scope includes the ordinary workflow, cases at their owners, meaningful variants, live role boundary, and known occurrence versus ingestion times. | 270-01 Tasks 1–3, 270-02 Tasks 1–3 |
| CONTEXT | D-01, real platform-admin and Morgan paths, ordinary Alice/Acme and distinct actors | 270-01 Tasks 1 and 3, 270-02 Tasks 1–2 |
| CONTEXT | D-02, one fixture source, stable production specimens and actual mounted fallback | 270-02 Tasks 1–3 |
| CONTEXT | D-03, corrected seed chronology, matching preview and mounted ingestion order, named case separation and narrow stress | 270-01 Task 1, 270-02 Tasks 1–3 |
| CONTEXT | D-04, false and nil absence, positive truth and timestamp cases | 270-01 Task 2 |
| CONTEXT | D-05, mounted behavior and guard evidence with existing spec ownership and cheap preflight | 270-01 Tasks 1 and 3, 270-02 Tasks 1–3 |

## Validation sign-off

- [x] Focused source, fixture, renderer and test discovery checks pass.
- [x] Mounted browser evidence covers read-only filter restoration, actual scope and withheld fields.
- [x] Storybook proof covers the ordinary investigation, named cases, intended production renderers and working mounted links.
- [x] Existing dependency, package and runtime boundary evidence is reconciled with this phase’s changed paths.

The final package/inventory checks passed (7 tests). Isolated example precommit passed (276 tests) after updating the summary-metric fixture to represent actual locked and scheduled accounts. The catalog addendum and security review record the fixed projection and compile guard.

## Validation Audit 2026-11-22

| Metric | Count |
|---|---|
| Gaps found | 2 |
| Resolved | 2 |
| Escalated | 0 |
