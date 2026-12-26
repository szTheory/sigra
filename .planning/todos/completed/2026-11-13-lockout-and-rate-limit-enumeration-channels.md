---
created: 2026-11-13T00:00:00.000Z
status: completed
title: Recovery request timing remains unproven for known and unknown addresses
area: security
severity: major
source: Phase 259 enumeration parity harness; Phase 265 audit follow-up
files:
  - lib/sigra/auth.ex
  - priv/templates/sigra.install/core/auth.ex
  - priv/templates/sigra.install/core/reset_password_controller.ex
  - priv/templates/sigra.install/core/reset_password_live.ex
  - test/example/lib/example/accounts.ex
  - test/fixtures/brand/public-surfaces.json
  - test/example/test/example_web/enumeration_parity_test.exs
---

# Completed — 2026-11-20

The original lockout and configured-rate-limit result findings were superseded by current code and tests. Phase 266 closes the remaining public recovery admission gap by requiring durable dispatch before account lookup or other account-specific work.

## Proven behavior

- Password sign-in returns `{:error, :invalid_credentials}` for both locked accounts and unknown addresses. Phase 265 adds one configured `no_user_verify/0` call on each path, without checking a locked account's stored hash. A deterministic unit test checks callback selection; it does not compare wall-clock time.
- Phase 265's focused tests, full local gate, and required pull-request CI passed on the same source SHA; exact delivery identity is recorded in `.planning/phases/265-close-authentication-enumeration-timing-gaps/265-DELIVERY.json`.
- When a rate limiter is configured, magic-link and reset requests check the normalized address before account lookup. The example parity harness proves the same denied result for an existing and an unknown address.
- Phase 266 generated endpoints enqueue the same authenticated encrypted request shape for existing and unknown addresses before account lookup. Accepted requests receive the same generic acknowledgment; unavailable dispatch receives the same generic service error. Deterministic example and generated-host probes cover queue admission, no pre-worker token/audit/email effects, known/unknown outcomes, and both delivered links.
- The exact Phase 266 source `eea2832344510d398023a6fb8c1104ae68746143` passed `MIX_ENV=test mix ci` and required PR #384 CI run [44793250362](https://github.com/szTheory/sigra/actions/runs/44793250362). The run's install-smoke and library checks passed; one unrelated Playwright protocol failure passed on the single failed-jobs-only retry.
- The parity registry compares only the listed result/response dimensions. It does not claim timing equality.

## Evidence limit retained

No wall-clock comparison or constant-time guarantee is claimed. Queue scheduling, database load, provider delivery, and worker timing can differ; those effects happen after durable admission and are not exposed through account-dependent public results.

The optional limiter remains disabled unless the host configures one. This closure does not claim an unconfigured host is throttled.

## Completion criteria met

Public generated recovery endpoints now avoid account-specific synchronous work through durable dispatch, fail closed when dispatch is unavailable, and preserve the existing low-level synchronous APIs for compatibility. Deterministic tests cover the request/worker boundary. No sleep-based or wall-clock-threshold test is used as proof of constant-time behavior.

## Superseded original findings

The Phase 259 report recorded a distinct locked-account result, a limiter checked only after user lookup, and reset callers that skipped the context for unknown addresses. These statements are stale. Current evidence is the Phase 265 auth test, the configured rate-limit cases in `test/example/test/example_web/enumeration_parity_test.exs`, and the corresponding result-only parity rows in `test/fixtures/brand/public-surfaces.json`.
