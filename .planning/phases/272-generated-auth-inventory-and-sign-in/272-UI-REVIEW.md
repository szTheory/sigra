# Phase 272 — UI Review

**Audited:** 2026-11-22
**Baseline:** Approved `272-UI-SPEC.md`
**Screenshots:** Not captured. The workflow attempted desktop, mobile, and tablet captures from port 8080; Playwright failed with npm cache `EPERM` errors, and that server's root redirected to `/dashboard/`, not a generated sign-in screen. The visual scores below are code- and evidence-derived.
**Interaction captures:** off (workflow.ui_interaction_capture is false)

---

## Pillar Scores

| Pillar | Score | Key Finding |
|--------|-------|-------------|
| 1. Copywriting | 4/4 | Both primary actions and the passkey recovery messages match the approved copy. |
| 2. Visuals | 3/4 | The approved checker left a non-blocking hierarchy flag; this review could not inspect generated-host screenshots. |
| 3. Color | 3/4 | Theme tokens and host branding are preserved, but the page backdrop also uses the accent color. |
| 4. Typography | 3/4 | The label and button CSS values differ from the contract's 16px/700 control role. |
| 5. Spacing | 4/4 | Existing auth spacing tokens and documented responsive padding are preserved; no new spacing was introduced. |
| 6. Experience Design | 4/4 | A generated-host keyboard path now checks canceled feedback, visible focus during reflow, disclosure recovery, and password sign-in. |

**Overall: 21/24**

---

## Follow-Up Items

1. **Reconcile control typography with the contract** — input labels are weight 650 and auth buttons are 15.2px/750, while the contract declares 16px/700 for labels and controls. Align these values in a scoped auth change, or update the contract if the current emphasis is intentional; verify the rendered result in the generated hosts.
2. **Keep the accent within its declared roles** — the page backdrop uses an 18% accent radial tint although the contract reserves accent for actions, links, disclosure, selected controls, and focus. Use the background/surface tokens for the decorative tint, or amend the contract and recheck Light, Dark, and System.
3. **Closed — exercise keyboard recovery after a passkey failure.** The generated-host test now opens the disclosure after cancellation and submits the alternate password form. It also checks visible focus at 320px and 200% text size.

## Follow-Up Verification

- The canceled-passkey case now keeps one keyboard sequence from the primary action through the recovery form and successful sign-in. It asserts the canceled status, scoped axe, focus-visible reflow at 320px/200% text size, native disclosure order, and the password form's 302 redirect (`admin-generated.spec.ts:365-482`; `generatedAuthSignIn.ts:34-214`).
- The final fresh generated-host run passed all six `@generated-passkeys-on` cases. The HTML report is `test/example/priv/playwright/playwright-report/generated-passkeys-on-sigrapasskeysdefaultrjDM1U/index.html`; the JUnit report is alongside it as `generated-passkeys-on-sigrapasskeysdefaultrjDM1U.xml`.
- Screenshots and interaction captures remain unavailable; the browser test proves rendered assertions and task behavior but does not replace the deferred visual hierarchy review. The typography and decorative accent findings remain outside the approved fix scope because no rendered defect was reproduced.

---

## Detailed Findings

### Pillar 1: Copywriting (4/4)

- **Pass — no copy defect found.** The passkeys-on primary action is “Continue with a passkey” and the passkeys-off primary action is “Email me a sign-in link”; the disclosure remains “Other ways to sign in” (`priv/templates/sigra.install/core/login_html.ex:57`, `:62`, `:86`). These match the contract (`272-UI-SPEC.md:96-102`).
- The browser helper checks the passkey states against the approved unsupported, canceled, timeout, and generic messages; `passkey_browser.js` emits those exact strings (`priv/templates/sigra.install/passkeys/passkey_browser.js:41-77`; `test/example/priv/playwright/tests/admin-generated.spec.ts:243-247`, `:302-305`, `:459-498`).
- Visible field labels describe each method (`login_html.ex:66`, `:83`, `:109-110`, `:134`); the browser helper verifies label associations and IDs (`generatedAuthSignIn.ts:10-83`). The normal invalid-password response is also asserted after a real form post (`admin-generated.spec.ts:323-337`).

### Pillar 2: Visuals (3/4)

- **WARNING — visual hierarchy needs a generated-host visual check.** The markup has a clear heading followed by one configuration-specific primary action and a separate native disclosure (`login_html.ex:21-31`, `:33-78`, `:81-97`). However, the approved UI checker records “FLAG — visual hierarchy” (`272-UI-SPEC.md:142-149`), and this review could not verify the rendered balance because desktop/mobile/tablet screenshot capture failed. The capture target on port 8080 was the dashboard, not the generated auth page.
- Re-capture the passkeys-off and passkeys-on generated sign-in screens at desktop and narrow widths, then resolve the hierarchy flag against the actual CTA and disclosure treatment. No rendered-state defect is claimed from source alone.
- Focus is given an accent border and a 3px ring for input, button, link, and summary controls (`sigra_auth.css:836-846`); the generated browser cases assert visible keyboard focus (`admin-generated.spec.ts:365-482`, `:567-629`, `:742-828`).

### Pillar 3: Color (3/4)

- **WARNING — decorative accent use exceeds the contract.** The theme fallbacks and host-overridable `--sigra-auth-*` tokens match the declared light/dark roles (`sigra_auth.css:1-16`, `:61-81`; `272-UI-SPEC.md:79-89`). But `.sigra-auth` uses `--sigra-auth-accent` in a radial background wash at 18% (`sigra_auth.css:46-58`, especially `:51`), outside the contract's reserved accent roles (`272-UI-SPEC.md:88`).
- Remove the accent from the decorative backdrop or explicitly include that tint in the contract's color usage. The passkeys-on test checks that Light, Dark, and System resolve distinct foregrounds and exercises long copy/reflow, but does not record a rendered 60/30/10 surface comparison (`admin-generated.spec.ts:505-557`).

### Pillar 4: Typography (3/4)

- **WARNING — control roles do not match the declared size and weight.** The heading uses the specified `clamp(1.55rem, 3vw, 2rem)` size and `1.12` line height (`sigra_auth.css:540-545`; `272-UI-SPEC.md:68-75`). Form labels use `font-weight: 650` (`sigra_auth.css:713-716`), while auth buttons use `font-size: 0.95rem` (15.2px at a 16px root) and `font-weight: 750` (`sigra_auth.css:848-865`). The contract declares 16px/700 for labels and controls (`272-UI-SPEC.md:70-72`).
- Align these semantic control roles or document the intended distinction. Do not change the auth type scale until a generated-host render confirms the difference is a user-visible defect, consistent with the proof-first contract.

### Pillar 5: Spacing (4/4)

- **Pass — no spacing defect found in the reviewed sign-in surface.** Form and disclosure gaps use the existing 8/12/16/24px auth variables (`sigra_auth.css:23-27`, `:162-168`, `:234-250`); page and panel padding retain the responsive `clamp()` values (`:116-144`). The contract explicitly preserves the existing 12px variable and these clamped paddings (`272-UI-SPEC.md:48-62`).
- Phase 272 did not change the auth CSS copies; no new arbitrary spacing was introduced.

### Pillar 6: Experience Design (4/4)

- **Pass — keyboard recovery after an error is one continuous generated-host path.** The test starts with keyboard disclosure order, closes the disclosure, triggers a real passkey options request, and checks canceled feedback. While focus remains on the primary action it asserts axe and 320px/200% reflow with a visible focus ring, then opens the native disclosure and submits the alternate password form successfully (`admin-generated.spec.ts:365-482`; `generatedAuthSignIn.ts:34-214`).
- Other state coverage is strong: the six passkeys-on cases cover untouched primary action, cancellation, unavailable support, password recovery, pending status, timeout/generic copy, Light/Dark/System, long content, focus, reflow, and scoped axe. The passkeys-off receipt covers the email-link primary action, keyboard disclosure, IDs, theme/reflow, and axe (`272-AUTH-EVIDENCE.json:146-201`; `272-02-SUMMARY.md` under Browser Evidence).
- The passkeys-on runner uses a unique temporary host/database, run-specific HTML/JUnit report paths, and preserves the Playwright exit status (`scripts/ci/passkeys-default-smoke.sh:39-53`, `:131-183`). These reporting and temp-root choices do not alter the sign-in UI or its user-facing behavior. The shared Playwright spec has unrelated dirty admin-shell selector edits; they were excluded from this auth review and left untouched.
- **Capture limitation:** interaction capture was off, so this review does not claim a new captured interaction state. The cited generated-host receipts are from the completed phase runs.

---

## Files Audited

- `.planning/phases/272-generated-auth-inventory-and-sign-in/272-UI-SPEC.md`
- `.planning/phases/272-generated-auth-inventory-and-sign-in/272-CONTEXT.md`
- `.planning/phases/272-generated-auth-inventory-and-sign-in/272-01-PLAN.md` and `272-01-SUMMARY.md`
- `.planning/phases/272-generated-auth-inventory-and-sign-in/272-02-PLAN.md` and `272-02-SUMMARY.md`
- `.planning/phases/272-generated-auth-inventory-and-sign-in/272-03-PLAN.md` and `272-03-SUMMARY.md`
- `.planning/phases/272-generated-auth-inventory-and-sign-in/272-AUTH-EVIDENCE.json`
- `.planning/notes/2026-11-22-ui-review-lessons.md` and `AGENTS.md`
- `priv/templates/sigra.install/core/login_html.ex`
- `priv/templates/sigra.install/core/sigra_auth_components.ex`
- `priv/templates/sigra.install/core/sigra_auth.css`
- `priv/templates/sigra.install/passkeys/passkey_browser.js`
- `test/example/priv/playwright/tests/admin-generated.spec.ts`
- `test/example/priv/playwright/helpers/generatedAuthSignIn.ts`
- `test/example/priv/playwright/playwright.config.ts`
- `scripts/ci/passkeys-default-smoke.sh` and `scripts/ci/admin-acceptance-smoke.sh`
