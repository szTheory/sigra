# Phase 266 Cross-Phase Integration Check

**Source checkout:** `/private/tmp/sigra-phase264-reconcile`
**Verified source SHA:** `eea2832344510d398023a6fb8c1104ae68746143`
**Scope:** generated reset and magic-link request delivery, the Example host, installer output, CI install smoke, docs, and compatibility with existing confirmation, SSO, and MFA behavior.

## Verdict

**Generated-host recovery integration: WIRED end to end. No BLOCKER found.** The request boundary, encrypted durable payload, trusted host resolution, transactional worker checkpoint, mail delivery, and redemption paths connect. Exact-head local and hosted CI evidence is recorded in [266-VALIDATION.md](266-VALIDATION.md); hosted `install-smoke` passed on this SHA.

**WARNING — the checked-in Example app does not activate its Oban recovery runtime by default.** `Example.Accounts` submits to `Sigra.Workers.RecoveryRequest` with host ID `"example"`, but the normal Example config/application neither registers that host in `:sigra, :recovery_hosts` nor supervises Oban. The public request therefore fails closed with the documented generic service error in an unconfigured local run. Example worker tests inject the registry and start Oban in test setup, so those tests prove the worker path once configured, not a ready-to-run Example deployment. This does not break the generated installer path: installer output supplies the host registry and queue settings, and the docs require the adopter to add the Oban dependency and supervision (or use a durable host dispatcher). If the Example app is expected to demonstrate live recovery out of the box, it needs a separately scoped runtime configuration change.

## Integration map

| Flow / connection | Status | Evidence |
|---|---|---|
| Generated reset LiveView and controller → `queue_recovery_request(:reset, email)` → `Sigra.Recovery.enqueue/3` | **WIRED** | Both public handlers call the queue helper. It checks the configured operation limiter before dispatcher admission, normalizes/validates input, encrypts the address and operation, and only returns accepted after the dispatcher succeeds. No request handler calls synchronous account lookup/token/mail helpers. (`priv/templates/sigra.install/core/reset_password_live.ex`, `reset_password_controller.ex`, `core/auth.ex`; `lib/sigra/recovery.ex`) |
| Generated magic-link POST → same durable boundary → generic result | **WIRED** | `SessionController.create/2` calls `Auth.queue_recovery_request(:magic_link, email)` and maps success, invalid input, and rate limiting to the existing generic acknowledgement; unavailable dispatch maps to the generic service error. (`priv/templates/sigra.install/core/session_controller.ex:38-49,108-117`) |
| Enqueue → trusted worker host → decrypt → prepare/checkpoint → deliver | **WIRED** | Oban job args carry only host ID and encrypted envelope. `RecoveryRequest.perform/1` resolves the host from the configured registry, obtains its Repo/secret, and calls `Recovery.process_request/4`. The worker's row-locked transaction invokes host preparation and persists an encrypted outcome before the delivery callback runs. Retry reuses the stable checkpoint. (`lib/sigra/workers/recovery_request.ex:19-47,54-139`; `lib/sigra/recovery.ex:122-164`) |
| Worker → existing account policy, token/audit writes, email and current-token check | **WIRED** | Generated `prepare_recovery_request/2` calls `Sigra.Auth.prepare_recovery/4`; unknown addresses yield no delivery. Known addresses select the matching reset/magic email template and URL. Before mail, the host rechecks token hash/context/user/mailbox/expiry (and reset guidance rechecks current SSO policy). (`priv/templates/sigra.install/core/auth.ex:180-228,230-278`; `lib/sigra/auth.ex`) |
| Delivered reset URL → reset form → password change → revocation | **WIRED** | The generated smoke extracts the actual delivered reset URL, opens the form, submits a new password, and proves replay has no form. The underlying reset implementation deletes all user tokens, preserving intentional cross-token revocation. (`scripts/ci/generated-reset-password-probe.exs:162-197`; `lib/sigra/auth.ex`) |
| Delivered magic URL → verification → confirmation/policy → single use → normal login or MFA challenge | **WIRED** | The route calls the host verification helper. `Sigra.Auth.verify_magic_link/3` checks TTL and `sent_to == current email`, applies the optional host authorization callback, deletes the token transactionally, confirms an unconfirmed user, and audits success. The generated controller preserves MFA-pending token/session handoff and ordinary login for other users. Example tests cover real queued delivery/replay, SSO denial, stale mailbox, and MFA handoff. (`lib/sigra/auth.ex:886-984`; `priv/templates/sigra.install/core/auth.ex:304-335`; `core/session_controller.ex:120-141`; `test/example/test/example/accounts/recovery_test.exs:203-232,409-449`; `session_controller_test.exs:250-267`) |
| Generated template → installed config/golden | **WIRED** | Installer config injects `:sigra, :recovery_hosts` and per-host `:sigra_recovery` settings; the golden generated tree contains matching entries and rendered helper/controller wiring. Generator tests assert reset, magic, registry, queue, and both generated controller flavors. (`lib/sigra/install/features/core.ex:611-615`; `test/fixtures/install_golden/tree/config/config.exs:78-82`; `test/sigra/install/generator_wiring_test.exs`) |
| Generated-host CI proof → actual admission, worker preparation, email URL, redemption | **WIRED, with split worker coverage** | `install-smoke.sh` renders and executes the recovery probe after fresh installation and compilation. The probe uses a database-backed durable dispatcher without Oban, verifies same public known/unknown responses, no pre-drain token/audit/mail, encrypted queue payload, known delivery and no unknown delivery, then redeems both URLs. It invokes `Sigra.Recovery.process_request/4` directly; the Oban `perform/1`/host-registry path is separately exercised by Example tests after their setup installs the host mapping and Oban supervisor. (`scripts/ci/install-smoke.sh:310-320`; `scripts/ci/generated-reset-password-probe.exs:122-198,311-319`; `test/example/test/example/accounts/recovery_test.exs:110-128,131-232`) |
| Generated public endpoints → docs and preserved synchronous compatibility APIs | **WIRED** | The reset and login guides explain queue-only public calls, required durable configuration, optional Oban, generic failure, retry/expiry and compatibility limits. The existing synchronous reset and magic-link APIs remain in `Sigra.Auth` and generated account helpers for trusted callers; the public templates do not invoke those paths. (`guides/flows/password-reset.md:17-25,27-89`; `guides/flows/login-and-logout.md:43-45`; `priv/templates/sigra.install/core/auth.ex:132-145`) |

## E2E and failure-path evidence

- **Known and unknown addresses:** generated smoke proves equal public response/redirect for each operation, no token/audit/mail before draining, encrypted envelope without plaintext address, known-only tokens and email, and no unknown-address mail.
- **Dispatch unavailable:** generated controller branches return one generic service error; focused Example tests compare the error for known and unknown addresses and verify no enqueue, token, audit, or mail. There is no synchronous fallback.
- **Limiter:** ingress uses the existing normalized reset and magic-link keys before dispatch; parity tests prove configured limits deny both known and unknown addresses before a job is persisted.
- **Retries/stale state:** transactional checkpoint tests cover rollback and stable retry; a mailbox change suppresses delivery for a checkpointed request. Magic-link SSO and old-mailbox tests prove the token is not consumed when authorization/current-address checks fail.
- **Confirmation/MFA:** magic-link verification retains confirmation behavior and the route continues to create an MFA-pending session for enrolled accounts. Confirmation journey tests remain in the install smoke; the existing Example MFA handoff test and the phase recovery tests cover the applicable links.
- **Required gate:** [266-VALIDATION.md](266-VALIDATION.md) records `mix ci` and exact-head hosted CI success, including the fresh generated-host install-smoke job. No long suite was rerun for this read-only audit.

## Requirements integration map

The v1.51 roadmap explicitly labels Phase 266 an **audit-closure phase with no new REQ IDs**. The applicable phase success criteria are mapped here instead:

| Phase criterion | Integration path | Status | Issue |
|---|---|---|---|
| SC1 — rate-limit and queue before account work | Reset/magic generated handlers → limiter → encrypted durable admission → generic acknowledgement | **WIRED** | — |
| SC2 — safely process and deliver known accounts; suppress unknowns | Queue envelope → trusted worker → checkpointed host preparation → current delivery → mail | **WIRED** | — |
| SC3 — fail closed if dispatcher is unavailable | Queue error → generic service error; no sync fallback | **WIRED** | — |
| SC4 — keep synchronous library contracts | Existing low-level APIs/helpers retained and documented for internal callers | **WIRED** | — |
| SC5 — redeemable magic link and accurate setup guidance | `:magic_link_email` route → token verification/policy/confirmation/MFA → docs/config | **WIRED** | — |
| SC6 — cheap preflight and exact-head required CI | Local validation ladder → PR #384 hosted required checks | **WIRED** | — |

**Requirements with no cross-phase wiring:** none were assigned to this phase. SC4 is intentionally a compatibility-only criterion; its unchanged APIs still connect to the generated synchronous helper surface for trusted/internal use. The Example runtime warning above is an adopter-configuration gap; it does not change the generated-host result or invalidate the exact-head generated smoke.

## Evidence limits

- The generated no-Oban probe deliberately supplies its own durable dispatcher and calls the shared processing function; it does not start `Sigra.Workers.RecoveryRequest` for that generated host. The built-in worker resolution is separately covered in Example tests and its generated host registry is present in installer/golden config.
- No claim is made about constant-time behavior. Verification establishes queue admission before account-specific work and equal deterministic public outcomes, not wall-clock equality.
- Hosted `upgrade_smoke` was skipped for the PR event and remains separate follow-up debt, as recorded in `266-VALIDATION.md`.
