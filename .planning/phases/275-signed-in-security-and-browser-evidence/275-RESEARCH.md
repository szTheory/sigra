# Phase 275 research

The generated Core templates emit settings, MFA settings and sessions in LiveView mode. The controller composition keeps the emitted MFA challenge. Passkeys registration is routed through authentication and sudo when emitted. Core owns the actual settings, MFA and session templates, so fixes should start there and reach the example and golden copies through the existing generation process.

The lifecycle guide requires sudo for first-password setup. The visible settings event calls the generated Auth adapter, while the generated sudo controller only accepts a password. The ordinary magic-link controller has separate branches for direct sign-in and MFA-pending sign-in. Reuse the mail and MFA primitives for the approved explicit reauthentication contract. Check stored session freshness at the action boundary and document the generated contract in the lifecycle guide.

Phase 274's generated-host runner, Playwright project, per-composition JUnit parser, and CI artifact step are the extension points. The parser currently selects scenarios by Core, Organizations and journey. Passkeys applicability and additional file provenance need explicit coverage. Existing browser cases and dedicated login/confirmation ownership remain in force. Use the Phase 272 inventory to reconcile controller MFA, LiveView passkeys on/off and the default-admin/no-Organizations HTTP boundary. The existing example passkey spec provides the Chromium virtual authenticator pattern.

Use role/label navigation, real readiness, mailbox delivery, focused axe checks after interaction, and explicit focus, accessible relationship and ID assertions. Inspect generated source and use scoped discovery before runtime. Phase 274 timings justify retaining compatible installs across journeys and measuring the current runner before changing CI infrastructure.

## Edge coverage

Cover rejected and corrected input, expired verification, session loss, applicable options absent, and persistence across reloads. Make deletion scheduling and subsequent sign-out visible and keep finalization evidence distinct. Never publish raw mailbox credentials, MFA secrets, browser storage or session data. Keep broader admin work, external provider ceremonies and CI infrastructure changes outside this phase.
