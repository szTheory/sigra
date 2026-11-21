# Roadmap: Sigra

## Milestones

- 🚧 **v1.51 BRAND-IDENTITY-ADOPTION** — Phases 259–267 (in progress; opened 2026-11-13). Adopt brand book v2.0 ("Kiln", accent kept at `#C2410C`) across generated output, admin/auth UI and public package surfaces without breaking any public API; Phases 265–266 close audit-discovered authentication-enumeration gaps, and Phase 267 closes concrete CI integrity and iteration-time gaps.
- ⚠️ **v1.50 CI-SPEED-AND-RELIABILITY** — closed 2026-11-10 as a partial internal closeout (`override_closeout`); 4 requirements satisfied, 1 adjusted, 4 deferred; 2/8 phases currently verified. [Full closeout and roadmap](milestones/v1.50-ROADMAP.md) · [requirements](milestones/v1.50-REQUIREMENTS.md) · [audit](milestones/v1.50-MILESTONE-AUDIT.md)
- ⚠️ **v1.49 RELEASE-1.6.0** — Phases 246–251 (closed 2026-10-12 with one known failed readiness check; 8/9 requirements proved) · full record in [milestones/v1.49-ROADMAP.md](milestones/v1.49-ROADMAP.md)
- ⚠️ **v1.48 CLEAN-BASELINE** — Phases 236–245; 21/27 requirements satisfied, four partial, two unsatisfied; seven stale verification reports and Phase 245 gaps_found. [Full roadmap](milestones/v1.48-ROADMAP.md) · [requirements](milestones/v1.48-REQUIREMENTS.md) · [audit](milestones/v1.48-MILESTONE-AUDIT.md)
- ⚠️ **v1.47 CI-EFFICIENCY** — Phases 230-235 (shipped 2026-09-15 · `override_closeout`, 21/24 requirements, TEST-01/TEST-02 unsatisfied, 46 artifacts acknowledged) · full detail in milestones/v1.47-ROADMAP.md
- ✅ **v1.46 ADOPTER-EXPERIENCE** — Phases 224-229 (shipped 2026-07-27 · `override_closeout`, 15/15 requirements, 8 audit findings deferred) · full detail in milestones/v1.46-ROADMAP.md
- ⚠️ **v1.45 RELEASE-CURRENCY** — Phases 221-223 (shipped 2026-07-11 · `override_closeout`, Phase 223 deferred) · full detail in milestones/v1.45-ROADMAP.md
- ✅ **v1.44 ADMIN-UX-RATCHET** — Phases 216-220 (shipped 2026-07-10) · full detail in milestones/v1.44-ROADMAP.md
- ✅ **v1.43 STABILIZE** — Phases 213-215 (shipped 2026-07-03) · full detail in milestones/v1.43-ROADMAP.md
- ✅ **v1.42 ADMIN-DS-ELEVATION** — Phases 205-212 (shipped 2026-07-02) · full detail in milestones/v1.42-ROADMAP.md
- ✅ **v1.41 ADMIN-UX-ELEVATION** — Phases 199-204 (shipped 2026-06-27)
- ✅ **v1.40 CI-PERF** — Phases 193-198 (shipped 2026-06-21)
- ✅ **v1.39 DS-COHERENCE** — Phases 184-192 (shipped 2026-06-19)
- ✅ **v1.38 BRAND-V2** — Phases 178-183 (shipped 2026-06-13)
- ✅ **v1.37 AUTH-BRANDING-WHITELABEL** — Phases 173-177 (shipped 2026-06-07)
- ✅ **v1.36 ADMIN-BRAND-THEME-POLISH** — Phases 168-172 (shipped 2026-06-06)
- ✅ **v1.35 BRAND-SYSTEM-PRESSURE-TEST** — Phases 161-167 (shipped 2026-06-05)
- ✅ **v1.34 ADMIN-UI-COHERENCE** — Phases 154-160 (shipped 2026-06-05)
- ✅ **v1.33 POST-1.0-MAINTENANCE-AND-STRATEGIC-BETS** — Phases 150-153 (shipped 2026-06-02)

## v1.51 — BRAND-IDENTITY-ADOPTION (In Progress)

## Overview

v1.51 is a words-and-visuals milestone with bounded audit-driven fixes. Sigra's output reaches adopters through three lanes with different update rules: library-owned admin LiveViews and components (every adopter, immediately, on `mix deps.update`), generated templates (new installs only), and host-owned CSS and logos (copied once, never refreshed). The roadmap moves in strict order through the brand and adopter surfaces (Phases 259–263), closes accessibility and fixture-tool gaps (Phase 264), equalizes locked-sign-in verifier work (Phase 265), moves public recovery requests onto durable dispatch before account lookup (Phase 266), and closes concrete CI integrity and iteration gaps (Phase 267).

Governing rules, from the milestone research (`.planning/research/v1.51-brand/SUMMARY.md`):

- Public module names, config keys, `--sg-*` / `--sigra-auth-*` token names, classes, routes, helpers and logo filenames are frozen. Only values and on-screen words change. SemVer level is minor.
- Verify, do not generate: no brand generator, marker-region CSS builder or new Mix task.
- Net-new dependencies: none.
- Nothing is pushed, merged, released, tagged or announced without explicit owner approval.
- The deferred v1.50 CI requirements (CISPEED-01/02, CIREL-01, CIDX-02) stay out of scope.

Phase numbering continues from v1.50 (last phase 258, plus 255.1). Phases are strictly sequential: 259 → 260 → 261 → 262 → 263 → 264 → 265 → 266 → 267.

## Milestone-Wide Gates

These are cross-cutting criteria. Each phase lists the ones that apply to it inside its own success criteria; they are collected here so the contract is visible in one place.

| Gate | Testable form | Applies to |
|------|---------------|------------|
| Frozen-surface ratchet | The frozen-surface snapshot only grows; legacy `Branding` profiles (explicit, partial, defaults) render byte-identically; `Profile` defaults, `data-testid`s, routes, installer targets and logo filenames are unchanged | Every phase |
| Enumeration parity | Existing-vs-unknown identity responses are identical across sign-in, reset, magic link, resend, registration, invitation, MFA and passkey; a deliberately leaky string turns the test red once (positive control); no enumeration-safety claim beyond what is proven | 259 (build), 262 (re-run on touched pre-auth slices) |
| Privacy grep | Added-product-diff, commit-message, and announcement-draft scans detect runtime-derived account names, non-.test emails, home paths, and the brand book authoring origin with planted controls; source_pin_test checks vendored binary, SVG, and PDF metadata; provenance reads "brand book v2.0 (2026-11-13)"; catalog data uses seeded `.test` addresses | Every gate |
| Process budget | `git diff --stat .github scripts` stays within the budget stated in the phase plan; no new workflow, receipt, ledger or hermetic fake of an external service; progress is counted in merged PRs, not plans; two failed attempts on the same step means change the prerequisite, not retry | Every phase |
| One golden rebless per phase | At most one reviewed golden rebless per phase, reviewed per directory, mechanical changes in separate commits, under pinned `phx_new 1.8.8`; template, golden and example stay byte-parity | 260, 261, 262 |
| CI-gate deadlock avoidance | The PNG park PR merges before the first visual value change; `ci-gate` is green on the first token-only PR; the `impersonation-banner` canary is never allowlisted; no darwin recapture | 260 exit, 261 |
| Fresh-host proof | One real run: `phx_new 1.8.8`, `mix sigra.install`, boot, real login, admin in Light/Dark/System, looked at; `MIX_ENV=test mix ci` green | 260, 261, 262 |
| Owner approval | Nothing pushed, merged, released, tagged or announced without explicit approval; no `!` / BREAKING footer; nothing hand-added under CHANGELOG "Unreleased" | Every phase |

## Phases

- [x] **Phase 259: Compatibility Policy, Pinned Source and Copy Contract** - Decide what may not change, pin the brand book, and put the copy and enumeration contracts under test; zero shipped bytes change (completed 2026-11-15)
- [x] **Phase 260: Deterministic Output, Before Catalog and PNG Park** - Make generated output byte-stable, repair latent CSS defects, capture the "before" catalog, and park the PNG-compare lanes (completed 2026-11-15)
- [x] **Phase 261: Tokens, Type, Logo, Favicon and Contrast** - Change visual values once, from one reviewed table, with names frozen and contrast proven in the real DOM (completed 2026-11-16)
- [x] **Phase 262: Words and Layout** - Operator job first, then every admin screen, then generated auth pages and email, delivered in owner-approved consolidated PR #383 (completed 2026-11-17)
- [ ] **Phase 263: Public Surfaces and Release Narrative** - README, HexDocs, Hex package assets, upgrade guide, and an announcement draft written last; claims-authority gap closure in progress
- [x] **Phase 264: Admin Accessibility and Fixture Tool Safety** (completed 2026-11-20)
- [x] **Phase 265: Equalize Locked-Account Sign-In Verification Work** (completed 2026-11-20; audit closure)
- [x] **Phase 266: Queued Recovery Requests and Delivery** (verified 2026-11-20)
- [x] **Phase 267: CI Integrity and Iteration Efficiency** (completed 2026-11-20)
- [x] **Phase 268: Close stale brand references and copy scanner gaps** (completed 2026-11-21)

## Phase Details

### Phase 259: Compatibility Policy, Pinned Source and Copy Contract
**Goal**: A maintainer can state, and a test enforces, exactly what the rebrand may and may not change: the policy is written, the brand book is pinned in-repo, and the copy and enumeration-safety contracts are under test before any visible change is made.
**Depends on**: Nothing (first phase of v1.51)
**Requirements**: BPOL-01, BPOL-02, BPOL-03, BPOL-04, BPOL-05, BPOL-06, BPOL-07, BCOPY-01, BCOPY-02, BCOPY-03, BCOPY-04, BCOPY-05, BCOPY-06, BCOPY-07
**Success Criteria** (what must be TRUE):
  1. A maintainer can open the ADR, the `contract.md` section and `guides/reference/brand-compatibility.md` and find the frozen list, add-only list, ownership-lane table (library-owned / generated / host-owned), the surface map naming the brand owner of each surface, and the recorded decisions (`Profile` defaults frozen, additive font tokens only, minor SemVer with no `!`/BREAKING, targeted msgid renames with a rename table, Suspended/unlock/seven-day rule out of scope, "Deletion scheduled" kept, PNG-lane policy) plus an upgrade-note skeleton.
  2. The consumed brand-book subset sits in `brand/` with a root `brand.sha256`; editing any vendored byte turns the single ExUnit drift test red; every imported file (including SVG/PDF metadata) passes the privacy scan; `brandbook/` is untouched; and `git diff --stat -- lib priv` is empty for the whole phase (zero shipped bytes).
  3. The frozen-surface ratchet test (CSS custom properties, `sg-*`/`sigra-auth-*` classes, `Profile` keys and defaults, config keys, routes/helpers, Gettext domain, `data-testid`s, logo filenames) is green, can only grow, and legacy Branding profiles render byte-identically.
  4. The reconciled vocabulary table, per-lane copy inventory, banned-term/lexicon drift test with shrink-only baseline, and three-segment install-snippet test (all segments equal across README, guides, docs, templates) all pass; the enumeration-parity tests pass for every pre-auth surface and go red exactly once when a deliberately leaky string is injected; the eight "Log in" Playwright locators are replaced by the test-only `loginSubmit` helper; docs and tests claim no enumeration safety beyond what is proven.
  5. The name-clearance record exists, titled "search log, not clearance", listing the same-name `crosswake_sigra` Hex package, with a claims register and decisions on logo-use statement and clear-space authority and no trademark claim; the instruction-file pointer fix (`CLAUDE.md`, `AGENTS.md`, admin guides) lands only after explicit owner approval; the privacy grep and process budget hold.
**Plans**: 18/18 plans complete
- [x] 259-14-PLAN.md
- [x] 259-15-PLAN.md
- [x] 259-16-PLAN.md
- [x] 259-17-PLAN.md
- [x] 259-18-PLAN.md
- [x] 259-01-PLAN.md
- [x] 259-02-PLAN.md
- [x] 259-03-PLAN.md
- [x] 259-04-PLAN.md
- [x] 259-05-PLAN.md
- [x] 259-06-PLAN.md
- [x] 259-07-PLAN.md
- [x] 259-08-PLAN.md
- [x] 259-09-PLAN.md
- [x] 259-10-PLAN.md
- [x] 259-11-PLAN.md
- [x] 259-12-PLAN.md
- [x] 259-13-PLAN.md
**Research at planning**: Standard patterns (only the name-clearance search needs a fresh lookup).
**Owner decisions needed**: #1 `Profile` defaults frozen; #2 admin typeface (record); #3 SemVer level; #4 changed msgid policy; #5 Suspended/unlock out of scope; #6 status labels; #7 PNG-lane policy (decide); #8 vendoring scope and pin; #9 verify-not-generate; #11 install-pin shape; #12 instruction-file pointer fix (explicit approval); #14 name/trademark posture and clear-space/logo-use authority.

### Phase 260: Deterministic Output, Before Catalog and PNG Park
**Goal**: Generated output is byte-stable and verifiably in sync with its sources, the latent CSS defects are repaired, the "before" state of every in-scope screen is captured while output is still byte-identical to main, and the PNG-compare lanes are parked so later visual changes can merge.
**Depends on**: Phase 259
**Requirements**: BGEN-01, BGEN-02, BGEN-03, BGEN-04, BGEN-05, BGEN-06, BGEN-07, BGEN-08
**Success Criteria** (what must be TRUE):
  1. A maintainer can read a committed "before" catalog (normalized rendered-HTML snapshots per in-scope screen × state × theme, three tiers: inventory, pure render, page render) captured at a pinned SHA on seeded `.test` personas while output was byte-identical to main, with auth pages rendered from the template CSS, no new PNG baselines, and a committed manifest plus copy inventory (full HTML as a CI artifact).
  2. Installing twice yields byte-identical output; `mix sigra.fixture.rebless_golden --check` is clean under pinned `phx_new 1.8.8`; every copied asset (including the refreshed example `sigra_auth.css`) has a template/example/golden parity test.
  3. In a real generated host, the brand mark and explicit Light/Dark theme rules render from the shipped `sigra_admin.css` alone (the `app.css` duplicates are gone), the CSS carries a version-stamp comment, and `admin-css-conformance.sh` and `admin-token-completeness.sh` run in `mix ci`/`fast_checks` (or are explicitly retired).
  4. The park PR (separate, small, not a brand PR) has demoted the PNG-compare lanes (`admin_checkpoints`, `demo_showcase`, design_gallery `@snapshot`) to dispatch while real-login and generated-host smoke, axe, golden install and behavior specs stay on the PR path; the canary is not allowlisted; nothing was recaptured on darwin; and it is merged, with explicit owner approval, before Phase 261 starts.
  5. No token value, logo, copy, `Components` markup or `Profile` key changed in this phase; the frozen-surface ratchet, privacy grep and process budget (no new workflow/receipt/ledger beyond the park PR) hold; at most one golden rebless; the fresh-host run is green.
**Plans**: 11/11 plans complete
- [x] 260-01-PLAN.md
- [x] 260-02-PLAN.md
- [x] 260-03-PLAN.md
- [x] 260-04-PLAN.md
- [x] 260-05-PLAN.md
- [x] 260-06-PLAN.md
- [x] 260-07-PLAN.md
- [x] 260-08-PLAN.md
- [x] 260-09-PLAN.md
- [x] 260-10-PLAN.md
- [x] 260-11-PLAN.md
**UI hint**: yes
**Research at planning**: Moderate (tier-2 normalization, LiveView `render/1` purity, live `ci.yml` PNG-lane behavior on PRs — read the live file before planning the park PR).
**Owner decisions needed**: #7 PNG lanes (execute: park PR merge approval); #13 orphaned CSS guards (wire or retire).

### Phase 261: Tokens, Type, Logo, Favicon and Contrast
**Goal**: Sigra's own surfaces carry the Kiln visual identity (values, type, logo, favicon) in Light and Dark, with every token name unchanged and contrast proven over the implemented CSS and the real DOM.
**Depends on**: Phase 260 (including the merged park PR)
**Requirements**: BTOK-01, BTOK-02, BTOK-03, BTOK-04, BTOK-05, BTOK-06, BTOK-07, BTOK-08
**Success Criteria** (what must be TRUE):
  1. The admin renders the new token values in both themes from one reviewed old→new migration table applied by hand: token names unchanged, Kiln Bright dark accent, dark `--sg-color-on-brand` = Char, `sigra_auth.css` host-default fallbacks untouched, additive status/selected-row/current-tab tokens present, exactly one golden rebless, and `ci-gate` green on the first token-only PR (no deadlock).
  2. The 30 brand-book contrast pairs pass over the implemented CSS in light and dark plus hover/focus/disabled states using `Sigra.Branding.Contrast`, a deliberately bad color fails the test, the existing axe gate is green over the catalog in both themes with its `incomplete` count recorded (never counted as pass), and a non-text helper confirms focus ring, control edge and logo square.
  3. The v2 lockup (light/dark) renders under the same filenames (`admin/sigra-logo-primary{,-dark}.svg`) with alt/title, stray rail files are gone from the example, favicon assets render at 16/32 px, and the owner has signed off on logo distinctness and 16–24 px legibility (the single human gate).
  4. Additive `--sg-font-sans`/`--sg-font-mono` tokens default to the host's typeface (book stack documented as opt-in); Sigra-owned surfaces self-host the two woff2 files with OFL texts; the installer ships no font binaries; the ~10 pinned assertions read from source and `admin-token-reference.md` points at `brand/tokens.json` names.
  5. Frozen-surface ratchet, privacy grep and process budget hold; the fresh-host run (install, boot, real login, admin Light/Dark/System) is green and was looked at; no `mix.exs`/ExDoc favicon wiring and no `Profile`/`Config` default or `--sigra-auth-*` change was made (those belong to Phase 263 or are frozen).
**Plans**: 12/12 plans complete
- [x] 261-01-PLAN.md — Contrast helper tracer: parse, cascade, composite, ratio, planted bad colour, four-place invariants
- [x] 261-02-PLAN.md — Vendored fonts and favicons by copy, example wiring, admin-scoped favicon links, sha parity
- [x] 261-03-PLAN.md — Reviewed token migration table applied in four places, additive tokens, focus ring, docs, pin rewrites
- [x] 261-04-PLAN.md — Font tokens and selectors, control-edge and sunken-header consumers, arrow-glyph guard
- [x] 261-05-PLAN.md — v2 lockups under frozen filenames, shell and lockup sizing, every old logo pin rewritten
- [x] 261-06-PLAN.md — 30 book pairs, state pairs, tones on new grounds, non-text, fail-closed unresolved scan
- [x] 261-07-PLAN.md — Playwright pins read from source, non-vacuous font guard in three files
- [x] 261-08-PLAN.md — Real-DOM axe incomplete annotation, non-text 3:1, theme matrix, font probe, topbar overflow, whole touched specs run
- [x] 261-09-PLAN.md — Lockup 2T geometry, favicon scope and 16/32 pixel render check
- [x] 261-10-PLAN.md — Pre-rebless gate: root gate minus golden readers, example suite, fresh-host acceptance, privacy legs with controls, budgets, ratchet
- [x] 261-11-PLAN.md — Single golden rebless, golden readers, final gate, contact sheet and non-blocking human gate
- [x] 261-12-PLAN.md — Stray rail and Phoenix-glyph files removed after reference grep, Rail Accent demo preset repointed (wave 1)
**UI hint**: yes
**Research at planning**: Yes (token migration table, `color-mix()` surfaces and axe `incomplete` volume, glyph coverage, favicon rendering).
**Owner decisions needed**: #2 admin typeface (apply); #15 demo identity and favicon scope; #17 human sign-off on logo distinctness and favicon legibility.

### Phase 262: Words and Layout
**Goal**: Every operator and adopter-facing screen speaks the book's vocabulary and uses its layout, starting with one operator job end to end ("a user says they can't sign in"), then the rest of the admin, then generated auth pages and email, without touching a route, helper or message the contracts freeze.
**Depends on**: Phase 261
**Requirements**: BOPS-01, BOPS-02, BOPS-03, BOPS-04, BOPS-05, BOPS-06, BOPS-07, BOPS-08, BAUTH-01, BAUTH-02, BAUTH-03, BAUTH-04, BAUTH-05, BAUTH-06, BAUTH-07
**Success Criteria** (what must be TRUE):
  1. (4a operator slice) An operator can open Users list, user detail and user sessions and find why someone cannot sign in: each user shows one status (Deleting, Locked, Unconfirmed, Active) as a `status_mark` with the word always rendered, times show the zone on the same line, destructive confirms name the user and consequence, empty and error states follow the rubric, and "unlock below" no longer promises a control that does not exist. 4b and 4c do not start until the slice's hard gate passes: before/after normalized-HTML diff reviewed in both themes, contrast + axe green, enumeration + lexicon tests green, old-CSS render test green, copy baseline shrinks.
  2. New library markup renders acceptably against the previous release's CSS, and `mix sigra.doctor` warns when generated CSS is older than the library markup needs.
  3. (4b) Per-user audit, overview, audit index, organizations, branding workbench ("Sign-in preview") and shell each have a before/after catalog entry and apply the label rulings; per-user audit goes first, and the selected-row and current-tab rules are additive CSS only.
  4. (4c) Generated auth and email screens say "Sign in" per the rename table with route paths, helpers and function names untouched and tier-1 exact strings unchanged; `organizations/**` and `org_switcher` use neutral `sigra-auth-*` classes (never `vt-*`, never Kiln-styled) with the a/b/c decision recorded; the brand-lane refute test shows no Sigra name or logo on rendered host-user screens or emails and the literal-"Sigra" lint under `priv/templates/sigra.install/core` is green; new installs resolve the passkey relying-party default to the product name; the SEED-003 literal inventory exists with a shrink-only allowlist and no runtime copy map.
  5. The phase lands in one consolidated PR (#383) with required CI green and explicit owner approval to merge; the approved consolidation supersedes the planned 4a/4b/4c split. At most one golden rebless is reviewed per directory, with mechanical changes in separate commits; no migration or query appears in a brand PR and no UI is drawn for a state the model cannot produce; the changelog gets a "Visual and copy changes" section via conventional-commit scopes; enumeration parity re-runs green on touched pre-auth slices; frozen-surface ratchet, privacy grep, process budget and the fresh-host run hold.
**Plans**: 17
- [x] 262-01-PLAN.md
- [x] 262-02-PLAN.md
- [x] 262-03-PLAN.md
- [x] 262-04-PLAN.md
- [x] 262-05-PLAN.md
- [x] 262-06-PLAN.md
- [x] 262-07-PLAN.md
- [x] 262-08-PLAN.md
- [x] 262-09-PLAN.md
- [x] 262-10-PLAN.md
- [x] 262-11-PLAN.md
- [x] 262-12-PLAN.md
- [x] 262-13-PLAN.md
- [x] 262-14-PLAN.md
- [x] 262-15-PLAN.md
- [x] 262-16-PLAN.md
- [x] 262-17-PLAN.md — Make Locked catalog personas satisfy the canonical fixed-time lockout policy and assert the real status mark

**UI hint**: yes
**Research at planning**: Yes (largest phase: slice rubric, `status_mark` precedence from existing columns, time helper, old-CSS render test, SEED-003 literal inventory).
**Owner decisions resolved**: #10 converted `organizations/**` to neutral `sigra-auth-*`; #16 selected the product name as the new-install passkey relying-party default; the owner approved consolidated delivery in PR #383 and separately approved its squash merge. The original 4a/4b/4c split was superseded.

### Phase 263: Public Surfaces and Release Narrative
**Goal**: The README, HexDocs and Hex package present the new identity accurately and without over-claiming, an adopter has an upgrade guide, and the announcement exists only as a draft written last.
**Depends on**: Phase 262
**Requirements**: BPUB-01, BPUB-02, BPUB-03, BPUB-04, BPUB-05, BPUB-06, BREL-01, BREL-02
**Success Criteria** (what must be TRUE):
  1. The README shows the new header (`<picture>` with light `<img>` fallback, absolute asset URLs pinned to a tag/SHA), tagline and descriptor, names the demo Tasklane (not Vaultr), passes the lexicon lint, and every `~>` pin in README and guides is a three-segment requirement bumped to the latest published minor in one commit with its contract test (1.7.1 vs 1.7.2 verified first), with a scratch `mix deps.get` resolving a non-retired release.
  2. A real `mix docs --warnings-as-errors` build renders the favicon and corrected stylesheet in light and dark with no typemark `logo:` and the pinned mermaid head block intact; the pinned favicon contract test is rewritten once; `mix.exs` description and links use approved text.
  3. `mix hex.build --unpack` shows `files:` unchanged, no `brand/` and no TTFs; brand assets and refreshed screenshots ship through ExDoc `assets:`; the social card is referenced (GitHub social preview recorded as a manual operator step); `brandbook/` is retired last with `axe-brandbook.mjs` retargeted.
  4. An adopter can read the upgrade guide (lane table, msgid rename table, token value table) and the primary-path guides use the new vocabulary; no `!`/BREAKING footer is used and nothing is hand-added under CHANGELOG "Unreleased".
  5. The announcement exists as a draft only, written last, using approved descriptions, passing the lexicon lint, with no trademark symbol and no claim missing from the claims register; nothing is pushed, merged, released, tagged or published without explicit owner approval; the privacy grep and process budget hold.
**Plans:** 11/11 plans executed
**Wave 1**
- [x] 263-01-PLAN.md — ExDoc CSS and favicon tracer plus docs typography
- [x] 263-03-PLAN.md — README identity, Sigra pins, and remote resolver proof
- [x] 263-05-PLAN.md — Bounded public library moduledoc claims

**Wave 2** *(blocked on Wave 1 completion)*
- [x] 263-02-PLAN.md — Packaged lockups, social card, and showcase screenshots
- [x] 263-04-PLAN.md — Adopter upgrade guide and primary guide vocabulary

**Wave 3** *(blocked on Wave 2 completion)*
- [x] 263-06-PLAN.md — Retarget consumers, retire brandbook, inspect package and docs

**Wave 4** *(blocked on Wave 3 completion)*
- [x] 263-07-PLAN.md — Local announcement draft written last

**Wave 5** *(blocked on Wave 4 completion)*
- [x] 263-08-PLAN.md — BPUB-05 isolated resolver PR CI evidence
**Wave 6** *(privacy-gate closure after the exact PR diff was rechecked)*
- [x] 263-09-PLAN.md — Complete-diff privacy gap closure
**Wave 7** *(policy-header exception after the exact PR diff was rechecked)*
- [x] 263-10-PLAN.md — Exact policy-header exception for the complete-diff privacy guard
**Wave 8** *(claims-authority reconciliation after later parity fixes)*
- [x] 263-11-PLAN.md — Reconcile five bounded parity claims and pin the promoted-row cohort
**Research at planning**: Moderate (hex.pm `<picture>`/external image rendering is a post-publish check, not a gate; ExDoc head hook; Hex build contents).
**Owner decisions needed**: #11 pin bump; #14 name/claims gate before any public text; #18 announcement and Hex currency (publishing requires explicit approval and either retiring stray 1.20.0, which needs interactive auth, or accepting that the hex.pm landing page will not show the brand).

### Phase 264: Admin Accessibility and Fixture Tool Safety
**Goal**: Finish the deferred admin keyboard-focus and control-edge treatment, make accessibility checks report actionable results, and ensure fixture rebless help or unknown options cannot write files.
**Depends on**: Phase 263
**Success Criteria** (what must be TRUE):
  1. Keyboard focus and interactive control edges in the audited admin surfaces follow the approved design contract in Light, Dark, and System without changing frozen selectors, token names, routes, or host-owned styling.
  2. The previously incomplete axe checks produce deterministic, actionable results for the reachable admin states; any remaining incomplete rule has a machine-readable reason and is not reported as a pass.
  3. The fixture rebless command has real help output and rejects unknown options before any filesystem write; focused tests cover help, unknown flags, and valid write behavior.
  4. Cheap CSS/source/CLI consistency checks run before focused browser checks and the full required suite; current outputs and rendered evidence are saved for the audited states without claiming pixel parity that was not measured.
  5. Required CI passes on the exact delivery head; no release, tag, package publication, or repository-setting change is made without separate owner approval.
**Plans**: 6/6 plans complete
**Wave 1**
- [x] 264-01-PLAN.md

**Wave 2** *(blocked on Wave 1 completion)*
- [x] 264-02-PLAN.md

**Wave 3** *(blocked on Wave 2 completion)*
- [x] 264-03-PLAN.md

**Wave 4** *(blocked on Wave 3 completion)*
- [x] 264-04-PLAN.md

**Wave 5** *(blocked on Wave 4 completion)*
- [x] 264-05-PLAN.md

**Wave 6** *(blocked on Wave 5 completion)*
- [x] 264-06-PLAN.md

**Cross-cutting constraints:** <!-- gsd:generated -->
- loading — Admin navigation links and active item: What is shown while data or content is still loading (skeleton, spinner, progressive reveal)?
- error — Admin navigation links and active item: What is shown when the load or submit fails (message, retry affordance, partial fallback)?
- overflow — Admin navigation links and active item: What happens when content exceeds its container — scroll, clip, wrap, or truncate?
- long-text — Admin navigation links and active item: What happens with unusually long text — truncation, wrapping, ellipsis, or reflow?
- loading — Admin scope-switch control: What is shown while data or content is still loading (skeleton, spinner, progressive reveal)?
- error — Admin scope-switch control: What is shown when the load or submit fails (message, retry affordance, partial fallback)?
- long-text — Admin scope-switch control: What happens with unusually long text — truncation, wrapping, ellipsis, or reflow?
- empty — Admin branding color field: What is shown when there is no data — zero items, an unfilled form, or absent media?
- loading — Admin branding color field: What is shown while data or content is still loading (skeleton, spinner, progressive reveal)?
- error — Admin branding color field: What is shown when the load or submit fails (message, retry affordance, partial fallback)?
- partial — Admin branding color field: What is shown for partial or incomplete data — some fields or rows present, others missing?
- long-text — Admin branding color field: What happens with unusually long text — truncation, wrapping, ellipsis, or reflow?
- empty — Admin command palette input and result list: What is shown when there is no data — zero items, an unfilled form, or absent media?
- loading — Admin command palette input and result list: What is shown while data or content is still loading (skeleton, spinner, progressive reveal)?
- error — Admin command palette input and result list: What is shown when the load or submit fails (message, retry affordance, partial fallback)?
- populated — Admin command palette input and result list: What does the normal populated (happy-path) state look like at a typical volume of content?
- partial — Admin command palette input and result list: What is shown for partial or incomplete data — some fields or rows present, others missing?
- overflow — Admin command palette input and result list: What happens when content exceeds its container — scroll, clip, wrap, or truncate?
- zero-one-many — Admin command palette input and result list: How does the layout read at zero, one, and many items (singular vs plural copy, spacing)?
- long-text — Admin command palette input and result list: What happens with unusually long text — truncation, wrapping, ellipsis, or reflow?

**UI hint**: yes
**Owner decision**: Add and execute this phase to close the remaining product and fixture-tool gaps before milestone closeout.

## Progress

**Execution order:** 259 → 260 → 261 → 262 → 263 → 264 → 265 → 266 → 267 (strictly sequential).

| Phase | Plans Complete | Status | Completed |
|-------|----------------|--------|-----------|
| 259. Compatibility Policy, Pinned Source and Copy Contract | 18/18 | Complete    | 2026-11-15 |
| 260. Deterministic Output, Before Catalog and PNG Park | 11/11 | Complete    | 2026-11-15 |
| 261. Tokens, Type, Logo, Favicon and Contrast | 12/12 | Complete    | 2026-11-16 |
| 262. Words and Layout | 17/17 | Complete    | 2026-11-21 |
| 263. Public Surfaces and Release Narrative | 11/11 | In Progress | — |
| 264. Admin Accessibility and Fixture Tool Safety | 6/6 | Complete    | 2026-11-20 |
| 265. Equalize Locked-Account Sign-In Verification Work | 1/1 | Complete | 2026-11-20 |
| 266. Queued Recovery Requests and Delivery | 4/4 | Complete | 2026-11-20 |
| 267. CI Integrity and Iteration Efficiency | 4/4 | Complete    | 2026-11-20 |

## Previous Milestone

**v1.50 record:** [Closeout roadmap](milestones/v1.50-ROADMAP.md) · [requirements and outcomes](milestones/v1.50-REQUIREMENTS.md) · [audit](milestones/v1.50-MILESTONE-AUDIT.md) · [phase archive](milestones/v1.50-phases/)

v1.50 closed as a partial internal milestone with deferred requirements (CISPEED-01/02, CIREL-01, CIDX-02). Those stay out of scope for v1.51; any retry needs fresh scope and authorization. Main CI run `42756400672` is green on `970055abcf1ee4e8b5d8ebcf79de0eeecf4f223d`; the working tree remains dirty and is outside that tested source.

### Phase 265: Equalize Locked-Account Sign-In Verification Work
**Goal**: Keep locked-account sign-in failures generic and perform the same configured dummy-password verification used for unknown email addresses before returning.
**Depends on**: Phase 264
**Success Criteria** (what must be TRUE):
  1. Locked and unknown email sign-in both return `{:error, :invalid_credentials}` and deterministically exercise the same dummy-password verifier; the test asserts verifier calls, not elapsed time.
  2. A locked account's stored password hash and lockout duration never select a distinct public result or error message; lockout remains recorded through the existing audit path.
  3. Existing configured magic-link and reset limiter probes continue to prove denial happens before account lookup and returns the same result for known and unknown addresses.
  4. Documentation and the pending security TODO describe only proven response and password-work behavior, explicitly leaving exact timing and account-specific reset/magic-link persistence or delivery as unproven.
  5. Cheap format, diff, and source-contract checks pass before focused auth and enumeration tests; required CI passes on the exact PR head, with no merge, release, tag, or publication.
**Plans**: 1/1 plan complete

**Wave 1**
- [x] 265-01-PLAN.md — Equalize and prove configured dummy verification, reconcile residual debt, and record exact-head delivery

**Verification:** `265-VERIFICATION.md` passed; local and required PR CI passed at `4eef99424e8fe1ca37f281a346633f98da7c8b20`. Allowed reset and magic-link request timing remains in its pending TODO.

### Phase 266: Queued Recovery Requests and Delivery

**Goal:** Make generated password-reset and magic-link requests return before account-specific work by durably dispatching the same encrypted request shape for known and unknown addresses. The worker performs lookup, token and audit work, and delivery after enqueue; missing dispatch fails closed without a synchronous fallback. Preserve existing low-level synchronous library APIs.
**Requirements**: Audit-closure phase; no new v1.51 requirement IDs.
**Depends on:** Phase 265
**Success Criteria** (what must be TRUE):
  1. Generated reset and magic-link endpoints rate-limit first and durably enqueue before any account lookup, token creation, account-specific audit, or delivery; deterministic tests prove both known and unknown addresses take the same public enqueue path and receive the same acknowledgment.
  2. The new public recovery-request job contains no plaintext email or recovery token. The worker resolves the encrypted address and operation, processes known accounts through existing policy/token/audit rules, and delivers valid reset and magic-link messages; unknown addresses create no account-specific records or email. Any downstream email job is created only after account lookup and follows the existing delivery contract.
  3. Missing or failed durable dispatch fails closed with the same generic service error for known and unknown addresses. No public generated endpoint falls back to synchronous account-specific work. Oban and a host-supplied durable dispatcher are supported without adding a required dependency.
  4. Existing low-level `Sigra.Auth.request_password_reset/3` and `request_magic_link/3` synchronous return contracts remain compatible and documented as unsuitable for exposing existence-dependent results or request timing.
  5. Generated magic-link requests actually deliver the returned link. The password-reset guide and config examples describe the supported limiter wiring accurately; registry/docs claims stay within deterministic behavior and do not claim constant-time responses.
  6. Cheap source, formatting, and generated-copy checks run before focused auth/generated-host tests and the full required gate; required CI passes on the exact delivery head. No merge, release, tag, or publication occurs.
**Plans:** 4/4 plans complete

**Wave 1**
- [x] 266-01-PLAN.md — Issue, checkpoint and deliver a queued reset request

**Wave 2** *(blocked on Wave 1 completion)*
- [x] 266-02-PLAN.md — Route generated recovery requests and deliver policy-aware magic links

**Wave 3** *(blocked on Wave 2 completion)*
- [x] 266-03-PLAN.md — Verify reference and generated recovery paths and refresh golden output

**Wave 4** *(blocked on Wave 3 completion)*
- [x] 266-04-PLAN.md — Document setup, verify delivery and reconcile recovery evidence

**Owner decision:** Durable dispatch is required for generated public recovery requests; preserve synchronous low-level APIs and do not synchronously fall back when dispatch is unavailable (approved 2026-11-20).

**Verification:** `266-VERIFICATION.md` passed (10/10 truths); `266-INTEGRATION-CHECK.md` found no blockers. The Example runtime warning is an intentional configuration boundary: it fails closed until a durable dispatcher is configured.

### Phase 267: CI Integrity and Iteration Efficiency

**Goal:** Make CI's upgrade coverage truthful, prevent new private identity and home-path data or oversized one-use evidence from entering tracked files, and reduce admin-eval setup cost while preserving every assertion and its existing non-gating status.
**Requirements**: Audit-closure phase; no new v1.51 requirement IDs.
**Depends on:** Phase 266
**Success Criteria** (what must be TRUE):
  1. Upgrade-test discovery uses a real Mix archive check; local absence is an explicit skip, but `SIGRA_CI_REQUIRED=1` makes an absent `phx_new` archive fail before exclusions can hide the lane. Positive and negative controls prove both paths, and all upgrade assertions remain intact.
  2. A deterministic tracked-tree privacy guard rejects newly introduced personal-name/home-path findings and oversized one-use evidence ledgers, with a reviewed shrink-only exception baseline and planted-failure tests. Existing public-diff privacy checks remain intact.
  3. Admin-eval registers once per project and reuses authenticated storage state when safe; the full render/probe matrix, zero-retry policy, and existing non-gating job status remain unchanged. Registration and authenticated setup are proven before the full render harness.
  4. Cheap source, format, script-syntax, baseline monotonicity, and Playwright discovery checks run before focused tests or long suites; measured setup/runtime evidence is recorded without claiming unmeasured CI savings.
  5. The exact required local and hosted CI gates pass on the delivery head. No workflow cache/concurrency/retry relaxation, repository setting change, merge, tag, or release is made without evidence and separate authorization.
**Plans:** 4/4 plans complete

Plans:
- [x] 267-01-PLAN.md — Make upgrade-test archive discovery explicit locally and fail-closed in required CI
- [x] 267-02-PLAN.md — Bootstrap tracked-tree privacy exceptions from merge-base findings and enforce a shrink-only evidence-size ratchet
- [x] 267-03-PLAN.md — Authenticate admin-eval once per project while preserving the full matrix
- [x] 267-04-PLAN.md — Wire fast checks, validate in cost order, prove exact-head CI, and reconcile the audit

### Phase 268: Close stale brand references and copy scanner gaps

**Goal:** Close the verified copy-scanner blind spots and admin-source coverage mismatch with planted controls and reviewable baseline/inventory proof, while preserving existing copy and claim boundaries and correcting only the stale brand-pointer completion record after current-source verification.
**Requirements**: [BCOPY-02, BCOPY-03, BCOPY-04]
**Depends on:** Phase 267
**Plans:** 2/2 plans complete

Plans:
**Wave 1**
- [x] 268-01-PLAN.md — Detect entity-separated phrases and direct one-word user messages without broadening generic literals

**Wave 2** *(blocked on Wave 1 completion)*
- [x] 268-02-PLAN.md — Constrain visible values, scan every admin Elixir source, preserve reviewed fixtures, and correct the stale completion record
