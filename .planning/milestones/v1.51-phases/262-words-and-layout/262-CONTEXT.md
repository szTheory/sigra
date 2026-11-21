# Phase 262: Words and Layout - Context

**Gathered:** 2026-11-16
**Status:** Ready for planning

<domain>
## Phase Boundary

Update operator-facing admin pages, generated host authentication pages, and email copy to use the brand book’s vocabulary and layout. Deliver in order: 4a user support path (Users list, user detail, sessions), then 4b remaining admin surfaces, then 4c generated auth and email surfaces. The 4a acceptance gate must pass before work starts on 4b or 4c. Keep routes, route helpers, function names, frozen tier-1 exact strings, data model, and authentication behavior unchanged. Add only the compatibility and presentation behavior specified in BOPS-06. Requirements BOPS-01–08 and BAUTH-01–07 define the scope.

</domain>

<decisions>
## Implementation Decisions

### 4a — Operator support path
- Use one visible status_mark per user with text always present and the roadmap precedence: Deleting, Locked, Unconfirmed, Active. Derive status only from existing persisted fields; do not invent a Suspended state in runtime UI.
- Keep the existing sg-status-pill component for its current jobs; status_mark is a separate component and its accessible text must carry the meaning without color.
- Treat “Deleting” as the internal status_mark state/precedence name; the visible pending-deletion wording remains “Deletion scheduled” per owner-confirmed ADR 005 Decision 6 and the admin glossary. Keep that phrase because it names the reversible grace period.
- Put the timezone on the same timestamp line (for example, “2:07 PM UTC”) and keep output deterministic from the stored timestamp, not the machine’s local timezone.
- Correct the “unlock below” message to describe the actual available action. Destructive confirmation copy names the affected user and states the consequence; behavior and authorization stay as they are.
- Apply the brand glossary and message rubric to empty, error, and confirmation states. Preserve existing route and helper identifiers.

### 4b — Remaining admin surfaces
- Reuse the established sg-* page archetypes, components, cascade layers, and BEM patterns from the admin design contract. Keep Light, Dark, and System behavior.
- Update per-user audit first, then overview, audit index, organizations, branding workbench (“Sign-in preview”), and shell. Give every changed screen a before/after catalog entry.
- Keep selected-row and current-tab styling additive CSS using the tokens introduced in Phase 261. Do not introduce a second styling system or redraw states the model cannot produce.
- Apply glossary rulings consistently, including “Review users” and the approved status labels; remove the inaccurate “No flagged accounts” empty-state wording.

### 4c — Generated authentication and email
- Use “Sign in” according to the rename table. Keep routes, route helpers, function names, and frozen tier-1 exact strings unchanged.
- Keep host-owned authentication surfaces neutral: organizations/** and org_switcher use sigra-auth-* classes only, never vt-* or Kiln styling. Do not show Sigra’s name or logo on host-user authentication pages or emails, except the explicitly allowed opt-in plain-text footer.
- Resolve the new-install passkey relying-party default from the product name. Do not rewrite an installed host’s configuration.
- Inventory raw user-facing literals under SEED-003 with a shrink-only allowlist and no runtime copy map. Wrap eligible core literals in dgettext("sigra", ...) while preserving the exact msgid text. Email copy leads with the action, then explains what happens if it is ignored.
- Fold the directly relevant generated-auth UI findings into this slice: 320px/200% product-name wrapping, duplicate passkey email labels/IDs, browser coverage for touched auth surfaces, and axe coverage for generated auth.

### Acceptance gates and delivery
- Finish 4a and prove its hard gate before starting 4b or 4c: reviewed normalized-HTML before/after diff in both themes, contrast and axe green, enumeration and lexicon tests green, old-CSS render green, and copy baseline smaller.
- Verify new library markup against the previous release CSS and make mix sigra.doctor warn when generated CSS is too old.
- Deliver 4a, 4b, and 4c as separate PRs in that order. Each PR needs explicit owner approval before merge. The phase may continue autonomously through implementation, reviews, required CI, and PR preparation; a prior approval for another PR does not authorize these merges.
- Keep to at most one golden rebless across the phase. Review changes by directory and keep mechanical rebless changes in a separate commit. Do not add migrations, database queries, or UI for impossible model states. Use conventional commit scopes so changelog generation groups the work under “Visual and copy changes.”
- Re-run enumeration parity on every touched pre-auth surface. Keep the frozen-surface ratchet, privacy grep, process budget, and fresh-host checks green.

### Folded Todos
- 2026-07-27-login-wordmark-midword-break-at-320: fix product-name wrapping on the generated login surface at 320px/200%.
- 2026-07-28-w1-passkey-primary-duplicate-email-label-and-id: ensure the passkey login form has distinct, correct labels and IDs.
- 2026-07-28-w2-example-sigra-auth-css-stale-no-parity-gate: cover old stylesheet compatibility and parity for auth CSS as part of BOPS-06.
- 2026-07-28-w3-generated-auth-runtime-coverage-is-login-only and 2026-07-28-w4-no-axe-run-covers-generated-auth: add deterministic browser and axe coverage for the auth surfaces changed in 4c.
- 2026-07-28-w8-per-user-audit-presets-have-no-e2e-assertion: add deterministic coverage for the per-user audit surface changed first in 4b.

### the agent's Discretion
- Exact wording where the brand book and rename table specify intent but not a sentence; exact status precedence implementation from existing fields; responsive spacing and focus treatment within the established design system; and the narrowest deterministic tests that prove each stated gate.
- For all automatically generated todo matches, fold only items that directly support the named Phase 262 requirements. The matcher returns many unrelated CI, release, planning, and security items from generic keyword overlap; these do not expand the phase.

</decisions>

<canonical_refs>
## Canonical References

**Downstream agents MUST read these before planning or implementing.**

### Phase scope and frozen contracts
- .planning/ROADMAP.md §Phase 262 — phase goal, slices, hard gate, delivery requirements
- .planning/REQUIREMENTS.md — BOPS-01 through BOPS-08 and BAUTH-01 through BAUTH-07
- .planning/decisions/005-brand-adoption-compatibility-policy.md — owner-confirmed identity, vocabulary, privacy, and compatibility decisions, including the visible “Deletion scheduled” label
- guides/reference/brand-compatibility.md — frozen/adoptable surface and copy compatibility contract
- .planning/phases/259-compatibility-policy-pinned-source-and-copy-contract/259-RESEARCH.md — compatibility, enumeration, copy, and frozen-surface boundaries
- .planning/phases/260-deterministic-output-before-catalog-and-png-park/260-VERIFICATION.md — before-catalog and deterministic-output evidence
- .planning/phases/261-tokens-type-logo-favicon-and-contrast/261-CONTEXT.md — current token, logo, font, and CSS decisions

### Brand and admin design
- brand/BRAND.md — brand voice, naming, privacy, and identity rules
- brand/tokens.json — approved design tokens and values
- guides/reference/admin-glossary.md — approved admin labels and terminology
- guides/reference/admin-ui-principles.md — admin jobs, page archetypes, accessibility, and interaction rules
- guides/reference/admin-design-contract.md — canonical sg-* components, markup, CSS, and page compositions
- guides/reference/admin-token-reference.md — installed admin token names and consumers

### Existing behavior and test evidence
- test/fixtures/brand/before/MANIFEST.json — pinned before-catalog file inventory
- test/example/priv/playwright/helpers/brandContrast.ts — browser-side contrast helper and established checks
- test/example/priv/playwright/tests/admin-design.spec.ts — current real-DOM theme and axe coverage
- test/sigra/install/features/admin_test.exs — generated admin rendering and template/example parity patterns
- test/sigra/install/auth_ui_contract_test.exs — generated auth copy and class contracts
- test/sigra/install/generator_passkey_primary_login_test.exs — passkey-primary login rendering
- test/sigra/install/asset_parity_test.exs and test/sigra/install/golden_diff_test.exs — copied asset parity and golden install checks
- test/support/brand/ — shared brand and CSS conformance helpers
- lib/sigra/admin/components.ex — shared admin components and existing activity timestamp formatter
- lib/sigra/admin/live/users_index_live.ex — Users list
- lib/sigra/admin/live/user_show_live.ex — user detail/status copy
- lib/sigra/admin/live/user_sessions_live.ex — user sessions
- lib/sigra/admin/live/audit_user_live.ex — per-user audit
- priv/templates/sigra.install/core/ — generated host authentication and email templates
- priv/templates/sigra.install/organizations/ — generated organization templates and org switcher
- priv/templates/sigra.install/passkeys/config_injection.ex — new-install relying-party name default
- test/example/lib/example_web/components/org_switcher.ex — example copy of the generated organization switcher

</canonical_refs>

<code_context>
## Existing Code Insights

### Reusable Assets
- The admin component module already owns shared status, timestamp, empty-state, and page components; reuse it rather than adding per-page variants.
- The Users list, user detail, sessions, and per-user audit are LiveViews with existing scope and return-path handling.
- Phase 260’s before catalog and Phase 261’s contrast and axe harnesses provide existing deterministic comparison and accessibility checks.

### Established Patterns
- Admin CSS is the sg-* cascade-layer/BEM system, with the shared implementation in the generated admin stylesheet and explicit Light, Dark, and System themes.
- Host-owned auth CSS is separate from Kiln-admin styles and uses sigra-auth-* class names.
- Installer templates, example copies, and golden fixtures are parity-sensitive. Keep behavior tests deterministic with roles or stable hooks and LiveView readiness; no sleeps.
- The generated host owns route/helper names and tier-1 exact messages. This phase changes approved presentation/copy while retaining those contracts.

### Integration Points
- Shared admin timestamps/status render through lib/sigra/admin/components.ex and the three 4a LiveViews.
- Admin and auth templates are copied through the install/golden flow and must stay in parity with the example.
- Before/after evidence is attached to the catalog and the Phase 262 hard gate; the three ordered PRs must remain independently reviewable.

</code_context>

<specifics>
## Specific Ideas

- Use the brand book’s calm, exact language and include a timezone on each admin timestamp line.
- Make the support task “a user says they can’t sign in” work from Users list through detail to active sessions.
- Test generated login product-name wrapping at both the narrow 320px viewport and 200% zoom behavior.
- Keep the 4a, 4b, and 4c work split into three explicit PR boundaries.

</specifics>

<deferred>
## Deferred Ideas

- The 2026-11-14 password-reset-request route/mount defect is explicitly deferred because routes and helpers are frozen for this phase.
- Existing account-enumeration timing and passkey-options oracle findings remain security work. Re-run the phase-required enumeration parity on touched pre-auth surfaces; do not change auth logic under this phase.
- The 2026-09-15 connected-LiveView GET-form race is separate behavior work and is not a copy/layout change; do not fold it into Phase 262 unless a required gate proves it blocks the approved slice.
- Unrelated CI, release, planning-tooling, schema, and historical security TODOs returned by generic keyword matching stay outside this phase.

### Reviewed Todos (not folded)
- 2026-11-14-generated-reset-request-page-mount-and-user-struct-call.md — route/mount behavior is outside the frozen route/helper scope.
- 2026-11-13-duplicate-registration-timing-oracle.md, 2026-11-13-lockout-and-rate-limit-enumeration-channels.md, and 2026-11-13-passkey-options-email-existence-oracle.md — security behavior stays out of scope; enumeration parity remains a gate.
- 2026-09-15-get-form-in-liveview-race-on-users-index-and-user-audit.md — separate interaction defect; defer unless a required phase check demonstrates it blocks the slice.

</deferred>

---

*Phase: 262-Words-and-Layout*
*Context gathered: 2026-11-16*
