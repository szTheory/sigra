# Phase 264: Admin Accessibility and Fixture Tool Safety - Research

**Researched:** 2026-11-18
**Domain:** Sigra admin CSS, Playwright/axe evidence, Mix task argument safety
**Confidence:** HIGH (in-repo patterns and phase contract inspected; no new stack introduced)

<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions

### Admin interaction affordances
- **D-01:** Reuse existing `sg-*` selectors and the documented focus-ring and `--sg-color-control-edge` tokens for the audited navigation, scope-switch, color-field, and command-palette states. Keep the installer template, example stylesheet, and golden fixture copy byte-identical. Preserve Light, Dark, and System behavior and avoid layout or host-owned changes. (Confident; based on the existing admin contract and token reference.)

### Axe incomplete results
- **D-02:** Fix reachable deterministic causes when practical. For any remaining axe incomplete result, emit machine-readable rule, target, and reason details as diagnostics, separate from violations. Never count incomplete results as passing checks. Do not turn an axe limitation into a blanket failure when it cannot decide a reachable state. (Likely; the current helper records only counts and rule IDs, while the roadmap requires actionable results and explicit reasons.)

### Fixture rebless CLI safety
- **D-03:** Handle `--help` with concise usage and validate all options and positional arguments before changing the Mix environment, compiling, setting up the fixture app, or writing files. Reject unknown options and unexpected arguments. Preserve the existing no-argument write behavior and `--check` behavior. (Confident; the module documentation already states the supported invocations, and validation must precede side effects.)

### Preflight and rendered evidence
- **D-04:** Before starting the example server or a long browser/full suite, run the cheapest applicable checks first: formatting/static parsing, CSS and token conformance, template/example/golden parity, CLI help and invalid-argument safety, and focused contract tests. Then run focused browser checks and required full gates. Keep rendered evidence labeled by state and theme; do not claim pixel parity without a measured comparison. (Likely; this reuses existing checks and directly addresses the user’s request to catch low-cost wiring errors before long jobs.)

### Delivery boundary
- **D-05:** Verify local changes and required CI against the exact delivery commit. PR #384 remains unmerged; reconcile its PR branch only after the local phase result is complete. No merge, release, tagging, package publication, or repository-setting mutation is included without separate owner approval.

### the agent's Discretion

- CSS rule placement, helper names, machine-readable diagnostic schema details, and test organization remain implementation choices as long as the canonical design contract, deterministic behavior, and success criteria above hold.

### Deferred Ideas (OUT OF SCOPE)

- Broader CI runtime reduction, Playwright sharding/DB isolation, or changes to unrelated slow lanes remain out of this product-gap phase; first land the cheap, scoped preflight from the success criteria.
- Generic todo-matcher results about auth, release, unrelated CI, and historical test issues were reviewed as out of scope and were not folded into Phase 264.
</user_constraints>

## Summary

This is an in-repo repair phase with no new external package requirement. The working source of truth is the generated admin stylesheet template, mirrored byte-for-byte by the example stylesheet and install golden. Existing Playwright tests already measure focus rings/control edges from the real DOM in each design project and run axe on the gallery; the planner should extend those helpers and selectors instead of creating a new visual or accessibility framework. `[VERIFIED: .planning/phases/264-admin-accessibility-and-fixture-tool-safety/264-CONTEXT.md]`

The fixture task has a strict sequencing requirement: parse and validate the complete argv before `Mix.env/1`, `loadpaths`, `compile`, fixture setup, or writes. Current code calls `OptionParser.parse/2` but discards the positional and invalid results, so `--help` and unknown switches currently flow into the writer path. Cheap checks already cover CSS conformance, token completeness, and template/example/golden parity; put CLI/contract checks alongside those before browser startup and full suites. `[VERIFIED: lib/mix/tasks/sigra.fixture.rebless_golden.ex:40-65; mix.exs:154-164]`

**Primary recommendation:** Keep implementation in the existing CSS template, Playwright `admin-design.spec.ts`, rebless Mix task, and narrowly scoped ExUnit/contract tests. Use the approved selectors/tokens, make axe incomplete output structured diagnostics distinct from violations, and validate CLI input before any Mix or filesystem side effects.

## Architectural Responsibility Map

| Capability | Primary Tier | Secondary Tier | Rationale |
|------------|-------------|----------------|-----------|
| Admin focus rings and control edges | Browser / Client | Frontend Server (SSR) | CSS and computed browser styles own interactive appearance; rendered shell/components supply existing `sg-*` markup. |
| axe and rendered-state evidence | Browser / Client | — | Playwright observes actual rendered DOM and emits test annotations/artifacts. |
| Fixture rebless CLI safety | API / Backend | Database / Storage | The Mix task validates arguments and controls local filesystem writes and fixture generation. |
| Cheap preflight sequencing | API / Backend | Browser / Client | Mix aliases, scripts, and CI jobs run source checks before app/server/browser work. |

## Standard Stack

### Core

| Library / tool | Version | Purpose | Why Standard |
|----------------|---------|---------|--------------|
| Elixir / Mix | Existing project requirement `~> 1.18`; observed local Elixir and Mix `1.19.5` on OTP 28 | Fixture task and ExUnit contracts | Project is an Elixir library; reuse existing Mix task and test conventions. `[VERIFIED: mix.exs:1-15; environment probe]` |
| `@playwright/test` and `@axe-core/playwright` | Existing package ranges `^1.48.0` and `^4.13.0` | Real-DOM browser tests and accessibility scan | Existing admin design suite already uses them; no package change is needed. `[VERIFIED: test/example/priv/playwright/package.json:1-18]` |
| Hand-authored `sg-*` cascade-layer/BEM CSS | Existing | Admin appearance | Project constraints require the established design system and theme tokens. `[VERIFIED: guides/reference/admin-ui-principles.md:27-38]` |

### Supporting

| Tool / test | Purpose | When to Use |
|-------------|---------|-------------|
| `scripts/ci/admin-css-conformance.sh` | Rejects raw CSS values and `transition: all` in protected contexts | Before any server or browser startup. `[VERIFIED: scripts/ci/admin-css-conformance.sh:258-338]` |
| `scripts/ci/admin-token-completeness.sh` | Checks stylesheet token definitions against the token reference | Alongside CSS conformance. `[VERIFIED: scripts/ci/admin-token-completeness.sh:156-178]` |
| `test/sigra/install/asset_parity_test.exs` | Enforces byte identity for generated/example/golden assets | After syncing the template and example; before reblessing/full install suites. `[VERIFIED: test/sigra/install/asset_parity_test.exs:1-40,275-370]` |
| Playwright `--list` | Resolves test discovery without launching browser execution | Cheap preflight before focused browser runs. `[VERIFIED: test/example/priv/playwright/helpers/brandSource.ts:11]` |

**New packages:** None. No package legitimacy audit or install step is required.

## Architecture Patterns

### Component and stylesheet ownership

Use the existing authored CSS and generated-asset sync flow. The project-level guidance says to keep the `sg-*` cascade/BEM system and use the three existing theme modes; the approved phase contract says the CSS template, example, and golden CSS remain byte-identical. Do not edit host-owned auth styling, selectors, route behavior, token names, or layout. `[VERIFIED: /private/tmp/sigra-phase262/AGENTS.md; .planning/phases/264-admin-accessibility-and-fixture-tool-safety/264-CONTEXT.md]`

Relevant existing DOM/CSS facts (verbatim source excerpts):

- Navigation hover/focus currently removes the outline but declares no ring in that rule: `.sg-nav-link:hover,` / `.sg-nav-link:focus-visible {` / `outline: none;` `[VERIFIED: priv/templates/sigra.install/admin/sigra_admin.css:2348-2353]`
- Scope menu item focus likewise removes outline and currently applies only brand-soft fill/text: `.sg-scope-switch__item:hover,` / `.sg-scope-switch__item:focus-visible {` / `outline: none;` `[VERIFIED: priv/templates/sigra.install/admin/sigra_admin.css:1976-1981]`
- Scope summary has an existing shared focus ring: `.sg-scope-switch > summary:focus-visible {` / `box-shadow: var(--sg-focus-ring);` `[VERIFIED: priv/templates/sigra.install/admin/sigra_admin.css:1942-1946]`
- Color picker currently has a strong divider edge and shared focus ring: `border: 1px solid var(--sg-color-line-strong);` and `box-shadow: var(--sg-focus-ring);` `[VERIFIED: priv/templates/sigra.install/admin/sigra_admin.css:2252-2268]`
- Command palette trigger currently uses the divider token and has only a hover rule in the excerpted rule block: `border: 1px solid var(--sg-color-line);` and `.sg-cmdk__trigger:hover {` `[VERIFIED: priv/templates/sigra.install/admin/sigra_admin.css:2531-2552]`
- The contract declares the control-edge token for color fields/command-palette controls and requires the existing 2px ring/offset: `Control edge | --sg-color-control-edge` and `Use the existing 2px focus ring and 2px offset tokens.` `[VERIFIED: .planning/phases/264-admin-accessibility-and-fixture-tool-safety/264-UI-SPEC.md:49-57]`

### Browser evidence and axe diagnostics

Extend the existing test `test/example/priv/playwright/tests/admin-design.spec.ts`. Its `beforeEach` navigates to `/admin/_design` and awaits LiveView readiness; the axe helper uses one `.analyze()` result and annotations, while current screenshots are tagged `@snapshot` and parked in ordinary PR/push/schedule runs. `[VERIFIED: test/example/priv/playwright/tests/admin-design.spec.ts:25-37,61-76,79-83,421-429]`

The current axe helper annotation only serializes incomplete count and sorted rule IDs. D-02 calls for machine-readable rule, target, and reason fields; prefer one stable JSON object per incomplete node, including a stable rule id, each node target, and a useful explanation derived from axe's node/check diagnostics. Keep that diagnostic output separate from `violations`; continue asserting violations as the hard gate, never decrementing or folding in incompletes. If a reachable issue can be fixed deterministically, fix it and retain a regression assertion. For an axe undecidable case, encode why it remains undecidable in the diagnostic entry rather than marking it passed or failing the suite by default. `[VERIFIED: test/example/priv/playwright/tests/admin-design.spec.ts:61-76; .planning/phases/264-admin-accessibility-and-fixture-tool-safety/264-CONTEXT.md]`

The three existing design projects are desktop Chromium, mobile, and dark Chromium; they do not themselves equal explicit Light/Dark/System control coverage. The existing design test already loops over radio roles named `Light`, `Dark`, and `System` on the branding surface. Add direct audited control-state assertions/screenshots in each intended theme state, and make each evidence record say which control/state/theme it represents. Existing PNG baselines being parked means screenshots saved as evidence are captures, not proof of pixel parity. `[VERIFIED: test/example/priv/playwright/playwright.config.ts:200-245; test/example/priv/playwright/tests/admin-design.spec.ts:262-320; AGENTS.md]`

### Fixture task lifecycle

The task currently parses with `strict: [check: :boolean]`, then immediately changes Mix environment and starts task lifecycle work. Replace the ignored tuple fields with an explicit validation branch before any side effect. Preserve exactly the documented no-argument writer and `--check` invocation. Add `--help` as read-only usage output; reject invalid/unknown args and extra positional args with a nonzero usage error before touching repo or temp fixture paths. `[VERIFIED: lib/mix/tasks/sigra.fixture.rebless_golden.ex:8-15,40-65]`

Useful comparison idiom: `Mix.Tasks.Sigra.Doctor.run/1` uses strict parsing, checks the invalid list, raises on an unknown flag, and only afterward runs `app.start`; follow its early-fail ordering while retaining the fixture task's own lifecycle. `[VERIFIED: lib/mix/tasks/sigra.doctor.ex:40-59]`

Test help and invalid invocations as subprocesses or a task seam that proves no filesystem mutation and no fixture setup/compile call occurs. Valid `--check` remains read-only to the committed fixture, while normal no-arg rebless retains writer behavior; tests for the writer must isolate or restore fixture output. Do not invoke `--help` against the current task before fixing it: prior state records that unknown `--help` reached writer behavior. `[VERIFIED: .planning/STATE.md; lib/mix/tasks/sigra.fixture.rebless_golden.ex:54-73]`

### Recommended project structure

```text
priv/templates/sigra.install/admin/sigra_admin.css      # canonical authored CSS
test/example/priv/static/assets/sigra_admin.css        # parity copy
test/fixtures/install_golden/tree/.../sigra_admin.css  # generated golden copy
test/example/priv/playwright/tests/admin-design.spec.ts # rendered theme/focus/axe evidence
lib/mix/tasks/sigra.fixture.rebless_golden.ex           # preflight argv validation
test/sigra/install/asset_parity_test.exs                # asset parity contract
test/sigra/planning/phase_264_*_contract_test.exs       # narrow ordering/CLI wiring contracts
```

`test/sigra/planning/phase_264_*` is a suggested test organization, not an existing path or enum; choose concrete filenames to fit the phase plan.

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| CSS/theme consistency | New design primitives, raw colors, or a separate theme system | Existing `sg-*` selectors and `--sg-focus-ring` / `--sg-color-control-edge` | These tokens and selectors are the approved admin contract. |
| DOM accessibility checks | A second axe harness or a new dependency | Existing `AxeBuilder` helper in `admin-design.spec.ts` | It already owns tags, page scope, and violation assertion. |
| Asset consistency | A bespoke copier or another rebless path | Existing parity test + deliberate `mix sigra.fixture.rebless_golden` writer | Keeps canonical template and generated output in one known flow. |
| Argument parsing | Manual string scanning | Elixir `OptionParser.parse/2` with strict switches, explicit invalid and positional checks | The task and `sigra.doctor` already use `OptionParser`; the bug is discarded parse results and late validation. |

## Common Pitfalls

1. **Validating too late.** `Mix.env(:test)` and compile are already side effects relative to the requested read-only invalid/help path. Parse and validate first.
2. **Counting axe incomplete as a pass.** Incomplete means axe could not decide; retain a separate diagnostics channel and leave the violation assertion unchanged.
3. **Only recording incomplete IDs.** Current count/rule-ID annotation lacks targets and explanations, so it cannot guide a deterministic fix.
4. **Testing the wrong theme state.** Desktop/mobile/dark Playwright projects are not a substitute for explicit Light, Dark, and System behavior. Assert resolved theme/state, then record evidence labels.
5. **Editing generated copies independently.** Only the template is canonical; update the example copy and verify/rebless golden when needed. Do not claim byte parity until the parity contract ran.
6. **Accidentally running a writer during CLI tests.** Current code ignores invalid options. Test help/unknown/extra args against filesystem state and setup invocation before testing valid writer behavior.
7. **Preflight after startup.** Avoid placing cheap checks after browser dependencies/server setup; preserve the required order from CONTEXT D-04.
8. **Overstating screenshots.** Saved renders establish what was captured at a named state/theme; without a measured comparison, they establish no pixel parity.

## Code Examples

### Early task argument validation shape

Use `OptionParser.parse/2` with strict declarations for the documented `--check` option and requested `--help` option. Inspect all three returned collections (`opts`, positional remainder, invalid options), reject invalid options and unexpected positional arguments, and make help exit before entering the valid execution branch. The current source excerpt is `{opts, _, _} = OptionParser.parse(argv, strict: [check: :boolean])`; the task documentation lists `MIX_ENV=test mix sigra.fixture.rebless_golden` and `MIX_ENV=test mix sigra.fixture.rebless_golden --check`. The phase decision requires “Handle `--help` with concise usage” and to reject unknown options/extra args before side effects. `[VERIFIED: lib/mix/tasks/sigra.fixture.rebless_golden.ex:8-15,40-48; .planning/phases/264-admin-accessibility-and-fixture-tool-safety/264-CONTEXT.md]`

### Deterministic keyboard focus helper

Reuse the existing pattern that drives Tab until the target becomes `document.activeElement`, then checks `:focus-visible` and waits for active transitions to finish. Add stable accessible-role or exact existing-selector locators for each audited control; avoid sleeps. `[VERIFIED: test/example/priv/playwright/tests/admin-design.spec.ts:437-446,479-487]`

## Validation Architecture

### Existing fast checks and order

1. `mix format --check-formatted` (or focused formatter check for changed Elixir files).
2. `bash scripts/ci/admin-css-conformance.sh`.
3. `bash scripts/ci/admin-token-completeness.sh`.
4. Focused `MIX_ENV=test mix test test/sigra/install/asset_parity_test.exs` plus new fixture CLI contract tests.
5. `cd test/example/priv/playwright && npx playwright test --list tests/admin-design.spec.ts` (discovery only, no browser server).
6. Focused browser test(s) for accessible focus/control edges and axe diagnostics, then existing required full gates (`MIX_ENV=test mix ci` and required CI jobs).

The `mix ci` alias already orders format/locked dependency checks/compile before the two CSS guards, then tests and install/dep-off gates. Do not move guards after long test legs. The phase can add a narrow contract for relevant order without broad CI lane optimization. `[VERIFIED: mix.exs:154-164; test/sigra/planning/phase_260_ci_alias_contract_test.exs:1-104]`

| Behavior | Test Type | Existing or recommended automated check |
|----------|-----------|-----------------------------------------|
| Template/example/golden CSS match | ExUnit | `MIX_ENV=test mix test test/sigra/install/asset_parity_test.exs` |
| Help is read-only and prints usage | Focused ExUnit/subprocess contract | Assert help exits successfully and no repo/temp fixture writes or setup occur |
| Unknown option/extra positional arg fail before lifecycle | Focused ExUnit/subprocess contract | Assert nonzero result and no environment/compile/setup/filesystem side effect |
| No-arg writer and `--check` remain valid | Focused ExUnit + existing install checks | Test `--check` read-only; isolate and review normal writer output |
| Focus/control edge and theme behavior | Playwright | Target `admin-design.spec.ts`; role selectors, stable `sg-*` hooks, readiness gate, no sleeps |
| Axe incomplete diagnostics are actionable | Playwright contract | Verify machine-readable rule/target/reason fields separately from violation assertion |
| Required delivery gate | CI | Verify required checks on exact delivery head; no phase scope change to merge/release |

### Evidence representation

Keep evidence objects keyed by stable `project`, `theme`, `surface`, `control`, and `state` labels; include measured computed style/contrast values and axe diagnostic JSON when applicable. Save current rendered capture artifacts where the test runner already collects them. Label captures as captures; only a passing image comparator can support a pixel-parity statement. Existing Playwright output is under `test-results` per `playwright.config.ts`. `[VERIFIED: test/example/priv/playwright/playwright.config.ts:64-91]`

## Security Domain

No authentication, authorization, session, or cryptographic code changes are in scope. The concrete security-relevant surface is CLI input validation and preventing untrusted/invalid arguments from reaching fixture setup or writes. Treat unknown options and positional input as invalid; help and invalid paths must terminate before side effects. Existing fixture generation writes only to project fixture paths in normal mode and temp paths in check mode. `[VERIFIED: lib/mix/tasks/sigra.fixture.rebless_golden.ex:40-73,92-107]`

| ASVS area | Applies | Standard control |
|-----------|---------|------------------|
| V2 Authentication | No | No auth code changes. |
| V3 Session Management | No | No session code changes. |
| V4 Access Control | No | No actor/data authorization changes. |
| V5 Input Validation | Yes, for local CLI | Strict option parsing; reject every invalid option/extra positional arg before side effects; test read-only invalid/help paths. |
| V6 Cryptography | No | No cryptographic code changes. |

## Environment Availability

| Dependency | Required By | Available | Version | Fallback |
|------------|-------------|-----------|---------|----------|
| Elixir / Mix | Task + ExUnit | Yes | Elixir/Mix 1.19.5, OTP 28 | — |
| Node/npm/npx | Playwright preflight and browser tests | `npx` available | Node v26.10.0, npm 11.19.1 | — |
| Playwright CLI on PATH | Browser specs | Not directly found | — | Invoke project-local `npx playwright` from Playwright workspace after deps are present. |
| PostgreSQL CLI | Project test setup | `postgres`, `pg_isready` found | Version not probed | Use existing project test DB setup only for tests that require it. |

## Assumptions Log

| # | Claim | Section | Risk if Wrong |
|---|-------|---------|---------------|
| A1 | A structured Playwright annotation or JSON result artifact can preserve per-incomplete rule, target, and reason fields while remaining machine-readable in CI artifacts. | Browser evidence | The precise artifact writer/annotation boundary may require a small test-runner integration decision. |
| A2 | Existing design-gallery markup exposes the navigation, scope switch, color field, and command-palette control in at least one accessible audited state suitable for direct computed-style assertions. | Architecture Patterns | Tests may need a narrowly scoped existing admin route instead of the gallery for one or more controls. |

## Planning Resolutions for Open Questions

1. **Axe reason source — resolved for implementation.** For each live axe `incomplete` node, emit one record per node target. Set `reason.category` to the stable value `axe_could_not_determine`, and populate `reason.checks` from that node's `any`, `all`, and `none` check results in source order. Each retained check records its group, check id, message, and serializable data. If the live node has no non-empty message or data, use a fixed fallback detail that says axe supplied no check detail and retain the check id. The mapper test uses a synthetic node to prove that target and check details survive normalization; the focused browser run then verifies the shape against live incomplete results. These records remain diagnostics and never affect the violation assertion or count as passes.
2. **Rendered evidence scope — resolved in Plan 02.** Use only the four audited controls named by the approved UI-SPEC: admin navigation links/active item, scope switch, branding color field, and command-palette input/results. Cover Light, Dark, and System for the in-scope focus/control-edge states, label each machine-readable measurement and capture with project, theme, surface, control, and state, and do not expand evidence to unrelated admin pages.

## Sources

### Primary (HIGH confidence)

- Phase CONTEXT, UI-SPEC, ROADMAP, REQUIREMENTS, and STATE under `.planning/` in the requested phase worktree.
- `AGENTS.md`, admin UI principles, design contract, and token reference.
- `priv/templates/sigra.install/admin/sigra_admin.css`, `lib/mix/tasks/sigra.fixture.rebless_golden.ex`, `lib/mix/tasks/sigra.doctor.ex`.
- Existing Playwright spec/config and ExUnit asset parity / CI alias contract tests.

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH — existing project files and local runtime versions inspected; no new dependencies.
- Architecture: HIGH — phase contract and target source/test code inspected.
- Pitfalls: HIGH — current parser ordering, CSS rules, axe annotation, and parity wiring are directly visible in source.

**Research date:** 2026-11-18
**Valid until:** 2026-12-18 (stable in-repository patterns; recheck if Playwright or project CI wiring changes)
