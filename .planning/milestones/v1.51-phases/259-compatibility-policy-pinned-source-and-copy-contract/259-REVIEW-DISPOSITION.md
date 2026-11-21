# Phase 259 code review disposition

Source: `259-REVIEW.md` (standard depth, 22 files, 0 critical / 8 warning / 5 info). Fix report: `259-REVIEW-FIX.md`.

| ID | Severity | Disposition | Reason |
|----|----------|-------------|--------|
| WR-01 | warning | fixed | additive multi-line matching, commit 77f4ae63b |
| WR-02 | warning | fixed | six scanner blind spots closed with planted tests, commit 3c829010c |
| WR-03 | warning | partial | wording fixed (be8faf8aa); scope expansion deferred to todo `2026-11-14-brand-harness-review-deferred-findings.md` |
| WR-04 | warning | deferred | owner/scope decision; tracked in the same todo |
| WR-05 | warning | deferred | owner decision (CI base diff / CODEOWNERS); tracked in the same todo |
| WR-06 | warning | fixed | per-unit claim judgment, commit 18cb6494c |
| WR-07 | warning | fixed | CI guard on all four fixture writers, commit 8a6744b69 |
| WR-08 | warning | fixed | non-empty capture asserted; mfa-challenge parity-count question deferred to the todo, commit 82e8821a1 |
| IN-01 | info | deferred | optional; tracked in the todo |
| IN-02 | info | deferred | optional; tracked in the todo |
| IN-03 | info | deferred | optional; tracked in the todo |
| IN-04 | info | deferred | optional; tracked in the todo |
| IN-05 | info | deferred | optional; tracked in the todo |

## Re-review after gap closure (plans 259-14..259-18)

Source: `259-REVIEW.md` (re-review, standard depth, 21 files, 0 critical / 6 warning / 2 info). It replaces the review above at the same path, so these rows are prefixed `R2-` to stay distinct from the `WR-`/`IN-` rows above.

| ID | Severity | Disposition | Reason |
|----|----------|-------------|--------|
| R2-WR-01 | warning | fixed | guide snippets pass the email; new claims test, commit 6a6629289 |
| R2-WR-02 | warning | fixed | README row reworded to what the harness proves, commit c2dc9a5f4 |
| R2-WR-03 | warning | fixed | per-row required compare dimensions pinned, commit 37aa60daa |
| R2-WR-04 | warning | deferred | no scanned file uses the shape; tracked in the deferred-findings todo, commit dda479613 |
| R2-WR-05 | warning | deferred | owner decision; tracked in the todo; Phase 262 sweeps those templates by hand until decided |
| R2-WR-06 | warning | deferred | no current doc affected; tracked in the todo |
| R2-IN-01 | info | fixed | README sentence reworded and pinned by a test, commit 320324c8d |
| R2-IN-02 | info | deferred | optional; tracked in the todo |

## Re-review after the public-doc extractor fix (2026-11-18)

Source: `259-REVIEW.md` (standard depth, 21 files, 0 critical / 6 warning / 2 info). The six remaining warnings and two info findings are the previously dispositioned R2 findings above. The new scanner finding from the intermediate review was fixed and re-reviewed before this report: the AST-based extractor now covers literal one-line, heredoc, and concatenated `@doc` / `@moduledoc` strings.

| ID | Severity | Disposition | Reason |
|----|----------|-------------|--------|
| R3-WR-07 | warning | fixed | Parsed literal public docs and concatenated `<>` strings; planted controls pass in `claims_docs_test.exs` (60 tests, 0 failures), commits `74c596bbb` and `81331ca69`. |

## Re-review after Phase 259 copy-contract closure (2026-11-18)

Source: `259-REVIEW.md` (standard depth, 10 files, 0 critical / 0 warning / 0 info). The latest review verified the four November 18 findings and their follow-up matcher controls. Fix details are in `259-REVIEW-FIX.md`.

| ID | Severity | Disposition | Reason |
|----|----------|-------------|--------|
| R4-WR-01 | warning | fixed | Adjacent `<>` literals are coalesced before matching, with same-line and wrapped planted controls; commit `33eaf2dda`. |
| R4-WR-02 | warning | fixed | `data-confirm`, `phx-disable-with`, and `aria-description` are scanned; generated session confirmation copy uses the approved “sign in” vocabulary; commits `1d75bf152` and `29d74481f`. |
| R4-WR-03 | warning | fixed | Generated OAuth code and standalone HEEx templates are scanned and inventoried; vocabulary was corrected and the generated inventory refreshed; commit `39c2b8fa3`. |
| R4-WR-04 | warning | fixed | Claim matching covers common enumeration promises and same/identical outcomes for registered and unknown addresses in either order; positive, bounded, and neutral controls pass; commits `65ab5abe9`, `7bd679825`, and `3486a70f0`. |

## Re-review of moved Phase 259 source (2026-11-21; active temp worktree)

Source: `259-REVIEW.md` (standard depth, 7 files, 0 critical / 3 warning / 0 info). These findings were surfaced during a verification-only refresh and remain open for a separately scoped fix.

| ID | Severity | Disposition | Reason |
|----|----------|-------------|--------|
| WR-01 | warning | open | The missing-row negative control raises instead of checking the intended rule split; deferred from this verification-only refresh. |
| WR-02 | warning | open | Two copyable guide routes use `/users/log-in` instead of generated `/users/log_in`; deferred from this verification-only refresh. |
| WR-03 | warning | open | The reset-call scanner misses valid struct expressions and no-parentheses calls; deferred from this verification-only refresh. |

## Supplemental review of glossary anchors (2026-11-21; active temp worktree)

Source: `259-REVIEW-SUPPLEMENT.md` (standard depth, 1 file, 0 critical / 0 warning / 0 info). The two current glossary anchors and shifted source anchors were checked against the temp-tree source; no new findings. The three warnings above remain open.
