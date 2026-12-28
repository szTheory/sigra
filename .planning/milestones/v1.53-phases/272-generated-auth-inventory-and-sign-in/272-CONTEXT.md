# Phase 272: Generated Auth Inventory and Sign-In - Context

**Gathered:** 2026-11-22
**Status:** Ready for planning

<domain>
## Phase Boundary

Inventory every auth screen, route, and supported configuration branch emitted by the installer, map each surface to the evidence that currently proves it, and make the high-risk gaps visible. Extend fresh generated-host browser proof for both passkeys-off and passkey-enabled login compositions. The passkey-primary path must expose usable alternate methods before credentials are entered, preserve a usable choice after cancellation or unavailable passkey support, and keep visible labels and DOM IDs correct and unique through disclosure interactions. Fix only defects reproduced in these flows.

</domain>

<decisions>
## Implementation Decisions

### Inventory and Evidence
- Treat the install templates, generated router/configuration branches, and installer output as the source of truth for emitted auth surfaces.
- Map each emitted surface and supported configuration to its actual evidence, labeling generated-host browser runs, source/contract checks, example-app runs, and HTTP-only checks separately.
- List high-risk gaps explicitly; do not imply that example-app or HTTP-only evidence proves generated-host browser behavior.

### Passkey-Enabled Sign-In
- Preserve the existing passkeys-off login presentation, keyboard disclosure, theme/reflow, and axe coverage.
- In a freshly installed passkey-enabled host, prove the passkey-primary control and alternate sign-in methods are usable from the untouched screen by pointer and keyboard.
- Prove that cancelled and unavailable passkey attempts leave a working alternate sign-in choice. Use deterministic browser automation and virtual or stubbed authenticator behavior; no physical authenticator ceremony is required.
- Preserve the already-resolved discoverable sign-in contract: the passkey options request does not submit an email identifier. Add a generated-host regression assertion for that behavior; do not redesign the endpoint response without a newly reproduced failure and a separate scope decision.

### Labels, IDs, and Fix Scope
- Check visible form labels against their controls and check ID uniqueness in both login compositions, including after alternate methods are revealed or dismissed.
- Apply fixes only to defects reproduced while completing the approved browser flows. Add a Storybook case only when it makes a reproduced state easier to review.

### the agent's Discretion
- Choose the smallest reliable generated-host fixture and Playwright helper changes that fit existing installer smoke patterns.
- Keep broad auth restyling, localization, unrelated email-client rendering, external identity-provider ceremonies, and broad Storybook expansion out of this phase.

</decisions>

<code_context>
## Existing Code Insights

### Reusable Assets
- `test/example/priv/playwright/tests/passkey-login.spec.ts` already uses a CDP virtual authenticator and checks a passkey-primary login fallback in the example app; it is a behavioral reference, not generated-host evidence.
- `test/example/priv/playwright/tests/admin-generated.spec.ts` and `test/example/priv/playwright/tests/generated-confirmation.spec.ts` establish generated-host readiness, browser interaction, and axe patterns. Keep their current coverage intact.
- `scripts/ci/install-smoke.sh` and `scripts/ci/admin-acceptance-smoke.sh` establish fresh-install, passkeys-off generated-host setup and smoke conventions.

### Established Patterns
- `priv/templates/sigra.install/core/login_html.ex` emits the login forms and the conditional passkey-primary composition; alternate methods are inside a native `<details>` disclosure.
- `priv/templates/sigra.install/passkeys/passkey_browser.js` owns passkey login status and error recovery, including status text for failed attempts.
- The pending copy of the 2026-11-13 passkey-options email-existence TODO conflicts with its completed copy dated 2026-11-20. Current generated and example controllers use discoverable credentials with empty `allowCredentials`, and existing browser proof checks that login options requests omit the account email; reconcile the stale pending record after generated-host proof confirms this remains true.
- Browser tests use Playwright role/label locators, wait for LiveView readiness where needed, and avoid fixed sleeps.

### Integration Points
- The installer selects passkey templates and injections through install options; generated-host proof must exercise the emitted output for both option states.
- The generated login controller and passkey routes supply the runtime state behind the template branch and passkey attempt.
- The v1.49 AUTHUI-01 follow-up is the source of the deferred auth coverage gap; this phase refreshes it against current emitted surfaces and current evidence.

</code_context>

<specifics>
## Specific Ideas

Keep the distinction between generated-host proof and the existing example-app passkey proof visible in the inventory. Preserve the user's approved scope: extend proof first, and change production UI only when an approved flow reproduces a defect.

</specifics>

<deferred>
## Deferred Ideas

Broad auth restyling, localization, unrelated email-client rendering, external IdP ceremonies, and broad Storybook expansion remain out of scope for v1.53.

</deferred>
