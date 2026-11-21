---
phase: "261"
slug: "tokens-type-logo-favicon-and-contrast"
status: verified
threats_open: 0
asvs_level: 1
created: "2026-11-18"
---

# Phase 261 — Security

> Per-phase security contract: threat register, accepted risks, and audit trail.

## Trust Boundaries

| Boundary | Description | Data Crossing |
|----------|-------------|---------------|
| Pinned brand assets to project copies | Vendored fonts, favicons, and lockups are copied byte-for-byte from the pinned in-repo source. | Public static files; no user data |
| CSS and token sources to validation helpers | Contrast and token checks read repository stylesheets and JSON sources. | CSS declarations and color values |
| Generated host output to browser checks | The example app serves static assets to local Playwright and axe checks. | Test fixtures and public assets; no credentials or user data |

No authentication, database, or new network endpoint was added in this phase.

## Threat Register

| Threat ID | Category | Component | Severity | Disposition | Mitigation | Status |
|-----------|----------|-----------|----------|-------------|------------|--------|
| T-261-01 | Repudiation | Contrast resolver false-green behavior | medium | mitigate | Fail-closed unresolved results, planted bad/unresolvable controls, and non-empty guards; `css_contrast_test` covers the resolver. | closed |
| T-261-02 | Tampering | Vendored WOFF2 and ICO files | medium | mitigate | Copy-only from pinned source; SHA-256 parity and planted mismatch controls. | closed |
| T-261-03 | Information disclosure | Metadata in vendored font and icon binaries | low | mitigate | Byte copies of scanned pinned assets; phase-end privacy checks cover the shipped diff. | closed |
| T-261-04 | Tampering | Token values drifting from the reviewed migration table | medium | mitigate | Migration-table agreement test with planted mismatch and four-location token parity invariants. | closed |
| T-261-05 | Information disclosure | Paths or names leaking through token docs | low | mitigate | Acceptance grep and phase-end privacy scans over changed files. | closed |
| T-261-06 | Tampering | Raw CSS values or undefined classes escaping token rules | low | mitigate | Admin CSS conformance and undefined-class checks. | closed |
| T-261-07 | Information disclosure | SVG metadata, descriptions, or absolute paths in logos | medium | mitigate | Logo contract checks and final diff privacy scan. | closed |
| T-261-08 | Tampering | Removing a referenced asset | low | mitigate | Reference scans before and after deletion, warnings-as-errors compile, and updated demo expectation. | closed |
| T-261-09 | Repudiation | Contrast checks passing without evaluating expected pairs | high | mitigate | Recorded-value parity, 30-pair minimum, planted bad/dropped/unresolvable/translucent cases, and exact exemption list. | closed |
| T-261-10 | Repudiation | Source-reading or font guards passing without loading assets | medium | mitigate | Missing tokens throw; font guard requires loaded FontFace status; browser checks exercise a booted host. | closed |
| T-261-11 | Repudiation | Axe incomplete results counted as a pass | medium | mitigate | Incomplete results are recorded as annotations only; the violations assertion remains unchanged. | closed |
| T-261-12 | Spoofing | Sigra favicon appearing on the host-facing Tasklane demo | low | mitigate | Scope test requires no demo `rel=icon` and preserves root favicon bytes. | closed |
| T-261-13 | Information disclosure | Personal data, paths, or origins in the shipped diff and binary metadata | high | mitigate | Six privacy checks include planted self-match controls; vendored binaries match scanned source bytes and final diff checks run. | closed |
| T-261-14 | Tampering | Golden rebless captures an unintended change | medium | mitigate | Pre/post `--check`, exact expected-path review, single rebless assertion, and prior gates. | closed |
| T-261-15 | Tampering | Push without required local gates or fresh-host review | medium | mitigate | Plan acceptance criteria require root/example checks, smoke, and browser review; final plan records the gates. | closed |
| T-261-16 | Information disclosure | Contact sheet contains a path, name, or tool string | low | mitigate | Contact sheet generated outside the repository and scanned before commit. | closed |
| T-261-SC | Tampering | Package-manager installs in this phase | high | accept | No dependency was added and no package-manager install was introduced; assets were copied from the pinned tree. | closed |

*Severity is ordered critical > high > medium > low. `threats_open` counts open threats at or above the configured `high` threshold.*

## Accepted Risks Log

| Risk ID | Threat Ref | Rationale | Accepted By | Date |
|---------|------------|-----------|-------------|------|
| AR-261-SC | T-261-SC | The plan explicitly avoids package-manager installs and new dependencies; the scoped supply-chain exposure is not introduced by this phase. | Phase 261 plan disposition | 2026-11-18 |

## Security Audit Trail

| Audit Date | Threats Total | Closed | Open | Run By |
|------------|---------------|--------|------|--------|
| 2026-11-18 | 17 | 17 | 0 | Codex, ASVS L1 review against plan registers and summaries |

## Sign-Off

- [x] All threats have a disposition (mitigate / accept / transfer)
- [x] Accepted risks documented in Accepted Risks Log
- [x] `threats_open: 0` confirmed
- [x] `status: verified` set in frontmatter

**Approval:** verified 2026-11-18
