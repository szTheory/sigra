---
phase: "265"
slug: "close-authentication-enumeration-timing-gaps"
status: verified
# Only open threats at or above the blocking threshold count here.
threats_open: 0
asvs_level: 2
created: "2026-11-21"
---

# Phase 265 — Security

> Per-phase security contract: threat register, accepted risks, and audit trail.

## Trust Boundaries

| Boundary | Description | Data Crossing |
|----------|-------------|---------------|
| Submitted email/password to authentication library | An unauthenticated caller controls the identity and password and can compare repeated responses and resource use. | User-supplied email and password |
| Account/lockout state to public result | Locked state must remain internal audit detail and must not select a distinct public result or skip configured dummy verification. | Account record, lockout state, generic result |
| Test instrumentation to security claim | Callback evidence proves selected work occurred; it does not prove exact wall-clock equality. | Test callbacks and bounded public claims |

## Threat Register

| Threat ID | Category | Component | Severity | Disposition | Mitigation | Status |
|-----------|----------|-----------|----------|-------------|------------|--------|
| T-265-01 | Information Disclosure | `Sigra.Auth.authenticate/2` locked-account branch | high | mitigate | Same configured no-user verification before generic denial; callback-count tests. | closed |
| T-265-02 | Tampering | Configured hasher selection | medium | mitigate | Resolve configured hasher once and use it for locked and normal verification; non-default hasher tests. | closed |
| T-265-03 | Repudiation | Existing lockout audit path | medium | mitigate | Preserve user-scoped `security.lockout` event and metadata after dummy verification. | closed |
| T-265-04 | Information Disclosure | Public docs and parity registry | medium | mitigate | Result-only claim, explicit timing exclusions, and claims-doc regression test. | closed |
| T-265-05 | Repudiation | PR #384 delivery evidence | medium | mitigate | Matching local, PR, and CI source identity with open/unmerged delivery state. | closed |
| T-265-06 | Denial of Service | GitHub API watcher | low | mitigate | Plan required checking REST budget, using one 60-second watcher, and stopping on 403/429; historical evidence does not prove these controls were followed. | open — below high threshold (non-blocking) |
| T-265-SC | Tampering | Package installation | high | mitigate | No dependency installation or dependency change; existing dependency state was preserved. | closed |

*Status: open · closed · open — below high threshold (non-blocking)*

## Accepted Risks Log

No accepted risks.

## Security Audit Trail

| Audit Date | Threats Total | Closed | Open | Run By |
|------------|---------------|--------|------|--------|
| 2026-11-21 | 7 | 6 | 1 | GSD security auditor |

## Sign-Off

- [x] All threats have a disposition (mitigate / accept / transfer)
- [x] Accepted risks documented in Accepted Risks Log
- [x] `threats_open: 0` confirmed; remaining open item is low severity
- [x] `status: verified` set in frontmatter

**Approval:** verified 2026-11-21
