---
phase: 269-review-runtime-and-feasibility
plan: "01"
subsystem: ui
tags: [phoenix-storybook, phoenix-live-view, mdex, playwright, postgres]

requires: []
provides:
  - "Default-off loopback Storybook review routes protected by the example's existing authentication and global-admin policy."
  - "A deterministic Users specimen rendered by the production Users renderer, with a link into the mounted product."
  - "Measured local and Linux runner-equivalent dependency, native artifact, and asset provenance."
affects: [phase-270, storybook-review, admin-users-renderer]

actuals:
  tokens: 10071.25
  tasks: 2
  commits: 2
commits: 2
plan_head_before: 17783f740175728918e9ce761260eeab831e3da2
plan_head_after: 48285d9469584f4bba72894704dc2d98658a01a2

tech-stack:
  added: [phoenix_storybook-1.5.0, mdex-0.14.7, mdex_native-0.3.2, rustler_precompiled-0.10.1]
  patterns:
    - "Exact development opt-in and loopback-only listener guard."
    - "Version-checked package route metadata with the host's authenticated mount lifecycle."
    - "Production screen renderer fed by deterministic fixture assigns, with navigation back to mounted product state."

key-files:
  created:
    - test/example/lib/example_web/storybook/users.story.exs
    - test/example/priv/playwright/storybook/playwright.config.ts
    - test/example/priv/playwright/storybook/review.spec.ts
    - test/example/test/storybook_route_contract.exs
  modified:
    - test/example/mix.exs
    - test/example/mix.lock
    - test/example/config/dev.exs
    - test/example/lib/example_web/router.ex
    - test/example/lib/example_web/storybook/review.ex

key-decisions:
  - "Keep Storybook and MDEx in the example's development environment and preserve Phoenix 1.8.5."
  - "Accept only the example-only Phoenix LiveView 1.1.34 patch in the existing ~> 1.1.0 range to fix the connected on_mount advisory."
  - "Expose the package iframe route only through the same authenticated global-admin live session as the root and story routes."

requirements-completed: [STORY-01, STORY-02]
coverage:
  - id: D1
    description: "The opt-in Storybook routes and assets use the example's loopback and global-admin boundary."
    requirement: STORY-02
    verification:
      - kind: integration
        ref: "test/storybook_route_contract.exs via MIX_ENV=dev mix run"
        status: pass
      - kind: integration
        ref: "Enabled /admin/storybook redirects to /users/log_in; disabled route returns 404; explicit non-loopback opt-in is rejected."
        status: pass
    human_judgment: false
  - id: D2
    description: "A real platform-admin browser opens the deterministic Users story and follows its link into the mounted Users LiveView."
    requirement: STORY-01
    verification:
      - kind: automated_ui
        ref: "test/example/priv/playwright/storybook/review.spec.ts#review tracer"
        status: pass
      - kind: unit
        ref: "test/example mix precommit: warnings-as-errors compile, format, and test suite"
        status: pass
    human_judgment: false
  - id: D3
    description: "Visible status pills faithfully reflect confirmation, MFA, and lock state for fixture and mounted users."
    requirement: STORY-01
    verification:
      - kind: automated_ui
        ref: "Attempted assertion recorded under Open Product Finding below; the current production renderer adds false-state pills."
        status: fail
    human_judgment: false

duration: 99m
started: 2026-11-21T15:13:17-05:00
completed: 2026-11-21
status: complete
---

# Phase 269 Plan 01: Review Runtime and Feasibility Summary

**A loopback-only Phoenix Storybook review now renders a deterministic Tasklane Users specimen and returns reviewers to the mounted admin application.**

## Performance

- **Duration:** 99 minutes
- **Started:** 2026-11-21 15:13 EST
- **Completed:** 2026-11-21
- **Tasks:** 2
- **Files modified:** 9

## Accomplishments

- Added an exact `SIGRA_STORYBOOK=1` development opt-in. Explicit opt-in requires `SIGRA_EXAMPLE_BIND=127.0.0.1`; the default remains disabled. Storybook root, stories, iframe, and private assets use the existing session, authentication, and global-admin authorization path.
- Added the production Users renderer as a deterministic four-row fixture and a top-level link to the mounted `/admin/users` route. A focused browser trace logged in as the seeded platform admin, rendered the story and assets, then navigated into the mounted Users LiveView and found a different seeded row.
- Kept Phoenix 1.8.5 and pinned Phoenix Storybook 1.5.0. The lock adds nine packages and updates only Phoenix LiveView from 1.1.28 to 1.1.34 among existing entries.
- Confirmed the native dependency on local Darwin arm64 and the existing Sigra Linux amd64 runner-equivalent image. Both official MDEx native release archives passed the package-shipped SHA-256 checksum.

## Task Commits

1. **Task 1: Prove the pinned package and a guarded native catalog entry** - `0b00c0553` (`feat`)
2. **Task 2: Render the literal Users fixture and follow the mounted route** - `48285d946` (`feat`)

## Files Created/Modified

- `test/example/mix.exs`, `test/example/mix.lock` - example-only package constraints and the accepted exact lock.
- `test/example/config/dev.exs`, `test/example/lib/example_web/router.ex` - default-off loopback opt-in and compile-gated routes.
- `test/example/lib/example_web/storybook/review.ex` - exact package route contract and host authorization adapter.
- `test/example/lib/example_web/storybook/users.story.exs` - production Users renderer with deterministic Tasklane fixture values.
- `test/example/priv/playwright/storybook/playwright.config.ts`, `review.spec.ts` - isolated headless tracer configuration and mounted navigation proof.
- `test/example/test/storybook_route_contract.exs` - direct package route, session, mount order, and authorization assertions.

## Dependency and Runtime Evidence

The accepted lock SHA-256 is `5d10c2e3e87afd197b89631fd22316c54f59346a02f07d21359dd8b7d536042c`. Phoenix Storybook 1.5.0, Phoenix 1.8.5, MDEx 0.14.7, mdex_native 0.3.2, and Phoenix LiveView 1.1.34 resolved. The one-entry LiveView update stays within the example's existing `~> 1.1.0` range and addresses EEF-CVE-2026-126334. The previously planned exact-lock equality was amended in `17783f740` so the connected-auth fix could be accepted without broad churn.

| Probe | Provenance | Cold fetch / compile | Warm fetch / compile | Result |
|---|---|---:|---:|---|
| Local native | Darwin arm64, Elixir 1.19.5, OTP 28.5 | 4.16s / 29.38s | 1.76s / 0.82s | Pass |
| Linux native | Existing `sigra-2551-linux-tools:pz94hsuz`, linux/amd64, Elixir 1.19.5, OTP 28.5 | 7.09s / 49.13s | 2.56s / 1.83s | Pass |
| Disabled Docker build | `scripts/uat/Dockerfile.example`, linux/arm64, Elixir 1.19.5, OTP 28.5 | 42.33s total; 2.7s deps.get, 30.2s deps.compile, 1.8s app compile | — | Pass; no Storybook route tree |

The local MDEx native archive was 1,328,480 bytes with SHA-256 `8d381b48343c3d660b9997256ba4b184335f255094f5daf854b5e177acd30582`. The Linux archive was 1,513,806 bytes with SHA-256 `a47f7d480d0773ba35695c3de1b48932cbe80d151675ae2ef3c833cdac8037b2`. Both matched the checksums shipped by the package. On Darwin, RustlerPrecompiled's cache was redirected to a disposable writable directory; checksum validation remained enabled. The Linux probe unset the runner image's inherited `HEX_OFFLINE=1` only for its scoped package fetch.

Changed and added lock-entry archives total 1,872,896 bytes. The installed Storybook package contains 872,756 uncompressed JavaScript bytes and 559,988 CSS bytes. The real browser received 610,571 JavaScript bytes and 139,298 CSS bytes from the authenticated asset route. These are separate measurements: installed package files versus HTTP response bodies.

The new Storybook/MDEx dependency subtree had no reviewed package advisories. Existing dependencies have distinct local-server risks: Bandit's HTTP/1, HTTP/2, and WebSocket denial-of-service issues and Phoenix's LiveView channel-join exhaustion can affect availability if a same-host client reaches the loopback listener. Plug's multipart and nested-parameter denial-of-service advisories affect other request paths, not the Storybook GET/assets flow. The preexisting Assent Apple OAuth callback advisory is not exercised; this example has no OAuth provider configured and uses seeded local login. The connected LiveView advisory was resolved by the accepted 1.1.34 patch. No hosted CI was run.

## Verification

- `mix compile --warnings-as-errors` passed for enabled and disabled Storybook builds. The disabled route tree contains no Storybook routes; explicit opt-in with a non-loopback bind fails with the required error.
- Enabled `/admin/storybook` returned the existing `302` login redirect on `127.0.0.1:4389`; the disabled route returned `404` on `127.0.0.1:4390`.
- The focused route contract passed. It checks package-generated root and iframe routes, ordered authenticated/global-admin/Storybook mounts, session metadata, redirects for missing and organization-only scope, and route fail-closed behavior.
- The focused Playwright `review tracer` passed through static rendering, package CSS/JavaScript, and mounted `/admin/users` navigation.
- The example-only `mix precommit` passed: warnings-as-errors compile, formatting, and 274 tests with 0 failures. The standalone route contract is run directly by the plan; it is intentionally outside the normal `*_test.exs` discovery pattern.
- `git diff --check` passed. Generated Playwright results and task-owned Docker resources were removed.

## Open Product Finding

State-label semantics are **not proved**. The attempted assertion `await expect(activeFixtureCard).not.toContainText('No MFA')` failed: the fixture marks the row active, confirmed, unlocked, and MFA/passkey protected, while the production renderer emitted `Active`, `Unconfirmed`, `No MFA`, and `Locked` pills. The mounted Morgan row reproduced the mismatch: Morgan is confirmed and unlocked and has no MFA, but the rendered pills included `Active`, `Unconfirmed`, `No MFA`, and `Locked`; only `No MFA` was correct for that seeded row.

The preexisting renderer at `lib/sigra/admin/live/users_index_live.ex:415-428` passes boolean false values into `maybe_append/3`, whose second clause appends every value except `nil`. This plan did not change that root product file. Keep this assertion and observation as a reproducible gap, and have Phase 270 consider the smallest truthful renderer correction before using Alice as the normal journey. The browser proof establishes rendering and mounted navigation, not correct status semantics.

## Decisions Made

- Keep the native Storybook shell free of product CSS. Product styling stays within the story's iframe; the link uses top-level navigation into the host.
- Derive both package root and iframe route metadata from the exact Phoenix Storybook 1.5.0 helper and apply the same host authorization lifecycle. The browser exposed that the package's inline frame also requires a registered `:root_iframe` route.
- Leave the preexisting status renderer unchanged in this wave and preserve the failed assertion rather than claiming the state mapping passed.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 3 - Blocking route issue] Added the package's authenticated iframe route**
- **Found during:** Task 2 browser trace
- **Issue:** The Storybook root loaded, but its native iframe requested `/admin/storybook/iframe/users`, which was not registered and returned 404.
- **Fix:** Added the exact package-generated `:root_iframe` route with the same browser, authentication, global-admin, session, and secure-header path as the root route. No visual-test routes were registered.
- **Files modified:** `test/example/lib/example_web/storybook/review.ex`
- **Verification:** The route contract and full browser trace passed.
- **Committed in:** `48285d946`

**2. [Rule 1 - Bug] Used the supported component update callback**
- **Found during:** Task 1 route-contract compilation
- **Issue:** The first adapter draft referenced an unavailable `Phoenix.LiveView.update/3` function.
- **Fix:** Used `Phoenix.Component.update/3` for the socket assign transformation.
- **Files modified:** `test/example/lib/example_web/storybook/review.ex`
- **Verification:** Enabled warnings-as-errors compilation and route-contract execution passed.
- **Committed in:** `0b00c0553`

**Total deviations:** 2 auto-fixed. Both were required to make the authorized route and verification path work.

## Issues Encountered

- RustlerPrecompiled's default global cache was not writable in the Darwin sandbox. A task-scoped cache directory fixed the write failure while retaining release checksum verification.
- The first isolated precommit mirror omitted the repository `brand/` asset tree, causing one existing asset test to fail. Adding that read-only fixture to the scratch mirror made the final example precommit pass; no tracked project files changed.
- Sandboxed Chromium could not complete its Darwin Mach bootstrap. The exact focused headless Playwright command passed under one scoped escalation; no security settings changed.

## User Setup Required

None. The review mode remains default-off and uses only the seeded example database and synthetic fixture rows.

## Next Phase Readiness

The guarded review route, static Users specimen, and mounted navigation are ready for Phase 270. Carry the open false-status-pill finding into that phase and verify both fixture and mounted rows after any renderer correction. Do not treat this wave as proof of status semantics.

---
*Phase: 269-review-runtime-and-feasibility*
*Plan: 01*
*Completed: 2026-11-21*

## Self-Check: PASSED

- Summary file exists and describes the measured candidate lock and native receipt.
- Task commits `0b00c0553` and `48285d946` are ancestors of the current branch head.
- Only preexisting dirty planning/config files and this new summary remain outside the two task commits.
- The enabled loopback server no longer responds, and the named task containers, volume, and image are absent.
