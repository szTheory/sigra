# Phase 273: Registration, Reactivation, and Reset Requests - Context

**Gathered:** 2026-11-22  
**Status:** Ready for planning

<domain>
## Phase Boundary

Prove the public generated-host registration, account-reactivation, and password-reset request journeys in a fresh installed host. Preserve the current behavior and generated auth design; change product behavior only when a covered journey reproduces a defect. Registration and reset request are covered in the supported Core LiveView and controller-only modes when emitted. Reactivation is a LiveView route and is absent from the controller-only install, so record that option boundary instead of adding a route. Password-reset and confirmation token completion belong to Phase 274; signed-in security settings belong to Phase 275.

</domain>

<decisions>
## Implementation Decisions

### Registration Journey
- Start from the generated sign-in page and try the visible registration action before entering data.
- Cover a rejected/invalid submission that leaves a clear correction path, then submit valid details and verify the confirmation instructions state.
- Preserve the existing host validation, confirmation policy, copy, labels, and generated auth component structure unless a browser flow reproduces a defect.

### Reactivation Journey
- Use a deterministic account fixture inside the deletion grace period and verify the scheduled outcome and available keep-account/sign-out choices.
- Keeping the account must restore active access with clear feedback; a rejected action must explain the next available step.
- Cover this route only in the install option that emits the LiveView reactivation route; do not create controller-mode functionality.

### Password-Reset Request
- Cover malformed input recovery and successful request feedback from the generated sign-in/reset path.
- Keep account-discovery behavior generic for known and unknown addresses; assert equivalent user-visible feedback while using a deterministic local delivery fixture for test evidence.
- Do not consume reset tokens or test password completion here; Phase 274 owns token validity and completion.

### Generated-Host and Accessibility Proof
- Exercise supported passkeys-off and passkey-enabled host configurations; cover the Core LiveView and controller-only modes for routes emitted in each mode.
- Use the existing fresh-host installer/browser patterns, deterministic fixtures, role/label selectors or stable hooks, explicit LiveView readiness, and no fixed sleeps.
- Check visible label associations and unique IDs, run targeted axe after meaningful interactions, and retain the generated host as the source of browser evidence.
- Keep the existing `sigra-auth` classes, `--sigra-auth-*` tokens, brand behavior, Light/Dark/System support, and current copy. Add a Storybook case only if it makes a covered state easier to review.

### the agent's Discretion
- Choose the smallest reliable host matrix, fixture setup, and Playwright helper changes that prove the approved success criteria.
- Use existing local delivery, fixture, and smoke-runner conventions; do not add a dependency or external email/auth provider.
- Fix only defects reproduced while completing these journeys.

</decisions>

<code_context>
## Existing Code Insights

### Reusable Assets
- `priv/templates/sigra.install/core/registration_live.ex` and `registration_html.ex` define the LiveView and controller registration screens.
- `priv/templates/sigra.install/core/reactivation_live.ex` owns the deletion-grace-period reactivation screen.
- `priv/templates/sigra.install/core/reset_password_live.ex` and `reset_password_html.ex` define the LiveView and controller reset request screens.
- `test/example/priv/playwright/tests/generated-confirmation.spec.ts` and `admin-generated.spec.ts` establish generated-host interaction, readiness, and scoped axe patterns.
- Phase 272's generated-auth inventory describes the `--no-live` route boundary and separates generated-host browser evidence from source/contract and example-app evidence.

### Established Patterns
- Generated public auth screens share the project-owned `sigra-auth` templates, visible labels, and host branding; the installer selects LiveView or controller routes through Core options.
- Recovery dispatch is queued through the configured local recovery interface. Tests should inspect deterministic fixture delivery without changing the generic account-discovery response.
- Browser tests use role/label selectors, wait for actual response or LiveView readiness, and avoid fixed sleeps.

### Integration Points
- Fresh generated hosts are created through the existing installer smoke scripts and disposable test database conventions.
- Registration confirmation links and reset emails connect Phase 273 request coverage to Phase 274 token completion; keep those evidence claims separate.
- Reactivation uses the authenticated browser route and the existing account grace-period policy; its signed-in security controls continue in Phase 275.

</code_context>

<specifics>
## Specific Ideas

Use the approved v1.53 proof-first direction: retain current user-facing behavior and fix only reproduced defects. The user selected no milestone research; use the existing source, current requirements, and Phase 272 inventory as the evidence base for this phase.

</specifics>

<deferred>
## Deferred Ideas

- Confirmation, password-reset token completion, and invitation token recovery — Phase 274.
- Signed-in security settings and the owned CI proof lane — Phase 275.
- Broad auth restyling, localization, unrelated email-client rendering, external identity-provider ceremonies, and broad Storybook expansion — outside v1.53 scope.

</deferred>
