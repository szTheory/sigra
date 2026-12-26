# Requirements: Sigra

**Defined:** 2026-12-21
**Milestone:** v1.54 Operator Catalog and Authority
**Core Value:** Authentication that works out of the box with great DX on the happy path and rough edges.

Scope input: [Storybook review batch 3 and its grill outcomes](notes/2026-12-21-storybook-review-batch-3-feedback.md) · [SEED-009 active-filter visibility](seeds/SEED-009-admin-audit-active-filter-visibility.md).

## v1 Requirements

### Proof and Reconciliation

Closes what v1.53 could not prove.

- [x] **PROOF-06**: The mixed source tree is reconciled into a scoped remote ref, so this milestone's work has one reviewable provenance instead of roughly 667 unpushed commits.
- [x] **PROOF-07**: Generated-host authentication browser specs run in the owned pull-request/push CI lane and pass there, closing v1.53's unproved PROOF-05.
- [x] **PROOF-08**: The duplicate archived phase directories (`259-…`, `260-….1`, `261-…`) are removed so the close-out audit reports zero phantom open items.

### Domain Language Authority

- [x] **LANG-01**: `guides/reference/admin-glossary.md` is the single source of truth for operator-facing domain language, and its term set covers every noun the admin surfaces display.
- [x] **LANG-02**: Every glossary term's code anchor resolves against the current tree; the stale anchors recorded during the grill are corrected.
- [x] **LANG-03**: "suspicious sign-in" (Sigra's own detection event) and "sign-in report" (a user's assertion that a sign-in was not theirs) are defined as distinct terms.
- [x] **LANG-04**: Shipped admin surfaces use glossary terms verbatim, with no synonyms or invented phrasing left behind.

### Jobs and Flows Authority

- [x] **FLOW-01**: `guides/reference/admin-persona-jtbd-rubric.md` is the source of truth for operator jobs and flows, and it absorbs the flows that currently exist only in the catalog.
- [x] **FLOW-02**: The three-way flow duplication — the rubric, the Storybook catalog stories, and the support-investigation planning note — is collapsed to one authority.
- [x] **FLOW-03**: The catalog derives its flows from the rubric rather than restating them, so a flow correction lands in exactly one place.

### Admin Shell Correctness

- [ ] **SHELL-01**: The Light/Dark/System switch works in a freshly generated host, because `admin_hooks.js` ships in the Admin install feature and the golden tree and `ThemeSwitch` therefore registers.
- [ ] **SHELL-02**: The admin shell offers a UTC/Local timestamp preference that persists across sessions and defaults to UTC.
- [ ] **SHELL-03**: Every admin timestamp renders through one shared formatter that follows the preference, and none prints a zone inline.
- [ ] **SHELL-04**: Hovering a timestamp reveals the complementary zone, so an operator can read the other rendering without changing the setting.
- [ ] **SHELL-05**: Copying a timestamp copies ISO-8601 UTC at full precision with an explicit `Z` designator, regardless of the display preference.
- [ ] **SHELL-06**: Copy-to-clipboard behaves identically on every copyable admin element, including the toast confirmation.
- [ ] **SHELL-07**: The Storybook catalog defaults previews to UTC, and the in-app theme control stays present in Sigra's own screens independently of Storybook's picker.

### Catalog and Table Corrections

- [ ] **CAT-01**: The Users table drops the Action column; the user's name becomes the link with a trailing chevron affordance, and the mobile card uses the same name link rather than a whole-card link.
- [ ] **CAT-02**: The audit table drops the Outcome column, with failure carried by the Event pill's existing risk tone.
- [ ] **CAT-03**: Counts render only when greater than one, on both the user detail Organizations heading and the Users index organization summary.
- [ ] **CAT-04**: The Sessions surface is not nested inside another card; the table panel is the surface and the surrounding card is removed.
- [ ] **CAT-05**: "end" is replaced by "revoke" everywhere a session or device is terminated.
- [ ] **CAT-06**: The per-user audit header offers a "Manage sessions" action, giving the audit-to-sessions step a real in-product path.
- [ ] **CAT-07**: The suspected-compromise flow copy names the actual mechanism — Sigra detected the new-IP sign-in and emailed the user, and the user forwarded that email — instead of implying the user inferred it.

### Audit Filter Visibility

Carried from SEED-009, which was planted for this exact surface.

- [ ] **FILT-01**: Quick filters (Failures, Impersonation) and Export CSV stay visible by default, while Action prefix moves under More filters.
- [ ] **FILT-02**: Applied filters are visible as removable pills even when the filter panel is collapsed, so an operator can tell at a glance what is filtering the results.
- [ ] **FILT-03**: The filter form stops echoing empty query parameters into the URL.

## v2 Requirements

Deferred to a later milestone. Tracked, not in this roadmap.

### Suspicious Sign-In Reporting

The UI is the source of truth for this feature and ships with stubbed behaviour; the backend catches up.

- **REPORT-01**: A user can assert that a sign-in was not theirs, from the notification email.
- **REPORT-02**: A sign-in report is stored as its own record with a lifecycle distinct from a suspicious sign-in.
- **REPORT-03**: Operators see pending sign-in reports in a queue rather than one alert at a time.
- **REPORT-04**: Operators receive a batched digest of sign-in reports instead of per-event mail.
- **REPORT-05**: A user can mark a network or address as trusted so a VPN does not re-alert on every sign-in.

### Enforcement Backstop

- **LANG-05**: A drift check fails the build when a shipped admin surface uses a term the glossary does not define.

### Catalog Expansion

- **CATL-08**: First-run admin bootstrap guidance for a freshly installed host (SEED-008).
- **CATL-09**: Generated auth pages adopt the Sigra brand instead of shipping unstyled (SEED-010).

## Out of Scope

| Feature | Reason |
|---------|--------|
| Broad auth restyling | This milestone corrects the operator catalog and admin shell; auth surfaces were proven in v1.53 and are not reopened. |
| Localization and multi-language auth copy | No adopter has asked, and it would multiply every copy correction in this milestone. |
| CI architecture changes | Phase 276 restores proof in the existing lane; restructuring CI is a separate effort. |
| CSV timestamp conversion | Exports stay ISO-8601 UTC. Converting them would make an audit artifact depend on a viewer's preference. |
| Suspicious sign-in reporting backend | Needs a new record type, email actions, and an operator queue; tracked as REPORT-01..05 above. |
| Retiring the legacy UI-process jobs | The replacement coverage this milestone adds must prove itself before the old machinery is removed. |

## Traceability

| Requirement | Phase | Status |
|-------------|-------|--------|
| PROOF-06 | Phase 276 | Complete |
| PROOF-07 | Phase 276 | Complete |
| PROOF-08 | Phase 276 | Complete |
| LANG-01 | Phase 277 | Complete |
| LANG-02 | Phase 277 | Complete |
| LANG-03 | Phase 277 | Complete |
| LANG-04 | Phase 277 | Complete |
| FLOW-01 | Phase 277 | Complete |
| FLOW-02 | Phase 277 | Complete |
| FLOW-03 | Phase 277 | Complete |
| SHELL-01 | Phase 278 | Pending |
| SHELL-02 | Phase 278 | Pending |
| SHELL-03 | Phase 278 | Pending |
| SHELL-04 | Phase 278 | Pending |
| SHELL-05 | Phase 278 | Pending |
| SHELL-06 | Phase 278 | Pending |
| SHELL-07 | Phase 278 | Pending |
| CAT-01 | Phase 279 | Pending |
| CAT-02 | Phase 279 | Pending |
| CAT-03 | Phase 279 | Pending |
| CAT-04 | Phase 279 | Pending |
| CAT-05 | Phase 279 | Pending |
| CAT-06 | Phase 279 | Pending |
| CAT-07 | Phase 279 | Pending |
| FILT-01 | Phase 279 | Pending |
| FILT-02 | Phase 279 | Pending |
| FILT-03 | Phase 279 | Pending |

**Coverage:**
- v1 requirements: 27 total
- Mapped to phases: 27
- Unmapped: 0 ✓

---
*Requirements defined: 2026-12-21*
*Last updated: 2026-12-21 — traceability verified against the v1.54 roadmap (Phases 276–279); 27/27 mapped, 0 unmapped*
