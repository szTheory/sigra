---
phase: 262-words-and-layout
plan: 09
subsystem: auth
tags: [phoenix, eex, passkeys, playwright, axe, identity]
requires:
  - phase: 262-08
    provides: neutral organization auth classes and completed 4c prerequisites
provides:
  - Fresh-install RP name and existing passkey ceremony defaults pinned by EEx-render contract
  - Stable email IDs and associated labels in generated login forms
  - Generated auth identity, axe, and reflow browser evidence across example and fresh generated hosts
affects: [262-10, generated-auth, passkeys, organizations]
actuals:
  tokens: 5856
  tasks: 3
  commits: 3
plan_head_before: 129a74866833502c7d2b557727ed4fa33d40f5c5
plan_head_after: 4a564e9e1ddc4daf11395feabb6b5ff468f4a4fe
commits: 3
tech-stack:
  added: []
  patterns: [explicit generated auth field IDs, host identity refutes, browser axe checks]
key-files:
  created: []
  modified:
    - priv/templates/sigra.install/core/login_html.ex
    - test/sigra/install/generator_passkey_primary_login_test.exs
    - test/sigra/install/auth_ui_contract_test.exs
    - test/example/priv/playwright/tests/passkey-login.spec.ts
    - test/example/priv/playwright/tests/organizations.spec.ts
    - test/example/priv/playwright/tests/admin-generated.spec.ts
    - test/example/priv/playwright/tests/generated-confirmation.spec.ts
    - test/example/priv/static/assets/css/app.css
    - .planning/phases/262-words-and-layout/262-09-PLAN.md
key-decisions:
  - "The passkey config EEx template already uses the installer's resolved app_name; pin its rendered value and unchanged ceremony settings instead of changing the working boundary."
  - "Browser identity checks allow the host's Tasklane identity and permit only the exact plain-text footer phrase Authentication by Sigra."
patterns-established:
  - "Host email fields receive stable IDs explicitly so forms sharing an email field cannot produce duplicate control IDs."
requirements-completed: [BAUTH-02, BAUTH-05]
coverage:
  - id: D1
    description: Fresh installs render the resolved product name as the passkey RP display name while preserving ceremony settings.
    requirement: BAUTH-05
    verification:
      - kind: unit
        ref: test/sigra/install/generator_passkey_primary_login_test.exs — fresh EEx config render
        status: pass
    human_judgment: false
  - id: D2
    description: Generated login email fields have distinct stable IDs and associated labels, with narrow and zoom reflow coverage.
    verification:
      - kind: unit
        ref: test/sigra/install/generator_passkey_primary_login_test.exs — generated field IDs
        status: pass
      - kind: automated_ui
        ref: test/example/priv/playwright/tests/passkey-login.spec.ts — passkey login axe and 320px/200% reflow pass at a 320px viewport
        status: pass
    human_judgment: false
    rationale: The field association and reflow assertions are deterministic browser checks.
  - id: D3
    description: Core auth source literals and rendered host auth/email surfaces are checked for library identity leakage and accessibility.
    requirement: BAUTH-02
    verification:
      - kind: unit
        ref: test/sigra/install/auth_ui_contract_test.exs — source identity guard
        status: pass
      - kind: integration
        ref: test/example/test/example_web/enumeration_parity_test.exs — known/unknown response parity, 38 tests
        status: pass
      - kind: automated_ui
        ref: test/example/priv/playwright/tests/organizations.spec.ts — registration, organization switcher, invitations, email identity, and axe; all 3 tests pass
        status: pass
      - kind: automated_ui
        ref: test/example/priv/playwright/tests/generated-confirmation.spec.ts against fresh generated host — email identity and axe; 1 test passes
        status: pass
      - kind: automated_ui
        ref: test/example/priv/playwright/tests/admin-generated.spec.ts against fresh generated host — 8 tests pass; revoked-admin case passes in the separate revocation run
        status: pass
    human_judgment: false
    rationale: Source, integration, browser, identity, and axe evidence is deterministic.
# Metrics
duration: 54min
completed: 2026-11-17T05:54:05Z
status: completed
---

# Phase 262 Plan 09: Passkey Defaults and Generated Auth Evidence Summary

**New passkey installs use the resolved product name, generated email controls have distinct labels and IDs, and example plus fresh generated-host auth surfaces pass their identity, accessibility, and reflow checks.**

## Performance

- **Duration:** 27 min
- **Started:** 2026-11-17T05:00:00Z
- **Completed:** 2026-11-17T05:27:32Z
- **Tasks:** 3
- **Files modified:** 9

## Accomplishments

- Added an EEx render assertion that pins the fresh-install RP name and confirms RP ID, origin, timeout, and ceremony settings stay unchanged. The config template already interpolated the installer's resolved `app_name`.
- Added stable IDs to passkey, magic-link, password, and work sign-in email fields, plus generated-source label/ID assertions.
- Added source and rendered-page identity refutes, email HTML/plain-text boundary checks, enumeration parity, and axe checks across the example and fresh generated host.
- Corrected example registration, confirmation, and invitation label contrast using the host's muted token; all related browser and axe checks pass.

## Task Commits

1. **Task 1: Resolve the new-install passkey relying-party name from the product name** — `3cadd5b61` (`test`)
2. **Task 2: Make passkey email labels unique and prove narrow/zoom reflow** — `4ad8a2946` (`fix`)
3. **Task 3: Cover every changed host-auth surface with browser, axe, and brand-lane refutes** — `4a564e9e1` (`test`)

Verification follow-up: `d3b2c8402` (`fix(262-09): close auth browser verification gaps`).

## Files Created/Modified

- `priv/templates/sigra.install/core/login_html.ex` — stable email control IDs for generated login forms.
- `test/sigra/install/generator_passkey_primary_login_test.exs` — fresh-config RP name and field ID assertions.
- `test/sigra/install/auth_ui_contract_test.exs` — source-literal identity refute.
- `test/example/priv/playwright/tests/passkey-login.spec.ts` — field association, identity, axe, and 320px/200% reflow evidence.
- `test/example/priv/playwright/tests/organizations.spec.ts` — organization page/email identity and axe checks.
- `test/example/priv/playwright/tests/admin-generated.spec.ts` — generated login identity refute.
- `test/example/priv/playwright/tests/generated-confirmation.spec.ts` — confirmation axe and email identity checks.
- `test/example/priv/static/assets/css/app.css` — example auth panel and form-label corrections.
- `.planning/phases/262-words-and-layout/262-09-PLAN.md` — declared the example auth stylesheet in Plan 09's file scope.

## Verification

- Command run: HEX_HOME=/private/tmp/sigra-phase262-hex-home MIX_ENV=test mix test test/sigra/install/generator_passkey_primary_login_test.exs test/sigra/install/auth_ui_contract_test.exs — 21 tests passed.
- Example enumeration parity — 38 tests passed.
- Passkey browser flow on the example host — 2 passed, including passkey options, axe, and the 320px/200% reflow check; all controls remain visible inside the viewport.
- Organization browser flow on the example host — 3 passed, including organization switching, registration/invitation identity checks, and axe.
- Fresh generated-host compile with warnings-as-errors and policy setup — passed; the setup policy test passed, and the smoke script HTTP parity probes passed.
- Fresh generated-host admin suite — 8 passed; the revoked-admin case passed in the separate post-revocation run.
- Fresh generated-host confirmation flow — 1 passed, including email identity and axe checks. The smoke used a fresh temporary Phoenix app and unique database while reusing cached dependencies without a fetch.

## Decisions Made

- The fresh-install config already interpolates `app_name`; the test now protects that behavior without changing installed host configuration or passkey settings.
- Rendered identity checks allow the example host's Tasklane identity. The plain-text email exception is restricted to the exact line `Authentication by Sigra`; HTML email content must not include Sigra or Kiln.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 2 - Missing critical functionality] Fixed example auth panel sizing exposed by the reflow test.**
- **Found during:** Task 2
- **Issue:** The auth panel's content-box sizing pushed the example login page beyond the viewport at 320px/200%.
- **Fix:** Added border-box sizing and a zero minimum width to the existing auth panel.
- **Files modified:** `test/example/priv/static/assets/css/app.css`
- **Verification:** The final browser reflow assertion passed at 320px width and 200% zoom, with all controls visible and inside the viewport.
- **Committed in:** `4ad8a2946`

**2. [Rule 2 - Missing critical functionality] Raised auth form label contrast to the existing host muted token.**
- **Found during:** Task 3
- **Issue:** Axe measured default registration labels at 4.38:1 against the form background.
- **Fix:** Applied `--vt-color-muted` to registration, confirmation, and invitation form labels.
- **Files modified:** `test/example/priv/static/assets/css/app.css`
- **Verification:** The two invitation browser flows, including axe, passed after the change.
- **Committed in:** `4a564e9e1`

**3. [Rule 3 - Blocking issue] Updated stale organization switcher selectors to Plan 08's neutral markup.**
- **Found during:** Task 3
- **Issue:** The browser test still queried `.vt-status-pill` and `.vt-menu__panel` after Plan 08 moved the switcher to `sigra-auth-*` markup.
- **Fix:** Updated the role badge and menu queries to `.sigra-auth-status` and the actual list element, including the trailing Owner badge.
- **Files modified:** `test/example/priv/playwright/tests/organizations.spec.ts`
- **Verification:** The complete organization flow passed after the final selector was updated to the neutral `sigra-auth-status` markup.
- **Committed in:** `d3b2c8402` (verification follow-up).

**4. [Rule 3 - Verification setup] Ran generated-auth browser coverage against a fresh installed host on port 4017.**
- **Found during:** Task 3 verification follow-up.
- **Issue:** The example Tasklane host cannot prove selectors and page semantics owned by a newly generated host.
- **Fix:** Used a fresh Phoenix host with the current installer templates, reusing the already-cached dependencies and a unique temporary database; split example-host and generated-host specs by their owning project.
- **Verification:** Generated admin suite 8 passed, confirmation 1 passed, the separate revoked-admin journey passed, and all host policy/HTTP probes passed.
- **Committed in:** `d3b2c8402` (verification follow-up).

**Total deviations:** 4 auto-fixes (Rule 2: 2; Rule 3: 1; verification setup: 1).
**Impact on plan:** All planned browser and identity evidence now passes.

## Deferred Issues

- Plan 06's separate Dark-mode branding contrast finding remains open at 2.83:1; it is outside Plan 09 and remains recorded in `262-06-SUMMARY.md` for milestone disposition.

## User Setup Required

None. The local Postgres setup was used without reading `tmp/db.env`.

## Next Phase Readiness

Plan 10 may proceed. All Plan 09 evidence is complete; no Plan 10 implementation was started by this plan.

## Self-Check: PASSED

- Summary file created at the planned path.
- All three planned task commits exist in the recorded plan range; the verification follow-up commit is separately identified above.

---
*Phase: 262-words-and-layout*
*Completed: 2026-11-17*
