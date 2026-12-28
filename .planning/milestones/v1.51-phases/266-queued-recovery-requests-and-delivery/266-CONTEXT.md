# Phase 266: Queued Recovery Requests and Delivery - Context

**Gathered:** 2026-11-20
**Status:** Ready for planning

<domain>
## Phase Boundary

Move generated password-reset and magic-link requests onto a durable dispatch path that accepts a request before looking up an account. Account-specific token creation, audit work, URL construction, and email delivery happen in the worker. Preserve the existing synchronous `Sigra.Auth` APIs for compatibility, but do not expose their account-dependent return values or timing through the generated public endpoints. Repair the generated magic-link delivery path and correct recovery limiter guidance. This phase does not claim constant-time behavior or redesign unrelated email flows.

</domain>

<decisions>
## Implementation Decisions

### Public recovery request behavior
- Both known and unknown addresses take the same durable enqueue path for a given operation before account lookup, token persistence, account-specific audit, or delivery.
- Check the configured recovery limiter before enqueue. A denied request performs no account lookup or enqueue.
- After successful enqueue, generated endpoints return the same generic acknowledgment for known and unknown addresses. If the dispatcher is missing or enqueue fails, fail closed with one generic service error for either address; never fall back to synchronous account-specific work.
- Use an Oban queue or a host-supplied durable dispatcher. Oban remains optional and no new required dependency is introduced; a generated host must configure a durable dispatcher to enable public recovery requests.

### Worker payload and delivery
- The initial public recovery-request job must not contain a plaintext email address or recovery token. Carry the normalized address in authenticated encrypted form and include the request operation so the worker can process reset and magic-link requests. Any downstream email job is created only after account lookup and follows the existing delivery contract.
- The worker handles account lookup, existing account policy, token creation, audit, URL construction, and email delivery after dispatch. Unknown addresses complete without account-specific records or mail.
- Generated magic-link requests must deliver the link that the worker creates. Password-reset delivery must continue to use the existing mailer and reset-token flow.
- Keep the existing `Sigra.Auth.request_password_reset/3` and `request_magic_link/3` synchronous return contracts for compatibility. Document that their result/timing must not be exposed directly from a public endpoint.

### Evidence and adopter guidance
- Prove the request/worker boundary with deterministic tests: no lookup or token write in the request process, the same enqueue path and public response for known/unknown addresses, no plaintext sensitive values in queue args, correct known-account delivery, no unknown-account mail, limiter-before-enqueue, and fail-closed dispatch errors.
- Do not use sleeps or wall-clock thresholds as proof of timing equality, and do not claim constant-time responses.
- Correct the password-reset guide and config examples to describe the supported limiter configuration and the generated host's required durable dispatcher. Keep public claims within the evidence above.
- Run cheap format, source, template/example/golden parity, and focused contracts before the browser/full test gates; run required CI only after the local preflight passes.

### the agent's Discretion
- Exact names and module boundaries for the dispatcher behavior, generated worker, and queue helpers; encryption implementation and key derivation; error status and retry policy; test organization; and plan wave ordering, provided the behavior above is preserved and the existing synchronous library APIs remain compatible.

</decisions>

<code_context>
## Existing Code Insights

### Reusable Assets
- `Sigra.Auth.request_magic_link/3` and `request_password_reset/3` already implement rate checks, token creation, and account-specific policy for the compatibility path.
- `Sigra.Delivery` and the generated mailer support configurable sync/async delivery, with optional Oban detection and queue configuration.
- The example host mirrors generated auth behavior and has an enumeration parity harness plus the `public-surfaces.json` registry.

### Established Patterns
- The installer owns generated auth contexts, controllers, LiveViews, routes, and worker modules; tests protect generated output and the example host.
- Public auth pages use generic copy for known and unknown addresses. Existing parity evidence is result-based and intentionally does not claim exact timing.
- Email delivery uses generated context functions and `Sigra.Delivery`; Oban is optional and current `:auto` delivery can fall back to synchronous delivery.

### Integration Points
- `lib/sigra/auth.ex` contains synchronous reset and magic-link request APIs.
- `priv/templates/sigra.install/core/auth.ex`, `session_controller.ex`, `reset_password_controller.ex`, and `reset_password_live.ex` connect generated endpoints to account lookup and delivery.
- `test/example/lib/example/accounts.ex` and generated-host smoke/parity tests exercise the adopter path; `test/fixtures/brand/public-surfaces.json` bounds the public claims.
- `guides/flows/password-reset.md` and the generated config examples need to match the actual limiter and dispatch configuration.

</code_context>

<specifics>
## Specific Ideas

The user selected durable dispatch: if no durable queue/dispatcher is available, the endpoint must fail closed and must not do account-specific work synchronously. The low-level synchronous library APIs stay compatible.

</specifics>

<deferred>
## Deferred Ideas

Do not add exact timing thresholds or broaden this phase into unrelated email workflows, nightly UI-process replacement, shared-cache decisions, or general CI cleanup. Those remain separately triaged milestone audit items.

</deferred>
