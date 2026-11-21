# Phase 264: Admin Accessibility and Fixture Tool Safety - Context

**Gathered:** 2026-11-18 (assumptions mode, autonomous)
**Status:** Ready for planning

<domain>
## Phase Boundary

Complete the deferred keyboard-focus and interactive control-edge polish on the audited Sigra admin surfaces in Light, Dark, and System modes; make the existing axe checks actionable about incomplete rules without counting them as passes; make the fixture rebless Mix task provide real help and reject invalid arguments before side effects; and add cheap consistency checks before browser and full-suite work. Save current rendered evidence for audited states without claiming pixel parity unless a comparison actually ran. Preserve frozen selectors, token names, routes, host-owned styling, and the existing scope of the brand migration. Required CI must pass on the exact delivery head. This phase does not authorize merge, release, tagging, package publication, or repository-setting changes.
</domain>

<decisions>
## Implementation Decisions

### Admin interaction affordances
- **D-01:** Reuse existing `sg-*` selectors and the documented focus-ring and `--sg-color-control-edge` tokens for the audited navigation, scope-switch, color-field, and command-palette states. Keep the installer template, example stylesheet, and golden fixture copy byte-identical. Preserve Light, Dark, and System behavior and avoid layout or host-owned changes. (Confident; based on the existing admin contract and token reference.)

### Axe incomplete results
- **D-02:** Fix reachable deterministic causes when practical. For any remaining axe incomplete result, emit machine-readable rule, target, and reason details as diagnostics, separate from violations. Never count incomplete results as passing checks. Do not turn an axe limitation into a blanket failure when it cannot decide a reachable state. (Likely; the current helper records only counts and rule IDs, while the roadmap requires actionable results and explicit reasons.)

### Fixture rebless CLI safety
- **D-03:** Handle `--help` with concise usage and validate all options and positional arguments before changing the Mix environment, compiling, setting up the fixture app, or writing files. Reject unknown options and unexpected arguments. Preserve the existing no-argument write behavior and `--check` behavior. (Confident; the module documentation already states the supported invocations, and validation must precede side effects.)

### Preflight and rendered evidence
- **D-04:** Before starting the example server or a long browser/full suite, run the cheapest applicable checks first: formatting/static parsing, CSS and token conformance, template/example/golden parity, CLI help and invalid-argument safety, and focused contract tests. Then run focused browser checks and required full gates. Keep rendered evidence labeled by state and theme; do not claim pixel parity without a measured comparison. (Likely; this reuses existing checks and directly addresses the user’s request to catch low-cost wiring errors before long jobs.)

### Delivery boundary
- **D-05:** Verify local changes and required CI against the exact delivery commit. PR #384 remains unmerged; reconcile its PR branch only after the local phase result is complete. No merge, release, tag, package publication, or repository-setting mutation is included without separate owner approval.

### the agent's Discretion

- CSS rule placement, helper names, machine-readable diagnostic schema details, and test organization remain implementation choices as long as the canonical design contract, deterministic behavior, and success criteria above hold.
</decisions>

<canonical_refs>
## Canonical References

**Downstream agents MUST read these before planning or implementing.**

### Phase and project boundaries
- `.planning/ROADMAP.md` §Phase 264 — goal and success criteria.
- `.planning/REQUIREMENTS.md` — existing milestone requirements and frozen boundaries.
- `.planning/METHODOLOGY.md` — automation-first verification, evidence integrity, decisive defaults, and phase context expectations.
- `.planning/v1.51-MILESTONE-AUDIT.md` — remaining accessibility, fixture safety, and evidence gaps that motivated this phase.

### Brand and admin interaction contract
- `brand/BRAND.md` — identity and interaction token meanings.
- `brand/tokens.json` — approved brand token source.
- `guides/reference/admin-ui-principles.md` — interaction, accessibility, and theme requirements.
- `guides/reference/admin-design-contract.md` — canonical component states and focus behavior.
- `guides/reference/admin-token-reference.md` — installed token names and intended consumers.

### Existing source, tests, and evidence
- `priv/templates/sigra.install/admin/sigra_admin.css` — canonical generated admin CSS.
- `test/example/priv/static/assets/sigra_admin.css` — example host CSS copy.
- `test/fixtures/install_golden/tree/priv/static/assets/sigra_admin.css` — golden install CSS copy.
- `test/example/priv/playwright/tests/admin-design.spec.ts` — design gallery axe and screenshot checks.
- `lib/mix/tasks/sigra.fixture.rebless_golden.ex` — fixture rebless command.
- `test/sigra/install/asset_parity_test.exs` — installer/example/golden byte-parity contracts.
- `scripts/ci/admin-css-conformance.sh` and `scripts/ci/admin-token-completeness.sh` — reusable fast CSS/token checks.
- `.github/workflows/ci.yml` — browser and full-suite job ordering.
- `.planning/phases/261-tokens-type-logo-favicon-and-contrast/261-CONTEXT.md` — token, focus, theme, and incomplete-axe decisions carried forward.

</canonical_refs>

<code_context>
## Existing Code Insights

### Reusable Assets
- The admin CSS already defines focus and control-edge tokens, and the admin token reference describes their use. The three generated/example/golden CSS locations have parity coverage.
- The admin design Playwright spec already runs a full-page axe scan in the three admin design projects and captures per-board screenshots.
- CSS conformance, token completeness, and asset-parity tests already provide fast checks before browser startup.
- The fixture task module documentation lists the valid `--check` and normal write invocations.

### Established Patterns
- Admin UI changes use the `sg-*` cascade-layer/BEM system and must preserve Light, Dark, and System modes.
- Playwright checks wait for LiveView readiness and avoid sleeps; role selectors and stable hooks are preferred.
- Axe violations are hard failures. Incomplete results are diagnostics only and must never be described as passes.
- Generated asset copies are checked against their source template; golden rebless is a deliberate writer operation.

### Integration Points
- Focus/control CSS changes connect the installer template to the example and golden copies, admin theme checks, and accessibility evidence.
- Axe diagnostics are produced in `test/example/priv/playwright/tests/admin-design.spec.ts` and feed test annotations or a machine-readable evidence artifact.
- CLI validation belongs at the start of `Mix.Tasks.Sigra.Fixture.ReblessGolden.run/1`, before any environment, compile, fixture setup, or file-write work.
- Cheap preflight checks should run before app boot and the longer Playwright/full-suite lanes in local and CI execution paths that this phase changes.
</code_context>

## Scope Amendment — 2026-11-20

The owner authorized expanding this cleanup to resolve and test the 20 UI-SPEC backstops before milestone closeout. Keep the existing no-redesign boundary: characterize current states, define applicability, and change product behavior only when a test exposes a real gap in the approved admin contract.

### State Applicability and Expected Outcomes

- **Navigation and scope switch:** Treat route loading and route errors as shell-level navigation states, using the existing loading rail and route error behavior; do not add control-local spinners, retries, or partial menus. Test the real long-organization-name boundary so the scope control remains usable, the viewport does not overflow, and accessible names remain complete.
- **Branding color field:** The palette is a fixed, complete set of values. Empty, loading, partial, and long-label states are not representable in the current contract; record those as not applicable with a focused invariant. Exercise the existing invalid-profile path and verify its actionable alert while the palette remains complete.
- **Command palette:** Its complete command list is built locally and synchronously. Verify zero-result, one-result, and normal three-result states; loading, remote-error, and partial-result states are not applicable. Test long organization-derived overview labels for usable text and no horizontal dialog/page overflow.
- **Evidence:** Resolve each backstop with a cheap invariant or explicit not-applicable assertion before browser startup. Use deterministic Playwright checks only for observable navigation, keyboard, selection, and geometry behavior. Record measured geometry without making pixel-parity claims.

### Scope Amendment — 2026-11-20: Long-Label Overflow CSS

The owner approved one narrow CSS correction after the 255-character organization boundary produced measured horizontal page overflow on desktop and mobile. D-01 is amended only for this demonstrated gap: constrain the scope summary/menu labels and command-palette option label so long text wraps within their existing controls and does not widen the page or dialog. Keep the complete source text and accessible names unchanged. Preserve the existing selectors, routes, typography, tokens, themes, and content hierarchy; do not redesign the shell or change control dimensions beyond the wrapping/constraining needed to prevent overflow. Update the installer stylesheet, example stylesheet, and golden fixture stylesheet together, then deliberately rebless and verify their byte parity. This amendment does not authorize any other CSS or layout changes.

<specifics>
## Specific Ideas

- Address the known navigation and scope-switch focus states, plus the color-field and command-palette control edges.
- Preserve the distinction between axe violations and axe incompletes, and include enough rule/target/reason detail to act on remaining incompletes.
- Keep the command’s help path and invalid-option path read-only, including no temp fixture app setup.

</specifics>

<deferred>
## Deferred Ideas

- Broader CI runtime reduction, Playwright sharding/DB isolation, or changes to unrelated slow lanes remain out of this product-gap phase; first land the cheap, scoped preflight from the success criteria.
- Generic todo-matcher results about auth, release, unrelated CI, and historical test issues were reviewed as out of scope and were not folded into Phase 264.

</deferred>

---

*Phase: 264-Admin Accessibility and Fixture Tool Safety*
*Context gathered: 2026-11-18*
