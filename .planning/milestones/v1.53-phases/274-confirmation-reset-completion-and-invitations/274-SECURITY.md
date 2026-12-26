---
phase: "274-confirmation-reset-completion-and-invitations"
slug: "confirmation-reset-completion-and-invitations"
status: verified
threats_open: 0
asvs_level: 1
created: "2026-11-26"
---

# Phase 274 — Security

## Trust Boundaries

| Boundary | Description | Data Crossing |
|-----------|-------------|---------------|
| Visitor browser ↔ generated Phoenix app | Public confirmation, reset, and invitation routes receive untrusted links, form values, and LiveView events. | Signed tokens, six-digit confirmation codes, email addresses, passwords, sessions |
| Generated app ↔ database | Auth and invitation operations read and mutate account, credential, session, invitation, and audit rows. | Token digests, credential state, owner IDs, audit records |
| Generated app ↔ mail transport | The app delivers links and confirmation codes through configured mail adapters. | Recipient addresses, signed links, confirmation codes |
| CI runner ↔ browser and generated-app diagnostics | Tests exercise credential-bearing journeys; failure output can reach logs and uploaded artifacts. | Codes, tokens, page state, ExUnit and Playwright diagnostics |

## Threat Register

| Threat ID | Category | Component | Severity | Disposition | Mitigation | Status |
|-----------|----------|-----------|----------|-------------|------------|--------|
| T-274-01 | Tampering | Confirmation redemption | High | mitigate | GET is read-only; explicit POST or LiveView submit redeems; routed state probe. | closed |
| T-274-02 | Spoofing | Confirmation ownership | High | mitigate | Signed-in owner is passed through and checked while locking the exact token row. | closed |
| T-274-03 | Information disclosure | Confirmation links | High | mitigate | Token routes set `no-referrer`; browser checks cover headers and external requests. | closed |
| T-274-04 | Denial of service | Confirmation code | Medium | mitigate | ASCII six-digit validation and configured optional limiter forwarding; optionality follows D-05. | closed |
| T-274-05 | Tampering | Password reset claim | High | mitigate | Lock and revalidate exact signed token inside the password transaction; race test. | closed |
| T-274-06 | Denial of service | Password reset rollback | Medium | mitigate | Rejected password changesets roll back token claim, password, and session changes. | closed |
| T-274-07 | Elevation of privilege | Session revocation | High | mitigate | Successful reset revokes generated Ecto sessions; old-session probe. | closed |
| T-274-08 | Information disclosure | Reset links | High | mitigate | `no-referrer`, neutral recovery, and external-request browser checks. | closed |
| T-274-09 | Spoofing | Invitation identity | High | mitigate | HMAC binds invited email; acceptance derives identity from the claimed row. | closed |
| T-274-10 | Tampering | Invitation claim/revoke | High | mitigate | Exact pending-row locks and revalidation; distinct-connection race tests. | closed |
| T-274-11 | Information disclosure | Invitation rendering | High | mitigate | Anonymous branch avoids recipient lookup; terminal views expose recovery without acceptance controls. | closed |
| T-274-12 | Information disclosure | Generated email delivery | High | mitigate | Runtime endpoint key and disposable local-mail delivery probe. | closed |
| T-274-13 | Information disclosure | Browser evidence | High | mitigate | Raw matrix output stays in disposable runs; durable receipts filter tokens and cookies. | closed |
| T-274-14 | Tampering | Generated composition matrix | High | mitigate | Selected Core compositions are installed and required skips fail; browser plus state probes. | closed |
| T-274-15 | Tampering | Golden fixture scope | Medium | mitigate | Mirror commit paths and scoped router changes were verified. | closed |
| T-274-16 | Tampering | Matrix result gate | High | mitigate | Missing, malformed, duplicate, skipped, or failed results are rejected. | closed |
| T-274-17 | Information disclosure | CI credential diagnostics | High | mitigate | Playwright and ExUnit output is captured privately; hosted output is generic; browser captures are disabled; temp files are cleaned. | closed |
| T-274-18 | Tampering | Final golden candidate | Medium | mitigate | Exact revision/tree passed clean detached-clone rebless and golden tests. | closed |
| T-274-SC | Tampering | Dependency and toolchain changes | High | mitigate | No dependency or lockfile changes; existing runtime and CI tool pins remain in force. | closed |

## Accepted Risks Log

No accepted risks.

The confirmation limiter remains optional and disabled when unset per decision D-05. Hosts that need an attempt bound must configure the limiter; no default dependency or policy was introduced in this phase.

## Security Audit Trail

| Audit Date | Threats Total | Closed | Open | Run By |
|------------|---------------|--------|------|--------|
| 2026-11-26 | 19 | 19 | 0 | gsd-security-auditor |

Final audit candidate: `bf2bfd0169a8741c12a8f2c58c432bdf5b52e29d` (tree `a20084cf2cfb14c48aade850c4af5e65e27f073a`). Evidence is recorded in [274-AUTH-EVIDENCE.json](274-AUTH-EVIDENCE.json). Hosted CI was not run for this candidate.

## Sign-Off

- [x] All threats have a disposition.
- [x] Accepted risks are documented; none were accepted.
- [x] `threats_open: 0` confirmed.
- [x] `status: verified` set in frontmatter.

**Approval:** verified 2026-11-26
