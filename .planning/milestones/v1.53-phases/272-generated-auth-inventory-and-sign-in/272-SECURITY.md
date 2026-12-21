---
phase: 272
slug: generated-auth-inventory-and-sign-in
status: verified
threats_open: 0
asvs_level: 1
created: "2026-11-23"
---

# Phase 272 — Security

> Per-phase security contract: threat register, accepted risks, and audit trail.

## Trust Boundaries

| Boundary | Description | Data Crossing |
|----------|-------------|---------------|
| Anonymous browser → generated options route | Same-origin, CSRF-protected passkey options request reaches the freshly installed host. | Empty request object; challenge response with an empty account-specific credential list. |
| Acceptance runner → generated host and database | CI creates a Phoenix app, runs the installer, starts a loopback server, and uses a disposable fixture database. | Synthetic account data and temporary build/test artifacts. |
| Browser credential boundary → generated sign-in | Controlled WebAuthn cancellation and unavailability exercise generated recovery behavior. | Credential result/error state; no real credential ceremony or secret is retained. |
| Visitor form → generated auth policy | Password and alternate sign-in submits pass through the generated controller, CSRF and session gates. | Synthetic identifiers and session outcome. |
| Installer and test run → retained evidence | Inventory receipts connect source topology and browser outcomes to tested configurations. | Sanitized case names, result statuses and configuration metadata; no challenge bytes, cookies, CSRF values, passwords or email tokens. |

## Threat Register

| Threat ID | Category | Component | Severity | Disposition | Mitigation | Status |
|-----------|----------|-----------|----------|-------------|------------|--------|
| T-272-01 | Information disclosure | Anonymous passkey options request | high | mitigate | Fresh-host proof records one empty same-origin request, HTTP 200, and an empty account-specific credential list; the request contains no account identifier. Receipt `GH-PASSKEY-OPTIONS-27201`. | closed |
| T-272-02 | Tampering | Fixture database and process scope | high | mitigate | Browser mode uses a unique temporary root and database, loopback binding, and cleanup limited to its owned run root. Non-browser mode uses a unique child under the caller's root and does not delete existing paths. The post-fix generated-host run passed 6/6. | closed |
| T-272-03 | Elevation of privilege | Failure recovery and fixtures | high | mitigate | Canceled or unavailable passkeys do not create a session; recovery uses the confirmed password account. The seed is limited to the disposable host database. Receipts `GH-PASSKEY-ON-FINAL-27203` and `EXAMPLE-PASSKEY-CASES-27203`. | closed |
| T-272-04 | Denial of service | Alternate sign-in controls | medium | mitigate | Browser checks cover keyboard disclosure, associated fields, password-backed recovery after failure, and scoped axe checks after interaction. | closed |
| T-272-05 | Repudiation | Coverage inventory | high | mitigate | Typed evidence IDs are checked against the inventory; the validator rejects missing or stale generated-host proof and the broad admin lane remains explicitly failed/deferred. The inventory validator passed 6/6. | closed |
| T-272-06 | Information disclosure | Test evidence | medium | mitigate | Evidence retains sanitized case-level outcomes and source links, excluding challenge bytes, cookie/CSRF values, passwords and email tokens. | closed |
| T-272-SC | Tampering | Package supply chain | high | mitigate | No dependency, lockfile, or workflow pin was added; the implementation reuses the repository's existing test and installer dependencies. | closed |

## Accepted Risks Log

No accepted risks.

| Risk ID | Threat Ref | Rationale | Accepted By | Date |
|---------|------------|-----------|-------------|------|

## Security Audit Trail

| Audit Date | Threats Total | Closed | Open | Run By |
|------------|---------------|--------|------|--------|
| 2026-11-23 | 7 | 7 | 0 | Codex orchestrator (ASVS L1 evidence review) |

## Sign-Off

- [x] All threats have a disposition (mitigate / accept / transfer)
- [x] Accepted risks documented in Accepted Risks Log
- [x] `threats_open: 0` confirmed
- [x] `status: verified` set in frontmatter

**Approval:** verified 2026-11-23
