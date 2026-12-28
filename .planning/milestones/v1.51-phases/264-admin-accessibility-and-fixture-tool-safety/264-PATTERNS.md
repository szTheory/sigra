# Phase 264: Admin Accessibility and Fixture Tool Safety — Pattern Map

**Mapped:** 2026-11-18  
**Files analyzed:** 11 likely implementation, validation, and evidence files  
**Analogs found:** 9 / 11 (two test/evidence artifacts have partial analogs)

## File Classification

| New/Modified File | Role | Data Flow | Closest Analog | Match Quality |
|---|---|---|---|---|
| `priv/templates/sigra.install/admin/sigra_admin.css` | config/static asset | file-I/O: authored template to installer output | same stylesheet's existing focus/control rules | exact |
| `test/example/priv/static/assets/sigra_admin.css` | config/static asset mirror | file-I/O: template mirror | `test/sigra/install/asset_parity_test.exs` | exact |
| `test/fixtures/install_golden/tree/priv/static/assets/sigra_admin.css` | config/static asset fixture | file-I/O: generated golden | `test/sigra/install/asset_parity_test.exs` | exact |
| `test/example/priv/playwright/tests/admin-design.spec.ts` | test | browser interaction and request/response | existing axe and non-text contrast tests in this file | exact |
| `lib/mix/tasks/sigra.fixture.rebless_golden.ex` | utility / CLI | request-response, then file-I/O | `lib/mix/tasks/sigra.doctor.ex` | role match |
| `test/sigra/install/asset_parity_test.exs` | test | file-I/O comparison | existing CSS parity and stamp tests in this file | exact |
| `test/sigra/install/fixture_rebless_golden_test.exs` (proposed) | test | request-response and filesystem effects | `test/sigra/planning/phase_260_ci_alias_contract_test.exs`; `test/sigra/install/idempotency_test.exs` | partial |
| `test/sigra/planning/phase_264_preflight_contract_test.exs` (if CI/preflight wiring changes) | test | batch/source transformation | `test/sigra/planning/phase_260_ci_alias_contract_test.exs` | role match |
| `.planning/phases/264-admin-accessibility-and-fixture-tool-safety/264-*.json` (rendered evidence, if emitted) | evidence artifact | file-I/O from browser/test results | Playwright `test.info().annotations` and existing test-results outputs | partial |
| `mix.exs` (only if the fast gate needs wiring) | config | batch command sequence | `test/sigra/planning/phase_260_ci_alias_contract_test.exs` | exact |
| `.github/workflows/ci.yml` (only if a required lane needs wiring) | config | batch CI sequence | `test/sigra/planning/phase_260_ci_alias_contract_test.exs` | exact |

The proposed test paths are suggestions, not existing files. Keep the phase scoped: `mix ci` already runs format and compile before CSS/token guards, then tests; do not restructure unrelated CI lanes.

## Pattern Assignments

### Admin stylesheet and its copies

**Canonical source:** `priv/templates/sigra.install/admin/sigra_admin.css` (the example and golden paths are mirrors).

Existing CSS demonstrates the approved `sg-*` selectors and tokens:

```css
.sg-scope-switch > summary:focus-visible {
  box-shadow: var(--sg-focus-ring);
}
```

`priv/templates/sigra.install/admin/sigra_admin.css:1942-1946`

The nav and scope menu item focus rules currently suppress the outline; patch those existing selectors using shared focus tokens. Apply control-edge changes to the existing color field and command-palette trigger selectors. Preserve selector names and layout. Then sync the example stylesheet and update the golden tree only through the deliberate rebless task; never edit mirrors independently. The project's `--sg-*` names and Light/Dark/System behavior remain fixed.

**Parity analog:** `test/sigra/install/asset_parity_test.exs:293-345` asserts template-to-golden equality, provides the approved writer command in mismatch text, and separately checks the stylesheet stamp in all three locations. Run this cheap contract before browser tests or suites after any stylesheet change.

### Browser focus, theme, axe, and evidence checks

**Target:** `test/example/priv/playwright/tests/admin-design.spec.ts`.

The existing setup waits for LiveView and the local fonts before assertions/captures:

```ts
async function waitForLiveViewReady(page: Page) {
  await page.waitForSelector('[data-phx-session].phx-connected', {
    state: 'attached',
  });
  await assertBrandFontsLoaded(page);
}
```

`admin-design.spec.ts:29-40`

Reuse the same `AxeBuilder` scan and retain `violations` as the hard assertion. Current incomplete handling is deliberately separate, but only records count and IDs:

```ts
test.info().annotations.push({
  type: 'axe-incomplete',
  description: `${incomplete.length}: ${[...new Set(incomplete.map((rule) => rule.id))].sort().join(', ')}`,
});
expect(violations, `${label}: axe violations\n${detail}`).toHaveLength(0);
```

`admin-design.spec.ts:61-76`

Extend the diagnostic data with stable rule, target, and reason fields while keeping it out of `violations`; do not turn incomplete checks into passes. For keyboard focus, reuse the Tab-driven helper, `:focus-visible` assertion, and animation settlement in `admin-design.spec.ts:434-487`. Add stable accessible-role or existing `sg-*` selectors for the audited nav, scope, color field, and command-palette controls, and label captured evidence by surface, control, state, and theme. Existing screenshot baselines are not proof of pixel parity unless the comparator ran.

### Fixture rebless CLI

**Target:** `lib/mix/tasks/sigra.fixture.rebless_golden.ex`.

The current run order is unsafe for help/invalid input: it discards `OptionParser`'s positional and invalid results, then switches environment and compiles at lines 41-48. Restructure this boundary so parsing recognizes `--help` and `--check`, rejects all invalid switches and extra positionals, and returns help or usage errors before `Mix.env/1`, `loadpaths`, `compile`, fixture setup, or file writes. Preserve the no-argument writer and `--check` behavior.

**Validation analog:** `lib/mix/tasks/sigra.doctor.ex:72-85` uses strict parsing, rejects unknown flags at lines 75-78, validates recognized options, and only then calls `Mix.Task.run("app.start")` at line 82. Follow that early-fail ordering; do not copy the doctor's feature checks. The task itself shows the writer sequence at `fixture.rebless_golden.ex:54-73`, so help/invalid-path tests should prove `InstallFixture.setup_tmp_app/0` and filesystem output were untouched.

For a new CLI contract test, use `test/sigra/planning/phase_260_ci_alias_contract_test.exs:23-88` as the pattern for narrow, fail-closed source contracts with a shared assertion helper and planted negative controls. If testing the command as a subprocess and checking filesystem effects, `test/sigra/install/idempotency_test.exs` is the closer file-I/O test analog. No existing direct rebless CLI test was found; avoid pretending a source-string test alone proves subprocess side-effect safety.

### Cheap preflight and CI wiring

Existing `mix ci` order in `mix.exs:157-166` is:

```elixir
"format --check-formatted",
"deps.get --check-locked",
"deps.unlock --check-unused",
"compile --warnings-as-errors",
"cmd bash scripts/ci/admin-css-conformance.sh",
"cmd bash scripts/ci/admin-token-completeness.sh",
"test --exclude scaffold",
```

Preserve the fast-fail placement. Add only narrowly scoped checks needed to put formatter/static parsing, CSS/token checks, asset parity, CLI contracts, and Playwright `--list` ahead of server/browser/full-suite work. `test/sigra/planning/phase_260_ci_alias_contract_test.exs:23-88` extracts alias entries in source order and rejects missing, late, or duplicate self-test wiring; reuse this contract-test style if `mix.exs` changes. The `scripts/ci/admin-css-conformance.sh` and `admin-token-completeness.sh` helpers already have inexpensive CLI parsing and usage behavior; avoid creating duplicate guards.

## Shared Patterns

- **CSS ownership/parity:** template is canonical; example and golden are copies checked by `asset_parity_test.exs`. CSS source, mirror sync, and golden regeneration should be separate deliberate steps with the byte-parity contract before longer checks.
- **UI determinism:** use the test's existing `/admin/_design` readiness setup, role selectors or stable `sg-*` selectors, Tab-based focus, computed-style assertions, and transition settlement. No sleeps.
- **Accessibility evidence:** violations remain failing assertions; axe incompletes are distinct diagnostic records with rule, target, and reason. Saved screenshots establish a capture at named state/theme only.
- **CLI input safety:** complete argv validation before environment changes, loading/compilation, fixture setup, or writes. Help is successful/read-only; invalid switches and positionals are nonzero/read-only.
- **Preflight order:** cheap formatting, shell/TypeScript syntax, CSS/token conformance, parity, CLI contracts, focused tests, then Playwright discovery (`--list`), browser checks, and full local/CI gates.

## No Direct Analog Found

| File | Reason |
|---|---|
| `test/sigra/install/fixture_rebless_golden_test.exs` (proposed) | No direct tests currently invoke this Mix task's help/invalid paths or prove they avoid fixture setup/writes. Combine the source-contract style from Phase 260 with subprocess/filesystem patterns from install tests. |
| Phase 264 machine-readable rendered evidence artifact (if created) | Existing annotations expose axe incomplete IDs, but no artifact currently records rule/target/reason plus named control/theme state. Extend the current Playwright evidence path rather than creating a separate framework. |

## Metadata

**Analog search scope:** admin CSS, fixture Mix task, Playwright design gallery, installer parity tests, planning contract tests, `mix ci` alias.  
**Tracked-source gate:** all analog source paths above were verified with `git ls-files`; no generated or ignored mirror paths are referenced as analogs.  
**Pattern extraction date:** 2026-11-18
