# Phase 266: Queued Recovery Requests and Delivery - Research

**Researched:** 2026-11-20  
**Domain:** Elixir/Phoenix authentication recovery, durable dispatch, generated-host email delivery  
**Confidence:** High for current source and test seams; implementation choices for idempotent queue processing need explicit planner treatment.

<user_constraints>
## User Constraints

- Generated reset and magic-link requests must use a durable dispatcher before account lookup. If dispatch is unavailable or fails, return one generic service error and do not fall back to synchronous account-specific work.
- Use Oban or a host-supplied durable dispatcher; Oban is optional and no new required dependency is allowed.
- Preserve the synchronous `Sigra.Auth.request_password_reset/3` and `request_magic_link/3` return contracts for compatibility.
- Keep the public response generic for registered and unknown addresses. Prove deterministic request-path behavior; do not use wall-clock thresholds or claim constant-time responses.
- Run cheap checks before browser/full suites and hosted CI. Do not merge, release, tag, or publish.
</user_constraints>

## Summary

The two library request functions are synchronous. They normalize and rate-limit the address, query the user table, and for registered users write a token plus audit data. Unknown reset requests perform dummy hash work and return `{:ok, :sent}`. The generated reset context then performs another user lookup and builds/delivers the email in the caller process. These paths explain the allowed-request timing gap. `[VERIFIED: lib/sigra/auth.ex:648-700,1140-1200]` `[VERIFIED: priv/templates/sigra.install/core/auth.ex:424-455]`

The generated magic-link controller calls the synchronous context helper and discards its result. `Sigra.Workers.EmailDelivery` already knows how to render and send a `magic_link`, and its unit test covers that worker branch; the missing piece is connecting the request to delivery. `[VERIFIED: priv/templates/sigra.install/core/session_controller.ex:38-45]` `[VERIFIED: lib/sigra/workers/email_delivery.ex:66-91]` `[VERIFIED: test/sigra/workers/email_delivery_test.exs:100-110]`

`Sigra.Delivery` is downstream of account lookup and email construction. Its `:auto` mode uses Oban only when supervised and otherwise sends synchronously, so changing email delivery mode alone cannot close the public request-path gap. The new recovery-request job must be a distinct boundary. `[VERIFIED: lib/sigra/delivery.ex:1-82]`

Oban is optional in `mix.exs` and the generated email worker is guarded with `Code.ensure_loaded?(Oban.Worker)`. A generated host can therefore compile without Oban today. Missing dispatcher behavior must be explicit and fail closed. `[VERIFIED: mix.exs:113]` `[VERIFIED: lib/sigra/workers/email_delivery.ex:1]`

## Existing Behavior and Contracts

| Layer | Current behavior | Phase 266 implication |
|---|---|---|
| `Sigra.Auth.request_magic_link/3` | Rate-limits, looks up address, creates token/audit for a known user, returns token+URL; unknown returns `{:ok, :sent}`. | Keep as a compatibility API; do not call it from the public request process. |
| `Sigra.Auth.request_password_reset/3` | Rate-limits, looks up address, creates token/audit for allowed known user; unknown does dummy hash and returns `{:ok, :sent}`. | Run after durable dispatch, in worker context. |
| Generated reset context | Calls the sync API, looks up the user again, constructs reset email, then invokes `Sigra.Delivery`. | Move this work after the worker boundary and avoid checking the limiter twice. |
| Generated magic-link controller | Calls sync request helper; generic flash; returned token/URL are discarded. | Enqueue first, then create and deliver the link in worker processing. |
| `Sigra.Delivery` | `:auto` selects async if Oban runs; otherwise sync. Async email args contain user ID and delivery metadata, not the full body. | Keep as the downstream mail path; do not treat it as the generic request queue. |
| Password-reset guide | Current limiter example uses `rate_limiting: [limiter: ...]` and `reset: [...]`; generated context reads those keys. It already says allowed-request timing is unproven. | Do not repeat the older deferred claim that this config is unsupported. Update only the dispatch requirement and evidence boundary as needed. |

## Recommended Architecture

1. Add a distinct generated-host recovery request ingress for reset and magic-link operations. Normalize the input and apply the configured limiter before dispatch. It must not query the user schema, create a token, write an account-specific audit event, or build email content.
2. Serialize an operation and an authenticated-encrypted normalized address into the durable job. The initial recovery-request job must contain neither a plaintext address nor a recovery token. `Plug.Crypto.encrypt/4` and `decrypt/4` provide authenticated encrypted tokens derived from a key base and salt; use a purpose-specific salt and the host secret, and handle invalid/expired payloads as non-retryable failures. `[CITED: https://plug-crypto.hexdocs.pm/2.2.1/Plug.Crypto.html]`
3. Use one worker contract for both address states. After decrypting, the worker may look up the account, apply existing account policy, create the appropriate token and audit event, build the URL, and invoke delivery. Unknown addresses complete without account-specific records or mail.
4. Keep downstream email delivery separate from the initial recovery job. Existing `Sigra.Workers.EmailDelivery` supports both `reset_password` and `magic_link`; the generated context should enqueue the magic-link email after it creates the URL. Do not expand the existing downstream email payload beyond its current contract without a security reason.
5. Configure an Oban adapter when Oban is available and permit a host-provided durable dispatcher when it is not. Missing configuration or insert failure returns a generic service error to either address. There is no synchronous fallback.

### Retry and idempotency risk

Oban workers retry returned errors and unhandled failures; the installed `Sigra.Workers.EmailDelivery` has `max_attempts: 3`. If recovery processing commits a token/audit record and then fails before enqueuing or completing delivery, retrying the same request may create duplicate tokens or messages. Design the token/audit/email enqueue boundary transactionally where the host repo permits it, and make retries idempotent by the durable request/job identity. Test the failure point after token persistence. Oban documents retries, unique-job controls, and transactional job insertion; the project locks Oban 2.24.1. `[CITED: https://oban.hexdocs.pm/2.24/Oban.Worker.html]` `[VERIFIED: lib/sigra/workers/email_delivery.ex:20-28]`

## Test and Integration Seams

- Unit tests for the new dispatch helper: normalization, limiter denial before dispatch, encrypted payload round-trip, tampered/expired payload rejection, missing dispatcher, enqueue failure, and no plaintext email/token in the initial job args.
- Worker tests: known reset account creates the expected token/audit and schedules delivery; known magic-link account creates and schedules the magic-link email; unknown addresses create no account-specific rows or email; retry after a staged failure does not duplicate token/audit/email effects.
- Generated HTTP/LiveView tests: for each operation, registered and unknown addresses create the same kind of request job and receive the same acknowledgment; dispatch failure yields the same generic error and performs no lookup. Preserve rate-limit parity tests.
- Keep existing `Sigra.Auth` synchronous unit tests unchanged and add compatibility assertions only if the new path shares a helper.
- Protect installer template, example app, and golden output parity. Add a generated-host smoke assertion that a magic-link request produces a usable delivered URL/token through the mailer test seam.

## Cheap-First Verification

Before browser or full CI runs, check:

1. `git diff --check` and formatter on every changed Elixir file.
2. Compile/script syntax checks and config-schema validation for the dispatcher setting.
3. Template/example/golden parity and generated-worker wiring.
4. Focused contracts for limiter-before-dispatch, no lookup before enqueue, encrypted args, and response parity.
5. Focused auth/worker tests, then the generated-host smoke/browser cases, then `MIX_ENV=test mix ci`.

Only dispatch hosted CI after the local preflight passes. Evaluate the exact CI run's critical path and runner-minutes afterward; preserve every required lane. `act` is useful only if it can run a workflow job with the required Postgres/Oban services locally; it must not replace hosted evidence.

## Scope Notes

- `guides/flows/password-reset.md` currently has valid limiter wiring; this phase should correct its recovery dispatch description, not rewrite the limiter configuration.
- The existing `Sigra.Workers.EmailDelivery` already supports magic-link email rendering. The code defect is missing request-to-delivery wiring.
- No exact timing equality or constant-time guarantee is part of the proof.
- Keep this phase scoped to public reset/magic-link dispatch and the recovery documentation/registry touched by those behaviors.
