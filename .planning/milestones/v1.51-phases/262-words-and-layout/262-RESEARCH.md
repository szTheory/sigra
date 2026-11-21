# Phase 262: Words and Layout - Research

**Researched:** 2026-11-16
**Domain:** Phoenix LiveView/HEEx admin UI, generated authentication templates, copy compatibility, and deterministic rendered-output verification
**Confidence:** HIGH for repository patterns and phase constraints; MEDIUM for the UTC formatting API citation

<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions

#### 4a — Operator support path
- Use one visible status_mark per user with text always present and the roadmap precedence: Deleting, Locked, Unconfirmed, Active. Derive status only from existing persisted fields; do not invent a Suspended state in runtime UI.
- Keep the existing sg-status-pill component for its current jobs; status_mark is a separate component and its accessible text must carry the meaning without color.
- Treat “Deleting” as the internal status_mark state/precedence name; the visible pending-deletion wording remains “Deletion scheduled” per owner-confirmed ADR 005 Decision 6 and the admin glossary. Keep that phrase because it names the reversible grace period.
- Put the timezone on the same timestamp line (for example, “2:07 PM UTC”) and keep output deterministic from the stored timestamp, not the machine’s local timezone.
- Correct the “unlock below” message to describe the actual available action. Destructive confirmation copy names the affected user and states the consequence; behavior and authorization stay as they are.
- Apply the brand glossary and message rubric to empty, error, and confirmation states. Preserve existing route and helper identifiers.

#### 4b — Remaining admin surfaces
- Reuse the established sg-* page archetypes, components, cascade layers, and BEM patterns from the admin design contract. Keep Light, Dark, and System behavior.
- Update per-user audit first, then overview, audit index, organizations, branding workbench (“Sign-in preview”), and shell. Give every changed screen a before/after catalog entry.
- Keep selected-row and current-tab styling additive CSS using the tokens introduced in Phase 261. Do not introduce a second styling system or redraw states the model cannot produce.
- Apply glossary rulings consistently, including “Review users” and the approved status labels; remove the inaccurate “No flagged accounts” empty-state wording.

#### 4c — Generated authentication and email
- Use “Sign in” according to the rename table. Keep routes, route helpers, function names, and frozen tier-1 exact strings unchanged.
- Keep host-owned authentication surfaces neutral: organizations/** and org_switcher use sigra-auth-* classes only, never vt-* or Kiln styling. Do not show Sigra’s name or logo on host-user authentication pages or emails, except the explicitly allowed opt-in plain-text footer.
- Resolve the new-install passkey relying-party default from the product name. Do not rewrite an installed host’s configuration.
- Inventory raw user-facing literals under SEED-003 with a shrink-only allowlist and no runtime copy map. Wrap eligible core literals in dgettext("sigra", ...) while preserving the exact msgid text. Email copy leads with the action, then explains what happens if it is ignored.
- Fold the directly relevant generated-auth UI findings into this slice: 320px/200% product-name wrapping, duplicate passkey email labels/IDs, browser coverage for touched auth surfaces, and axe coverage for generated auth.

#### Acceptance gates and delivery
- Finish 4a and prove its hard gate before starting 4b or 4c: reviewed normalized-HTML before/after diff in both themes, contrast and axe green, enumeration and lexicon tests green, old-CSS render green, and copy baseline smaller.
- Verify new library markup against the previous release CSS and make mix sigra.doctor warn when generated CSS is too old.
- Deliver 4a, 4b, and 4c as separate PRs in that order. Each PR needs explicit owner approval before merge. The phase may continue autonomously through implementation, reviews, required CI, and PR preparation; a prior approval for another PR does not authorize these merges.
- Keep to at most one golden rebless across the phase. Review changes by directory and keep mechanical rebless changes in a separate commit. Do not add migrations, database queries, or UI for impossible model states. Use conventional commit scopes so changelog generation groups the work under “Visual and copy changes.”
- Re-run enumeration parity on every touched pre-auth surface. Keep the frozen-surface ratchet, privacy grep, process budget, and fresh-host checks green.

#### Folded Todos
- 2026-07-27-login-wordmark-midword-break-at-320: fix product-name wrapping on the generated login surface at 320px/200%.
- 2026-07-28-w1-passkey-primary-duplicate-email-label-and-id: ensure the passkey login form has distinct, correct labels and IDs.
- 2026-07-28-w2-example-sigra-auth-css-stale-no-parity-gate: cover old stylesheet compatibility and parity for auth CSS as part of BOPS-06.
- 2026-07-28-w3-generated-auth-runtime-coverage-is-login-only and 2026-07-28-w4-no-axe-run-covers-generated-auth: add deterministic browser and axe coverage for the auth surfaces changed in 4c.
- 2026-07-28-w8-per-user-audit-presets-have-no-e2e-assertion: add deterministic coverage for the per-user audit surface changed first in 4b.

### the agent's Discretion
- Exact wording where the brand book and rename table specify intent but not a sentence; exact status precedence implementation from existing fields; responsive spacing and focus treatment within the established design system; and the narrowest deterministic tests that prove each stated gate.
- For all automatically generated todo matches, fold only items that directly support the named Phase 262 requirements. The matcher returns many unrelated CI, release, planning, and security items from generic keyword overlap; these do not expand the phase.

### Deferred Ideas (OUT OF SCOPE)
- The 2026-11-14 password-reset-request route/mount defect is explicitly deferred because routes and helpers are frozen for this phase.
- Existing account-enumeration timing and passkey-options oracle findings remain security work. Re-run the phase-required enumeration parity on touched pre-auth surfaces; do not change auth logic under this phase.
- The 2026-09-15 connected-LiveView GET-form race is separate behavior work and is not a copy/layout change; do not fold it into Phase 262 unless a required gate proves it blocks the approved slice.
- Unrelated CI, release, planning-tooling, schema, and historical security TODOs returned by generic keyword matching stay outside this phase.

</user_constraints>

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|------------------|
| BOPS-01 | Operator slice 4a "find a user who can't sign in and see why": Users list, user detail, user sessions, end to end, with a hard gate (before/after normalized-HTML diff in both themes, contrast + axe green, enumeration + lexicon tests green, old-CSS render test green, copy baseline shrinks). 4b/4c do not start until it passes. | Shared components and three support-path LiveViews; ordered gate and catalog/test commands below. [VERIFIED: `.planning/REQUIREMENTS.md:51`] |
| BOPS-02 | `status_mark` component beside `sg-status-pill` with one-status-per-user precedence from existing columns (Deleting, Locked, Unconfirmed, Active); word always rendered; Suspended drawn in the catalog only. | Existing user projections and persisted deletion/lock/confirmation fields; status precedence implementation guidance below. [VERIFIED: `.planning/REQUIREMENTS.md:52`] |
| BOPS-03 | One time helper rendering the zone on the same line ("2:07 PM UTC"). | Existing absolute activity formatter and `:utc_datetime` model fields; UTC conversion citation and code sketch below. [VERIFIED: `.planning/REQUIREMENTS.md:53`] |
| BOPS-04 | Destructive-confirm, empty and error copy per rubric, naming the user and consequence; correct "unlock below" to the truth. | Current summary-alert promise and session confirmation rendering are identified; use approved UI-SPEC copy and no behavior changes. [VERIFIED: `.planning/REQUIREMENTS.md:54`] |
| BOPS-05 | Label rulings applied across the slice. | Existing copy inventory/lexicon guard and context-locked status terminology. [VERIFIED: `.planning/REQUIREMENTS.md:55`] |
| BOPS-06 | Doctor check and CSS stamp: `mix sigra.doctor` warns when generated CSS is older than the library markup needs; new lib markup renders acceptably against the previous release's CSS. | CSS stamp parser/parity tests already exist; doctor task has a thin shell and injection seam. Recommended additive, nonfatal stale-CSS warning and previous-release compatibility fixture below. [VERIFIED: `.planning/REQUIREMENTS.md:56`] |
| BOPS-07 | 4b remaining admin: per-user audit first, then overview, audit index, organizations, branding workbench ("Sign-in preview"), shell; each with before/after catalog entry. | Catalog supports pure library renders, example seeded renders, generated host captures, immutable before, and text diff. [VERIFIED: `.planning/REQUIREMENTS.md:57`] |
| BOPS-08 | Selected-row 2 px rule and current-tab square (additive CSS). | Phase 261 adds dedicated selected/current tokens; reuse them in shipped `sg-*` stylesheet. [VERIFIED: `.planning/REQUIREMENTS.md:58`] |
| BAUTH-01 | SEED-010 residue: `organizations/**` and `org_switcher` converted to neutral `sigra-auth-*` classes (never `vt-*`, never Kiln-ified); demo pages (17 literals); `lib/sigra/admin/components.ex:1099` fixed additively; record the a/b/c decision. | Generated organization templates/example switcher and `components.ex` are direct targets; keep CSS neutral and avoid modifying tier-1 behavior. [VERIFIED: `.planning/REQUIREMENTS.md:61`] |
| BAUTH-02 | Brand-lane refute test: no Sigra name or logo in rendered host-user screens or emails (opt-in plain-text footer excepted); literal "Sigra" lint under `priv/templates/sigra.install/core`. | Generated host is already a catalog capture lane; add rendered-page/email negative assertions plus the specified source lint. [VERIFIED: `.planning/REQUIREMENTS.md:62`] |
| BAUTH-03 | "Sign in" vocabulary per surface across templates and emails; route paths, helpers and function names untouched; rename table; golden rebless. | `brand-compatibility.md` makes msgid renames table-driven and preserves names; copy changes must keep routes and function identifiers. [VERIFIED: `.planning/REQUIREMENTS.md:63`] |
| BAUTH-04 | SEED-003 audit and ratchet: inventory raw user-facing literals, allowlist that may only shrink; no runtime copy map. | Existing per-lane copy inventory documents coverage holes; extend literal inventory with narrow, explicit coverage limits and shrink-only ratchet. [VERIFIED: `.planning/REQUIREMENTS.md:64`] |
| BAUTH-05 | Passkey relying-party default name: literal "Sigra" → resolved product name (generated template, new installs only). | Passkey config injection is an EEx installer template and can be changed for newly generated files without editing existing host config. [VERIFIED: `.planning/REQUIREMENTS.md:65`] |
| BAUTH-06 | Wrap core raw literals in `dgettext("sigra", ...)`; document `mix gettext.extract`/`merge`. | Existing generated core templates already use the `sigra` domain; wrap eligible prose while preserving literal msgid text. [VERIFIED: `.planning/REQUIREMENTS.md:66`] |
| BAUTH-07 | Email copy pass (action first, then what happens if ignored). | Email builders have HTML and text branches; update both, then compare generated email catalog output. [VERIFIED: `.planning/REQUIREMENTS.md:67`] |

</phase_requirements>

## Summary

Phase 262 has established copy, catalog, doctor, generated-host, and browser test infrastructure, and no new dependency is required [VERIFIED: `.planning/REQUIREMENTS.md:8`; `test/sigra/brand/copy_contract_test.exs:1-38`; `test/sigra/brand/catalog_test.exs:1-28`; `lib/sigra/doctor.ex:7-16`]. Reuse `Sigra.Admin.Components`, existing admin LiveViews, the `sg-*`/cascade-layer design system, and the generated host's `sigra-auth-*` lane [VERIFIED: `lib/sigra/admin/components.ex:1-12`; `.planning/phases/262-words-and-layout/262-CONTEXT.md:24-35`]. Implement and review 4a first; its normalized output, accessibility, contrast, copy, enumeration, lexicon and previous-CSS gate is a strict prerequisite for 4b and 4c [VERIFIED: `.planning/REQUIREMENTS.md:51`; `.planning/ROADMAP.md:154-158`]. Keep the PR boundaries explicit and allow only one golden fixture rebless for the entire phase [VERIFIED: `.planning/phases/262-words-and-layout/262-CONTEXT.md:37-42`].

The main compatibility risk is confusing visible copy or CSS changes with API/auth changes. Keep the UI owner-side and host-side lanes separate; keep route paths, helpers, function names, `sigra` Gettext domain and unlisted msgids frozen [VERIFIED: `.planning/decisions/005-brand-adoption-compatibility-policy.md`, Frozen list and Decision 4 — quote: `Every msgid is frozen unless it appears as a row in the rename table`; `the sigra Gettext domain, route paths and route helpers are never renamed`]. Let `Deletion.scheduled?/1` distinguish the reversible pending-deletion period from a finalized deleted record [VERIFIED: `lib/sigra/account/deletion.ex:121-139` — quote: `when both deleted_at and scheduled_deletion_at are set`; `deleted_at set but no scheduled_deletion_at`]. For BOPS-06, preserve the current doctor result contract and make the new stale-CSS finding a nonfatal warning in the Mix task shell [VERIFIED for existing contract: `lib/sigra/doctor.ex:74-78,121-127`; recommended nonfatal warning: `[ASSUMED]` pending implementation test].

**Primary recommendation:** plan three slices in order with 4a's gate as the hard stop; carry over existing catalog/parity/lexicon/doctor patterns, add focused deterministic checks for the genuinely missing boundaries, and use one reviewed golden rebless after the final template/example sources are aligned.

## Architectural Responsibility Map

| Capability | Primary Tier | Secondary Tier | Rationale |
|------------|-------------|----------------|-----------|
| Admin status, session and audit presentation | API / Backend (Phoenix LiveView) | Browser / Client | Library-owned LiveViews shape markup and own authorization/scope; browser applies theme CSS and keyboard interactions. [VERIFIED: `lib/sigra/admin/live/users_index_live.ex:1`; `lib/sigra/admin/live/user_show_live.ex:1`; `lib/sigra/admin/live/user_sessions_live.ex:1`] |
| Admin visual system | CDN / Static | Browser / Client | Shipped `sigra_admin.css` is copied to hosts and the browser consumes it; keep existing token and cascade ownership. [VERIFIED: `test/sigra/install/asset_parity_test.exs:319-345`] |
| Generated host authentication pages | API / Backend (generated host) | Browser / Client | Installer templates emit host-owned LiveViews/controllers; browser handles reflow and accessible labels. [VERIFIED: `priv/templates/sigra.install/core/login_html.ex:20-44`; `test/example/priv/playwright/tests/admin-generated.spec.ts:251-338`] |
| Transactional email copy | API / Backend | — | `Emails` builders generate HTML/text output. [VERIFIED: `priv/templates/sigra.install/core/emails.ex:20-60`] |
| CSS freshness diagnostics | API / Backend (Mix task) | Filesystem / Static | `mix sigra.doctor` can inspect the host's copied stylesheet and report whether its stamp meets the markup contract. [VERIFIED for task shell: `lib/mix/tasks/sigra.doctor.ex:30-41,74-89`; stamp: `test/sigra/install/asset_parity_test.exs:319-345`; inspection recommendation is `[ASSUMED]`]. |

## Standard Stack

### Core

| Library | Version | Purpose | Why Standard |
|---------|---------|---------|--------------|
| Phoenix LiveView / HEEx | Phoenix 1.8.15; LiveView 1.2.12 | Render library admin and generated host auth pages. | Existing source, fixtures and browser harness all use this stack. [VERIFIED: `mix.lock:47,49`] |
| Phoenix.Component | Phoenix 1.8.15 | Shared stateless `sg-*` admin components. | `Sigra.Admin.Components` is the established component owner. [VERIFIED: `mix.lock:47`; `lib/sigra/admin/components.ex:1-9`] |
| Elixir Calendar / DateTime | Elixir 1.19.5 / OTP 28.5 | Deterministic UTC timestamp display. | Existing timestamps are `DateTime` and existing formatters use `Calendar.strftime/2`. [VERIFIED: `.tool-versions:1-2`; `lib/sigra/admin/components.ex:1195-1202`] |
| Gettext `dgettext("sigra", ...)` | Existing generated domain | Localizable generated auth/email copy. | The `sigra` domain is an explicit frozen contract; no new translation runtime is needed. [VERIFIED: `.planning/decisions/005-brand-adoption-compatibility-policy.md`, Decision 4 — quote: `the sigra Gettext domain ... are never renamed`]. |

### Supporting

| Library / Tool | Version | Purpose | When to Use |
|----------------|---------|---------|-------------|
| ExUnit | Project-locked | Copy, model, rendering, parity, and contract tests. | Fast local library-side checks. |
| Playwright + axe-core | Playwright 1.59.1; axe Playwright 4.13.0 | Browser reflow, theme, role, label, generated host, and accessibility checks. | Browser-facing acceptance for all touched screens. [VERIFIED: `test/example/priv/playwright/package-lock.json:43-50,141-149`] |
| Existing catalog scripts | In repository | Normalized before/after output capture and review. | Every changed page/state/theme and generated email. |

### Alternatives Considered

| Instead of | Could Use | Tradeoff |
|------------|-----------|----------|
| A new runtime copy map or admin override layer | Generated template literals with Gettext | The latter keeps host-owned wording in the generated surface and avoids adding a new product/config API; SEED-003 explicitly warns against introducing a loose runtime copy map for this work. |
| A parallel styling system | Existing `sg-*` cascade layers and Phase 261 tokens | A second system would split ownership and make theme parity harder. |

**Installation:** No package installation. The phase requirements state `Net-new dependencies: none` [VERIFIED: `.planning/REQUIREMENTS.md:8` — quote: `Net-new dependencies: none.`].

## Architecture Patterns

### Recommended Project Structure

```text
lib/sigra/admin/components.ex                   # reusable status/time/copy components
lib/sigra/admin/live/*_live.ex                 # admin page markup and existing scope behavior
priv/templates/sigra.install/admin/             # copied admin CSS and generated shell
priv/templates/sigra.install/core/              # generated auth, email, locales
priv/templates/sigra.install/organizations/     # neutral generated organization auth views
priv/templates/sigra.install/passkeys/          # new-install passkey config default
test/sigra/brand/                               # copy, frozen contract, catalog, and CSS tests
test/sigra/install/                             # generated template, golden, and asset parity
test/example/priv/playwright/tests/             # deterministic UI and accessibility checks
```

### Pattern 1: Single visible user status from existing model fields

**What:** Calculate one primary status mark by the locked ordering, and render its text with the geometric square mark. Keep `sg-status-pill` for additional facts such as MFA; it remains a separate component. Status computation should be pure and must not add a query or persisted state.

**Evidence and implementation detail:** existing list pills inspect `confirmed_at`, `locked_at`, and `deleted_at`; detail projection maps those same fields to boolean facts [VERIFIED: `lib/sigra/admin/live/users_index_live.ex:398-404` — quote: `is_nil(row.user.confirmed_at)`, `row.user.locked_at`, `row.user.deleted_at`; `lib/sigra/admin/users/detail.ex:37-43` — quote: `confirmed?: not is_nil(Map.get(user, :confirmed_at))`, `locked?: not is_nil(Map.get(user, :locked_at))`, `deleted?: not is_nil(Map.get(user, :deleted_at))`]. The model separately defines a scheduled deletion as `not is_nil(user.deleted_at) and not is_nil(user.scheduled_deletion_at)` [VERIFIED: `lib/sigra/account/deletion.ex:121-128` — quote: `Returns true when both deleted_at and scheduled_deletion_at are set` and `not is_nil(user.deleted_at) and not is_nil(user.scheduled_deletion_at)`]. This distinction avoids rendering a finalized deleted record as the reversible “Deletion scheduled” grace state.

**Locked order:** `Deleting → Locked → Unconfirmed → Active` [VERIFIED: `.planning/phases/262-words-and-layout/262-CONTEXT.md` Decisions/4a — verbatim: `Use one visible status_mark per user with text always present and the roadmap precedence: Deleting, Locked, Unconfirmed, Active.`]. “Deleting” is an internal precedence name; visible copy remains `Deletion scheduled` [VERIFIED: `262-CONTEXT.md` Decisions/4a — verbatim: `the visible pending-deletion wording remains “Deletion scheduled”`].

**When to use:** Users list and user detail only. Catalog's `Suspended` example is not a runtime state.

### Pattern 2: Format instants explicitly in UTC

**What:** Use one shared formatter for list, detail and sessions. Convert the supplied `DateTime` to `Etc/UTC` before formatting, then put the zone on the same rendered line. Existing model fields are typed `:utc_datetime` [VERIFIED: `lib/sigra/admin/users/query.ex:87-90` — verbatim: `field :inserted_at, :utc_datetime`, `field :confirmed_at, :utc_datetime`, `field :locked_at, :utc_datetime`, `field :deleted_at, :utc_datetime`]. Current `activity_value/1` and list activity formatter omit timezone [VERIFIED: `lib/sigra/admin/components.ex:1195-1202` — quote: `def activity_value(%DateTime{} = at), do: Calendar.strftime(at, "%Y-%m-%d %H:%M")`; `lib/sigra/admin/live/users_index_live.ex:622-625` — quote: `Calendar.strftime(at, "%Y-%m-%d %H:%M")`].

**Example:**

```elixir
def activity_value(%DateTime{} = at) do
  at
  |> DateTime.shift_zone!("Etc/UTC")
  |> Calendar.strftime("%-I:%M %p %Z")
end
```

Elixir's official docs show `DateTime.shift_zone!/2` preserving the same instant while changing to `Etc/UTC`; the docs' example is `utc = DateTime.shift_zone!(new_york, "Etc/UTC")` and states the default `Calendar.UTCOnlyTimeZoneDatabase` only handles UTC [CITED: https://hexdocs.pm/elixir/DateTime.html]. `Calendar.strftime/2` documents `%I`, `%M`, `%p`, and `%Z` as hour, minute, AM/PM and timezone abbreviation (`%Z` examples include `CET`, `BRST`) [CITED: https://hexdocs.pm/elixir/Calendar.html]. For stored `:utc_datetime` inputs the result is deterministic and does not depend on host machine timezone [inference from UTC-typed fields and the explicit shift].

**When to use:** Any user-facing absolute activity timestamp in 4a, including the user-detail session preview and sessions page; catalog captures retain absolute text and normalize only relative strings.

### Pattern 3: Stale CSS warning without changing doctor result contract

**What:** Reuse the integer `/* sigra-admin-css: N */` stamp and template/example/golden parity. The stamp is explicitly a CSS contract level, not package version [VERIFIED: `test/sigra/install/asset_parity_test.exs:319-345` — quote: `an integer CSS contract level (not the package version)`; test names include `the template starts with a /* sigra-admin-css: N */ stamp line` and `the golden install tree copy carries the same stamp as the template`]. The library already keeps doctor diagnostics pure and the Mix task as the formatting/exit shell, with an injection test seam [VERIFIED: `lib/sigra/doctor.ex:7-16` — quote: `Sigra.Doctor is a pure library module — no IO calls, no Mix.Task dependency, no side effects.` and `The Mix task Mix.Tasks.Sigra.Doctor is a thin formatter + exit shell`; `lib/mix/tasks/sigra.doctor.ex:82-89` — quote: `run_with_opts/1 is a test seam`].

**Recommendation:** Add a separate, nonfatal “generated admin CSS is stale” warning in the Mix task shell (or its existing diagnostic output adapter) based on the host project's generated asset and a minimum CSS level required by the library's new markup. Preserve the existing `Sigra.Doctor.run/1` return map and exit semantics. Keep new markup usable with the old CSS by making status words and other meaning-carrying content plain, visible HTML; only optional geometric decoration may lack styling. A focused compatibility test should render the new component markup with the previous release stylesheet and assert no hidden/overlapping content, then assert the doctor warning for an older stamp and no warning at/above the minimum. The exact minimum-level source and host asset-resolution seam are not yet present; planning should introduce them without inventing new public API or changing auth behavior.

**When to use:** BOPS-06 only; no new check should make a harmless stale copied stylesheet fail the existing doctor exit gate.

### Pattern 4: Before/after catalog and generated-file parity

The catalog harness has three capture lanes: library pure renders, seeded example app renders, and generated-host auth/email captures. The committed before is hash protected and intentionally is not regenerated after changes. Produce an after tree with `SIGRA_BRAND_CATALOG=after mix test test/sigra/brand/catalog_test.exs`, capture the example lane with `(cd test/example && source ../../tmp/db.env && SIGRA_BRAND_CATALOG=after MIX_ENV=test mix test --include example_app test/example_web/catalog_test.exs)`, and capture auth/email with `GITHUB_WORKSPACE=$(pwd) PORT=4017 scripts/ci/admin-acceptance-smoke.sh --test catalog`; then compare with `bash scripts/brand/catalog-diff.sh` [VERIFIED: `test/sigra/brand/catalog_test.exs:5-24`, `scripts/ci/admin-acceptance-smoke.sh:17-24`, `scripts/brand/catalog-diff.sh:23-39`]. Review normalized HTML per screen/state/theme; don't rewrite committed before snapshots. For generated changes, template/example/golden parity tests pinpoint stale copies and print the resync/rebless command [VERIFIED: `test/sigra/install/asset_parity_test.exs:334-345`]. Run exactly one `MIX_ENV=test mix sigra.fixture.rebless_golden` after all intended templates and example copies are final, keep mechanical fixture updates in a separate commit, and finish with `MIX_ENV=test mix sigra.fixture.rebless_golden --check`.

### Pattern 5: Apply auth wording at the template/message boundary

**What:** Use the approved UI copy contract and the explicit msgid rename table to locate the user-visible string, then edit only that template literal. Login markup and its existing `dgettext("sigra", ...)` msgids are in `priv/templates/sigra.install/core/login_html.ex`; registration has separate literal “Log in” occurrences in `registration_live.ex` and `registration_html.ex`; transactional email builders in `core/emails.ex` produce paired HTML and text bodies for confirmation, reset, magic-link and other message types [VERIFIED: `login_html.ex:24-28,44-74`; `registration_live.ex:16`; `registration_html.ex:21`; `emails.ex:20-62,66-118` — quotes include `dgettext("sigra", "Sign in")`, `Log in`, `def confirmation_email`, `html_body(...)`, and `text_body(...)`]. Check the applicable rename-table row before changing an existing msgid; for eligible raw literals, wrap the original exact text in `dgettext("sigra", ...)`. Change the action-first copy in both email bodies, without changing function names, route/helper names or existing msgids that have no rename row [VERIFIED: `guides/reference/brand-compatibility.md:30,43` — quote: `Every msgid is frozen unless it appears as a row in the msgid rename table`; `A rename is never an addition in disguise`].

**SEED-003 inventory pattern:** Keep generated user-facing wording in generated templates/Gettext, not a runtime copy map [VERIFIED: `.planning/seeds/SEED-003-auth-copy-locale-hardening.md:14-16` — quote: `kept user-facing wording in generated Phoenix templates and Gettext files instead of adding a runtime copy map`]. Extend `CopyInventory`/TSV with a separate raw-literal inventory that states exactly which template extensions and literal forms it covers; current inventory explicitly leaves `.js` hooks, HEEx attribute values, and literals outside `dgettext` uncovered [VERIFIED: `test/sigra/brand/copy_inventory_test.exs:278-292` — quote: `HEEx attribute values`; `.planning/seeds/SEED-003-auth-copy-locale-hardening.md:31-35` — quote: `Audit generated login, registration, confirmation, reset, MFA, passkey, OAuth, invitation, and email templates`]. The exception list may only shrink. Keep existing lexicon/frozen-surface checks in their distinct roles; passing either is not evidence of complete raw-literal inventory.

**When to use:** BAUTH-01 through BAUTH-07. Existing host installations retain their generated files and configuration; installer-template changes affect only fresh generated output.

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| Shared admin status, timestamp, notice, empty and audit rendering | Page-local variants with duplicated markup | `Sigra.Admin.Components` plus targeted additions | Existing imports and CSS contract already centralize shared presentation. |
| Brand copy drift checks | A new linter from scratch | `Sigra.Test.Brand.CopyScan`, `copy_contract_test.exs`, and shrink-only `test/fixtures/brand/copy-baseline.json` | Existing scanner distinguishes prose from identifiers and has positive controls. |
| Generated copy inventory | Runtime `Profile` copy map | Extend the existing per-lane `CopyInventory`/TSV pattern and explicitly track coverage | The template owns generated text; no runtime copy map or new config is in scope. |
| Template/example/golden parity | Ad hoc manual comparisons or repeated rebless | `asset_parity_test.exs`, `golden_diff_test.exs`, and one guarded golden rebless | Existing byte-parity checks detect the exact stale copy. |
| Accessible contrast/a11y | Color-only status and visual judgment alone | Existing `brandContrast.ts`, contrast-pair ExUnit checks and Playwright axe helper | Phase 261 already supplies deterministic CSS and DOM checks. |

**Key insight:** Phase 262 changes several ownership lanes at once, so a visible change is safe only when its runtime behavior stays fixed and the right generated copy, shared CSS, example copy, golden output and catalog lane all agree.

## Common Pitfalls

### Pitfall 1: Treating `deleted_at` alone as scheduled deletion
**What goes wrong:** A finalized deleted record is labeled as a pending/reversible deletion.
**Why it happens:** Existing detail UI has a `deleted?` projection from `deleted_at`, while `Sigra.Account.Deletion.scheduled?/1` requires both timestamps.
**How to avoid:** Base “Deleting” on the scheduled-deletion state (`deleted_at` and `scheduled_deletion_at`) when the schema supports it; retain the required visible label “Deletion scheduled.” Avoid database queries or new lifecycle state.
**Warning signs:** One status can be shown for a user with only the finalization timestamp, or visible label changes to “Deleting.”

### Pitfall 2: Formatting local time with a hard-coded UTC suffix
**What goes wrong:** A UTC label is attached to wall-clock-local time, or browser/machine timezone affects output.
**Why it happens:** Existing formatters use `Calendar.strftime/2` without converting or printing a zone.
**How to avoid:** Shift the `DateTime` to `Etc/UTC` before formatting and test a fixed instant across at least two non-UTC input offsets.
**Warning signs:** output changes with TZ environment or has a non-UTC clock reading beside `UTC`.

### Pitfall 3: Changing frozen auth contracts while changing copy
**What goes wrong:** Generated route names, helpers, function names or unlisted msgids drift; installed hosts or translations break.
**Why it happens:** The same source templates contain both user-facing copy and identifiers.
**How to avoid:** Use an explicit old-to-new msgid rename table, `dgettext("sigra", ...)` with unchanged msgid where eligible, and the frozen-surface ratchet; don't rename paths/helpers/functions/domain.
**Warning signs:** routing strings or identifiers appear in a copy-only diff; msgid change has no rename-table row.

### Pitfall 4: Counting a partial inventory as complete
**What goes wrong:** Raw HEEx attributes or JS copy escape the inventory.
**Why it happens:** Existing generated lane inventory says it does not cover all raw literals, `.js` hooks, HEEx attributes, or literals outside `dgettext`. The older copy scanner covers text and selected attributes for lexicon/banned-word checks, which is not the same as a complete literal inventory.
**How to avoid:** Have BAUTH-04's inventory define file/type coverage and preserve uncovered cases as an explicit allowlist; make the allowlist shrink-only and do not claim completeness beyond the scanner.
**Warning signs:** A newly changed email/auth sentence is not listed or a string moves to a JS/attribute location to evade tracking.

### Pitfall 5: Beginning later slices early or reblessing repeatedly
**What goes wrong:** 4b/4c become entangled with an unproven 4a change, or golden rebless hides unintended output drift.
**Why it happens:** The whole phase touches shared styles, templates and copied assets.
**How to avoid:** Make 4a's gate a hard task dependency, and make the single golden rebless a final, reviewed, isolated commit after all source parity is green.
**Warning signs:** any 4b/4c task starts before the catalog/axe/enumeration/lexicon/old-CSS gate is documented green, or rebless output includes unexplained files.

## Code Examples

Verified patterns from repository sources and official documentation:

### Status derivation inputs

```elixir
# Existing projections establish these persisted fields.
confirmed?: not is_nil(Map.get(user, :confirmed_at))
locked?: not is_nil(Map.get(user, :locked_at))
deleted?: not is_nil(Map.get(user, :deleted_at))

# Existing lifecycle predicate distinguishes scheduled from finalized deletion.
not is_nil(user.deleted_at) and not is_nil(user.scheduled_deletion_at)
```

Source: [lib/sigra/admin/users/detail.ex:37-43] and [lib/sigra/account/deletion.ex:121-128]. Status names and precedence are locked in CONTEXT: `Deleting`, `Locked`, `Unconfirmed`, `Active`; visible pending deletion remains `Deletion scheduled`.

### Deterministic timestamp formatting

```elixir
def activity_value(%DateTime{} = at) do
  at
  |> DateTime.shift_zone!("Etc/UTC")
  |> Calendar.strftime("%-I:%M %p %Z")
end

def activity_value(_), do: "Not available"
```

Source: [DateTime docs](https://hexdocs.pm/elixir/DateTime.html) and [Calendar docs](https://hexdocs.pm/elixir/Calendar.html); this replaces the existing no-zone `activity_value/1` formatter in `lib/sigra/admin/components.ex`.

## State of the Art

| Old Approach | Current Approach | When Changed | Impact |
|--------------|------------------|--------------|--------|
| Admin pages showed several pills but no single headline status | Phase 262 introduces one precedence status mark and retains decision-bearing `sg-status-pill` facts | Phase 262 | Improves scanability while preserving existing pill component role. |
| Absolute admin activity time omitted zone | Shared formatter emits explicit UTC in the same line | Phase 262 | Catalog becomes deterministic across hosts and reviewers. |
| CSS stamp only checked template/example/golden parity | BOPS-06 asks doctor to compare generated-host CSS against the minimum library markup contract | Phase 262 | A stale copied asset becomes a clear, nonfatal operator warning. |
| Generated copy checks inventory `dgettext` msgids and selected prose | BAUTH-04 extends inventory coverage to raw user-facing literals under SEED-003 | Phase 262 | New strings stay reviewable without a runtime copy map. |

**Deprecated/outdated:** Do not use a “Confirmed” headline mark, “Suspended” runtime state, “unlock below” promise, or a host-local timestamp without an explicit timezone; each conflicts with the approved Phase 262 contract.

## Assumptions Log

| # | Claim | Section | Risk if Wrong |
|---|-------|---------|---------------|
| A1 | The current universal Mix runtime available in the research checkout is sufficient to implement and run the lockfile-pinned project toolchain. | Environment Availability | Compile/test may require the repository's exact `.tool-versions` runtime. |
| A2 | RESOLVED: BOPS-06 stale-CSS warning stays in the Mix task output path and preserves the public `Sigra.Doctor.run/1` return map. | Architecture Patterns; BOPS-06 decision | The doctor API boundary is fixed; tests must prove the warning is nonfatal. |
| A3 | RESOLVED: Resolve the generated CSS at the active Mix project root under `priv/static/assets/sigra_admin.css`; minimum required contract level is 2 for Phase 262 markup. | Architecture Patterns; BOPS-06 decision | Missing/malformed or older stamps warn nonfatally; at/above level 2 is current. |
| A4 | RESOLVED: Treat `scheduled_deletion_at` as optional on configured adopter schemas; absent means no scheduled-deletion mark. | Pattern 1; BOPS-02 decision | Use safe field access and do not add queries or schema requirements. |

## Open Questions — RESOLVED

1. **RESOLVED — CSS minimum contract and doctor path.** Decision: Phase 262 requires CSS contract level 2; resolve the host asset from the active Mix project root at `priv/static/assets/sigra_admin.css`. A missing/malformed stamp or level below 2 emits a nonfatal warning in the Mix task output path; keep `Sigra.Doctor.run/1`'s return map and exit semantics unchanged. Evidence: CONTEXT.md requires a warning for CSS older than the library markup and a previous-release CSS render; REQUIREMENTS.md BOPS-06 states that exact compatibility contract; the existing asset parity test defines the first-line integer as a CSS contract level; the approved `sg-*` design contract governs the new support markup. The current shipped stamp is level 1, so the additive Phase 262 markup increments it once to level 2 and Plan 262-03 tests that threshold.
2. **RESOLVED — Custom schemas without `scheduled_deletion_at`.** Decision: treat the timestamp as optional and access it safely; without that field, the status mark cannot claim “Deletion scheduled” and derives only from persisted fields the configured schema exposes. Do not add a migration, query, or required adopter field. Evidence: CONTEXT.md and REQUIREMENTS.md BOPS-02 require status derivation from existing persisted fields and forbid impossible model states; the design contract keeps the visible status text-bearing and separate from styling; `Sigra.Admin.Users.Detail` already uses `Map.get/2` for optional custom-schema fields and Plan 262-01 covers the safe projection path.
3. **RESOLVED — BAUTH-04 inventory scope.** Decision: inventory authored generated auth/email and organization templates for the SEED-003 login, registration, confirmation, reset, MFA, passkey, OAuth, invitation, and email surfaces; include visible HEEx text/accessibility attributes, generated JS hook user-facing literals, and raw prose outside `dgettext`. Keep any unscanned source form as an explicit exception in the shrink-only TSV allowlist; exclude identifiers, routes, event names, CSS, tests, and other non-user-facing text; add no runtime copy map. Evidence: REQUIREMENTS.md BAUTH-04 and CONTEXT.md require a SEED-003 raw-literal audit, shrink-only allowlist, and no runtime map; UI-SPEC.md 4c requires per-surface copy and generated-auth coverage; Plan 262-07 names the generated core/organization templates, JS hooks, HEEx text/attributes, and explicit coverage limits.

## Environment Availability

| Dependency | Required By | Available | Version | Fallback |
|------------|------------|-----------|---------|----------|
| Elixir / Mix | ExUnit, installer, Mix doctor | ✓ | Elixir 1.19.5 / OTP 28 | `.tool-versions` is authoritative; align before execution if it differs. |
| Node / npm | Playwright and browser specs | ✓ | Node 26.10.0 / npm 11.19.1 | CI-pinned Node may differ; use repository/CI version. |
| Docker CLI/daemon | Optional isolated test DB setup | CLI ✓; daemon unknown | Client 29.5.2; server response unavailable | Existing PostgreSQL at localhost can serve test setup if isolated database config is honored. |
| PostgreSQL client/service | Example DB-backed LiveView and catalog tests | ✓ | PostgreSQL client 14.17; localhost:5432 accepting | No fallback for database-backed render parity; use repository's isolated DB workflow. |
| Phoenix installer archive | Fresh generated-host capture | Unknown | Not probed (no execution required for research) | Install exact pinned archive only in the phase implementation environment. |
| Playwright browsers/dependencies | Browser and axe acceptance | Unknown | Not probed (no browser test run) | Existing CI browser lanes; no new browser package. |

## Validation Architecture

### Test Framework

| Property | Value |
|----------|-------|
| Framework | ExUnit; Playwright with axe-core for browser-level UI |
| Config file | Root `mix.exs`; `test/example/priv/playwright/playwright.config.ts` |
| Quick run command | `MIX_ENV=test mix test test/sigra/admin/components_test.exs test/sigra/install/auth_ui_contract_test.exs test/sigra/install/generator_passkey_primary_login_test.exs` |
| Full suite command | `source tmp/db.env && MIX_ENV=test mix ci` plus `cd test/example && MIX_ENV=test mix test --include example_app` and the relevant Playwright/acceptance smoke |

### Phase Requirements → Test Map

| Req ID | Behavior | Test Type | Automated Command | File Exists? |
|--------|----------|-----------|-------------------|-------------|
| BOPS-01 | Support path, exact normalized before/after, two themes, statuses and confirmations | Unit + LiveView + browser + catalog | `MIX_ENV=test mix test test/sigra/admin/components_test.exs test/sigra/brand/catalog_test.exs test/sigra/brand/css_contrast_test.exs`; example: `(cd test/example && source ../../tmp/db.env && MIX_ENV=test mix test --include example_app test/example_web/live/admin_user_index_live_test.exs test/example_web/live/admin_user_show_live_test.exs test/example_web/live/admin_user_sessions_live_test.exs test/example_web/enumeration_parity_test.exs)`; browser/generated host: `GITHUB_WORKSPACE=$(pwd) PORT=4017 scripts/ci/admin-acceptance-smoke.sh --test all` | Existing; expand for new status/copy, two-theme catalog matrix and old-CSS rendering. |
| BOPS-02 | One status from persisted fields; text always present | Unit + browser | `MIX_ENV=test mix test test/sigra/admin/components_test.exs`; example: `(cd test/example && source ../../tmp/db.env && MIX_ENV=test mix test --include example_app test/example_web/live/admin_user_index_live_test.exs test/example_web/live/admin_user_show_live_test.exs)` | Existing component/live tests; status-mark-specific assertions required. |
| BOPS-03 | Fixed absolute timestamp prints UTC on same line | Unit + catalog | `MIX_ENV=test mix test test/sigra/admin/components_test.exs test/sigra/brand/catalog_test.exs` | Existing formatter tests; add fixed-offset cases for UTC and offset inputs. |
| BOPS-04 | Confirmation/error/empty copy truthfully states action and consequence | LiveView + browser | `(cd test/example && source ../../tmp/db.env && MIX_ENV=test mix test --include example_app test/example_web/live/admin_user_show_live_test.exs test/example_web/live/admin_user_sessions_live_test.exs)`; generated auth/browser: `GITHUB_WORKSPACE=$(pwd) PORT=4017 scripts/ci/admin-acceptance-smoke.sh --test all` | Existing; add dialog content and accessible title assertions if absent. |
| BOPS-05 | Glossary and lexicon remain satisfied | Contract | `MIX_ENV=test mix test test/sigra/brand/copy_contract_test.exs test/sigra/admin/glossary_test.exs` | Exists. |
| BOPS-06 | New markup works with previous CSS; doctor warns on older CSS | Unit + generated host/browser | `MIX_ENV=test mix test test/sigra/doctor_test.exs test/sigra/mix/tasks/doctor_task_test.exs test/sigra/install/asset_parity_test.exs` | Stamp parity exists; stale-warning and old-CSS render tests are Wave 0 gaps. |
| BOPS-07 | Ordered 4b screens and before/after entries | Catalog + browser | `SIGRA_BRAND_CATALOG=after MIX_ENV=test mix test test/sigra/brand/catalog_test.exs`; example catalog test from `test/example`; Playwright admin specs | Existing harness; update catalog expectations and assertions for changed screens. |
| BOPS-08 | Selected row/current tab additive style | CSS conformance + browser | `bash scripts/ci/admin-css-conformance.sh && bash scripts/ci/admin-token-completeness.sh` plus admin browser spec | Existing guards; add computed-style assertions for selected/current states. |
| BAUTH-01 | Neutral org auth classes and approved demo literal changes | Generated template/unit + browser | `MIX_ENV=test mix test test/sigra/install/auth_ui_contract_test.exs`; example: `(cd test/example && source ../../tmp/db.env && MIX_ENV=test mix test --include example_app test/example_web/live/organization_members_live_test.exs)` | Existing auth and organization tests; expand class/refute coverage. |
| BAUTH-02 | No Sigra identity in host-owned auth pages/email except allowed opt-in plain-text footer | Generated catalog + source lint | `GITHUB_WORKSPACE=$(pwd) PORT=4017 scripts/ci/admin-acceptance-smoke.sh --test catalog` and `MIX_ENV=test mix test test/sigra/install/auth_ui_contract_test.exs` | Catalog capture exists; add brand-lane refute and literal lint. |
| BAUTH-03 | “Sign in” vocabulary while route/helper/function and nonlisted msgids stay frozen | Frozen-surface + golden | `MIX_ENV=test mix test test/sigra/brand/frozen_surface_test.exs test/sigra/install/golden_diff_test.exs` | Existing; rename table and targeted assertions needed. |
| BAUTH-04 | Inventory all targeted raw copy; allowlist only shrinks | Copy inventory contract | `MIX_ENV=test mix test test/sigra/brand/copy_inventory_test.exs` | Existing TSV inventory has explicit gaps; new literal inventory/ratchet is a Wave 0 gap. |
| BAUTH-05 | New-install RP display name derives from product default | Installer test + golden | `MIX_ENV=test mix test test/sigra/install/generator_passkey_primary_login_test.exs test/sigra/install/golden_diff_test.exs` | Existing generated configuration tests; add product-default/new-install assertion. |
| BAUTH-06 | Eligible raw literals become `dgettext("sigra", ...)` without msgid text drift | Generated source + Gettext extraction | `MIX_ENV=test mix test test/sigra/install/auth_ui_contract_test.exs test/sigra/brand/copy_inventory_test.exs`; run `mix gettext.extract`/`mix gettext.merge` according to generated-host docs | Existing; targeted extraction assertions/documentation required. |
| BAUTH-07 | HTML and text email copy begins with action and explains ignored-request outcome | Generated email + catalog | `MIX_ENV=test mix test test/sigra/install/auth_ui_contract_test.exs` and generated-host catalog capture | Existing email builder and capture harness; add per-builder copy assertions. |

### Sampling Rate

- **Per task commit:** relevant focused ExUnit file(s), plus `mix format --check-formatted` when Elixir files change.
- **Per slice:** slice test set, relevant example app tests, catalog diff, frozen/copy/asset contract tests; browser and axe for the touched surface.
- **Phase gate:** prove 4a gate before starting 4b/4c; full `MIX_ENV=test mix ci`, example app suite, generated-host smoke, touched pre-auth enumeration parity, and golden `--check` before each PR is ready.

### Wave 0 Gaps

- [ ] Status-mark component and tests for locked precedence, visible “Deletion scheduled”, accessible text and catalog-only Suspended specimen.
- [ ] Fixed UTC timestamp formatter tests covering differing input offsets.
- [ ] BOPS-06 minimum CSS contract level, stale warning tests and previous-release stylesheet compatibility render test.
- [ ] Expanded generated literal inventory/allowlist test covering the uncovered source forms declared in its coverage header.
- [ ] Generated-auth browser and axe coverage for all touched auth pages; current generated browser coverage centers on login.
- [ ] Passkey-login unique email labels/IDs and 320px/200% reflow assertions.
- [ ] Explicit 4a catalog output comparisons in Light and Dark and 4b per-screen catalog diffs.
- [ ] Per-user audit preset end-to-end assertion.

## Security Domain

### Applicable ASVS Categories

| ASVS Category | Applies | Standard Control |
|---------------|---------|-----------------|
| V2 Authentication | Yes | Preserve existing sign-in behavior and generic auth-boundary responses; only copy/layout changes are allowed. |
| V3 Session Management | Yes | Keep revoke authorization and behavior unchanged; test the existing action and confirmation copy. |
| V4 Access Control | Yes | Preserve current scope/return-path checks in user and audit LiveViews; do not move authorization to the browser. |
| V5 Input Validation | Yes | Preserve existing validation and submitted values; do not broaden accepted input in a copy/layout phase. |
| V6 Cryptography | No direct change | No token, password, key, or cryptographic implementation changes are in scope. |

### Known Threat Patterns for Phoenix LiveView / generated auth

| Pattern | STRIDE | Standard Mitigation |
|---------|--------|---------------------|
| Existing-vs-unknown identity copy diverges after template edits | Information disclosure | Re-run enumeration parity on every touched pre-auth surface; do not claim the broader timing/oracle findings are fixed. |
| Cross-scope user/session action becomes available through markup refactor | Elevation of privilege | Keep server-side authorization/scope and test scope-sensitive LiveViews; markup changes must not add actions. |
| Host-owned login page/email accidentally names Sigra or uses admin styles | Information disclosure / spoofing | Add source lint and generated-render refute tests; use neutral `sigra-auth-*` classes. |
| Destructive session confirmation omits target/consequence | Repudiation / unintended action | Accessible dialog with affected user, concrete effect, Cancel and action-specific confirm; preserve existing server event path. |

## Project Constraints (from AGENTS.md)

- For admin UI work, follow `guides/reference/admin-ui-principles.md` and `guides/reference/admin-design-contract.md`.
- Preserve the `sg-*` cascade-layer/BEM design system.
- Use the brand book in `brand/` (`brand/BRAND.md`, `brand/tokens.json`); keep `--sg-*` token names and honor the phase's locked token-value policy.
- Support Light, Dark, and System modes.
- Keep Playwright/admin tests deterministic: role selectors, stable hooks, LiveView readiness, and no sleeps.
- Within the authorized phase, prefer deterministic tests/browser automation/CI evidence; never waive missing evidence.
- These constraints do not authorize work on unrelated phases or product scope.

## Sources

### Primary (HIGH confidence)

- Phase 262 CONTEXT, REQUIREMENTS, ROADMAP and approved UI-SPEC — locked scope, status vocabulary, layout and success gates.
- `lib/sigra/admin/components.ex`, `lib/sigra/admin/users/detail.ex`, `lib/sigra/admin/users/query.ex`, `lib/sigra/account/deletion.ex`, `lib/sigra/admin/live/users_index_live.ex`, `lib/sigra/admin/live/user_show_live.ex`, `lib/sigra/admin/live/user_sessions_live.ex` — current status, date and page behavior.
- `lib/sigra/doctor.ex`, `lib/mix/tasks/sigra.doctor.ex`, `test/sigra/install/asset_parity_test.exs` — pure diagnostic contract, shell and CSS version stamp.
- `test/sigra/brand/copy_contract_test.exs`, `test/sigra/brand/copy_inventory_test.exs`, `test/support/brand/`, `.planning/seeds/SEED-003-auth-copy-locale-hardening.md` — copy scope and inventory patterns.
- `test/sigra/brand/catalog_test.exs`, `test/example/test/example_web/catalog_test.exs`, `scripts/brand/catalog-diff.sh`, `scripts/ci/admin-acceptance-smoke.sh`, `test/sigra/install/{asset_parity_test,golden_diff_test,auth_ui_contract_test,generator_passkey_primary_login_test}.exs` — before/after and generated-host evidence flow.

### Secondary (MEDIUM confidence)

- Official Elixir DateTime and Calendar documentation, checked 2026-11-16: https://hexdocs.pm/elixir/DateTime.html and https://hexdocs.pm/elixir/Calendar.html.

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH — all framework and library choices are confirmed by repository source and lockfile.
- Architecture: HIGH — ownership boundaries and exact phase gates are specified in approved context and UI contract.
- Pitfalls: HIGH — derived from existing code, explicit inventory limitations and prior phase evidence.
- UTC formatting: MEDIUM — checked against official Elixir docs; use only UTC conversion supported by the project's pinned runtime.

**Research date:** 2026-11-16
**Valid until:** 2026-12-16 for repository patterns; re-check package/runtime tool versions if execution begins later.
