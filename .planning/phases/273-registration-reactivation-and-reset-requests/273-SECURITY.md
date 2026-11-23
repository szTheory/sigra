---
phase: "273"
slug: "registration-reactivation-and-reset-requests"
status: verified
threats_open: 0
asvs_level: 1
register_authored_at_plan_time: true
block_on: high
created: "2026-11-23"
---

# Phase 273 — Security

> Threat mitigation verification for generated registration, reset request, reactivation, and the disposable browser runner.

## Trust Boundaries

| Boundary | Description | Data Crossing |
|----------|-------------|---------------|
| Anonymous browser to registration/reset endpoint | Public forms accept untrusted addresses and registration credentials; account discovery must remain generic. | Synthetic email and password input; generic response text |
| Test runner to generated host and database | The runner provisions disposable hosts and databases, then cleans only those resources. | Run ID, run-owned database/path identity, synthetic fixture credentials |
| Authenticated browser to lifecycle routes | Only the authenticated current account may view or change its scheduled deletion state. | Current scope and account lifecycle state |
| Evidence to review and CI | Reports describe tested modes without publishing credentials, tokens, or mailbox payloads. | Run IDs, mode, sanitized outcomes and report paths |

## Threat Register

| Threat ID | Category | Component | Severity | Disposition | Mitigation | Status |
|-----------|----------|-----------|----------|-------------|------------|--------|
| T-273-01 | I | Generated registration | medium | mitigate | New and duplicate addresses use the same generic acknowledgement; confirmation delivery is through the disposable local mailbox. | closed |
| T-273-02 | T | Public auth runner | high | mitigate | Strict argument allowlist, `mktemp`-owned root, run-derived database name, database identity check, and cleanup limited to the generated host/database. | closed |
| T-273-03 | I | Reset request feedback | high | mitigate | Browser proof compares the visible known/unknown address outcomes; request handling preserves generic feedback. | closed |
| T-273-04 | I | Recovery proof fixtures | high | mitigate | Disposable local mailbox and encrypted recovery envelopes; fixture credentials, token payloads, and mailbox contents are excluded from the typed evidence. | closed |
| T-273-05 | T | Recovery queue fixture | medium | mitigate | The fixture is restricted to `Mix.env() == :dev`, checks run-owned host/database identity, and invokes the generated recovery processor with its durable checkpoint path. | closed |
| T-273-06 | E | Reactivation guard and mutation | high | mitigate | Generated LiveView routes share the authenticated lifecycle session/account-active guard; the event uses the current scoped user and existing impersonation denial. | closed |
| T-273-07 | T | Lifecycle fixture | high | mitigate | Three synthetic accounts use run-unique addresses and independent states; seed paths and database identity are checked, and the runner tears down only its own resources. | closed |
| T-273-08 | I | Public auth artifacts | medium | mitigate | Four typed receipts contain mode, claim, counts, and sanitized paths; no secrets or token payloads are recorded. | closed |
| T-273-SC | T | Dependency inputs | high | mitigate | The phase reuses checked-in fixture code and existing repository/browser dependencies; no package dependency was added. | closed |

`T-273-SC` is declared in all three plan threat models and is represented once here.

## Accepted Risks Log

No accepted risks.

## Security Audit Trail

| Audit Date | Threats Total | Closed | Open | Run By |
|------------|---------------|--------|------|--------|
| 2026-11-23 | 9 | 9 | 0 | Codex |

## Related Deferred Issue

`Sigra.Auth.execute_deletion/3` still reads `audit_schema` through `get_in(config, [:audit, :audit_schema])` although its argument is `%Sigra.Config{}`. Final deletion was outside Phase 273 and was not exercised; Phase 275 success criterion 3 covers the destructive-account control and resulting deletion state. See `deferred-items.md`.

## Sign-Off

- [x] All threats have a disposition.
- [x] Accepted risks are documented; none were accepted.
- [x] `threats_open: 0` confirmed.
- [x] `status: verified` set in frontmatter.

**Approval:** verified 2026-11-23
