---
phase: 265
name: Equalize Locked-Account Sign-In Verification Work
status: ready_for_planning
created: 2026-11-20
---

# Phase 265 Context

## Why this phase exists

The v1.51 audit's old lockout/rate-limit TODO no longer matches current code. Configured magic-link and password-reset rate limits are keyed by normalized email and checked before account lookup; the example parity harness already compares denied results for existing and unknown addresses. Password sign-in also returns the same generic `:invalid_credentials` result for locked and unknown accounts, and the HTTP response test covers the generic response.

One concrete timing difference remains in password sign-in: a locked account returns before the dummy password work that an unknown address performs. This phase closes that low-risk gap and adds deterministic evidence. Tests must observe the dummy verifier call directly, never use a wall-clock threshold as proof of constant-time behavior.

## Locked decisions and scope

- Add the same dummy-password verification work to the locked-account sign-in path before its generic failure result.
- Preserve the existing generic result, audit event, lockout accounting, session behavior, config surface, and generated-host API.
- Keep the existing pre-lookup rate-limit behavior and parity probes; do not redesign limiter policy.
- Do not claim exact response-time equality. Database lookup, audit persistence, scheduler load, and unrelated host work still vary.
- Reset and magic-link request timing remains unproven because known addresses may persist tokens and trigger account-specific delivery. Do not change public return types or delivery architecture in this focused phase; keep this residual explicit in the TODO/audit.
- No release, tag, publication, PR merge, repository setting change, or owner UAT gate.
- For the source delivery, update the already-authorized PR #384 branch and require CI on the exact resulting head. Do not force-push.

## Evidence already inspected

- `lib/sigra/auth.ex`: locked sign-in returns `{:error, :invalid_credentials}` before password verification; unknown sign-in calls `Crypto.verify_with_upgrade(password, nil)`.
- `test/sigra/auth_test.exs`: existing tests assert the generic result but incorrectly describe the locked path as doing no password work.
- `test/fixtures/brand/public-surfaces.json` and `test/example/test/example_web/enumeration_parity_test.exs`: configured reset and magic-link rate-limit rows are already `parity`; they test denial result, not timing.
- The pending `.planning/todos/pending/2026-11-13-lockout-and-rate-limit-enumeration-channels.md` contains stale claims about the result divergence and limiter lookup order and must be reconciled, not silently marked resolved while recovery timing is unproven.

## Verification approach

1. Run `mix format --check-formatted` and `git diff --check` first.
2. Run focused `test/sigra/auth_test.exs` with a test hasher that reports dummy-work calls synchronously.
3. Run the example enumeration parity test, including configured limiter probes.
4. Run any required full local gate only after the focused checks pass; use one GitHub CI watcher and exact-head evidence for PR #384.
