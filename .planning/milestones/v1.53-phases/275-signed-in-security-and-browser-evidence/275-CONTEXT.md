# Phase 275: Signed-In Security and Browser Evidence - Context

**Gathered:** 2026-11-26 (assumptions mode with delegated review)  
**Status:** Ready for planning

<domain>

## Phase Boundary

Deliver AUTHUI-08, PROOF-04, and PROOF-05 through fresh generated-host evidence for account settings, MFA and backup codes, passkeys, sessions, destructive account actions, and their recovery and authorization states. Retain the milestone's existing browser journeys in the owned PR/push lane. Repair defects demonstrated by these journeys.

</domain>

<decisions>

## Implementation Decisions

### Account settings and security boundaries

- **D-01:** Start the normal journey from an emitted signed-in entry point and follow visible links to settings, security, and sessions. Use the shared auth components, host branding, Light/Dark/System, and existing accessible status and alert semantics. Add navigation or feedback only where the observed journey needs it. Show pending email changes until confirmed by the generated host's normal delivery path. Distinguish a scheduled deletion and its recovery window from completed permanent deletion.
- **D-02:** Keep ordinary settings accessible with a valid account session. Require the existing current-password proof for password change and enforce recent verification for deletion, initial password setup where supported, and the existing MFA/passkey privileged operations. Recheck actor, account, session validity, and required freshness at the mutation boundary, including after an already-open LiveView has aged. Denial must leave state unchanged. Reauthentication returns to the relevant settings surface within the host and requires the user to deliberately confirm the destructive action again.
- **D-03:** Enforce initial-password eligibility server-side and preserve legitimate passwordless account access. Reconcile the lifecycle guide's requirements with the generated password-only sudo form before implementing. Prefer a genuine, account-bound, fresh proof through an existing supported authentication method. If preserving an existing journey requires a new public authentication contract, surface that decision during planning. An ordinary session, an impersonating scope, or an impossible password prompt is insufficient. The generated sudo controller currently only verifies passwords. Treat other factor paths as unproved until their own generated-host checks pass. Verify that impersonation cannot mutate the covered account-security controls or initiate a covered identity-change delivery.
- **D-04:** Use the existing owner-constrained session revocation path for settings mutations. Show a distinguishable current-session label and identify the target of each revoke control. Use separate browser contexts to prove the target session loses access, the initiating session remains valid when revoking another session, and unrelated account state is unchanged. Handle rejected or already-ended actions with accurate feedback. For account deletion, verify explicit confirmation, actual sign-out and scheduled state through the existing grace-period contract.

### MFA, backup codes, and passkeys

- **D-05:** Prove actual enrollment, a rejected code with a usable retry, and a subsequent normal MFA challenge that accepts a real host-issued backup code. Check the resulting security state and the code's existing one-time-use semantics. Preserve the existing capability and factor requirements for disablement and rotation. Keep backup codes, TOTP secrets, session values, and tokens out of published artifacts.
- **D-06:** Use Chromium's existing virtual authenticator pattern to complete the emitted registration ceremony and remove the credential through the generated UI. Verify persisted visible state and failure/cancellation recovery. Cover LiveView signed-in surfaces using existing passkeys-on and passkeys-off compositions according to applicability. Retain controller-only MFA challenge coverage where emitted and record the absence of LiveView settings/session pages in that mode. Preserve the no-Organizations invitation absence check and verify the Phase 272 inventory's explicitly assigned default-admin/no-Organizations boundary with the smallest fresh-host probe.

### Accessibility and owned evidence

- **D-07:** Use role or label locators, stable hooks where needed, and actual LiveView or response readiness. For each newly covered surface, drive the first obvious interaction by keyboard, verify reachable correction or recovery and focus after the interaction, assert label and error/help references and unique DOM IDs, and run targeted axe in meaningful rendered states. Reuse the milestone's helpers and retained cases. Reconcile Playwright spec ownership and inventory coverage per surface and emitted option, distinguishing browser, HTTP, source, and example evidence.
- **D-08:** Extend the existing PR/push CI owner and fresh-host runner. Reuse each compatible install for public and signed-in journeys where setup and isolation allow, keeping existing login, confirmation, and public auth evidence. Use disposable run-owned state, host-issued credentials, a local test mailbox, and deterministic fixture timestamps. Require the expected case set for each applicable mode, reject missing, duplicate, unexpectedly skipped, or failed cases, and bind sanitized results to the tested source, install composition and runner invocation. Keep hosted and local outcomes distinct.
- **D-09:** Before full browser and CI runs, reconcile case ownership, static syntax and generated-copy parity, validate the result parser and scoped test discovery, and verify one small fresh-host run through setup, readiness, evidence and cleanup. Use the existing stage timings to identify duplicated setup or a timeout risk before changing the matrix, budgets, or infrastructure. Prefer the current Playwright, axe, and installer tooling.

- **D-10:** The owner approved generated email-link reauthentication for passwordless accounts. Reuse local mail delivery and preserve configured MFA. Apply the explicit step-up to the existing authenticated account and session, with a safe return to settings. Keep ordinary magic-link sign-in behavior intact. Cover passwordless first-password setup and privileged settings recovery through the fresh generated host.

</decisions>

<canonical_refs>

## Canonical References

- `.planning/ROADMAP.md` and `.planning/REQUIREMENTS.md` define Phase 275's boundary and acceptance criteria.
- `.planning/PROJECT.md`, `.planning/METHODOLOGY.md`, `.planning/VERIFICATION-POLICY.md`, and `prompts/fan-out-prompt.txt` define proof-first delivery and review conventions.
- `.planning/phases/272-generated-auth-inventory-and-sign-in/272-AUTH-INVENTORY.md` defines emitted options, retained evidence and remaining gaps.
- `.planning/phases/273-registration-reactivation-and-reset-requests/273-CONTEXT.md` and `.planning/phases/274-confirmation-reset-completion-and-invitations/274-CONTEXT.md` document public auth, local delivery, and reactivation choices.
- `.planning/phases/274-confirmation-reset-completion-and-invitations/274-VERIFICATION.md` records the preceding generated-host proof.
- `guides/flows/account-lifecycle.md`, `lib/sigra/install/features/core.ex`, and `priv/templates/sigra.install/passkeys/router_injection.ex` describe policy and emitted route boundaries. Confirm behavior against current source and generated output.
- `.github/workflows/ci.yml`, `scripts/ci/generated-public-auth-smoke.sh`, `scripts/ci/generated-public-auth-results.py`, and `test/example/priv/playwright/tests/generated-public-auth.spec.ts` own the existing CI and evidence seams.

</canonical_refs>

<code_context>

## Existing Code Insights

- `priv/templates/sigra.install/core/settings_live.ex`, `mfa_settings_live.ex`, `session_live.ex`, `sudo_controller.ex`, `user_auth.ex`, and `auth.ex` under the same template directory own the relevant UI and host adapter. Reconcile connected LiveView events with route and mount checks.
- `lib/sigra/plug/require_sudo.ex` and `lib/sigra/auth.ex` provide existing freshness and session ownership primitives. Compare them with the lifecycle guide where the guide and generated behavior differ.
- The generated public auth runner creates isolated installs and sanitizes per-composition results. Its current case manifest, selection and source fingerprint need to account for the signed-in additions.
- `test/example/priv/playwright/tests/passkey-login.spec.ts` provides a virtual-authenticator pattern. Generated host results need to confirm the emitted browser and server path.

</code_context>

<specifics>

## Specific Ideas

- Treat the historical generated-runtime and axe coverage TODOs (W-3 and W-4) as inventory inputs. Close only the portions proven by this milestone's evidence.
- Review the installer-context impersonation TODO only for account-security actions covered by AUTHUI-08. Keep its broader API and export work separate.

</specifics>

<deferred>

## Deferred Ideas

Broad auth restyling, localization, new controller-only settings pages, external provider ceremonies, broad admin expansion, and speculative CI sharding or cache work remain outside this discussion.

</deferred>
