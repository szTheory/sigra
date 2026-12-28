---
phase: "262"
slug: "words-and-layout"
status: verified
threats_open: 0
asvs_level: 1
created: "2026-11-17"
---

# Phase 262 — Security

> Per-phase security contract: threat register, accepted risks, and audit trail.

Security enforcement is enabled. The configured gate blocks open high and critical threats. The threat registers were authored in the plans; all 28 unique entries were reviewed at ASVS level 1. Repeated `T-262-SC` rows are deduplicated below. No `Threat Flags` were recorded in the plan summaries.

## Trust Boundaries

| Boundary | Description | Data Crossing |
|----------|-------------|---------------|
| Operator UI to privileged server actions | Existing authorization and user scope must remain server-owned through copy and layout changes. | User, organization, session and audit identifiers |
| Anonymous browser to pre-auth endpoints | Identity-dependent responses must preserve existing known/unknown parity. | Login, confirmation, reset and passkey inputs |
| Library templates to adopter-owned hosts | Generated auth and CSS must not leak Sigra operator identity or change host-owned routes and behavior. | Templates, CSS classes, logo and email content |
| Authored sources to generated golden output | Generated files must match approved source changes; rebless count is bounded. | Template source, catalogs, fixtures and stdout snapshot |
| CI and PR delivery to main | Passing tests and exact owner approval govern the single merge. | Source diff, CI result and merge authorization |

## Threat Register

| Threat ID | Category | Component | Severity | Disposition | Mitigation and evidence | Status |
|-----------|----------|-----------|----------|-------------|-------------------------|--------|
| T-262-01 | Information Disclosure | Users LiveView status rendering | high | mitigate | Scope/query behavior retained; touched enumeration checks and current CI; Plan 01 summary. | closed |
| T-262-02 | Elevation of Privilege | Users LiveView row actions | medium | mitigate | Existing server authorization and route-level LiveView tests; Plan 01 summary and current CI. | closed |
| T-262-03 | Elevation of Privilege | User session revoke flow | high | mitigate | Existing scope and authorization path exercised by focused LiveView/browser checks; Plan 02 summary and current CI. | closed |
| T-262-04 | Repudiation | Revoke confirmation | medium | mitigate | Named user and immediate consequence retained and asserted before the unchanged server action; Plan 02 summary. | closed |
| T-262-05 | Tampering | CSS stamp reader | medium | mitigate | Old/current/new/missing/malformed stamp cases are covered by the CSS contract; Plan 03 summary and current CI. | closed |
| T-262-06 | Tampering | 4a gate evidence writer | high | mitigate | Gate records passing results only after the checks; gate JSON and final verification are machine-validated; Plan 03 summary. | closed |
| T-262-07 | Information Disclosure | Per-user audit filters and presets | high | mitigate | Server-side scope and preset fixtures exercised in LiveView/browser checks; Plan 04 summary and current CI. | closed |
| T-262-08 | Repudiation | Per-user audit event presentation | medium | mitigate | Actor, effective user and event details retain explicit fallbacks; populated and empty states are tested; Plan 04 summary. | closed |
| T-262-09 | Elevation of Privilege | Overview action links and audit filters | medium | mitigate | Routes and query validation remain unchanged and are covered by library/example LiveView assertions; Plan 05 summary. | closed |
| T-262-10 | Information Disclosure | Global audit result scope | high | mitigate | Server-side result scope and selected scope are covered by LiveView/browser checks; Plan 05 summary and current CI. | closed |
| T-262-11 | Elevation of Privilege | Organization and branding actions | medium | mitigate | Existing server handlers remain in place and admin browser/LiveView checks pass; Plan 06 summary. | closed |
| T-262-12 | Tampering | Admin CSS token and selector contract | medium | mitigate | Existing token/layer contract, CSS parity, conformance and computed-style checks pass; Plan 06 summary and current CI. | closed |
| T-262-13 | Tampering | Raw literal inventory baseline | medium | mitigate | Positive controls and shrink-only baseline checks pass; Plan 07 summary and current CI. | closed |
| T-262-14 | Information Disclosure | Generated auth template copy | medium | mitigate | Copy remains in templates/Gettext and rendered host-auth refute checks pass; Plan 07/09 summaries and current CI. | closed |
| T-262-15 | Information Disclosure | Organization auth templates | high | mitigate | Identity-safe messages and scope are exercised by auth contracts and generated-host browser refute checks; Plan 08/09 summaries. | closed |
| T-262-16 | Spoofing | Host-owned authentication styles | medium | mitigate | Neutral `sigra-auth-*` classes are enforced and rendered host pages are checked for operator-brand leakage; Plan 08/09 summaries. | closed |
| T-262-17 | Information Disclosure | Login and passkey responses | high | mitigate | Generic response parity and touched pre-auth enumeration/browser checks pass; Plan 09 summary and current CI. | closed |
| T-262-18 | Spoofing | Generated host branding and passkey RP name | medium | mitigate | Rendered host identity refute and product-name config assertion pass; Plan 09 summary and current CI. | closed |
| T-262-19 | Information Disclosure | Confirmation/reset wording | high | mitigate | Identity-safe response text and enumeration parity are covered on touched pre-auth surfaces; Plan 10 summary and current CI. | closed |
| T-262-20 | Tampering | Msgid rename table and localization | medium | mitigate | Rename table, inventory, frozen-surface and auth contracts pass; Plan 10 summary and current CI. | closed |
| T-262-21 | Information Disclosure | Session and auth error responses | high | mitigate | Known/unknown response parity and enumeration coverage pass; Plan 11 summary and current CI. | closed |
| T-262-22 | Tampering | Generated auth source and inventory | medium | mitigate | Eligible-string inventory and frozen-surface checks pass; Plan 11 summary and current CI. | closed |
| T-262-23 | Information Disclosure | Auth email and rendered catalog | high | mitigate | Identity-neutral copy, fixed catalog inputs and rendered host-brand absence checks pass; Plan 12 summary and current CI. | closed |
| T-262-24 | Tampering | Generated golden tree and stdout | high | mitigate | Exactly two recorded reblesses, including the one owner-authorized correction; directory review, parity and golden check passed. No further rebless is authorized; Plan 13 evidence. | closed |
| T-262-25 | Tampering | Phase verification evidence | high | mitigate | Final report records the passing requirement matrix and exact verification; required PR CI run 1346 passed on the identical merged tree. | closed |
| T-262-26 | Tampering | Stacked slice branches and PR diffs | high | mitigate | Original split was superseded by explicit owner approval for consolidated PR #383. The consolidated diff passed CI and was merged from the identical tested tree; the deviation is recorded in Plan 14 and the delivery record. | closed |
| T-262-27 | Elevation of Privilege | Merge authorization | high | mitigate | PR #383 was squash-merged only after fresh explicit owner approval for that PR; delivery record contains the merge commit. | closed |
| T-262-SC | Tampering | Package manager | high | mitigate | No dependency or package-manager files changed in Phase 262; current PR CI passed. Repeated plan entries share this result. | closed |

## Accepted Risks Log

No residual security risks were accepted. The approved single-PR delivery is a documented plan deviation; the source diff, passing CI and explicit merge approval remain recorded.

## Security Audit Trail

| Audit Date | Threats Total | Closed | Open | Run By |
|------------|---------------|--------|------|--------|

## Sign-Off

- [x] All threats have a disposition.
- [x] Accepted risks documented (none).
- [x] `threats_open: 0` confirmed.
- [x] `status: verified` set in frontmatter.

**Approval:** verified 2026-11-17

## Security Audit Trail 2026-11-17

| Metric | Count |
|---|---|
| Threats found | 28 |
| Closed | 28 |
| Open | 0 |

## Security Audit 2026-11-21

| Metric | Count |
|---|---|
| Threats found | 28 |
| Closed | 28 |
| Open | 0 |
