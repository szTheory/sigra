# Requirements: Sigra — v1.53 Generated Auth Proof

**Defined:** 2026-11-22  
**Core Value:** Authentication that works out of the box with a clear path for Phoenix adopters.  
**Milestone goal:** Reconcile the current generated authentication output with browser evidence, then close the highest-risk unproven flows in a freshly installed host.

**Verification default:** Prefer deterministic generated-host Playwright, focused ExUnit/contract checks, and CI evidence. Keep example-app coverage distinct from generated-output proof. See [VERIFICATION-POLICY.md](VERIFICATION-POLICY.md).

## v1 Requirements

### Coverage Inventory

- [ ] **AUTHUI-01**: Carry forward and refresh the deferred v1.49 generated-auth coverage requirement: every emitted auth screen, route, and supported configuration branch is mapped to its actual generated-host browser or source/contract evidence; example-only and HTTP-only evidence are identified as such, and high-risk gaps are explicit.

### Public Authentication

- [ ] **AUTHUI-05**: In a freshly installed host, browser evidence covers the no-passkeys and passkey-enabled login compositions, including the passkey-primary branch and its alternate sign-in methods, with distinct and correctly associated labels and DOM IDs.
- [ ] **AUTHUI-06**: A visitor can use generated registration, reactivation, and password-reset request screens, and each submitted action gives clear success, rejection, and recovery feedback where applicable.

### Token and Authenticated Flows

- [ ] **AUTHUI-07**: A visitor can complete generated confirmation, password-reset completion, and invitation acceptance using host-issued tokens; invalid, expired, or mismatched tokens produce an accurate message and a usable recovery path.
- [ ] **AUTHUI-08**: An authenticated user can exercise generated account settings, MFA, backup-code, passkey, session, and destructive-account controls with required reauthentication and authorization enforced and the resulting state made clear.

### Browser Evidence Quality

- [ ] **PROOF-04**: Browser checks cover keyboard and accessible form relationships, reject duplicate DOM IDs, and run targeted axe scans after meaningful interaction on each generated auth surface added by this milestone.
- [ ] **PROOF-05**: Generated-host auth browser specs run in the owned pull-request/push CI lane with deterministic token/mailbox setup, role-based selectors or stable hooks, LiveView readiness, and no fixed sleeps.

## Future Requirements

Tracked for later milestones; not part of the v1.53 roadmap.

- **EMAIL-01**: Resolve the Mailglass ownership question and address remaining email-client rendering findings from the generated email review.
- **AUTHCOPY-01**: Decide whether Sigra needs locale-aware or admin-managed generated auth copy beyond host-owned templates and Gettext.
- **AUTHSTYLE-01**: Decide the adopter-facing visual baseline for generated auth pages before broad styling changes.

## Out of Scope

| Feature | Reason |
|---------|--------|
| Broad generated-auth restyling or design-system conversion | This proof milestone does not settle the separate product choice about neutral versus adopter-owned styling. |
| Locale-aware or admin-managed auth copy | Localization and copy administration require a separate product decision. |
| Email-client compatibility redesign | Remaining rendering reports depend on the unresolved email-rendering ownership boundary; they are unrelated to browser proof of the generated auth flows. |
| External identity-provider accounts and live third-party ceremonies | Use deterministic local behavior where the generated host supports it; production-provider access is outside this test scope. |
| Storybook catalog expansion beyond useful auth review cases | Add a case only when it improves review of a covered flow. |
| CI runner, shard, or dependency architecture redesign | Keep the existing generated-host acceptance lane and extend its verified ownership. |

## Traceability

The roadmapper will map each requirement to one phase after the user approves the requirements.

| Requirement | Phase | Status |
|-------------|-------|--------|
| AUTHUI-01 | Pending | Pending |
| AUTHUI-05 | Pending | Pending |
| AUTHUI-06 | Pending | Pending |
| AUTHUI-07 | Pending | Pending |
| AUTHUI-08 | Pending | Pending |
| PROOF-04 | Pending | Pending |
| PROOF-05 | Pending | Pending |

**Coverage:**
- v1 requirements: 7 total
- Mapped to phases: 0
- Unmapped: 7

---
*Requirements defined: 2026-11-22*
*Last updated: 2026-11-22 at the v1.53 scope review*
