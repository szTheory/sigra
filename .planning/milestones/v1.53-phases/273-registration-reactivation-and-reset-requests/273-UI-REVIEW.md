# Phase 273 — UI Review

**Audited:** 2026-11-23

**Baseline:** Phase 273 UI-SPEC.md (draft, approval pending), CONTEXT.md, current AGENTS.md, Kiln brand v2.0 and tokens.json

**Screenshots:** Final generated-host renders reviewed: first-visit sign-in, registration, reset request, rejected registration, and a 320×800 system-dark reflow capture. All are from the final passing four-mode matrix.

**Interaction captures:** off (workflow.ui_interaction_capture is false)

---

## Pillar Scores

| Pillar | Score | Key Finding |
|--------|-------|-------------|
| 1. Copywriting | 4/4 | Direct registration and reset actions use the contracted copy; known and unknown reset requests receive equivalent feedback. |
| 2. Visuals | 4/4 | Desktop entry and rejected-registration renders are paired with a narrow/dark reflow capture; browser checks confirm the passkeys-on form has no horizontal overflow at 320px/200%. |
| 3. Color | 4/4 | Neutral host surfaces and reserved accent roles match the contract; the previous decorative accent wash is gone. |
| 4. Typography | 4/4 | Auth header support copy now uses 16px/400/1.5 and field labels use the declared 700 weight. |
| 5. Spacing | 4/4 | The password-strength badge and placeholder host mark use the existing 4/8/12px spacing tokens. |
| 6. Experience Design | 4/4 | The final four-mode run passes all 14 applicable cases, including correction, pending states, local delivery, and reactivation outcomes. |

**Overall: 24/24**

---

## Follow-up Review

1. **Type scale closed** — Scoped auth CSS sets the header subtitle to 1rem/400/1.5 and field labels to 700. The 200% reflow check caught a 3px passkey-helper overflow; the helper now shrinks and wraps inside its row.
2. **Visual receipts closed** — The final Playwright report includes first-visit sign-in, registration and reset screens, a rejected-registration state, and the narrow/dark reflow capture.
3. **Spacing alignment closed** — The status badge uses `--sigra-auth-space-3`, while the host mark uses `--sigra-auth-space-1` and `--sigra-auth-space-2`.

---

## Detailed Findings

### Pillar 1: Copywriting (4/4)

- **PASS:** The screenshot of the untouched sign-in page shows “Create an account” and a visible “Forgot your password?” link without opening “Other ways to sign in.” The first-time visitor can reach both journeys before entering data (`login_html.ex:22-30,90-105`; screenshot receipts listed below).
- **RESOLVED:** The previous review found reset discovery behind the collapsed alternate-sign-in disclosure. The reset link is now a separate visible sign-in action (`login_html.ex:101-105`), and the supplied first-visit screenshot confirms it renders before interaction.
- **PASS:** Registration keeps the required CTA, rejection guidance, and generic confirmation next step in LiveView and controller templates (`registration_live.ex:33-35,83-85,171-178`; `registration_html.ex:29-36,53-55`; `registration_controller.ex:62-72`).
- **PASS:** Reset keeps the helper, primary CTA, generic acknowledgement, and retry copy (`reset_password_live.ex:19-23,32-36,154-166,202-205`; `reset_password_html.ex:18-29`; `reset_password_controller.ex:23-41`).
- **PASS:** The final evidence reports 14 passing browser cases, no failures, and no skips (`273-AUTH-EVIDENCE.json:92-124,199-229,307-324,398-415`). The reset scenario compares normalized status and destination for a known and unknown address, then verifies local delivery for the known fixture (`generated-public-auth.spec.ts:667-699`).

### Pillar 2: Visuals (4/4)

- **PASS:** All three supplied desktop screenshots show a centered, constrained auth panel, a clear heading, labeled fields, and one dominant primary action. The direct reset link remains visible on the sign-in screen; registration and reset both provide a return-to-sign-in path.
- **PASS:** The final renders cover first-visit sign-in, initial registration and reset, and rejected registration in the default desktop layout. They show the account actions and red feedback with the expected hierarchy.
- **PASS:** The 320×800 system-dark reflow screenshot shows the form controls in the narrow layout. The Playwright assertion checks no horizontal document/root overflow, verifies visible controls remain inside the panel, and checks keyboard focus across light, dark, and system themes.
- Screenshot receipts from `test/example/priv/playwright/playwright-report/generated-public-auth-live-off-sigrapublicauthliveoffcb1iyn/data/`: `eaafce5163572f6aaebfbd6d9469510e17f49bfd.png` (sign-in), `d02068f06e0b5bb5a7ab3f28d9b1d073dbd1b234.png` (registration), `257f3f20c12a81acc840c659e0eacc723ad56b3f.png` (reset request), `f4a6ff3f3700e5ac81b63a7b0a2141e070bead8c.png` (registration rejection), and `6ab70c5c4ece304272d40f59af1cc720d76e12f4.png` (narrow/system-dark reflow).

### Pillar 3: Color (4/4)

- **PASS:** The supplied screens use a quiet warm page background, white panel and field surfaces, and the host accent for primary action and navigation. The frame uses `--sigra-auth-*` variables, preserves the host branding profile, and supports light, dark, and system palettes (`sigra_auth.css:1-98`; `sigra_auth_components.ex:18-32`).
- **RESOLVED:** The previous review flagged a decorative accent gradient on `.sigra-auth`. It now uses only `background: var(--sigra-auth-bg)` (`sigra_auth.css:46-49`); the registration/reset acknowledgement check also asserts `background-image: none` (`generated-public-auth.spec.ts:63-78`). There are 23 accent-token references in the stylesheet; usage is concentrated in action, link, focus, selection, and host-mark treatments. Hardcoded colors are fallback or semantic status values, not a second page palette.
- Kiln v2.0 remains the reference for Sigra-owned surfaces. The generated auth fallback values intentionally remain the contract’s current host-auth values, with host `Sigra.Branding` overrides taking precedence; the screenshots show the fixture host’s configured palette, not Sigra-owned branding.

### Pillar 4: Typography (4/4)

- **RESOLVED:** The scoped `.sigra-auth header > div > p` rule now sets support copy to 1rem/400/1.5 without changing the host’s shared header component. Registration and reset use this slot, and the final desktop captures show the helper text at body size.
- **RESOLVED:** Auth labels now use weight 700 as declared; native labels remain associated and the passkeys-on path passes the 320px/200% reflow check.
- **RESOLVED:** The previous review flagged compact/bold acknowledgement feedback and undersized/bold buttons. Shared feedback is now 1rem, weight 400, line-height 1.5 (`sigra_auth.css:281-290`), and auth actions are 1rem/700 (`sigra_auth.css:862-883`). The heading clamp remains within the declared range (`sigra_auth.css:554-558`).

### Pillar 5: Spacing (4/4)

- **PASS:** The page/panel keeps the declared responsive `clamp()` exceptions, while form stacks, notice/feedback padding, and field grouping use the existing 8/12/16/24px tokens (`sigra_auth.css:23-27,106-163,242-248,281-289`).
- **RESOLVED:** The password-strength status badge uses `--sigra-auth-space-3` (12px); the placeholder host mark uses `--sigra-auth-space-1` (4px) and `--sigra-auth-space-2` (8px). The rejected-registration screenshot shows the badge within the meter row.
- **RESOLVED:** The prior review’s visible notice and long-feedback padding gap is closed: `.sigra-auth-notice` and `.sigra-auth-feedback` now use `--sigra-auth-space-3` and `--sigra-auth-space-4` (`sigra_auth.css:242-248,281-289`).

### Pillar 6: Experience Design (4/4)

- **PASS:** Registration errors now use `role="alert"` and `aria-live="assertive"` in both emitted templates (`registration_live.ex:33-35`; `registration_html.ex:29-32`). Shared success/error feedback uses status/alert semantics (`sigra_auth_components.ex:52-57`).
- **PASS:** The named registration and reset browser cases exercise untouched required fields, invalid input correction, visible next-step feedback, unique IDs, native label associations, targeted axe, and the configured narrow/theme checks (`generated-public-auth.spec.ts:497-699`). For LiveView, the test holds the actual submit event and verifies the disabled “Creating account...” and “Sending...” labels; controller mode performs document POSTs (`generated-public-auth.spec.ts:17-61,571-582,630-680`).
- **PASS:** Registration proves local confirmation delivery; reset proves matching known/unknown acknowledgement and local reset delivery without consuming a token. The reset action is reachable directly from first-visit sign-in and supports keyboard activation (`generated-public-auth.spec.ts:437-486,667-699`).
- **PASS:** Reactivation covers keep-account success, keyboard sign-out with the schedule intact, active-account guidance, and session revocation after scheduling deletion in both LiveView modes. The controller route boundary is separately established by source-contract evidence (`273-AUTH-EVIDENCE.json:443-476`). No destructive confirmation dialog is warranted for these choices.
- **RESOLVED:** The previous review’s pending-state assertion gap is closed by an event barrier and explicit disabled/text assertions for both LiveView request actions. No fixed sleeps are used.

---

## Files Audited

- `AGENTS.md`
- `.planning/notes/2026-11-22-ui-review-lessons.md`
- `.planning/phases/273-registration-reactivation-and-reset-requests/273-CONTEXT.md`, `273-UI-SPEC.md`, `273-01-PLAN.md`, `273-01-SUMMARY.md`, `273-02-PLAN.md`, `273-02-SUMMARY.md`, `273-03-PLAN.md`, `273-03-SUMMARY.md`, and `273-AUTH-EVIDENCE.json`
- `brand/BRAND.md`, `brand/tokens.json`
- `priv/templates/sigra.install/core/login_html.ex`
- `priv/templates/sigra.install/core/registration_live.ex`, `registration_html.ex`, and `registration_controller.ex`
- `priv/templates/sigra.install/core/reset_password_live.ex`, `reset_password_html.ex`, and `reset_password_controller.ex`
- `priv/templates/sigra.install/core/reactivation_live.ex`, `settings_live.ex`, `sigra_auth_components.ex`, and `sigra_auth.css`
- `test/example/lib/example_web/components/core_components.ex`
- `test/example/priv/static/assets/default.css`
- `test/example/priv/playwright/tests/generated-public-auth.spec.ts`
- The three supplied desktop screenshot receipts listed under Pillar 2
