# Roadmap: Sigra

## Milestones

- 🚧 **v1.54 Operator Catalog and Authority** — Phases 276–279 (in progress). [Scope input](notes/2026-12-21-storybook-review-batch-3-feedback.md)
- ⚠️ **v1.53 Generated Auth Proof** — Phases 272–275 (closed 2026-12-21, `override_closeout`; PROOF-05 deferred to v1.54 Phase 276). [Roadmap archive](milestones/v1.53-ROADMAP.md) · [requirements](milestones/v1.53-REQUIREMENTS.md)
- ✅ **v1.52 Operator Storybook** — Phases 269–271 completed locally. [Approved scope](research/2026-11-21-v1.52-operator-storybook-proposal.md) · [Roadmap archive](milestones/v1.52-ROADMAP.md) · [Requirements](milestones/v1.52-REQUIREMENTS.md) · [Audit](milestones/v1.52-MILESTONE-AUDIT.md)
- ⚠️ **v1.51 BRAND-IDENTITY-ADOPTION** — Phases 259–268 (internal closeout 2026-11-21; audit `tech_debt`, 53/53 requirements, three TODOs acknowledged; PR #384 remains open and unmerged). [Roadmap archive](milestones/v1.51-ROADMAP.md) · [requirements](milestones/v1.51-REQUIREMENTS.md) · [audit](milestones/v1.51-MILESTONE-AUDIT.md)
- ⚠️ **v1.50 CI-SPEED-AND-RELIABILITY** — closed 2026-11-10 as a partial internal closeout (`override_closeout`); 4 requirements satisfied, 1 adjusted, 4 deferred; 2/8 phases verified. [Full closeout and roadmap](milestones/v1.50-ROADMAP.md) · [requirements](milestones/v1.50-REQUIREMENTS.md) · [audit](milestones/v1.50-MILESTONE-AUDIT.md)
- ⚠️ **v1.49 RELEASE-1.6.0** — Phases 246–251 (closed 2026-10-12 with one known failed readiness check; 8/9 requirements proved). [Full record](milestones/v1.49-ROADMAP.md)
- ⚠️ **v1.48 CLEAN-BASELINE** — Phases 236–245 (21/27 requirements satisfied, four partial, two unsatisfied). [Full roadmap](milestones/v1.48-ROADMAP.md) · [requirements](milestones/v1.48-REQUIREMENTS.md) · [audit](milestones/v1.48-MILESTONE-AUDIT.md)
- ⚠️ **v1.47 CI-EFFICIENCY** — Phases 230–235 (shipped 2026-09-15; `override_closeout`, 21/24 requirements; TEST-01/02 unsatisfied).
- ✅ **v1.46 ADOPTER-EXPERIENCE** — Phases 224–229 (shipped 2026-07-27; `override_closeout`, 15/15 requirements).
- ⚠️ **v1.45 RELEASE-CURRENCY** — Phases 221–223 (shipped 2026-07-11; `override_closeout`, Phase 223 deferred).
- ✅ **v1.44 ADMIN-UX-RATCHET** — Phases 216–220 (shipped 2026-07-10).
- ✅ **v1.43 STABILIZE** — Phases 213–215 (shipped 2026-07-03).
- ✅ **v1.42 ADMIN-DS-ELEVATION** — Phases 205–212 (shipped 2026-07-02).
- ✅ **v1.41 ADMIN-UX-ELEVATION** — Phases 199–204 (shipped 2026-06-27).
- ✅ **v1.40 CI-PERF** — Phases 193–198 (shipped 2026-06-21).
- ✅ **v1.39 DS-COHERENCE** — Phases 184–192 (shipped 2026-06-19).
- ✅ **v1.38 BRAND-V2** — Phases 178–183 (shipped 2026-06-13).
- ✅ **v1.37 AUTH-BRANDING-WHITELABEL** — Phases 173–177 (shipped 2026-06-07).
- ✅ **v1.36 ADMIN-BRAND-THEME-POLISH** — Phases 168–172 (shipped 2026-06-06).
- ✅ **v1.35 BRAND-SYSTEM-PRESSURE-TEST** — Phases 161–167 (shipped 2026-06-05).
- ✅ **v1.34 ADMIN-UI-COHERENCE** — Phases 154–160 (shipped 2026-06-05).
- ✅ **v1.33 POST-1.0-MAINTENANCE-AND-STRATEGIC-BETS** — Phases 150–153 (shipped 2026-06-02).

## v1.54 — Operator Catalog and Authority

The catalog, the admin shell, and the product vocabulary should agree with one source of truth, and the close-out audit should stop reporting stale duplicates. This milestone carries the owner's live Storybook review: eleven concrete corrections, a domain-language and flows authority that the catalog derives from, the shell features those corrections depend on, and the reconciliation that v1.53 left open. Scope input: [batch 3 review feedback and grill outcomes](notes/2026-12-21-storybook-review-batch-3-feedback.md).

The milestone also absorbs [SEED-009, admin audit active-filter visibility](seeds/SEED-009-admin-audit-active-filter-visibility.md). It was planted during the 2026-07-18 demo click-through for exactly this surface and lands in Phase 279 as FILT-01..03, so the audit filter hierarchy is corrected once rather than in two passes.

## Phases

- [x] **Phase 276: Reconcile and Close the Proof Gap** - Triage the mixed source tree into a scoped remote ref, run PROOF-05, and remove the stale duplicate archived phase directories that make the close-out audit report resolved items as open. (completed 2026-12-21)
- [x] **Phase 277: Authority Consolidation** - Make `admin-glossary.md` the domain-language source of truth and the persona JTBD rubric the source of truth for jobs and flows; collapse the three-way flow duplication and make the catalog derive from them. (completed 2026-12-22)
- [x] **Phase 278: Admin Shell Correctness** - Install the theme hook that makes the Light/Dark/System switch work in generated hosts, add the UTC/local timestamp preference, unify the timestamp formatters behind one function, and make copy-to-clipboard consistent app-wide. (completed 2026-12-28)
- [ ] **Phase 279: Catalog and Table Corrections** - Apply the eleven review items: Outcome column, Users action column, redundant organization counts, the nested Sessions card, audit filter hierarchy, the audit-to-sessions path, the flow copy, and revoke terminology.

## Phase Details

The settled decisions each phase implements are recorded in the [scope input note](notes/2026-12-21-storybook-review-batch-3-feedback.md#grill-outcomes-2026-12-21--resolved-decisions). Deep implementation detail is authored per phase at plan time.

### Phase 276: Reconcile and Close the Proof Gap
**Goal**: This milestone's work has one reviewable provenance, the generated-host auth browser proof runs and passes in the owned pull-request/push lane, and the close-out audit stops reporting resolved items as open.
**Depends on**: Nothing (first phase)
**Requirements**: PROOF-06, PROOF-07, PROOF-08
**Success Criteria** (what must be TRUE):
  1. A reviewer can read this milestone's changes as one scoped ref against a named base; no phase work exists only in an unpushed local branch.
  2. Generated-host auth browser specs appear in the owned pull-request/push CI lane and pass there on a real run.
  3. The close-out audit reports zero open items that resolve to an already-resolved archived phase directory.
  4. The 11 items carried as un-acknowledged at v1.53 close read as acknowledged or resolved, and no duplicate directory remains for archived phases `259-…`, `260-….1`, or `261-…`.
**Plans:** 3/3 plans complete
**Wave 1**
- [x] 276-01-PLAN.md — remove the three duplicate archived trees, rescue the two 261-only findings, reconcile the STATE note, clear the home-path literals
- [x] 276-02-PLAN.md — pin the pull-request trigger, the unconditioned job, and the fail-closed gate in the CI contract test, with negative controls

**Wave 2** *(blocked on Wave 1 completion)*
- [x] 276-03-PLAN.md — publish the scoped ref, open the draft pull request, capture step-level hosted evidence

### Phase 277: Authority Consolidation
**Goal**: `admin-glossary.md` is the single authority for operator-facing domain language and `admin-persona-jtbd-rubric.md` is the single authority for operator jobs and flows, so the catalog derives from them instead of restating them.
**Depends on**: Phase 276
**Requirements**: LANG-01, LANG-02, LANG-03, LANG-04, FLOW-01, FLOW-02, FLOW-03
**Success Criteria** (what must be TRUE):
  1. Every noun a shipped admin surface displays resolves to a glossary entry, and no surface uses a synonym the glossary marks banned.
  2. Every glossary term's code anchor resolves against the current tree, including the anchors the grill recorded as stale.
  3. "suspicious sign-in" and "sign-in report" are separate glossary entries with separate definitions, and no shipped surface uses one to mean the other.
  4. Each operator flow is defined in exactly one file — the rubric — and neither the catalog stories nor the support-investigation planning note restates one.
**Plans:** 5/5 plans complete

**Wave 1**
- [x] 277-01-PLAN.md — rubric absorbs all seven operator flows as ```flow blocks; `Flows` parses them at compile time; stories derive; planning note becomes a pointer; UAT image copies the rubric
- [x] 277-02-PLAN.md — resolve every glossary anchor across the whole document; repair the nine stale references; bind each anchor to its own row's term

**Wave 2** *(blocked on Wave 1)*
- [x] 277-03-PLAN.md — fix the banned-term copy; move the drift guard onto `CopyScan`; rule on the scope pill; re-point the shrink-only baseline

**Wave 3** *(blocked on Wave 2)*
- [x] 277-04-PLAN.md — run the coverage sweep; commit the coverage rule and exclusion list; add the missing entries and the two detection terms; close the phase gate

- [x] 277-05-PLAN.md — reject malformed and nested flow fences at their source line

### Phase 278: Admin Shell Correctness
**Goal**: The admin shell's controls work in a generated host, and time and clipboard behaviour is the same on every admin surface.
**Depends on**: Phase 276
**Requirements**: SHELL-01, SHELL-02, SHELL-03, SHELL-04, SHELL-05, SHELL-06, SHELL-07
**Success Criteria** (what must be TRUE):
  1. In a freshly generated host, the theme switch changes the rendered theme and survives a reload.
  2. An operator can choose UTC or Local timestamps; the choice persists across sessions and defaults to UTC.
  3. Every admin timestamp renders through one formatter, prints no zone inline, and reveals the complementary zone on hover.
  4. A copied timestamp pastes as an ISO-8601 UTC string ending in `Z`.
  5. Copying any copyable admin element gives the same confirmation, and catalog previews default to UTC while the in-app theme control stays present in Sigra's own screens.
**Plans:** 12/13 plans executed

**Wave 1**
- [x] 278-01-PLAN.md — ship `admin_hooks.js` in the Admin feature and bundle it through a new `:app_js_admin_hooks` anchor

**Wave 2** *(blocked on Wave 1)*
- [x] 278-02-PLAN.md — collapse every timestamp renderer onto one server helper with an ISO copy payload and hover source

**Wave 3** *(blocked on Wave 2)*
- [x] 278-03-PLAN.md — add the UTC/Local preference, pre-paint bootstrap, formatter, and bounded failsafe

**Wave 4** *(blocked on Wave 3)*
- [x] 278-04-PLAN.md — unify copy-to-clipboard on one delegated `[data-copy]` handler with an honest toast

**Wave 5** *(blocked on Waves 3-4)*
- [x] 278-05-PLAN.md — pin the catalog to UTC, prove the generated host, and hand the CI-native recapture to the operator

**Wave 6** *(depends on Wave 5)*
- [x] 278-06-PLAN.md — preserve timestamp precision, restore tooltip metadata and make ID and IP copies accessible

**Wave 7** *(depends on Wave 6)*
- [x] 278-07-PLAN.md — resolve the privacy finding and restore deterministic catalog rendering

**Wave 8** *(depends on Wave 7)*
- [x] 278-08-PLAN.md — reconcile installer ownership, vocabulary, frozen surfaces and CSS compatibility

**Wave 9** *(depends on Wave 8)*
- [x] 278-09-PLAN.md — verify historical contracts, passkey opt-outs and golden fixtures

**Wave 10** *(depends on Wave 9)*
- [x] 278-10-PLAN.md — restore generated-host smoke and report the admin outcome before public auth

**Wave 11** *(depends on Wave 10)*
- [x] 278-11-PLAN.md — repair admin journeys, navigation, help and geometry checks

**Wave 12** *(depends on Wave 11)*
- [x] 278-12-PLAN.md — verify demo personas, gallery tokens and mobile board width

**Wave 13** *(depends on Wave 12)*
- [ ] 278-13-PLAN.md — reconcile the complete local and hosted gates and refresh verification

**UI hint**: yes

### Phase 279: Catalog and Table Corrections
**Goal**: The catalog and tables carry the owner's review corrections, and the audit surfaces say what is filtering the results and where to go next.
**Depends on**: Phase 277, Phase 278
**Requirements**: CAT-01, CAT-02, CAT-03, CAT-04, CAT-05, CAT-06, CAT-07, FILT-01, FILT-02, FILT-03
**Success Criteria** (what must be TRUE):
  1. The Users table has no Action column: each row's name is the link with a trailing chevron, the mobile card uses that same name link, and no surface displays a count of one while counts above one still appear.
  2. The audit table has no Outcome column, and a failed event is still distinguishable from a successful one by the Event pill's risk tone.
  3. The Sessions surface renders as a table panel with no card around it, and every control that terminates a session or device reads "revoke".
  4. The per-user audit header offers a "Manage sessions" action that reaches that user's sessions, and the suspected-compromise copy names the mechanism: Sigra detected the new-IP sign-in and emailed the user, who forwarded that email.
  5. On the audit surface, applied filters show as removable pills with the panel collapsed, quick filters and Export CSV are visible by default with Action prefix under More filters, and applying an empty form adds no query parameters to the URL.
**Plans**: TBD
**UI hint**: yes

## Verification and Scope

Fix the source of truth first, then sweep every surface that is now inconsistent. Every vocabulary or flow correction updates `guides/reference/admin-glossary.md` or `guides/reference/admin-persona-jtbd-rubric.md` in the same change, so the authorities compound in accuracy instead of drifting per screen. Browser and Storybook contract coverage carries the review: catalog previews default to UTC and the local-time rendering is proven by automated checks rather than manual flipping.

Out of scope are the suspicious-login reporting feature (its own milestone: it needs a new record type, email actions, and an operator queue in the backend), broad auth restyling, localization, and CI architecture changes.

## Progress

| Phase | Plans Complete | Status | Completed |
|-------|----------------|--------|-----------|
| 276. Reconcile and Close the Proof Gap | 3/3 | Complete    | 2026-12-21 |
| 277. Authority Consolidation | 5/5 | Complete    | 2026-12-22 |
| 278. Admin Shell Correctness | 12/13 | In Progress | - |
| 279. Catalog and Table Corrections | 0/0 | Not started | - |

## v1.53 — Generated Auth Proof (closed)

<details>
<summary>⚠️ v1.53 Generated Auth Proof — closed 2026-12-21 (`override_closeout`); PROOF-05 deferred</summary>

Three of four phases were verified. Phase 275 executed all five plans but halted on source reconciliation and the hosted PROOF-05 lane, so the milestone closed with one known gap: generated-host auth browser specs are not yet proven in the owned pull-request/push CI lane. That gap and the branch reconciliation it depends on are Phase 276 of v1.54.

- [x] Phase 272: Generated Auth Inventory and Sign-In — completed 2026-11-22
- [x] Phase 273: Registration, Reactivation, and Reset Requests — completed 2026-11-23
- [x] Phase 274: Confirmation, Reset Completion, and Invitations — completed 2026-11-26
- [ ] Phase 275: Signed-In Security and Browser Evidence — 5/5 plans executed, halted pending reconciliation / PROOF-05

Full plans, summaries, verification, review, and validation artifacts are in [`milestones/v1.53-phases/`](milestones/v1.53-phases/).

</details>

## Previous Milestone

<details>
<summary>⚠️ v1.51 BRAND-IDENTITY-ADOPTION — closed 2026-11-21 (`override_closeout`)</summary>

All ten phases are complete and verified. The audit remains `tech_debt`; three current TODOs were acknowledged, and nine historical phase-deferred notes remain recorded. The closeout does not merge PR #384, publish a package, or create a tag.

- [x] Phase 259: Compatibility Policy, Pinned Source and Copy Contract — completed 2026-11-15
- [x] Phase 260: Deterministic Output, Before Catalog and PNG Park — completed 2026-11-15
- [x] Phase 261: Tokens, Type, Logo, Favicon and Contrast — completed 2026-11-16
- [x] Phase 262: Words and Layout — completed 2026-11-21
- [x] Phase 263: Public Surfaces and Release Narrative — completed 2026-11-21
- [x] Phase 264: Admin Accessibility and Fixture Tool Safety — completed 2026-11-20
- [x] Phase 265: Equalize Locked-Account Sign-In Verification Work — completed 2026-11-20
- [x] Phase 266: Queued Recovery Requests and Delivery — completed 2026-11-20
- [x] Phase 267: CI Integrity and Iteration Efficiency — completed 2026-11-20
- [x] Phase 268: Close Stale Brand References and Copy Scanner Gaps — completed 2026-11-21

Full plans, summaries, verification, review, and validation artifacts are in [`milestones/v1.51-phases/`](milestones/v1.51-phases/).

</details>

v1.51 hosted delivery and PR #384 reconciliation remain a separate source and review task. The v1.52 local baseline and any hosted evidence have distinct provenance. [Activation record](research/2026-11-21-v1.52-operator-storybook-proposal.md#starting-source-and-handoff)

## Owner review

The Tasklane fixture catalog now opens without sign-in after the v1.52 review follow-up. [Local Storybook](http://127.0.0.1:4389/storybook/user_flows/support_investigation) · [Review record](milestones/v1.52-phases/271-focused-verification-and-owner-review/271-OWNER-REVIEW.json)
