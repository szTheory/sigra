# Phase 275: Signed-In Security and Browser Evidence - Discussion Log

> Audit trail. The implementation decisions are in 275-CONTEXT.md.

**Date:** 2026-11-26  
**Mode:** Assumptions with delegated review

## Decisions and tradeoffs

| Lens | Recommendation | Material tradeoff and evidence |
| --- | --- | --- |
| Product, design, and adopter experience | Preserve the generated auth design and installer option boundaries. Prove users can find settings and understand pending, rejected, and completed states. | A targeted link, focus, or feedback repair is preferable to a redesigned account area. The Core installer emits settings, MFA settings, and sessions only in LiveView mode. See Phase 272 inventory and the generated settings templates. |
| Account and session authorization | Put existing account and freshness requirements at the sensitive mutation boundary. Scope revocation to its owner. | A route-only gate cannot establish freshness over the lifetime of a mounted LiveView. A new password-only prompt would strand passwordless users. The lifecycle guide, generated settings and sudo templates, and library session API establish those constraints. Source review motivates focused defensive checks on current generated output before fixes. |
| Browser and accessibility | Prove actual WebAuthn enrollment with a virtual authenticator and use existing keyboard, label, DOM-ID, and interacted axe checks on generated surfaces. | Example-app tests and option requests offer useful diagnostics with narrower evidence claims. Keep each emitted configuration's coverage explicit. |
| CI and maintenance | Extend the existing CI lane and sanitized result gate, reusing compatible host boots and keeping journey isolation. | Another full matrix or job would repeat dependency and asset setup. Phase 274 measured those stages as larger than most browser runs. Keep existing coverage, measure the hosted critical path, and expand provenance for the new cases. |

## Prior art

- [Phoenix authentication generator](https://phoenix.hexdocs.pm/mix_phx_gen_auth.html) documents recent authentication for sensitive operations. The Sigra route and mutation requirements come from current project contracts.
- [Playwright accessibility testing](https://playwright.dev/docs/accessibility-testing) documents scanning rendered state after interaction. [Playwright locators](https://playwright.dev/docs/locators) describes role and explicit test contracts.
- [W3C labeling controls](https://www.w3.org/WAI/tutorials/forms/labels/) describes programmatic associations. Explicit duplicate-ID and focus checks remain separate phase requirements.

## Discussion disposition

The owner asked to apply the coherent recommendations after fan-out. The review covered product and design, defensive authorization, and CI ownership and evidence. Keyword-matched TODOs were screened against the roadmap. W-3/W-4 inform proof reconciliation and only in-scope identity/security actions overlap the installer impersonation TODO. Unrelated CI and installer TODOs remain outside Phase 275.

## Independent challenge

The challenge confirmed that the emitted sudo controller only verifies a password, so a passwordless account needs an explicit supported proof decision and usable recovery. It confirmed the need for mutation-time freshness, owner-scoped session revocation, and separate evidence claims for controller MFA and LiveView settings. The review also surfaced a deferred finalization code path in `lib/sigra/auth.ex`. Keep scheduling evidence distinct from finalization evidence and investigate the finalization path if the covered journey depends on it.

## Planning decision

The owner selected generated email-link reauthentication for passwordless accounts, with existing mail delivery and configured MFA preserved. This resolves the generated password-only sudo form limitation for Phase 275.
