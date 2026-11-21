---
phase: "264"
slug: "admin-accessibility-and-fixture-tool-safety"
status: validated
nyquist_compliant: true
wave_0_complete: true
created: "2026-11-18"
---

# Phase 264 — Validation Strategy

> Measured local validation for focus/control polish, axe diagnostics, fixture CLI safety, and truthful rendered evidence. Required remote CI passed on the exact open PR #384 head `8b18a0a9a6b6fc09ec9bac78ce11cf2013679a5e`; the PR remains unmerged.

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | ExUnit (`MIX_ENV=test`) and Playwright (TypeScript) |
| **Config file** | `mix.exs`; `test/example/priv/playwright/playwright.config.ts` |
| **Quick run command** | `git diff --check HEAD && mix format --check-formatted && bash scripts/ci/admin-css-conformance.sh && bash scripts/ci/admin-token-completeness.sh` |
| **Focused contract command** | `MIX_ENV=test mix test test/sigra/install/asset_parity_test.exs` and `MIX_ENV=test mix test test/sigra/install/fixture_rebless_golden_test.exs` |
| **Browser discovery** | `(cd test/example/priv/playwright && npx playwright test --list tests/admin-design.spec.ts)` |
| **Full suite command** | `MIX_ENV=test mix ci`; exact-head remote CI recorded in `264-DELIVERY.json` |
| **Hex cache** | `/private/tmp/sigra-phase264-hex` |

## Ordered Plan 264-04 Preflight

All commands passed, in this order, before the full local gate. Durations use wall-clock elapsed time measured around each command. The extra app CSS corruption check was requested because Plan 264-02 corrected two example-host declarations.

| Order | Exact command | Outcome | Elapsed |
|------:|---------------|---------|--------:|
| 1 | `git diff --check HEAD` | PASS | 0.022 s |
| 2 | `mix format --check-formatted` | PASS | 0.938 s |
| 3 | `bash scripts/ci/admin-css-conformance.sh` | PASS | 0.101 s |
| 4 | `bash scripts/ci/admin-token-completeness.sh` | PASS (112 tokens; `:root` matches docs) | 0.082 s |
| 5 | `MIX_ENV=test mix test test/sigra/install/asset_parity_test.exs` | PASS (35 tests, 0 failures) | 2.600 s |
| 6 | `MIX_ENV=test mix test test/sigra/install/fixture_rebless_golden_test.exs` | PASS (6 tests, 0 failures) | 2.122 s |
| 7 | `MIX_ENV=test mix sigra.fixture.rebless_golden --check` | PASS (fixture up to date; check mode) | 42.227 s |
| 8 | `MIX_ENV=test mix test test/sigra/planning/phase_234_playwright_inventory_contract_test.exs` | PASS (6 tests, 0 failures) | 2.242 s |
| 9 | `bash scripts/ci/app-css-corruption-check.sh` | PASS (no orphaned value fragments in example `:root`) | 0.046 s |
| 10 | `(cd test/example/priv/playwright && npx playwright test --list tests/admin-design.spec.ts)` | PASS; 138 tests in 2 files discovered; no browser/server started | 1.039 s |

## Focused Retests and Final-Head Gate

After the first remote run exposed mobile evidence and focus issues, the mobile UI assertions and viewport evidence capture were corrected. A subsequent CI run exposed a repeated Chromium CDP response-body read failure in the passkey smoke; that browser test now checks request and completion behavior while its existing controller tests retain the `allowCredentials` payload assertion.

| Check | Exact command / evidence | Outcome |
|-------|--------------------------|---------|
| Mobile admin axe + audited controls | `npx --no-install playwright test tests/admin-design.spec.ts --project=admin-design-mobile --grep='axe: full-page WCAG|Phase 264 audited control affordances' --retries=0` | PASS: setup plus both focused tests; 16.3 s |
| Mobile-width Tab traversal, nested axe target, and audited controls | `SIGRA_EXAMPLE_URL=http://127.0.0.1:4011 npx --no-install playwright test tests/admin-design.spec.ts --project=admin-design-chromium --grep='Phase 264 axe incomplete mapper contract|Phase 264 mobile bottom navigation is Tab reachable|Phase 264 audited control affordances' --retries=0` | PASS: setup plus 3 focused tests; 22.0 s. At a 390×844 viewport, Chromium reached the first bottom-nav link by Tab. |
| Passkey browser flow after CDP fix | `npx --no-install playwright test tests/passkey-login.spec.ts --project=chromium --grep='clicking passkey login requests real options path' --retries=0` | PASS: 1 test; 5.8 s |
| Fixture `--check` cleanup | `MIX_ENV=test mix sigra.fixture.rebless_golden --check` with before/after scan of `System.tmp_dir!()` for `sigra_rebless_check_*` entries | PASS: fixture up to date; no temporary target directory remained. |
| UI review recheck | `264-UI-REVIEW.md` | PASS: 24/24; the auditor used saved theme captures because its own Chromium screenshot launch was denied by macOS. |
| Code review recheck | `264-REVIEW.md` | PASS: clean across the ten-file Phase 264 source scope on `8b18a0a9a6b6fc09ec9bac78ce11cf2013679a5e`. |
| Security review | `264-SECURITY.md` | PASS: ASVS L1; 6 threats closed, 0 blocking threats. |
| Final source diff and Playwright discovery | `git diff --check`; focused Playwright `--list` | PASS; one intended passkey test discovered |
| Required local gate before targeted review fixes | `MIX_ENV=test mix ci` at `4fd7036038fbac2d53d5d01e49dce6e8c7164ced` | PASS: 3,546 tests, 0 failures, 12 skipped (28 excluded), plus 69 threadline-guard tests with 0 failures; 21.706 s |
| Required local gate on final source head | `MIX_ENV=test mix ci` at `8b18a0a9a6b6fc09ec9bac78ce11cf2013679a5e` | PASS (exit 0) |
| Required remote CI on final source head | Run 44567427763, event `pull_request`, head `8b18a0a9a6b6fc09ec9bac78ce11cf2013679a5e` | PASS; all required jobs green; PR #384 remains open and unmerged |

## Per-Task Verification Map

| Plan task | Exact automated check / evidence | Result |
|-----------|----------------------------------|--------|
| 264-01 Task 1 — help exits before fixture lifecycle | `MIX_ENV=test mix test test/sigra/install/fixture_rebless_golden_test.exs`; `MIX_ENV=test mix sigra.fixture.rebless_golden --help` | PASS; recorded in `264-01-SUMMARY.md` |
| 264-01 Task 2 — reject invalid argv and preserve valid modes | `MIX_ENV=test mix test test/sigra/install/fixture_rebless_golden_test.exs`; later `MIX_ENV=test mix sigra.fixture.rebless_golden --check` | PASS; test contract and current check-mode invocation passed |
| 264-02 Task 1 — shared focus/control-edge tokens and stylesheet parity | `git diff --check HEAD`; `bash scripts/ci/admin-css-conformance.sh`; `bash scripts/ci/admin-token-completeness.sh`; `MIX_ENV=test mix sigra.fixture.rebless_golden`; `MIX_ENV=test mix test test/sigra/install/asset_parity_test.exs`; `MIX_ENV=test mix test test/sigra/planning/phase_234_playwright_inventory_contract_test.exs` | PASS; recorded in `264-02-SUMMARY.md` |
| 264-02 Task 2 — real DOM across Light, Dark, System | `cd test/example/priv/playwright && npx playwright test --list tests/admin-design.spec.ts`; `npx playwright test tests/admin-design.spec.ts --project=admin-design-chromium --grep='Phase 264 audited control affordances' --output=../../../../.planning/phases/264-admin-accessibility-and-fixture-tool-safety/264-rendered` | PASS; JSON measurements and current-state PNGs are in `264-rendered/`; no pixel-parity claim; recorded in `264-02-SUMMARY.md` |
| 264-03 Task 1 — deterministic axe incomplete mapping | `cd test/example/priv/playwright && npx playwright test --list tests/admin-design.spec.ts`; `npx playwright test tests/admin-design.spec.ts --project=admin-design-chromium --grep='Phase 264 axe incomplete mapper contract'` | PASS; recorded in `264-03-SUMMARY.md` |
| 264-03 Task 2 — live axe diagnostics | `cd test/example/priv/playwright && npx playwright test --list tests/admin-design.spec.ts`; focused existing axe scan, saved under `.planning/phases/264-admin-accessibility-and-fixture-tool-safety/264-axe-evidence/` | PASS with 0 violations and 53 undecided incompletes (3 `aria-prohibited-attr`, 50 `color-contrast`); incompletes remain diagnostics, not passes; evidence and details in `264-03-SUMMARY.md` |
| 264-04 Task 1 — ordered preflight | Commands 1–10 above | PASS; all checks completed before full suite |
| 264-04 Task 2 — required local gate | `MIX_ENV=test mix ci` | PASS on final tested source `8b18a0a9a6b6fc09ec9bac78ce11cf2013679a5e`; exit 0 |
| 264-04 Task 3 — exact-head required remote CI | PR #384, run 44567427763 | PASS on the same head; PR remains open and unmerged; no release, tag, publication, or repository-setting change |

## Roadmap Success Criteria

| Criterion | Verification and current status |
|-----------|--------------------------------|
| 1. Focus and interactive edges follow the contract in Light, Dark, System without changing frozen selectors, names, routes, or host styling | BLOCKED: the final diff adds a duplicate `.sg-bottom-nav__item:focus-visible` rule to the Vaultr host `app.css`. The same rule already exists in the canonical Sigra stylesheet and byte-identical copies. |
| 2. Axe incompletes are actionable and never reported as passes | PASS: Plan 264-03 mapper contract and live scan. The scan had 0 violations and 53 undecided incomplete diagnostics, recorded separately. |
| 3. Fixture command has real help and rejects invalid options before writes; valid writer behavior is covered | PASS: Plan 264-01 focused contract/help; Plan 264-02 deliberate golden write and parity; current `--check` invocation passes. |
| 4. Cheap checks precede browser/full suite; captures do not imply unmeasured pixel parity | PASS: ordered preflight passed before `MIX_ENV=test mix ci`; focused screenshots are current-state evidence only. All 20 UI-SPEC state considerations remain backstops (table below). |
| 5. Required CI passes on exact delivery head, with no unauthorized release actions | PASS: local and remote required gates passed on `8b18a0a9a6b6fc09ec9bac78ce11cf2013679a5e`. PR #384 remains open; no merge, tag, release, publication, or repository-setting change occurred. |

## Goal Verification Result

The GSD verifier returned `gaps_found` on 2026-11-19. Its blocking finding is the redundant mobile focus rule in the host-owned `app.css`; the same selector and declaration already exist in the library-owned template and generated stylesheet copies. Removing only the duplicate host rule is the scoped candidate fix. No source edit has been made after the phase's previously approved targeted revision; see `264-VERIFICATION.md` for the full report and current fingerprint.

## UI-SPEC State Considerations — Backstop Status

The 20 rows below remain unverified backstops. The focus/control and axe checks establish only their stated affordance and diagnostic assertions; they do not prove these content/loading/error states.

| # | Category | Element | Verification status |
|--:|----------|---------|---------------------|
| 1 | loading | Admin navigation links and active item | Backstop; no state-specific verification |
| 2 | error | Admin navigation links and active item | Backstop; no state-specific verification |
| 3 | overflow | Admin navigation links and active item | Backstop; no state-specific verification |
| 4 | long-text | Admin navigation links and active item | Backstop; no state-specific verification |
| 5 | loading | Admin scope-switch control | Backstop; no state-specific verification |
| 6 | error | Admin scope-switch control | Backstop; no state-specific verification |
| 7 | long-text | Admin scope-switch control | Backstop; no state-specific verification |
| 8 | empty | Admin branding color field | Backstop; no state-specific verification |
| 9 | loading | Admin branding color field | Backstop; no state-specific verification |
| 10 | error | Admin branding color field | Backstop; no state-specific verification |
| 11 | partial | Admin branding color field | Backstop; no state-specific verification |
| 12 | long-text | Admin branding color field | Backstop; no state-specific verification |
| 13 | empty | Admin command palette input and result list | Backstop; no state-specific verification |
| 14 | loading | Admin command palette input and result list | Backstop; no state-specific verification |
| 15 | error | Admin command palette input and result list | Backstop; no state-specific verification |
| 16 | populated | Admin command palette input and result list | Backstop; no state-specific verification |
| 17 | partial | Admin command palette input and result list | Backstop; no state-specific verification |
| 18 | overflow | Admin command palette input and result list | Backstop; no state-specific verification |
| 19 | zero-one-many | Admin command palette input and result list | Backstop; no state-specific verification |
| 20 | long-text | Admin command palette input and result list | Backstop; no state-specific verification |

## Requirement Probe

There are no Phase 264 requirement IDs (`phase_req_ids=null` from `init.execute-phase`), so the requirements-marking probe is intentionally skipped.

## Full Local Gate

| Attempt | Tested source SHA | Command / environment | Outcome | Elapsed |
|---------|-------------------|-----------------------|---------|--------:|
| 1 | `4a7cf1d5364fb1e8e43ecd8930546e79fbe441cb` | `MIX_ENV=test mix ci` in the restricted shell | FAIL: stale Phase 260 callback-shape assertion; Phase 235 network-isolated attestation helper could not start (`sandbox-exec: sandbox_apply: Operation not permitted`) | 25.770 s |
| 2 | `9d6a8c124bdf1b9bfa8fdd0b54a252dbbf8b1e49` | `MIX_ENV=test mix ci` with the existing network-isolated helper enabled | FAIL: stale Phase 230 callback-shape assertion | 61.292 s |
| 3 | `e921016a1bbc5028eb677c4c1480c4da0eddc19b` | `MIX_ENV=test mix ci` with the existing network-isolated helper enabled | PASS: CSS/token guards and full test leg passed; 3,529 tests, 0 failures (plus 69 threadline-guard tests, 0 failures) | 46.007 s |
| 4 | `4fd7036038fbac2d53d5d01e49dce6e8c7164ced` | `MIX_ENV=test mix ci` with the existing network-isolated helper enabled | PASS: CSS/token guards and full test leg passed; 3,546 tests, 0 failures, 12 skipped (28 excluded), plus 69 threadline-guard tests, 0 failures | 21.706 s |
| 5 | `8b18a0a9a6b6fc09ec9bac78ce11cf2013679a5e` | `HEX_HOME=/private/tmp/sigra-phase264-hex MIX_ENV=test mix ci` with the existing network-isolated helper enabled | PASS: full local CI gate exited 0 after the targeted UI and fixture cleanup revisions | recorded on final head |

The final passing tested head is `8b18a0a9a6b6fc09ec9bac78ce11cf2013679a5e`. The restricted shell denied an already network-isolated script; its focused Phase 235 contract passed after running with the permission required by macOS `sandbox-exec`. The two contract fixes only relax stale callback-parameter pins; the axe test title and untagged status remain enforced.

The manifest-gated GSD regression runner has no `workflow.test_command`, Makefile `test` target, or Justfile target for this Mix project, so its generic resolver would select `true` rather than execute tests. No redundant suite was launched: the final `MIX_ENV=test mix ci` run and required CI run above both passed on the exact same source SHA.

## Remote CI History

| Run | Tested head | Result | Diagnosis / follow-up |
|-----|-------------|--------|-----------------------|
| 44549106575 | `ae52b89f733196124847910b30280d9d4af080b4` | FAIL | Mobile full-page screenshot exceeded WebKit's image limit and the test selected desktop-only navigation; the passkey CDP body-read error also appeared. |
| 44554920198 | `f6ab2be69da74be982e43e8601d73af282ff0f4c` | FAIL | Mobile axe/control checks passed; the same Chromium CDP body-read error recurred, identifying a brittle test assertion. |
| 44557924012 | `4fd7036038fbac2d53d5d01e49dce6e8c7164ced` | PASS | All required CI jobs passed on the pre-review-fix head; superseded by exact-final-head run 44567427763. |
| 44567427763 | `8b18a0a9a6b6fc09ec9bac78ce11cf2013679a5e` | PASS | All required CI jobs passed after the targeted UI review and fixture cleanup revisions. |

### Auto-fixed Issues

**1. [Rule 1 - Bug] Updated stale axe test callback assertions**
- **Found during:** Task 2 full `mix ci` gate
- **Issue:** Phase 230 and Phase 260 regression contracts required the old `async ({ page })` signature after Plan 264-03 added Playwright's `testInfo` callback parameter, so both contracts failed despite the required axe test remaining present and untagged.
- **Fix:** Assert the stable full-page axe test title and callback prefix while allowing the optional `testInfo` parameter.
- **Files modified:** `test/sigra/planning/phase_230_design_gallery_split_test.exs`, `test/sigra/planning/phase_260_png_park_contract_test.exs`
- **Commits:** `9d6a8c124`, `e921016a1`
- **Verification:** Focused Phase 230 and Phase 260 contract files passed; final `MIX_ENV=test mix ci` passed.

## Validation Sign-Off

- [x] Tasks 264-01 through 264-03 have automated results recorded in their plan summaries.
- [x] Task 264-04 cheap checks ran before the full local gate.
- [x] Required local `MIX_ENV=test mix ci` passes and its tested source SHA/result/duration are recorded.
- [x] Required remote CI is green for the exact SHA recorded in `264-DELIVERY.json`.
- [x] No watch-mode flags were used; Playwright discovery did not start a browser or server.
- [x] Every plan task has an automated result or an explicit backstop disposition; the Nyquist audit found no missing task verification.
- [x] Security audit, UI review, and code review are recorded; phase goal verification ran.
- [ ] Phase goal verification passes before phase completion (current result: `gaps_found`).

## Validation Audit 2026-11-19

| Metric | Count |
|---|---|
| Gaps found | 4 |
| Resolved | 4 |
| Escalated | 0 |

## Phase 264 gap closure source preflight

- Source checkout: `/private/tmp/sigra-phase264-reconcile`; HEAD before the approved fix: `8b18a0a9a6b6fc09ec9bac78ce11cf2013679a5e`.
- Scope check: PASS. The only tracked delta is `test/example/priv/static/assets/css/app.css`, exactly `0 additions / 4 deletions`; the removed hunk is the duplicate `.sg-bottom-nav__item:focus-visible` block.
- Ownership/parity: PASS. The host rule is absent; the canonical rule remains exactly once; the example and install-golden CSS copies compare byte-for-byte with the canonical file; `git diff --check` passes.
- CSS conformance: PASS, `bash scripts/ci/admin-css-conformance.sh` (all three checks passed).
- Test discovery diagnostic: the original start-and-end-anchored leaf-title expression returned `Total: 0 tests` because Playwright matches the nested full title. The plan was corrected to the exact leaf-title suffix with a trailing anchor. `npx --no-install playwright test --list tests/admin-design.spec.ts --project=admin-design-chromium --grep 'Phase 264 mobile bottom navigation is Tab reachable$' --retries=0` PASS; Playwright lists the target test and its required setup test.
- Browser/server: not started. The next gate is isolated `cd test/example && mix precommit` in a detached disposable worktree.
- All 20 UI-SPEC backstops remain unverified.

## Example mix precommit isolation

- Command: `cd test/example && mix precommit` inside a disposable detached worktree at 8b18a0a9a6b6fc09ec9bac78ce11cf2013679a5e plus the authorized app.css patch.
- Exit status: 1
- Disposable worktree status before cleanup:

M  test/example/priv/static/assets/css/app.css
!! deps/
!! test/example/_build/
!! test/example/deps/
- Cleanup status: 0; temporary path absent: yes; worktree registration after prune: absent; SOURCE_ROOT status unchanged: yes
- SOURCE_ROOT status snapshot before:

 M test/example/priv/static/assets/css/app.css
?? deps
?? test/example/deps
?? test/example/priv/playwright/node_modules
!! _build/
!! test/example/_build/
!! test/example/priv/playwright/playwright-report/
!! test/example/priv/playwright/test-results/
!! tmp/
- SOURCE_ROOT status snapshot after:

 M test/example/priv/static/assets/css/app.css
?? deps
?? test/example/deps
?? test/example/priv/playwright/node_modules
!! _build/
!! test/example/_build/
!! test/example/priv/playwright/playwright-report/
!! test/example/priv/playwright/test-results/
!! tmp/

Full command output:

```text
==> mime
Compiling 1 file (.ex)
Generated mime app
==> x509
Compiling 24 files (.ex)
Generated x509 app
==> nimble_options
Compiling 3 files (.ex)
Generated nimble_options app
==> fine
Compiling 1 file (.ex)
Generated fine app
==> comeonin
Compiling 3 files (.ex)
Generated comeonin app
==> plug_crypto
Compiling 5 files (.ex)
Generated plug_crypto app
==> hpax
Compiling 4 files (.ex)
Generated hpax app
==> jose
Compiling 113 files (.erl)
Compiling 8 files (.ex)
Generated jose app
==> assent
Compiling 38 files (.ex)
Generated assent app
==> nimble_csv
Compiling 1 file (.ex)
Generated nimble_csv app
==> asn1_compiler
Compiling 1 file (.ex)
    warning: :asn1ct.compile/2 is undefined (module :asn1ct is not available or is yet to be defined)
    │
 74 │       :asn1ct.compile(to_charlist(input), options)
    │               ~
    │
    └─ lib/mix/tasks/compile.asn1.ex:74:15: Mix.Tasks.Compile.Asn1.run/1

Generated asn1_compiler app
==> elixir_make
Compiling 8 files (.ex)
Generated elixir_make app
==> argon2_elixir
mkdir -p /private/var/folders/f3/f0clj9rd2zb85n2c849wcsrc0000gn/T/sigra-phase264-precommit.sOIowT/worktree/test/example/_build/test/lib/argon2_elixir/priv
cc -g -O3 -pthread -Wall -I"/Users/jon/.asdf/installs/erlang/28.5/erts-16.4/include" -Iargon2/include -Iargon2/src -Ic_src -dynamiclib -undefined dynamic_lookup  argon2/src/argon2.c argon2/src/core.c argon2/src/blake2/blake2b.c argon2/src/thread.c argon2/src/encoding.c argon2/src/ref.c c_src/argon2_nif.c -o /private/var/folders/f3/f0clj9rd2zb85n2c849wcsrc0000gn/T/sigra-phase264-precommit.sOIowT/worktree/test/example/_build/test/lib/argon2_elixir/priv/argon2_nif.so
Compiling 3 files (.ex)
Generated argon2_elixir app
==> decimal
Compiling 4 files (.ex)
Generated decimal app
==> jason
Compiling 10 files (.ex)
Generated jason app
==> nimble_totp
Compiling 1 file (.ex)
Generated nimble_totp app
==> example
===> Analyzing applications...
===> Compiling unicode_util_compat
===> Analyzing applications...
===> Compiling idna
===> Analyzing applications...
===> Compiling telemetry
==> telemetry_metrics
Compiling 7 files (.ex)
Generated telemetry_metrics app
==> example
===> Analyzing applications...
===> Compiling telemetry_poller
==> thousand_island
Compiling 18 files (.ex)
Generated thousand_island app
==> db_connection
Compiling 18 files (.ex)
Generated db_connection app
==> ecto
Compiling 56 files (.ex)
Generated ecto app
==> flop
Compiling 17 files (.ex)
Generated flop app
==> cbor
Compiling 5 files (.ex)
Generated cbor app
==> wax_
Compiling 3 files (.erl)
Compiling 25 files (.ex)
Generated wax_ app
==> phoenix_html
Compiling 6 files (.ex)
Generated phoenix_html app
==> phoenix_template
Compiling 4 files (.ex)
Generated phoenix_template app
==> expo
Compiling 2 files (.erl)
Compiling 22 files (.ex)
Generated expo app
==> gettext
Compiling 18 files (.ex)
Generated gettext app
==> phoenix_pubsub
Compiling 12 files (.ex)
Generated phoenix_pubsub app
==> cloak
Compiling 14 files (.ex)
Generated cloak app
==> dns_cluster
Compiling 1 file (.ex)
Generated dns_cluster app
==> plug
Compiling 1 file (.erl)
Compiling 42 files (.ex)
Generated plug app
==> postgrex
Compiling 69 files (.ex)
Generated postgrex app
==> phoenix_ecto
Compiling 7 files (.ex)
Generated phoenix_ecto app
==> ecto_sql
Compiling 25 files (.ex)
Generated ecto_sql app
==> oban
Compiling 65 files (.ex)
Generated oban app
==> joken
Compiling 8 files (.ex)
Generated joken app
==> hammer
Compiling 11 files (.ex)
Generated hammer app
==> eqrcode
Compiling 10 files (.ex)
Generated eqrcode app
==> cc_precompiler
Compiling 3 files (.ex)
Generated cc_precompiler app
==> lazy_html
Compiling 3 files (.ex)
Generated lazy_html app
==> websock
Compiling 1 file (.ex)
Generated websock app
==> bandit
Compiling 54 files (.ex)
Generated bandit app
==> swoosh
Compiling 59 files (.ex)
Generated swoosh app
==> websock_adapter
Compiling 4 files (.ex)
Generated websock_adapter app
==> phoenix
Compiling 74 files (.ex)
Generated phoenix app
==> phoenix_live_view
Compiling 49 files (.ex)
Generated phoenix_live_view app
==> threadline
Compiling 83 files (.ex)
Generated threadline app
==> flop_phoenix
Compiling 6 files (.ex)
Generated flop_phoenix app
==> nimble_ownership
Compiling 2 files (.ex)
Generated nimble_ownership app
==> mox
Compiling 2 files (.ex)
Generated mox app
==> cloak_ecto
Compiling 23 files (.ex)
Generated cloak_ecto app
==> sigra
Compiling 161 files (.ex)
Generated sigra app
==> example
Compiling 79 files (.ex)
     warning: no route path for ExampleWeb.Router matches "/dev/mailbox"
     │
 133 │                   <a href={~p"/dev/mailbox"} class="vt-link">dev mailbox</a>).
     │                   ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
     │
     └─ lib/example_web/live/settings_live.ex:133: ExampleWeb.SettingsLive.render/1

Compilation failed due to warnings while using the --warnings-as-errors option
```

### Precommit failure diagnosis and cleanup follow-up

- `test/example/mix.exs` declares `preferred_envs: [precommit: :test]` and `precommit: ["compile --warnings-as-errors", "deps.unlock --unused", "format", "test"]`. The isolated run therefore stopped during its first compile before `deps.unlock`, formatting, or tests.
- The compile failed on the existing `/dev/mailbox` route warning in `test/example/lib/example_web/live/settings_live.ex:133`. The approved source diff changes only `app.css`; this route is outside scope. No source repair or retry was made.
- The EXIT trap removed the disposable directory and initially reported no worktree registration. A separate post-trap inspection found a stale Git administrative registration; `git worktree prune --verbose` removed it. A follow-up `git worktree list` check confirms the registration is absent and the temporary path is absent.
- Gate result: FAIL. Per the plan, no UAT server, browser run, local full CI gate, or PR update was started. The CSS deletion remains uncommitted in the product checkout. All 20 UI-SPEC backstops remain unverified.

## Separate example test-build route fix

- Root cause: the router adds `/dev/mailbox` only when `Application.compile_env(:example, :dev_routes)` is true. `SettingsLive` previously compiled `~p"/dev/mailbox"` unconditionally, so test builds warned about a route that intentionally does not exist there; the `precommit` alias promotes that warning to an error.
- TDD: a disposable test-only assertion failed before the fix because the pending-email banner exposed `/dev/mailbox` and had no inbox fallback. After the fix, the focused `settings_live_test.exs` suite passed (3 tests, 0 failures).
- Fix: commit `f2e8c62ad6412226610ab8ad228486eb595e5bf0` conditionally compiles the verified mailbox path only with dev routes enabled, and shows an inbox fallback otherwise. The CSS gap fix remains separate.
- Cheap checks: `mix format --check-formatted` passed for the changed LiveView and test; `MIX_ENV=dev mix compile --warnings-as-errors` passed; the test-build focused suite passed; `git diff --check` passed.
- Plan baseline updated to this prerequisite commit; PR #384 is expected to remain at its prior head `8b18a0a9a6b6fc09ec9bac78ce11cf2013679a5e` until the exact final SHA passes local verification.

## Example mix precommit isolation

- Command: `cd test/example && mix precommit` inside a disposable detached worktree at f2e8c62ad6412226610ab8ad228486eb595e5bf0 plus the authorized app.css patch.
- Exit status: 0
- Disposable worktree status before cleanup:

 M test/example/lib/example_web/components/admin_shell.ex
 M test/example/lib/example_web/components/demo_bar.ex
 M test/example/lib/example_web/components/layouts.ex
 M test/example/lib/example_web/components/org_switcher.ex
 M test/example/lib/example_web/controllers/page_html/home.html.heex
 M test/example/lib/example_web/controllers/reset_password_html.ex
 M test/example/lib/example_web/live/admin/design_gallery_live.ex
 M test/example/lib/example_web/live/invitation_accept_live.ex
 M test/example/lib/example_web/live/mfa_challenge_live.ex
 M test/example/lib/example_web/live/mfa_settings_live.ex
 M test/example/lib/example_web/live/registration_live.ex
 M test/example/lib/example_web/live/reset_password_live.ex
M  test/example/priv/static/assets/css/app.css
!! deps/
!! test/example/_build/
!! test/example/deps/
- Cleanup status: 0; temporary path absent: yes; worktree registration after prune: absent; SOURCE_ROOT status unchanged: yes
- SOURCE_ROOT status snapshot before:

 M test/example/priv/static/assets/css/app.css
?? deps
?? test/example/deps
?? test/example/priv/playwright/node_modules
!! _build/
!! test/example/_build/
!! test/example/priv/playwright/playwright-report/
!! test/example/priv/playwright/test-results/
!! tmp/
- SOURCE_ROOT status snapshot after:

 M test/example/priv/static/assets/css/app.css
?? deps
?? test/example/deps
?? test/example/priv/playwright/node_modules
!! _build/
!! test/example/_build/
!! test/example/priv/playwright/playwright-report/
!! test/example/priv/playwright/test-results/
!! tmp/

Full command output:

```text
==> mime
Compiling 1 file (.ex)
Generated mime app
==> x509
Compiling 24 files (.ex)
Generated x509 app
==> nimble_options
Compiling 3 files (.ex)
Generated nimble_options app
==> fine
Compiling 1 file (.ex)
Generated fine app
==> comeonin
Compiling 3 files (.ex)
Generated comeonin app
==> plug_crypto
Compiling 5 files (.ex)
Generated plug_crypto app
==> hpax
Compiling 4 files (.ex)
Generated hpax app
==> jose
Compiling 113 files (.erl)
Compiling 8 files (.ex)
Generated jose app
==> assent
Compiling 38 files (.ex)
Generated assent app
==> nimble_csv
Compiling 1 file (.ex)
Generated nimble_csv app
==> asn1_compiler
Compiling 1 file (.ex)
    warning: :asn1ct.compile/2 is undefined (module :asn1ct is not available or is yet to be defined)
    │
 74 │       :asn1ct.compile(to_charlist(input), options)
    │               ~
    │
    └─ lib/mix/tasks/compile.asn1.ex:74:15: Mix.Tasks.Compile.Asn1.run/1

Generated asn1_compiler app
==> elixir_make
Compiling 8 files (.ex)
Generated elixir_make app
==> argon2_elixir
mkdir -p /private/var/folders/f3/f0clj9rd2zb85n2c849wcsrc0000gn/T/sigra-phase264-precommit.c5s6WR/worktree/test/example/_build/test/lib/argon2_elixir/priv
cc -g -O3 -pthread -Wall -I"/Users/jon/.asdf/installs/erlang/28.5/erts-16.4/include" -Iargon2/include -Iargon2/src -Ic_src -dynamiclib -undefined dynamic_lookup  argon2/src/argon2.c argon2/src/core.c argon2/src/blake2/blake2b.c argon2/src/thread.c argon2/src/encoding.c argon2/src/ref.c c_src/argon2_nif.c -o /private/var/folders/f3/f0clj9rd2zb85n2c849wcsrc0000gn/T/sigra-phase264-precommit.c5s6WR/worktree/test/example/_build/test/lib/argon2_elixir/priv/argon2_nif.so
Compiling 3 files (.ex)
Generated argon2_elixir app
==> decimal
Compiling 4 files (.ex)
Generated decimal app
==> jason
Compiling 10 files (.ex)
Generated jason app
==> nimble_totp
Compiling 1 file (.ex)
Generated nimble_totp app
==> example
===> Analyzing applications...
===> Compiling unicode_util_compat
===> Analyzing applications...
===> Compiling idna
===> Analyzing applications...
===> Compiling telemetry
==> telemetry_metrics
Compiling 7 files (.ex)
Generated telemetry_metrics app
==> example
===> Analyzing applications...
===> Compiling telemetry_poller
==> thousand_island
Compiling 18 files (.ex)
Generated thousand_island app
==> db_connection
Compiling 18 files (.ex)
Generated db_connection app
==> ecto
Compiling 56 files (.ex)
Generated ecto app
==> flop
Compiling 17 files (.ex)
Generated flop app
==> cbor
Compiling 5 files (.ex)
Generated cbor app
==> wax_
Compiling 3 files (.erl)
Compiling 25 files (.ex)
Generated wax_ app
==> phoenix_html
Compiling 6 files (.ex)
Generated phoenix_html app
==> phoenix_template
Compiling 4 files (.ex)
Generated phoenix_template app
==> expo
Compiling 2 files (.erl)
Compiling 22 files (.ex)
Generated expo app
==> gettext
Compiling 18 files (.ex)
Generated gettext app
==> phoenix_pubsub
Compiling 12 files (.ex)
Generated phoenix_pubsub app
==> cloak
Compiling 14 files (.ex)
Generated cloak app
==> dns_cluster
Compiling 1 file (.ex)
Generated dns_cluster app
==> plug
Compiling 1 file (.erl)
Compiling 42 files (.ex)
Generated plug app
==> postgrex
Compiling 69 files (.ex)
Generated postgrex app
==> phoenix_ecto
Compiling 7 files (.ex)
Generated phoenix_ecto app
==> ecto_sql
Compiling 25 files (.ex)
Generated ecto_sql app
==> oban
Compiling 65 files (.ex)
Generated oban app
==> joken
Compiling 8 files (.ex)
Generated joken app
==> hammer
Compiling 11 files (.ex)
Generated hammer app
==> eqrcode
Compiling 10 files (.ex)
Generated eqrcode app
==> cc_precompiler
Compiling 3 files (.ex)
Generated cc_precompiler app
==> lazy_html
Compiling 3 files (.ex)
Generated lazy_html app
==> websock
Compiling 1 file (.ex)
Generated websock app
==> bandit
Compiling 54 files (.ex)
Generated bandit app
==> swoosh
Compiling 59 files (.ex)
Generated swoosh app
==> websock_adapter
Compiling 4 files (.ex)
Generated websock_adapter app
==> phoenix
Compiling 74 files (.ex)
Generated phoenix app
==> phoenix_live_view
Compiling 49 files (.ex)
Generated phoenix_live_view app
==> threadline
Compiling 83 files (.ex)
Generated threadline app
==> flop_phoenix
Compiling 6 files (.ex)
Generated flop_phoenix app
==> nimble_ownership
Compiling 2 files (.ex)
Generated nimble_ownership app
==> mox
Compiling 2 files (.ex)
Generated mox app
==> cloak_ecto
Compiling 23 files (.ex)
Generated cloak_ecto app
==> sigra
Compiling 161 files (.ex)
Generated sigra app
==> example
Compiling 79 files (.ex)
Generated example app
Running ExUnit with seed: 548440, max_cases: 36
Excluding tags: [:example_app]

........................................................................................................................................................................................18:35:02.372 [error] GenServer #PID<0.11905.0> terminating
** (ArgumentError) accept_invitation is not bound on branch=:revoked — Jetstream #907 structural defense. This event should not originate from a legitimate client.
    (example 0.1.0) lib/example_web/live/invitation_accept_live.ex:207: ExampleWeb.InvitationAcceptLive.handle_event/3
    (phoenix_live_view 1.1.28) lib/phoenix_live_view/channel.ex:530: anonymous fn/3 in Phoenix.LiveView.Channel.view_handle_event/3
    (telemetry 1.4.1) /private/var/folders/f3/f0clj9rd2zb85n2c849wcsrc0000gn/T/sigra-phase264-precommit.c5s6WR/worktree/test/example/deps/telemetry/src/telemetry.erl:359: :telemetry.span/3
    (phoenix_live_view 1.1.28) lib/phoenix_live_view/channel.ex:260: Phoenix.LiveView.Channel.handle_info/2
    (stdlib 7.3) gen_server.erl:2434: :gen_server.try_handle_info/3
    (stdlib 7.3) gen_server.erl:2420: :gen_server.handle_msg/3
    (stdlib 7.3) proc_lib.erl:333: :proc_lib.init_p_do_apply/3
Process Label: {Phoenix.LiveView, ExampleWeb.InvitationAcceptLive, "lv:phx-GOmWaJL--h_A7PlD"}
Last message: %Phoenix.Socket.Message{topic: "lv:phx-GOmWaJL--h_A7PlD", event: "event", payload: %{"event" => "accept_invitation", "type" => "click", "value" => %{}}, ref: "1", join_ref: 0}
....18:35:02.420 [error] GenServer #PID<0.11935.0> terminating
** (ArgumentError) accept_invitation is not bound on branch=:already_accepted — Jetstream #907 structural defense. This event should not originate from a legitimate client.
    (example 0.1.0) lib/example_web/live/invitation_accept_live.ex:207: ExampleWeb.InvitationAcceptLive.handle_event/3
    (phoenix_live_view 1.1.28) lib/phoenix_live_view/channel.ex:530: anonymous fn/3 in Phoenix.LiveView.Channel.view_handle_event/3
    (telemetry 1.4.1) /private/var/folders/f3/f0clj9rd2zb85n2c849wcsrc0000gn/T/sigra-phase264-precommit.c5s6WR/worktree/test/example/deps/telemetry/src/telemetry.erl:359: :telemetry.span/3
    (phoenix_live_view 1.1.28) lib/phoenix_live_view/channel.ex:260: Phoenix.LiveView.Channel.handle_info/2
    (stdlib 7.3) gen_server.erl:2434: :gen_server.try_handle_info/3
    (stdlib 7.3) gen_server.erl:2420: :gen_server.handle_msg/3
    (stdlib 7.3) proc_lib.erl:333: :proc_lib.init_p_do_apply/3
Process Label: {Phoenix.LiveView, ExampleWeb.InvitationAcceptLive, "lv:phx-GOmWaJXiGXRNFjaB"}
Last message: %Phoenix.Socket.Message{topic: "lv:phx-GOmWaJXiGXRNFjaB", event: "event", payload: %{"event" => "accept_invitation", "type" => "click", "value" => %{}}, ref: "1", join_ref: 0}
.18:35:02.433 [error] GenServer #PID<0.11942.0> terminating
** (ArgumentError) accept_invitation is not bound on branch=:mismatch — Jetstream #907 structural defense. This event should not originate from a legitimate client.
    (example 0.1.0) lib/example_web/live/invitation_accept_live.ex:207: ExampleWeb.InvitationAcceptLive.handle_event/3
    (phoenix_live_view 1.1.28) lib/phoenix_live_view/channel.ex:530: anonymous fn/3 in Phoenix.LiveView.Channel.view_handle_event/3
    (telemetry 1.4.1) /private/var/folders/f3/f0clj9rd2zb85n2c849wcsrc0000gn/T/sigra-phase264-precommit.c5s6WR/worktree/test/example/deps/telemetry/src/telemetry.erl:359: :telemetry.span/3
    (phoenix_live_view 1.1.28) lib/phoenix_live_view/channel.ex:260: Phoenix.LiveView.Channel.handle_info/2
    (stdlib 7.3) gen_server.erl:2434: :gen_server.try_handle_info/3
    (stdlib 7.3) gen_server.erl:2420: :gen_server.handle_msg/3
    (stdlib 7.3) proc_lib.erl:333: :proc_lib.init_p_do_apply/3
Process Label: {Phoenix.LiveView, ExampleWeb.InvitationAcceptLive, "lv:phx-GOmWaJaV3SUrXKqF"}
Last message: %Phoenix.Socket.Message{topic: "lv:phx-GOmWaJaV3SUrXKqF", event: "event", payload: %{"event" => "accept_invitation", "type" => "click", "value" => %{}}, ref: "1", join_ref: 0}
.....18:35:02.471 [error] GenServer #PID<0.11977.0> terminating
** (ArgumentError) accept_invitation is not bound on branch=:expired — Jetstream #907 structural defense. This event should not originate from a legitimate client.
    (example 0.1.0) lib/example_web/live/invitation_accept_live.ex:207: ExampleWeb.InvitationAcceptLive.handle_event/3
    (phoenix_live_view 1.1.28) lib/phoenix_live_view/channel.ex:530: anonymous fn/3 in Phoenix.LiveView.Channel.view_handle_event/3
    (telemetry 1.4.1) /private/var/folders/f3/f0clj9rd2zb85n2c849wcsrc0000gn/T/sigra-phase264-precommit.c5s6WR/worktree/test/example/deps/telemetry/src/telemetry.erl:359: :telemetry.span/3
    (phoenix_live_view 1.1.28) lib/phoenix_live_view/channel.ex:260: Phoenix.LiveView.Channel.handle_info/2
    (stdlib 7.3) gen_server.erl:2434: :gen_server.try_handle_info/3
    (stdlib 7.3) gen_server.erl:2420: :gen_server.handle_msg/3
    (stdlib 7.3) proc_lib.erl:333: :proc_lib.init_p_do_apply/3
Process Label: {Phoenix.LiveView, ExampleWeb.InvitationAcceptLive, "lv:phx-GOmWaJjuq8kbC6sF"}
Last message: %Phoenix.Socket.Message{topic: "lv:phx-GOmWaJjuq8kbC6sF", event: "event", payload: %{"event" => "accept_invitation", "type" => "click", "value" => %{}}, ref: "1", join_ref: 0}
.18:35:02.474 [error] GenServer #PID<0.11984.0> terminating
** (ArgumentError) accept_invitation is not bound on branch=:invalid — Jetstream #907 structural defense. This event should not originate from a legitimate client.
    (example 0.1.0) lib/example_web/live/invitation_accept_live.ex:207: ExampleWeb.InvitationAcceptLive.handle_event/3
    (phoenix_live_view 1.1.28) lib/phoenix_live_view/channel.ex:530: anonymous fn/3 in Phoenix.LiveView.Channel.view_handle_event/3
    (telemetry 1.4.1) /private/var/folders/f3/f0clj9rd2zb85n2c849wcsrc0000gn/T/sigra-phase264-precommit.c5s6WR/worktree/test/example/deps/telemetry/src/telemetry.erl:359: :telemetry.span/3
    (phoenix_live_view 1.1.28) lib/phoenix_live_view/channel.ex:260: Phoenix.LiveView.Channel.handle_info/2
    (stdlib 7.3) gen_server.erl:2434: :gen_server.try_handle_info/3
    (stdlib 7.3) gen_server.erl:2420: :gen_server.handle_msg/3
    (stdlib 7.3) proc_lib.erl:333: :proc_lib.init_p_do_apply/3
Process Label: {Phoenix.LiveView, ExampleWeb.InvitationAcceptLive, "lv:phx-GOmWaJkbJlh7RKuF"}
Last message: %Phoenix.Socket.Message{topic: "lv:phx-GOmWaJkbJlh7RKuF", event: "event", payload: %{"event" => "accept_invitation", "type" => "click", "value" => %{}}, ref: "1", join_ref: 0}
......
=== Demo Credentials ===
[admin]  admin@demo.tasklane.test  DemoAdmin1!SecurePass  (Admin — TOTP MFA, passkey display row, multi-org owner, rich audit trail)
[alice]  alice@demo.tasklane.test  AliceDemoPass1!  (Standard confirmed user — happy path login, Acme Corp member)
[bob]  bob@demo.tasklane.test  BobDemoPass1!Beta  (TOTP MFA enrolled — org owner (Beta Labs))
[carol]  carol@demo.tasklane.test  CarolDemoPass1!Github  (OAuth identity — GitHub-linked login (carol@demo.tasklane.test))
[dave]  dave@demo.tasklane.test  DaveDemoPass1!Locked  (Locked account — failed login attempts exhausted, unconfirmed)
[frank]  frank@demo.tasklane.test  FrankDemoPass1!Deleted  (Scheduled deletion — account marked for deletion)
[morgan]  morgan@demo.tasklane.test  MorganDemo1!OrgAdmin  (Org admin — Acme Corp admin, non-platform, org-scoped console)
[pat]  pat@demo.tasklane.test  PatDemoPass1!Passkey  (Passkey-only user — no MFA, passkey display row, demonstrates Passkeys pill on users index)
[grace]  grace@demo.tasklane.test  GraceDemoPass1!Acme  (Deletion-scheduled Acme member — demonstrates in-roster Deletion scheduled pill)
[zoe]  zoe@demo.tasklane.test  ZoeDemoPass1!Empty  (Zero-state user — confirmed, no MFA/passkey/identity/org/sessions/audit; drives empty panels on user detail)

=== Demo Credentials ===
[admin]  admin@demo.tasklane.test  DemoAdmin1!SecurePass  (Admin — TOTP MFA, passkey display row, multi-org owner, rich audit trail)
[alice]  alice@demo.tasklane.test  AliceDemoPass1!  (Standard confirmed user — happy path login, Acme Corp member)
[bob]  bob@demo.tasklane.test  BobDemoPass1!Beta  (TOTP MFA enrolled — org owner (Beta Labs))
[carol]  carol@demo.tasklane.test  CarolDemoPass1!Github  (OAuth identity — GitHub-linked login (carol@demo.tasklane.test))
[dave]  dave@demo.tasklane.test  DaveDemoPass1!Locked  (Locked account — failed login attempts exhausted, unconfirmed)
[frank]  frank@demo.tasklane.test  FrankDemoPass1!Deleted  (Scheduled deletion — account marked for deletion)
[morgan]  morgan@demo.tasklane.test  MorganDemo1!OrgAdmin  (Org admin — Acme Corp admin, non-platform, org-scoped console)
[pat]  pat@demo.tasklane.test  PatDemoPass1!Passkey  (Passkey-only user — no MFA, passkey display row, demonstrates Passkeys pill on users index)
[grace]  grace@demo.tasklane.test  GraceDemoPass1!Acme  (Deletion-scheduled Acme member — demonstrates in-roster Deletion scheduled pill)
[zoe]  zoe@demo.tasklane.test  ZoeDemoPass1!Empty  (Zero-state user — confirmed, no MFA/passkey/identity/org/sessions/audit; drives empty panels on user detail)
.
=== Demo Credentials ===
[admin]  admin@demo.tasklane.test  DemoAdmin1!SecurePass  (Admin — TOTP MFA, passkey display row, multi-org owner, rich audit trail)
[alice]  alice@demo.tasklane.test  AliceDemoPass1!  (Standard confirmed user — happy path login, Acme Corp member)
[bob]  bob@demo.tasklane.test  BobDemoPass1!Beta  (TOTP MFA enrolled — org owner (Beta Labs))
[carol]  carol@demo.tasklane.test  CarolDemoPass1!Github  (OAuth identity — GitHub-linked login (carol@demo.tasklane.test))
[dave]  dave@demo.tasklane.test  DaveDemoPass1!Locked  (Locked account — failed login attempts exhausted, unconfirmed)
[frank]  frank@demo.tasklane.test  FrankDemoPass1!Deleted  (Scheduled deletion — account marked for deletion)
[morgan]  morgan@demo.tasklane.test  MorganDemo1!OrgAdmin  (Org admin — Acme Corp admin, non-platform, org-scoped console)
[pat]  pat@demo.tasklane.test  PatDemoPass1!Passkey  (Passkey-only user — no MFA, passkey display row, demonstrates Passkeys pill on users index)
[grace]  grace@demo.tasklane.test  GraceDemoPass1!Acme  (Deletion-scheduled Acme member — demonstrates in-roster Deletion scheduled pill)
[zoe]  zoe@demo.tasklane.test  ZoeDemoPass1!Empty  (Zero-state user — confirmed, no MFA/passkey/identity/org/sessions/audit; drives empty panels on user detail)
.
=== Demo Credentials ===
[admin]  admin@demo.tasklane.test  DemoAdmin1!SecurePass  (Admin — TOTP MFA, passkey display row, multi-org owner, rich audit trail)
[alice]  alice@demo.tasklane.test  AliceDemoPass1!  (Standard confirmed user — happy path login, Acme Corp member)
[bob]  bob@demo.tasklane.test  BobDemoPass1!Beta  (TOTP MFA enrolled — org owner (Beta Labs))
[carol]  carol@demo.tasklane.test  CarolDemoPass1!Github  (OAuth identity — GitHub-linked login (carol@demo.tasklane.test))
[dave]  dave@demo.tasklane.test  DaveDemoPass1!Locked  (Locked account — failed login attempts exhausted, unconfirmed)
[frank]  frank@demo.tasklane.test  FrankDemoPass1!Deleted  (Scheduled deletion — account marked for deletion)
[morgan]  morgan@demo.tasklane.test  MorganDemo1!OrgAdmin  (Org admin — Acme Corp admin, non-platform, org-scoped console)
[pat]  pat@demo.tasklane.test  PatDemoPass1!Passkey  (Passkey-only user — no MFA, passkey display row, demonstrates Passkeys pill on users index)
[grace]  grace@demo.tasklane.test  GraceDemoPass1!Acme  (Deletion-scheduled Acme member — demonstrates in-roster Deletion scheduled pill)
[zoe]  zoe@demo.tasklane.test  ZoeDemoPass1!Empty  (Zero-state user — confirmed, no MFA/passkey/identity/org/sessions/audit; drives empty panels on user detail)
.
=== Demo Credentials ===
[admin]  admin@demo.tasklane.test  DemoAdmin1!SecurePass  (Admin — TOTP MFA, passkey display row, multi-org owner, rich audit trail)
[alice]  alice@demo.tasklane.test  AliceDemoPass1!  (Standard confirmed user — happy path login, Acme Corp member)
[bob]  bob@demo.tasklane.test  BobDemoPass1!Beta  (TOTP MFA enrolled — org owner (Beta Labs))
[carol]  carol@demo.tasklane.test  CarolDemoPass1!Github  (OAuth identity — GitHub-linked login (carol@demo.tasklane.test))
[dave]  dave@demo.tasklane.test  DaveDemoPass1!Locked  (Locked account — failed login attempts exhausted, unconfirmed)
[frank]  frank@demo.tasklane.test  FrankDemoPass1!Deleted  (Scheduled deletion — account marked for deletion)
[morgan]  morgan@demo.tasklane.test  MorganDemo1!OrgAdmin  (Org admin — Acme Corp admin, non-platform, org-scoped console)
[pat]  pat@demo.tasklane.test  PatDemoPass1!Passkey  (Passkey-only user — no MFA, passkey display row, demonstrates Passkeys pill on users index)
[grace]  grace@demo.tasklane.test  GraceDemoPass1!Acme  (Deletion-scheduled Acme member — demonstrates in-roster Deletion scheduled pill)
[zoe]  zoe@demo.tasklane.test  ZoeDemoPass1!Empty  (Zero-state user — confirmed, no MFA/passkey/identity/org/sessions/audit; drives empty panels on user detail)
.
=== Demo Credentials ===
[admin]  admin@demo.tasklane.test  DemoAdmin1!SecurePass  (Admin — TOTP MFA, passkey display row, multi-org owner, rich audit trail)
[alice]  alice@demo.tasklane.test  AliceDemoPass1!  (Standard confirmed user — happy path login, Acme Corp member)
[bob]  bob@demo.tasklane.test  BobDemoPass1!Beta  (TOTP MFA enrolled — org owner (Beta Labs))
[carol]  carol@demo.tasklane.test  CarolDemoPass1!Github  (OAuth identity — GitHub-linked login (carol@demo.tasklane.test))
[dave]  dave@demo.tasklane.test  DaveDemoPass1!Locked  (Locked account — failed login attempts exhausted, unconfirmed)
[frank]  frank@demo.tasklane.test  FrankDemoPass1!Deleted  (Scheduled deletion — account marked for deletion)
[morgan]  morgan@demo.tasklane.test  MorganDemo1!OrgAdmin  (Org admin — Acme Corp admin, non-platform, org-scoped console)
[pat]  pat@demo.tasklane.test  PatDemoPass1!Passkey  (Passkey-only user — no MFA, passkey display row, demonstrates Passkeys pill on users index)
[grace]  grace@demo.tasklane.test  GraceDemoPass1!Acme  (Deletion-scheduled Acme member — demonstrates in-roster Deletion scheduled pill)
[zoe]  zoe@demo.tasklane.test  ZoeDemoPass1!Empty  (Zero-state user — confirmed, no MFA/passkey/identity/org/sessions/audit; drives empty panels on user detail)
.
=== Demo Credentials ===
[admin]  admin@demo.tasklane.test  DemoAdmin1!SecurePass  (Admin — TOTP MFA, passkey display row, multi-org owner, rich audit trail)
[alice]  alice@demo.tasklane.test  AliceDemoPass1!  (Standard confirmed user — happy path login, Acme Corp member)
[bob]  bob@demo.tasklane.test  BobDemoPass1!Beta  (TOTP MFA enrolled — org owner (Beta Labs))
[carol]  carol@demo.tasklane.test  CarolDemoPass1!Github  (OAuth identity — GitHub-linked login (carol@demo.tasklane.test))
[dave]  dave@demo.tasklane.test  DaveDemoPass1!Locked  (Locked account — failed login attempts exhausted, unconfirmed)
[frank]  frank@demo.tasklane.test  FrankDemoPass1!Deleted  (Scheduled deletion — account marked for deletion)
[morgan]  morgan@demo.tasklane.test  MorganDemo1!OrgAdmin  (Org admin — Acme Corp admin, non-platform, org-scoped console)
[pat]  pat@demo.tasklane.test  PatDemoPass1!Passkey  (Passkey-only user — no MFA, passkey display row, demonstrates Passkeys pill on users index)
[grace]  grace@demo.tasklane.test  GraceDemoPass1!Acme  (Deletion-scheduled Acme member — demonstrates in-roster Deletion scheduled pill)
[zoe]  zoe@demo.tasklane.test  ZoeDemoPass1!Empty  (Zero-state user — confirmed, no MFA/passkey/identity/org/sessions/audit; drives empty panels on user detail)
.
=== Demo Credentials ===
[admin]  admin@demo.tasklane.test  DemoAdmin1!SecurePass  (Admin — TOTP MFA, passkey display row, multi-org owner, rich audit trail)
[alice]  alice@demo.tasklane.test  AliceDemoPass1!  (Standard confirmed user — happy path login, Acme Corp member)
[bob]  bob@demo.tasklane.test  BobDemoPass1!Beta  (TOTP MFA enrolled — org owner (Beta Labs))
[carol]  carol@demo.tasklane.test  CarolDemoPass1!Github  (OAuth identity — GitHub-linked login (carol@demo.tasklane.test))
[dave]  dave@demo.tasklane.test  DaveDemoPass1!Locked  (Locked account — failed login attempts exhausted, unconfirmed)
[frank]  frank@demo.tasklane.test  FrankDemoPass1!Deleted  (Scheduled deletion — account marked for deletion)
[morgan]  morgan@demo.tasklane.test  MorganDemo1!OrgAdmin  (Org admin — Acme Corp admin, non-platform, org-scoped console)
[pat]  pat@demo.tasklane.test  PatDemoPass1!Passkey  (Passkey-only user — no MFA, passkey display row, demonstrates Passkeys pill on users index)
[grace]  grace@demo.tasklane.test  GraceDemoPass1!Acme  (Deletion-scheduled Acme member — demonstrates in-roster Deletion scheduled pill)
[zoe]  zoe@demo.tasklane.test  ZoeDemoPass1!Empty  (Zero-state user — confirmed, no MFA/passkey/identity/org/sessions/audit; drives empty panels on user detail)
.
=== Demo Credentials ===
[admin]  admin@demo.tasklane.test  DemoAdmin1!SecurePass  (Admin — TOTP MFA, passkey display row, multi-org owner, rich audit trail)
[alice]  alice@demo.tasklane.test  AliceDemoPass1!  (Standard confirmed user — happy path login, Acme Corp member)
[bob]  bob@demo.tasklane.test  BobDemoPass1!Beta  (TOTP MFA enrolled — org owner (Beta Labs))
[carol]  carol@demo.tasklane.test  CarolDemoPass1!Github  (OAuth identity — GitHub-linked login (carol@demo.tasklane.test))
[dave]  dave@demo.tasklane.test  DaveDemoPass1!Locked  (Locked account — failed login attempts exhausted, unconfirmed)
[frank]  frank@demo.tasklane.test  FrankDemoPass1!Deleted  (Scheduled deletion — account marked for deletion)
[morgan]  morgan@demo.tasklane.test  MorganDemo1!OrgAdmin  (Org admin — Acme Corp admin, non-platform, org-scoped console)
[pat]  pat@demo.tasklane.test  PatDemoPass1!Passkey  (Passkey-only user — no MFA, passkey display row, demonstrates Passkeys pill on users index)
[grace]  grace@demo.tasklane.test  GraceDemoPass1!Acme  (Deletion-scheduled Acme member — demonstrates in-roster Deletion scheduled pill)
[zoe]  zoe@demo.tasklane.test  ZoeDemoPass1!Empty  (Zero-state user — confirmed, no MFA/passkey/identity/org/sessions/audit; drives empty panels on user detail)
.
=== Demo Credentials ===
[admin]  admin@demo.tasklane.test  DemoAdmin1!SecurePass  (Admin — TOTP MFA, passkey display row, multi-org owner, rich audit trail)
[alice]  alice@demo.tasklane.test  AliceDemoPass1!  (Standard confirmed user — happy path login, Acme Corp member)
[bob]  bob@demo.tasklane.test  BobDemoPass1!Beta  (TOTP MFA enrolled — org owner (Beta Labs))
[carol]  carol@demo.tasklane.test  CarolDemoPass1!Github  (OAuth identity — GitHub-linked login (carol@demo.tasklane.test))
[dave]  dave@demo.tasklane.test  DaveDemoPass1!Locked  (Locked account — failed login attempts exhausted, unconfirmed)
[frank]  frank@demo.tasklane.test  FrankDemoPass1!Deleted  (Scheduled deletion — account marked for deletion)
[morgan]  morgan@demo.tasklane.test  MorganDemo1!OrgAdmin  (Org admin — Acme Corp admin, non-platform, org-scoped console)
[pat]  pat@demo.tasklane.test  PatDemoPass1!Passkey  (Passkey-only user — no MFA, passkey display row, demonstrates Passkeys pill on users index)
[grace]  grace@demo.tasklane.test  GraceDemoPass1!Acme  (Deletion-scheduled Acme member — demonstrates in-roster Deletion scheduled pill)
[zoe]  zoe@demo.tasklane.test  ZoeDemoPass1!Empty  (Zero-state user — confirmed, no MFA/passkey/identity/org/sessions/audit; drives empty panels on user detail)
.
=== Demo Credentials ===
[admin]  admin@demo.tasklane.test  DemoAdmin1!SecurePass  (Admin — TOTP MFA, passkey display row, multi-org owner, rich audit trail)
[alice]  alice@demo.tasklane.test  AliceDemoPass1!  (Standard confirmed user — happy path login, Acme Corp member)
[bob]  bob@demo.tasklane.test  BobDemoPass1!Beta  (TOTP MFA enrolled — org owner (Beta Labs))
[carol]  carol@demo.tasklane.test  CarolDemoPass1!Github  (OAuth identity — GitHub-linked login (carol@demo.tasklane.test))
[dave]  dave@demo.tasklane.test  DaveDemoPass1!Locked  (Locked account — failed login attempts exhausted, unconfirmed)
[frank]  frank@demo.tasklane.test  FrankDemoPass1!Deleted  (Scheduled deletion — account marked for deletion)
[morgan]  morgan@demo.tasklane.test  MorganDemo1!OrgAdmin  (Org admin — Acme Corp admin, non-platform, org-scoped console)
[pat]  pat@demo.tasklane.test  PatDemoPass1!Passkey  (Passkey-only user — no MFA, passkey display row, demonstrates Passkeys pill on users index)
[grace]  grace@demo.tasklane.test  GraceDemoPass1!Acme  (Deletion-scheduled Acme member — demonstrates in-roster Deletion scheduled pill)
[zoe]  zoe@demo.tasklane.test  ZoeDemoPass1!Empty  (Zero-state user — confirmed, no MFA/passkey/identity/org/sessions/audit; drives empty panels on user detail)
.
=== Demo Credentials ===
[admin]  admin@demo.tasklane.test  DemoAdmin1!SecurePass  (Admin — TOTP MFA, passkey display row, multi-org owner, rich audit trail)
[alice]  alice@demo.tasklane.test  AliceDemoPass1!  (Standard confirmed user — happy path login, Acme Corp member)
[bob]  bob@demo.tasklane.test  BobDemoPass1!Beta  (TOTP MFA enrolled — org owner (Beta Labs))
[carol]  carol@demo.tasklane.test  CarolDemoPass1!Github  (OAuth identity — GitHub-linked login (carol@demo.tasklane.test))
[dave]  dave@demo.tasklane.test  DaveDemoPass1!Locked  (Locked account — failed login attempts exhausted, unconfirmed)
[frank]  frank@demo.tasklane.test  FrankDemoPass1!Deleted  (Scheduled deletion — account marked for deletion)
[morgan]  morgan@demo.tasklane.test  MorganDemo1!OrgAdmin  (Org admin — Acme Corp admin, non-platform, org-scoped console)
[pat]  pat@demo.tasklane.test  PatDemoPass1!Passkey  (Passkey-only user — no MFA, passkey display row, demonstrates Passkeys pill on users index)
[grace]  grace@demo.tasklane.test  GraceDemoPass1!Acme  (Deletion-scheduled Acme member — demonstrates in-roster Deletion scheduled pill)
[zoe]  zoe@demo.tasklane.test  ZoeDemoPass1!Empty  (Zero-state user — confirmed, no MFA/passkey/identity/org/sessions/audit; drives empty panels on user detail)
.
=== Demo Credentials ===
[admin]  admin@demo.tasklane.test  DemoAdmin1!SecurePass  (Admin — TOTP MFA, passkey display row, multi-org owner, rich audit trail)
[alice]  alice@demo.tasklane.test  AliceDemoPass1!  (Standard confirmed user — happy path login, Acme Corp member)
[bob]  bob@demo.tasklane.test  BobDemoPass1!Beta  (TOTP MFA enrolled — org owner (Beta Labs))
[carol]  carol@demo.tasklane.test  CarolDemoPass1!Github  (OAuth identity — GitHub-linked login (carol@demo.tasklane.test))
[dave]  dave@demo.tasklane.test  DaveDemoPass1!Locked  (Locked account — failed login attempts exhausted, unconfirmed)
[frank]  frank@demo.tasklane.test  FrankDemoPass1!Deleted  (Scheduled deletion — account marked for deletion)
[morgan]  morgan@demo.tasklane.test  MorganDemo1!OrgAdmin  (Org admin — Acme Corp admin, non-platform, org-scoped console)
[pat]  pat@demo.tasklane.test  PatDemoPass1!Passkey  (Passkey-only user — no MFA, passkey display row, demonstrates Passkeys pill on users index)
[grace]  grace@demo.tasklane.test  GraceDemoPass1!Acme  (Deletion-scheduled Acme member — demonstrates in-roster Deletion scheduled pill)
[zoe]  zoe@demo.tasklane.test  ZoeDemoPass1!Empty  (Zero-state user — confirmed, no MFA/passkey/identity/org/sessions/audit; drives empty panels on user detail)
.
=== Demo Credentials ===
[admin]  admin@demo.tasklane.test  DemoAdmin1!SecurePass  (Admin — TOTP MFA, passkey display row, multi-org owner, rich audit trail)
[alice]  alice@demo.tasklane.test  AliceDemoPass1!  (Standard confirmed user — happy path login, Acme Corp member)
[bob]  bob@demo.tasklane.test  BobDemoPass1!Beta  (TOTP MFA enrolled — org owner (Beta Labs))
[carol]  carol@demo.tasklane.test  CarolDemoPass1!Github  (OAuth identity — GitHub-linked login (carol@demo.tasklane.test))
[dave]  dave@demo.tasklane.test  DaveDemoPass1!Locked  (Locked account — failed login attempts exhausted, unconfirmed)
[frank]  frank@demo.tasklane.test  FrankDemoPass1!Deleted  (Scheduled deletion — account marked for deletion)
[morgan]  morgan@demo.tasklane.test  MorganDemo1!OrgAdmin  (Org admin — Acme Corp admin, non-platform, org-scoped console)
[pat]  pat@demo.tasklane.test  PatDemoPass1!Passkey  (Passkey-only user — no MFA, passkey display row, demonstrates Passkeys pill on users index)
[grace]  grace@demo.tasklane.test  GraceDemoPass1!Acme  (Deletion-scheduled Acme member — demonstrates in-roster Deletion scheduled pill)
[zoe]  zoe@demo.tasklane.test  ZoeDemoPass1!Empty  (Zero-state user — confirmed, no MFA/passkey/identity/org/sessions/audit; drives empty panels on user detail)
.
=== Demo Credentials ===
[admin]  admin@demo.tasklane.test  DemoAdmin1!SecurePass  (Admin — TOTP MFA, passkey display row, multi-org owner, rich audit trail)
[alice]  alice@demo.tasklane.test  AliceDemoPass1!  (Standard confirmed user — happy path login, Acme Corp member)
[bob]  bob@demo.tasklane.test  BobDemoPass1!Beta  (TOTP MFA enrolled — org owner (Beta Labs))
[carol]  carol@demo.tasklane.test  CarolDemoPass1!Github  (OAuth identity — GitHub-linked login (carol@demo.tasklane.test))
[dave]  dave@demo.tasklane.test  DaveDemoPass1!Locked  (Locked account — failed login attempts exhausted, unconfirmed)
[frank]  frank@demo.tasklane.test  FrankDemoPass1!Deleted  (Scheduled deletion — account marked for deletion)
[morgan]  morgan@demo.tasklane.test  MorganDemo1!OrgAdmin  (Org admin — Acme Corp admin, non-platform, org-scoped console)
[pat]  pat@demo.tasklane.test  PatDemoPass1!Passkey  (Passkey-only user — no MFA, passkey display row, demonstrates Passkeys pill on users index)
[grace]  grace@demo.tasklane.test  GraceDemoPass1!Acme  (Deletion-scheduled Acme member — demonstrates in-roster Deletion scheduled pill)
[zoe]  zoe@demo.tasklane.test  ZoeDemoPass1!Empty  (Zero-state user — confirmed, no MFA/passkey/identity/org/sessions/audit; drives empty panels on user detail)
.
=== Demo Credentials ===
[admin]  admin@demo.tasklane.test  DemoAdmin1!SecurePass  (Admin — TOTP MFA, passkey display row, multi-org owner, rich audit trail)
[alice]  alice@demo.tasklane.test  AliceDemoPass1!  (Standard confirmed user — happy path login, Acme Corp member)
[bob]  bob@demo.tasklane.test  BobDemoPass1!Beta  (TOTP MFA enrolled — org owner (Beta Labs))
[carol]  carol@demo.tasklane.test  CarolDemoPass1!Github  (OAuth identity — GitHub-linked login (carol@demo.tasklane.test))
[dave]  dave@demo.tasklane.test  DaveDemoPass1!Locked  (Locked account — failed login attempts exhausted, unconfirmed)
[frank]  frank@demo.tasklane.test  FrankDemoPass1!Deleted  (Scheduled deletion — account marked for deletion)
[morgan]  morgan@demo.tasklane.test  MorganDemo1!OrgAdmin  (Org admin — Acme Corp admin, non-platform, org-scoped console)
[pat]  pat@demo.tasklane.test  PatDemoPass1!Passkey  (Passkey-only user — no MFA, passkey display row, demonstrates Passkeys pill on users index)
[grace]  grace@demo.tasklane.test  GraceDemoPass1!Acme  (Deletion-scheduled Acme member — demonstrates in-roster Deletion scheduled pill)
[zoe]  zoe@demo.tasklane.test  ZoeDemoPass1!Empty  (Zero-state user — confirmed, no MFA/passkey/identity/org/sessions/audit; drives empty panels on user detail)
.
=== Demo Credentials ===
[admin]  admin@demo.tasklane.test  DemoAdmin1!SecurePass  (Admin — TOTP MFA, passkey display row, multi-org owner, rich audit trail)
[alice]  alice@demo.tasklane.test  AliceDemoPass1!  (Standard confirmed user — happy path login, Acme Corp member)
[bob]  bob@demo.tasklane.test  BobDemoPass1!Beta  (TOTP MFA enrolled — org owner (Beta Labs))
[carol]  carol@demo.tasklane.test  CarolDemoPass1!Github  (OAuth identity — GitHub-linked login (carol@demo.tasklane.test))
[dave]  dave@demo.tasklane.test  DaveDemoPass1!Locked  (Locked account — failed login attempts exhausted, unconfirmed)
[frank]  frank@demo.tasklane.test  FrankDemoPass1!Deleted  (Scheduled deletion — account marked for deletion)
[morgan]  morgan@demo.tasklane.test  MorganDemo1!OrgAdmin  (Org admin — Acme Corp admin, non-platform, org-scoped console)
[pat]  pat@demo.tasklane.test  PatDemoPass1!Passkey  (Passkey-only user — no MFA, passkey display row, demonstrates Passkeys pill on users index)
[grace]  grace@demo.tasklane.test  GraceDemoPass1!Acme  (Deletion-scheduled Acme member — demonstrates in-roster Deletion scheduled pill)
[zoe]  zoe@demo.tasklane.test  ZoeDemoPass1!Empty  (Zero-state user — confirmed, no MFA/passkey/identity/org/sessions/audit; drives empty panels on user detail)
.
=== Demo Credentials ===
[admin]  admin@demo.tasklane.test  DemoAdmin1!SecurePass  (Admin — TOTP MFA, passkey display row, multi-org owner, rich audit trail)
[alice]  alice@demo.tasklane.test  AliceDemoPass1!  (Standard confirmed user — happy path login, Acme Corp member)
[bob]  bob@demo.tasklane.test  BobDemoPass1!Beta  (TOTP MFA enrolled — org owner (Beta Labs))
[carol]  carol@demo.tasklane.test  CarolDemoPass1!Github  (OAuth identity — GitHub-linked login (carol@demo.tasklane.test))
[dave]  dave@demo.tasklane.test  DaveDemoPass1!Locked  (Locked account — failed login attempts exhausted, unconfirmed)
[frank]  frank@demo.tasklane.test  FrankDemoPass1!Deleted  (Scheduled deletion — account marked for deletion)
[morgan]  morgan@demo.tasklane.test  MorganDemo1!OrgAdmin  (Org admin — Acme Corp admin, non-platform, org-scoped console)
[pat]  pat@demo.tasklane.test  PatDemoPass1!Passkey  (Passkey-only user — no MFA, passkey display row, demonstrates Passkeys pill on users index)
[grace]  grace@demo.tasklane.test  GraceDemoPass1!Acme  (Deletion-scheduled Acme member — demonstrates in-roster Deletion scheduled pill)
[zoe]  zoe@demo.tasklane.test  ZoeDemoPass1!Empty  (Zero-state user — confirmed, no MFA/passkey/identity/org/sessions/audit; drives empty panels on user detail)

=== Demo Credentials ===
[admin]  admin@demo.tasklane.test  DemoAdmin1!SecurePass  (Admin — TOTP MFA, passkey display row, multi-org owner, rich audit trail)
[alice]  alice@demo.tasklane.test  AliceDemoPass1!  (Standard confirmed user — happy path login, Acme Corp member)
[bob]  bob@demo.tasklane.test  BobDemoPass1!Beta  (TOTP MFA enrolled — org owner (Beta Labs))
[carol]  carol@demo.tasklane.test  CarolDemoPass1!Github  (OAuth identity — GitHub-linked login (carol@demo.tasklane.test))
[dave]  dave@demo.tasklane.test  DaveDemoPass1!Locked  (Locked account — failed login attempts exhausted, unconfirmed)
[frank]  frank@demo.tasklane.test  FrankDemoPass1!Deleted  (Scheduled deletion — account marked for deletion)
[morgan]  morgan@demo.tasklane.test  MorganDemo1!OrgAdmin  (Org admin — Acme Corp admin, non-platform, org-scoped console)
[pat]  pat@demo.tasklane.test  PatDemoPass1!Passkey  (Passkey-only user — no MFA, passkey display row, demonstrates Passkeys pill on users index)
[grace]  grace@demo.tasklane.test  GraceDemoPass1!Acme  (Deletion-scheduled Acme member — demonstrates in-roster Deletion scheduled pill)
[zoe]  zoe@demo.tasklane.test  ZoeDemoPass1!Empty  (Zero-state user — confirmed, no MFA/passkey/identity/org/sessions/audit; drives empty panels on user detail)
.
=== Demo Credentials ===
[admin]  admin@demo.tasklane.test  DemoAdmin1!SecurePass  (Admin — TOTP MFA, passkey display row, multi-org owner, rich audit trail)
[alice]  alice@demo.tasklane.test  AliceDemoPass1!  (Standard confirmed user — happy path login, Acme Corp member)
[bob]  bob@demo.tasklane.test  BobDemoPass1!Beta  (TOTP MFA enrolled — org owner (Beta Labs))
[carol]  carol@demo.tasklane.test  CarolDemoPass1!Github  (OAuth identity — GitHub-linked login (carol@demo.tasklane.test))
[dave]  dave@demo.tasklane.test  DaveDemoPass1!Locked  (Locked account — failed login attempts exhausted, unconfirmed)
[frank]  frank@demo.tasklane.test  FrankDemoPass1!Deleted  (Scheduled deletion — account marked for deletion)
[morgan]  morgan@demo.tasklane.test  MorganDemo1!OrgAdmin  (Org admin — Acme Corp admin, non-platform, org-scoped console)
[pat]  pat@demo.tasklane.test  PatDemoPass1!Passkey  (Passkey-only user — no MFA, passkey display row, demonstrates Passkeys pill on users index)
[grace]  grace@demo.tasklane.test  GraceDemoPass1!Acme  (Deletion-scheduled Acme member — demonstrates in-roster Deletion scheduled pill)
[zoe]  zoe@demo.tasklane.test  ZoeDemoPass1!Empty  (Zero-state user — confirmed, no MFA/passkey/identity/org/sessions/audit; drives empty panels on user detail)
.
=== Demo Credentials ===
[admin]  admin@demo.tasklane.test  DemoAdmin1!SecurePass  (Admin — TOTP MFA, passkey display row, multi-org owner, rich audit trail)
[alice]  alice@demo.tasklane.test  AliceDemoPass1!  (Standard confirmed user — happy path login, Acme Corp member)
[bob]  bob@demo.tasklane.test  BobDemoPass1!Beta  (TOTP MFA enrolled — org owner (Beta Labs))
[carol]  carol@demo.tasklane.test  CarolDemoPass1!Github  (OAuth identity — GitHub-linked login (carol@demo.tasklane.test))
[dave]  dave@demo.tasklane.test  DaveDemoPass1!Locked  (Locked account — failed login attempts exhausted, unconfirmed)
[frank]  frank@demo.tasklane.test  FrankDemoPass1!Deleted  (Scheduled deletion — account marked for deletion)
[morgan]  morgan@demo.tasklane.test  MorganDemo1!OrgAdmin  (Org admin — Acme Corp admin, non-platform, org-scoped console)
[pat]  pat@demo.tasklane.test  PatDemoPass1!Passkey  (Passkey-only user — no MFA, passkey display row, demonstrates Passkeys pill on users index)
[grace]  grace@demo.tasklane.test  GraceDemoPass1!Acme  (Deletion-scheduled Acme member — demonstrates in-roster Deletion scheduled pill)
[zoe]  zoe@demo.tasklane.test  ZoeDemoPass1!Empty  (Zero-state user — confirmed, no MFA/passkey/identity/org/sessions/audit; drives empty panels on user detail)
.
=== Demo Credentials ===
[admin]  admin@demo.tasklane.test  DemoAdmin1!SecurePass  (Admin — TOTP MFA, passkey display row, multi-org owner, rich audit trail)
[alice]  alice@demo.tasklane.test  AliceDemoPass1!  (Standard confirmed user — happy path login, Acme Corp member)
[bob]  bob@demo.tasklane.test  BobDemoPass1!Beta  (TOTP MFA enrolled — org owner (Beta Labs))
[carol]  carol@demo.tasklane.test  CarolDemoPass1!Github  (OAuth identity — GitHub-linked login (carol@demo.tasklane.test))
[dave]  dave@demo.tasklane.test  DaveDemoPass1!Locked  (Locked account — failed login attempts exhausted, unconfirmed)
[frank]  frank@demo.tasklane.test  FrankDemoPass1!Deleted  (Scheduled deletion — account marked for deletion)
[morgan]  morgan@demo.tasklane.test  MorganDemo1!OrgAdmin  (Org admin — Acme Corp admin, non-platform, org-scoped console)
[pat]  pat@demo.tasklane.test  PatDemoPass1!Passkey  (Passkey-only user — no MFA, passkey display row, demonstrates Passkeys pill on users index)
[grace]  grace@demo.tasklane.test  GraceDemoPass1!Acme  (Deletion-scheduled Acme member — demonstrates in-roster Deletion scheduled pill)
[zoe]  zoe@demo.tasklane.test  ZoeDemoPass1!Empty  (Zero-state user — confirmed, no MFA/passkey/identity/org/sessions/audit; drives empty panels on user detail)
.
=== Demo Credentials ===
[admin]  admin@demo.tasklane.test  DemoAdmin1!SecurePass  (Admin — TOTP MFA, passkey display row, multi-org owner, rich audit trail)
[alice]  alice@demo.tasklane.test  AliceDemoPass1!  (Standard confirmed user — happy path login, Acme Corp member)
[bob]  bob@demo.tasklane.test  BobDemoPass1!Beta  (TOTP MFA enrolled — org owner (Beta Labs))
[carol]  carol@demo.tasklane.test  CarolDemoPass1!Github  (OAuth identity — GitHub-linked login (carol@demo.tasklane.test))
[dave]  dave@demo.tasklane.test  DaveDemoPass1!Locked  (Locked account — failed login attempts exhausted, unconfirmed)
[frank]  frank@demo.tasklane.test  FrankDemoPass1!Deleted  (Scheduled deletion — account marked for deletion)
[morgan]  morgan@demo.tasklane.test  MorganDemo1!OrgAdmin  (Org admin — Acme Corp admin, non-platform, org-scoped console)
[pat]  pat@demo.tasklane.test  PatDemoPass1!Passkey  (Passkey-only user — no MFA, passkey display row, demonstrates Passkeys pill on users index)
[grace]  grace@demo.tasklane.test  GraceDemoPass1!Acme  (Deletion-scheduled Acme member — demonstrates in-roster Deletion scheduled pill)
[zoe]  zoe@demo.tasklane.test  ZoeDemoPass1!Empty  (Zero-state user — confirmed, no MFA/passkey/identity/org/sessions/audit; drives empty panels on user detail)
.
=== Demo Credentials ===
[admin]  admin@demo.tasklane.test  DemoAdmin1!SecurePass  (Admin — TOTP MFA, passkey display row, multi-org owner, rich audit trail)
[alice]  alice@demo.tasklane.test  AliceDemoPass1!  (Standard confirmed user — happy path login, Acme Corp member)
[bob]  bob@demo.tasklane.test  BobDemoPass1!Beta  (TOTP MFA enrolled — org owner (Beta Labs))
[carol]  carol@demo.tasklane.test  CarolDemoPass1!Github  (OAuth identity — GitHub-linked login (carol@demo.tasklane.test))
[dave]  dave@demo.tasklane.test  DaveDemoPass1!Locked  (Locked account — failed login attempts exhausted, unconfirmed)
[frank]  frank@demo.tasklane.test  FrankDemoPass1!Deleted  (Scheduled deletion — account marked for deletion)
[morgan]  morgan@demo.tasklane.test  MorganDemo1!OrgAdmin  (Org admin — Acme Corp admin, non-platform, org-scoped console)
[pat]  pat@demo.tasklane.test  PatDemoPass1!Passkey  (Passkey-only user — no MFA, passkey display row, demonstrates Passkeys pill on users index)
[grace]  grace@demo.tasklane.test  GraceDemoPass1!Acme  (Deletion-scheduled Acme member — demonstrates in-roster Deletion scheduled pill)
[zoe]  zoe@demo.tasklane.test  ZoeDemoPass1!Empty  (Zero-state user — confirmed, no MFA/passkey/identity/org/sessions/audit; drives empty panels on user detail)
.......................................
Finished in 4.9 seconds (0.6s async, 4.3s sync)
261 tests, 0 failures (192 excluded)
```

### Isolated precommit cleanup post-check

- The task trap reported success and removed the temp directory, but the independent post-run listing still exposed a stale Git worktree registration. `git worktree prune --expire now --verbose` removed that stale entry; a subsequent `git worktree list --porcelain` contained no precommit worktree and the temp directory was absent.
- The plan cleanup command now uses `--expire now` and explicitly checks the worktree list before removing UAT diagnostics.

## Isolated disposable UAT browser run

resolved run root: /private/tmp/sigra-phase264-uat.1d4JIL
resolved checkout: /private/tmp/sigra-phase264-uat.1d4JIL/checkout
UAT checkout HEAD: f2e8c62ad6412226610ab8ad228486eb595e5bf0
UAT checkout exact app.css hunk: pass
unique Compose project: sigra-phase264-4390
dependency-copy result: pass
browser cache: /Users/jon/Library/Caches/ms-playwright
browser cache read-only: yes
Chromium executable: /Users/jon/Library/Caches/ms-playwright/chromium-1217/chrome-mac-arm64/Google Chrome for Testing.app/Contents/MacOS/Google Chrome for Testing
browser downloads disabled: yes
browser output isolation: pass
UAT startup exit status: 0
UAT startup command: env SIGRA_UAT_PROJECT=sigra-phase264-4390 COMPOSE_PROJECT_NAME=sigra-phase264-4390 SIGRA_UAT_REAP=0 scripts/uat/up.sh --dev --no-open
UAT startup cwd: /private/tmp/sigra-phase264-uat.1d4JIL/checkout
UAT print-env command: scripts/uat/up.sh --print-env
UAT print-env cwd: /private/tmp/sigra-phase264-uat.1d4JIL/checkout
SIGRA_EXAMPLE_URL source: file=/private/tmp/sigra-phase264-uat.1d4JIL/print-env.env; SIGRA_EXAMPLE_URL=http://127.0.0.1:4011
browser command: npx --no-install playwright test tests/admin-design.spec.ts --project=admin-design-chromium --grep Phase\ 264\ mobile\ bottom\ navigation\ is\ Tab\ reachable\$ --retries=0 --output /private/tmp/sigra-phase264-uat.1d4JIL/playwright-output
browser cwd: /private/tmp/sigra-phase264-uat.1d4JIL/checkout/test/example/priv/playwright
browser runtime environment: PLAYWRIGHT_BROWSERS_PATH=/Users/jon/Library/Caches/ms-playwright PLAYWRIGHT_SKIP_BROWSER_DOWNLOAD=1 TMPDIR=/private/tmp/sigra-phase264-uat.1d4JIL/tmp
browser SIGRA_EXAMPLE_URL: http://127.0.0.1:4011
Compose purge command: env SIGRA_UAT_PROJECT=sigra-phase264-4390 COMPOSE_PROJECT_NAME=sigra-phase264-4390 SIGRA_UAT_REAP=0 docker compose -p sigra-phase264-4390 -f scripts/uat/docker-compose.yml -f scripts/uat/docker-compose.watch.yml --profile \* down -v --remove-orphans
Compose purge cwd: /private/tmp/sigra-phase264-uat.1d4JIL/checkout
container inventory command: docker ps -aq --filter label=com.docker.compose.project=sigra-phase264-4390
network inventory command: docker network ls -q --filter label=com.docker.compose.project=sigra-phase264-4390
volume inventory command: docker volume ls -q --filter label=com.docker.compose.project=sigra-phase264-4390
stale reaper: disabled
deps.get shim: blocked_and_replaced_by_deps.loadpaths
UAT run temp root: /private/tmp/sigra-phase264-uat.1d4JIL
UAT checkout: disposable /private/tmp/sigra-phase264-uat.1d4JIL/checkout
UAT state/PID/log root: /private/tmp/sigra-phase264-uat.1d4JIL/checkout/tmp
SOURCE_ROOT UAT state untouched: yes
Playwright dependencies copied: yes
Chromium cache executable preflight: pass
UAT TMPDIR: /private/tmp/sigra-phase264-uat.1d4JIL/tmp
Playwright output: /private/tmp/sigra-phase264-uat.1d4JIL/playwright-output
output/temp path confined: pass
browser exit status: 0
browser ran while host and database live: yes
phx.server ever started: yes
startup failure explanation: not_applicable
down.sh status: not_used
Compose purge status: 0
initial containers: none
initial containers query status: 0
initial networks: none
initial networks query status: 0
initial volumes: none
initial volumes query status: 0
fallback status: not_needed
fallback exact IDs: none
post-teardown containers: none
post-teardown containers query status: 0
post-teardown networks: none
post-teardown networks query status: 0
post-teardown volumes: none
post-teardown volumes query status: 0
captured Phoenix PID: 5990
process start time: 1795132725.832509
command identity: /Users/jon/.asdf/installs/erlang/28.5/erts-16.4/bin/beam.smp beam.smp
captured PID cleanup: success
process gone: yes
SOURCE_ROOT status unchanged: yes
lockfiles unchanged: yes
exact app.css hunk: pass
worktree registration absent: yes
temporary directory absent: yes
cleanup blocker: none
cleanup result: pass

All 20 UI-SPEC backstops remain unverified.

## Full local gate — initial sandbox-restricted attempt

- Exact command: `HEX_HOME=/private/tmp/sigra-phase264-hex MIX_ENV=test mix ci`
- Tested source SHA: `06d536a6f011adf5c252619612fc5ed65a199755`
- Failed stage: `test --exclude scaffold`; ExUnit reported 3 doctests, 3 properties, 3546 tests, **2 failures**, 12 skipped, 28 excluded.
- Failure 1: `authenticated strict pass is reconciled exactly into FAST-01 and its residual` in `test/sigra/planning/phase_235_fast_01_source_complete_contract_test.exs:169`. Its verifier subprocess returned `sandbox-exec: sandbox_apply: Operation not permitted` with child status 71.
- Failure 2: `semantic fixture parsing stays isolated from the authenticated default path` in the same test file at line 143. It invokes the same verifier and receives the same sandbox denial/status 71.
- Diagnosis: both tests use `System.cmd("bash", [@verifier])`; the default execution sandbox denied launching that child shell. This is an environment restriction, not a failure in the approved CSS change. The complete output is preserved in `264-mix-ci.log`.
- Exit status: Mix's effective test failure status is 2, inferred from the installed `Mix.Tasks.Test.exit_status_opts/1` default and the observed failures. A direct capture was lost because the wrapper's `status=$?` assignment hit zsh's read-only `status` parameter, and the wrapper exited 1. The Mix test failure is unambiguous; the wrapper's 1 is not reported as the Mix exit code.
- Historical result: this first attempt hit the original one-run stop. The user later authorized exactly one plan revision/retry. No source changes were made, and both lockfiles were restored; the one permitted retry passed as recorded below.
- Existing PR/CI evidence in `264-DELIVERY.json` still describes the prior remote head `8b18a0a9a6b6fc09ec9bac78ce11cf2013679a5e`, not this local commit.

All 20 UI-SPEC backstops remain unverified.

## Authorized one-time gate revision

On 2026-11-19, the user authorized a narrow plan revision and one retry of the exact full local gate with local execution permission. The observed failure came from Phase 235 contract tests intentionally invoking the macOS `sandbox-exec` network-denial wrapper; the default sandbox prevented creating that nested sandbox. The retry is conditional on a cheap elevated probe using the exact same profile and `/usr/bin/true`. No source, test, configuration, or asset edits are authorized by this revision. If the probe fails, or the single rerun fails, stop without further retry or PR update.

## Full local gate — authorized elevated retry

- Cheap preflight: the exact network-denied `sandbox-exec` profile successfully launched `/usr/bin/true` with local execution permission.
- Command: `HEX_HOME=/private/tmp/sigra-phase264-hex MIX_ENV=test mix ci` from `/private/tmp/sigra-phase264-reconcile`, run with local execution permission and captured through the non-reserved `ci_rc` shell variable.
- Source SHA: `06d536a6f011adf5c252619612fc5ed65a199755`.
- Exit status: `0`.
- Result: PASS. The main suite reported 3 doctests, 3 properties, 3546 tests, 0 failures, 12 skipped, 28 excluded; the dependency-off lane reported 69 tests, 0 failures. The full output is preserved in `264-mix-ci-retry.log`.
- Post-gate check: tracked source remained clean at the same SHA; `mix.lock` and `test/example/mix.lock` were unchanged.
- This was the single user-authorized retry. No further local gate run is planned.

## PR #384 pre-update read

- Read with `gh pr view 384 --repo szTheory/sigra --json state,headRefName,headRefOid,baseRefName,url,isDraft`.
- State: OPEN; base: `main`; head branch: `codex/phase-263-autonomous-pr`; head SHA: `8b18a0a9a6b6fc09ec9bac78ce11cf2013679a5e`.
- Local final SHA `06d536a6f011adf5c252619612fc5ed65a199755` is a fast-forward descendant with exactly two source commits after that head: the separate example mailbox compile-warning prerequisite and the CSS-only gap fix.
- Remote update and required CI watch are now authorized by the plan and remain pending. No merge or release action is authorized.

## PR #384 fast-forward and required CI watcher

- Before the write, PR #384 was re-read as OPEN with base `main`, head branch `codex/phase-263-autonomous-pr`, and expected old head `8b18a0a9a6b6fc09ec9bac78ce11cf2013679a5e`.
- The first local push invocation did not update the remote: zsh parsed an unbraced SHA followed by `:refs` as a parameter modifier. Read-only checks confirmed the remote still pointed to the expected old SHA.
- Corrected command: `git push origin \"${FINAL_SHA}:refs/heads/${PR_BRANCH}\"`, with `FINAL_SHA=06d536a6f011adf5c252619612fc5ed65a199755` and `PR_BRANCH=codex/phase-263-autonomous-pr`; no force option. Exit status: 0. `git ls-remote` confirmed the remote branch now points to the tested SHA.
- One matching workflow was found: `CI`, event `pull_request`, run `44651276960`, head `06d536a6f011adf5c252619612fc5ed65a199755`, status `in_progress`.
- Before the long watch, `gh api rate_limit` reported REST core remaining 4989 (above the 250-request stop threshold). Exactly one watcher is active: `gh run watch 44651276960 --repo szTheory/sigra --compact --interval 60 --exit-status`. Its final status and the final PR snapshot will be recorded after it completes.

## Final delivery verification

- The single 60-second watcher completed successfully for run `44651276960`. No failed-log fetch was needed.
- One structured `gh run view` summary was saved in `264-ci-summary.json`: workflow `CI`, event `pull_request`, status `completed`, conclusion `success`, head `06d536a6f011adf5c252619612fc5ed65a199755`.
- One final `gh pr view` snapshot was saved in `264-pr-summary.json`: PR #384 remains OPEN on base `main`, head branch `codex/phase-263-autonomous-pr`, head `06d536a6f011adf5c252619612fc5ed65a199755`.
- Local HEAD, PR head, and CI head match. No merge, release, tag, publication, auto-merge, or repository-setting change occurred.
- All 20 UI-SPEC backstops remain unverified; this gap closure added no broader coverage.

## Plan 264-06 Task 1: cheap invariant checks

- Source checkout: `/private/tmp/sigra-phase264-reconcile`; starting source HEAD: `06d536a6f011adf5c252619612fc5ed65a199755`.
- Ordered checks: `git diff --check HEAD` (pass); `mix format --check-formatted` (pass); `node --check test/example/assets/js/admin_hooks.js` (pass); `node --check priv/templates/sigra.install/admin/admin_hooks.js` (pass); `MIX_ENV=test mix test test/sigra/planning/phase_264_state_coverage_contract_test.exs` (8 tests, 0 failures); `(cd test/example && MIX_ENV=test mix test test/example_web/admin_shell_test.exs test/example_web/live/admin_branding_live_test.exs)` (22 tests, 0 failures).
- The initial contract-test run exposed an overly broad test extractor that crossed into other hooks. The extractor was narrowed to the `CmdK` block boundary; this was a test-only correction, not a product RED. The final ordered verification passed.
- The maximum-length organization and invalid-branding assertions passed against the existing source. No product source correction was needed.
- Task 1 source commit: `d83251f16` (`test(264-06): cover fixed admin state invariants`). Existing untracked dependency directories remain outside the commit.


## Plan 264-06 Task 2: browser failure and cleanup diagnostics

- Source checkpoint: `d83251f162d2544a927e7c75f0bcc59ad0bf6041`; disposable detached worktree: `/private/tmp/sigra-phase264-state-uat-d83251f162d2`; project label: `sigra-phase264-d83251f162d2`.
- Startup command: `env SIGRA_UAT_PROJECT=sigra-phase264-d83251f162d2 COMPOSE_PROJECT_NAME=sigra-phase264-d83251f162d2 SIGRA_UAT_REAP=0 scripts/uat/up.sh --dev --no-open`; physical cwd: `/private/tmp/sigra-phase264-state-uat-d83251f162d2`; exit: `0`.
- Startup stdout:
```text
[36m==> sigra UAT environment bring-up[0m
[36m==> Compose project: sigra-phase264-d83251f162d2[0m
[36m==> Starting Postgres in Docker[0m
[36m==> Waiting for Postgres to be ready[0m
[32m    Postgres is ready[0m
[36m==> Fetching deps for test/example[0m
[36m==> Creating + migrating database[0m
==> file_system
Compiling 7 files (.ex)
Generated file_system app
==> mime
Compiling 1 file (.ex)
Generated mime app
==> x509
Compiling 24 files (.ex)
Generated x509 app
==> nimble_options
Compiling 3 files (.ex)
Generated nimble_options app
==> comeonin
Compiling 3 files (.ex)
Generated comeonin app
==> plug_crypto
Compiling 5 files (.ex)
Generated plug_crypto app
==> hpax
Compiling 4 files (.ex)
Generated hpax app
==> jose
Compiling 113 files (.erl)
Compiling 8 files (.ex)
Generated jose app
==> assent
Compiling 38 files (.ex)
Generated assent app
==> nimble_csv
Compiling 1 file (.ex)
Generated nimble_csv app
==> asn1_compiler
Compiling 1 file (.ex)
Generated asn1_compiler app
==> elixir_make
Compiling 8 files (.ex)
Generated elixir_make app
==> argon2_elixir
mkdir -p /private/tmp/sigra-phase264-state-uat-d83251f162d2/test/example/_build/dev/lib/argon2_elixir/priv
cc -g -O3 -pthread -Wall -I"/Users/jon/.asdf/installs/erlang/28.5/erts-16.4/include" -Iargon2/include -Iargon2/src -Ic_src -dynamiclib -undefined dynamic_lookup  argon2/src/argon2.c argon2/src/core.c argon2/src/blake2/blake2b.c argon2/src/thread.c argon2/src/encoding.c argon2/src/ref.c c_src/argon2_nif.c -o /private/tmp/sigra-phase264-state-uat-d83251f162d2/test/example/_build/dev/lib/argon2_elixir/priv/argon2_nif.so
Compiling 3 files (.ex)
Generated argon2_elixir app
==> decimal
Compiling 4 files (.ex)
Generated decimal app
==> jason
Compiling 10 files (.ex)
Generated jason app
==> nimble_totp
Compiling 1 file (.ex)
Generated nimble_totp app
==> example
===> Analyzing applications...
===> Compiling unicode_util_compat
===> Analyzing applications...
===> Compiling idna
===> Analyzing applications...
===> Compiling telemetry
==> telemetry_metrics
Compiling 7 files (.ex)
Generated telemetry_metrics app
==> example
===> Analyzing applications...
===> Compiling telemetry_poller
==> thousand_island
Compiling 18 files (.ex)
Generated thousand_island app
==> db_connection
Compiling 18 files (.ex)
Generated db_connection app
==> ecto
Compiling 56 files (.ex)
Generated ecto app
==> flop
Compiling 17 files (.ex)
Generated flop app
==> cbor
Compiling 5 files (.ex)
Generated cbor app
==> wax_
Compiling 3 files (.erl)
Compiling 25 files (.ex)
Generated wax_ app
==> phoenix_html
Compiling 6 files (.ex)
Generated phoenix_html app
==> phoenix_template
Compiling 4 files (.ex)
Generated phoenix_template app
==> expo
Compiling 2 files (.erl)
Compiling 22 files (.ex)
Generated expo app
==> gettext
Compiling 18 files (.ex)
Generated gettext app
==> phoenix_pubsub
Compiling 12 files (.ex)
Generated phoenix_pubsub app
==> cloak
Compiling 14 files (.ex)
Generated cloak app
==> dns_cluster
Compiling 1 file (.ex)
Generated dns_cluster app
==> plug
Compiling 1 file (.erl)
Compiling 42 files (.ex)
Generated plug app
==> postgrex
Compiling 69 files (.ex)
Generated postgrex app
==> phoenix_ecto
Compiling 7 files (.ex)
Generated phoenix_ecto app
==> ecto_sql
Compiling 25 files (.ex)
Generated ecto_sql app
==> oban
Compiling 65 files (.ex)
Generated oban app
==> joken
Compiling 8 files (.ex)
Generated joken app
==> hammer
Compiling 11 files (.ex)
Generated hammer app
==> eqrcode
Compiling 10 files (.ex)
Generated eqrcode app
==> websock
Compiling 1 file (.ex)
Generated websock app
==> bandit
Compiling 54 files (.ex)
Generated bandit app
==> swoosh
Compiling 59 files (.ex)
Generated swoosh app
==> websock_adapter
Compiling 4 files (.ex)
Generated websock_adapter app
==> phoenix
Compiling 74 files (.ex)
Generated phoenix app
==> phoenix_live_reload
Compiling 5 files (.ex)
Generated phoenix_live_reload app
==> phoenix_live_view
Compiling 49 files (.ex)
Generated phoenix_live_view app
==> threadline
Compiling 83 files (.ex)
Generated threadline app
==> flop_phoenix
Compiling 6 files (.ex)
Generated flop_phoenix app
==> cloak_ecto
Compiling 23 files (.ex)
Generated cloak_ecto app
==> sigra
Compiling 161 files (.ex)
Generated sigra app
==> example
Compiling 75 files (.ex)
Generated example app

22:18:25.725 [info] == Running 20260410125242 Example.Repo.Migrations.CreateSigraAuthTables.up/0 forward

22:18:25.728 [info] execute "CREATE SCHEMA IF NOT EXISTS auth"

22:18:25.729 [info] execute "CREATE EXTENSION IF NOT EXISTS citext"

22:18:25.738 [info] create table auth.users

22:18:25.742 [info] create index auth.users_email_active_index

22:18:25.744 [info] create index auth.users_pending_email_index

22:18:25.745 [info] create index auth.users_inserted_at_index

22:18:25.747 [info] create table auth.user_tokens

22:18:25.750 [info] create index auth.user_tokens_user_id_index

22:18:25.752 [info] create index auth.user_tokens_context_token_index

22:18:25.754 [info] create table auth.user_sessions

22:18:25.756 [info] create index auth.user_sessions_hashed_token_index

22:18:25.758 [info] create index auth.user_sessions_user_id_index

22:18:25.760 [info] create index auth.user_sessions_user_id_type_index

22:18:25.761 [info] create index auth.user_sessions_inserted_at_index

22:18:25.763 [info] create index auth.user_sessions_last_active_at_index

22:18:25.764 [info] create index auth.user_sessions_user_id_last_active_at_index

22:18:25.766 [info] create table auth.user_mfa_credentials

22:18:25.769 [info] create index auth.user_mfa_credentials_user_id_type_index

22:18:25.771 [info] create table auth.user_backup_codes

22:18:25.774 [info] create index auth.user_backup_codes_user_id_index

22:18:25.775 [info] alter table auth.users

22:18:25.777 [info] == Migrated 20260410125242 in 0.0s

22:18:25.798 [info] == Running 20260410125243 Example.Repo.Migrations.AddActiveOrganizationIdToUserSessions.change/0 forward

22:18:25.799 [info] alter table auth.user_sessions

22:18:25.800 [info] == Migrated 20260410125243 in 0.0s

22:18:25.804 [info] == Running 20260410125244 Example.Repo.Migrations.CreateAuditEvents.change/0 forward

22:18:25.804 [info] create table auth.audit_events

22:18:25.811 [info] create index auth.audit_events_actor_id_inserted_at_index

22:18:25.815 [info] create index auth.audit_events_action_inserted_at_index

22:18:25.817 [info] create index auth.audit_events_inserted_at_index

22:18:25.819 [info] == Migrated 20260410125244 in 0.0s

22:18:25.823 [info] == Running 20260410125245 Example.Repo.Migrations.CreateOrganizations.up/0 forward

22:18:25.823 [info] create table auth.organizations

22:18:25.826 [info] create index auth.organizations_slug_active_index

22:18:25.828 [info] create table auth.organization_memberships

22:18:25.831 [info] create index auth.organization_memberships_user_id_organization_id_index

22:18:25.834 [info] create index auth.organization_memberships_organization_id_index

22:18:25.836 [info] create table auth.organization_invitations

22:18:25.839 [info] create index auth.organization_invitations_pending_index

22:18:25.841 [info] create index auth.organization_invitations_hashed_token_index

22:18:25.843 [info] == Migrated 20260410125245 in 0.0s

22:18:25.845 [info] == Running 20260410125246 Example.Repo.Migrations.AlterAuditEventsAddOrgColumns.up/0 forward

22:18:25.845 [info] alter table auth.audit_events

22:18:25.847 [info] create index auth.audit_events_organization_id_inserted_at_index

22:18:25.850 [info] == Migrated 20260410125246 in 0.0s

22:18:25.855 [info] == Running 20260413120000 Example.Repo.Migrations.CreateOrganizationSlugAliases.up/0 forward

22:18:25.855 [info] create table auth.organization_slug_aliases

22:18:25.860 [info] create index auth.organization_slug_aliases_organization_id_index

22:18:25.862 [info] create index auth.organization_slug_aliases_old_slug_active_idx

22:18:25.864 [info] == Migrated 20260413120000 in 0.0s

22:18:25.869 [info] == Running 20260414000000 Example.Repo.Migrations.AddRevokedByIdToOrganizationInvitations.change/0 forward

22:18:25.869 [info] alter table auth.organization_invitations

22:18:25.871 [info] == Migrated 20260414000000 in 0.0s

22:18:25.875 [info] == Running 20260415000001 Example.Repo.Migrations.AddOwnerUserIdAndPersonalToOrganizations.change/0 forward

22:18:25.875 [info] alter table auth.organizations

22:18:25.877 [info] create index auth.organizations_owner_user_id_index

22:18:25.879 [info] create index auth.organizations_personal_owner_unique_index

22:18:25.882 [info] == Migrated 20260415000001 in 0.0s

22:18:25.887 [info] == Running 20260415000002 Example.Repo.Migrations.CreateUserPasskeys.change/0 forward

22:18:25.887 [info] create table auth.user_passkeys

22:18:25.892 [info] create index auth.user_passkeys_user_id_index

22:18:25.894 [info] create index auth.user_passkeys_credential_id_index

22:18:25.897 [info] == Migrated 20260415000002 in 0.0s

22:18:25.901 [info] == Running 20260416193000 Example.Repo.Migrations.AddDisplayNameToUsers.change/0 forward

22:18:25.901 [info] alter table auth.users

22:18:25.902 [info] create index auth.users_display_name_index

22:18:25.905 [info] == Migrated 20260416193000 in 0.0s

22:18:25.911 [info] == Running 20260525010000 Example.Repo.Migrations.CreateEnterpriseConnections.change/0 forward

22:18:25.911 [info] create table auth.enterprise_connections

22:18:25.915 [info] create index auth.enterprise_connections_organization_id_index

22:18:25.917 [info] create index auth.enterprise_connections_active_display_name_index

22:18:25.919 [info] == Migrated 20260525010000 in 0.0s

22:18:25.923 [info] == Running 20260526043000 Example.Repo.Migrations.CreateOrganizationAuthPolicies.change/0 forward

22:18:25.923 [info] create table auth.organization_auth_policies

22:18:25.926 [info] create index auth.organization_auth_policies_organization_id_index

22:18:25.928 [info] create table auth.organization_auth_policy_exemptions

22:18:25.931 [info] create index auth.organization_auth_policy_exemptions_organization_id_index

22:18:25.933 [info] create index auth.organization_auth_policy_exemptions_organization_id_user_id_index

22:18:25.935 [info] identifier "organization_auth_policy_exemptions_organization_id_user_id_index" will be truncated to "organization_auth_policy_exemptions_organization_id_user_id_ind"

22:18:25.935 [info] == Migrated 20260526043000 in 0.0s

22:18:25.940 [info] == Running 20260528152137 ThreadlineAuditSchema.up/0 forward

22:18:25.940 [info] execute "CREATE TABLE IF NOT EXISTS audit_transactions (\n  id          uuid        PRIMARY KEY DEFAULT gen_random_uuid(),\n  txid        bigint      NOT NULL UNIQUE,\n  occurred_at timestamptz NOT NULL DEFAULT now(),\n  source      text,\n  meta        jsonb\n)\n"

22:18:25.944 [info] execute "CREATE INDEX IF NOT EXISTS audit_transactions_txid_idx ON audit_transactions (txid)"

22:18:25.947 [info] execute "CREATE TABLE IF NOT EXISTS audit_changes (\n  id             uuid        PRIMARY KEY DEFAULT gen_random_uuid(),\n  transaction_id uuid        NOT NULL REFERENCES audit_transactions(id) ON DELETE CASCADE,\n  table_schema   text        NOT NULL,\n  table_name     text        NOT NULL,\n  table_pk       jsonb       NOT NULL,\n  op             text        NOT NULL CHECK (op IN ('insert', 'update', 'delete')),\n  data_after     jsonb,\n  changed_fields text[],\n  changed_from     jsonb,\n  captured_at    timestamptz NOT NULL DEFAULT now()\n)\n"

22:18:25.951 [info] execute "CREATE INDEX IF NOT EXISTS audit_changes_transaction_id_idx ON audit_changes (transaction_id)"

22:18:25.954 [info] execute "CREATE INDEX IF NOT EXISTS audit_changes_table_name_idx ON audit_changes (table_name)"

22:18:25.957 [info] execute "CREATE INDEX IF NOT EXISTS audit_changes_captured_at_idx ON audit_changes (captured_at)"

22:18:25.960 [info] execute "CREATE OR REPLACE FUNCTION threadline_capture_changes()\nRETURNS TRIGGER\nLANGUAGE plpgsql\nAS $threadline_trigger$\nDECLARE\n  v_txid           bigint;\n  v_tx_id          uuid;\n  v_data_after     jsonb;\n  v_table_pk       jsonb;\n  v_changed_fields text[];\nBEGIN\n  v_txid := txid_current();\n\n  -- Upsert the audit_transactions row keyed on the PostgreSQL transaction ID.\n  -- ON CONFLICT DO NOTHING is idempotent: multiple writes in the same transaction\n  -- reuse the existing row. This is PgBouncer-safe because txid_current() is\n  -- transaction-scoped, not session-scoped.\n  INSERT INTO audit_transactions (id, txid, occurred_at, actor_ref)\n  VALUES (\n    gen_random_uuid(),\n    v_txid,\n    clock_timestamp(),\n    NULLIF(current_setting('threadline.actor_ref', true), '')::jsonb\n  )\n  ON CONFLICT (txid) DO NOTHING;\n\n  SELECT id INTO v_tx_id\n  FROM audit_transactions\n  WHERE txid = v_txid;\n\n\n  IF TG_OP = 'DELETE' THEN\n    v_table_pk       := jsonb_build_object('id', (to_jsonb(OLD) ->> 'id'));\n    v_data_after     := NULL;\n    v_changed_fields := NULL;\n\n  ELSIF TG_OP = 'INSERT' THEN\n    v_table_pk       := jsonb_build_object('id', (to_jsonb(NEW) ->> 'id'));\n    v_data_after     := to_jsonb(NEW);\n    v_changed_fields := NULL;\n\n  ELSE\n    -- UPDATE: capture changed field names\n    v_table_pk   := jsonb_build_object('id', (to_jsonb(NEW) ->> 'id'));\n    v_data_after := to_jsonb(NEW);\n\n    SELECT array_agg(n.key ORDER BY n.key)\n    INTO   v_changed_fields\n    FROM   jsonb_each(to_jsonb(NEW)) AS n\n    JOIN   jsonb_each(to_jsonb(OLD)) AS o ON n.key = o.key\n    WHERE  n.value IS DISTINCT FROM o.value;\n  END IF;\n\n  INSERT INTO audit_changes (\n    id, transaction_id, table_schema, table_name,\n    table_pk, op, data_after, changed_fields, changed_from, captured_at\n  ) VALUES (\n    gen_random_uuid(), v_tx_id, TG_TABLE_SCHEMA, TG_TABLE_NAME,\n    v_table_pk, lower(TG_OP), v_data_after, v_changed_fields, NULL::jsonb, clock_timestamp()\n  );\n\n\n  IF TG_OP = 'DELETE' THEN\n    RETURN OLD;\n  END IF;\n  RETURN NEW;\nEND;\n$threadline_trigger$\n"

22:18:25.961 [info] == Migrated 20260528152137 in 0.0s

22:18:25.966 [info] == Running 20260528152138 ThreadlineSemanticsMigration.up/0 forward

22:18:25.966 [info] execute "CREATE TABLE IF NOT EXISTS audit_actions (\n  id             uuid        PRIMARY KEY DEFAULT gen_random_uuid(),\n  name           text        NOT NULL,\n  actor_ref      jsonb       NOT NULL,\n  status         text        NOT NULL CHECK (status IN ('ok', 'error')),\n  verb           text,\n  category       text,\n  reason         text,\n  comment        text,\n  correlation_id text,\n  request_id     text,\n  job_id         text,\n  inserted_at    timestamptz NOT NULL DEFAULT now()\n)\n"

22:18:25.970 [info] execute "CREATE INDEX IF NOT EXISTS audit_actions_actor_ref_idx\n  ON audit_actions USING GIN (actor_ref)\n"

22:18:25.971 [info] execute "CREATE INDEX IF NOT EXISTS audit_actions_inserted_at_idx\n  ON audit_actions (inserted_at)\n"

22:18:25.973 [info] execute "CREATE INDEX IF NOT EXISTS audit_actions_name_idx\n  ON audit_actions (name)\n"

22:18:25.975 [info] execute "ALTER TABLE audit_transactions\n  ADD COLUMN IF NOT EXISTS actor_ref jsonb,\n  ADD COLUMN IF NOT EXISTS action_id uuid REFERENCES audit_actions(id) ON DELETE SET NULL\n"

22:18:25.977 [info] == Migrated 20260528152138 in 0.0s

22:18:25.983 [info] == Running 20260528152139 ThreadlineGovernanceSchema.up/0 forward

22:18:25.983 [info] execute "CREATE TABLE IF NOT EXISTS threadline_export_jobs (\n  id             uuid        PRIMARY KEY DEFAULT gen_random_uuid(),\n  status         text        NOT NULL,\n  query_params   jsonb       NOT NULL,\n  actor_ref      jsonb,\n  file_path      text,\n  error_message  text,\n  started_at     timestamptz,\n  completed_at   timestamptz,\n  expires_at     timestamptz,\n  inserted_at    timestamptz NOT NULL DEFAULT now(),\n  updated_at     timestamptz NOT NULL DEFAULT now()\n)\n"

22:18:25.986 [info] execute "CREATE TABLE IF NOT EXISTS threadline_retention_runs (\n  id             uuid        PRIMARY KEY DEFAULT gen_random_uuid(),\n  status         text        NOT NULL,\n  deleted_count  integer,\n  duration_ms    integer,\n  error_message  text,\n  started_at     timestamptz,\n  completed_at   timestamptz,\n  inserted_at    timestamptz NOT NULL DEFAULT now(),\n  updated_at     timestamptz NOT NULL DEFAULT now()\n)\n"

22:18:25.990 [info] execute "CREATE TABLE IF NOT EXISTS threadline_saved_views (\n  id             uuid        PRIMARY KEY DEFAULT gen_random_uuid(),\n  name           text        NOT NULL,\n  actor_ref      jsonb       NOT NULL,\n  filters        jsonb       NOT NULL,\n  inserted_at    timestamptz NOT NULL DEFAULT now(),\n  updated_at     timestamptz NOT NULL DEFAULT now()\n)\n"

22:18:25.994 [info] execute "CREATE TABLE IF NOT EXISTS threadline_evidence_records (\n  id             uuid        PRIMARY KEY DEFAULT gen_random_uuid(),\n  subject        text        NOT NULL,\n  subject_ref    jsonb       NOT NULL,\n  summary_status text        NOT NULL,\n  recorded_at    timestamptz NOT NULL,\n  actor_ref      jsonb,\n  provenance     jsonb       NOT NULL DEFAULT '{}'::jsonb,\n  detail         jsonb       NOT NULL DEFAULT '{}'::jsonb,\n  schema_version integer     NOT NULL DEFAULT 1,\n  inserted_at    timestamptz NOT NULL DEFAULT now()\n)\n"

22:18:25.999 [info] execute "CREATE INDEX IF NOT EXISTS threadline_evidence_records_subject_idx\n  ON threadline_evidence_records (subject)\n"

22:18:26.002 [info] execute "CREATE INDEX IF NOT EXISTS threadline_evidence_records_recorded_at_idx\n  ON threadline_evidence_records (recorded_at)\n"

22:18:26.006 [info] execute "CREATE INDEX IF NOT EXISTS threadline_evidence_records_subject_ref_idx\n  ON threadline_evidence_records\n  USING gin (subject_ref)\n"

22:18:26.007 [info] == Migrated 20260528152139 in 0.0s

22:18:26.011 [info] == Running 20260529000000 Example.Repo.Migrations.CreateUserIdentities.change/0 forward

22:18:26.011 [info] create table if not exists auth.user_identities

22:18:26.015 [info] create index if not exists auth.user_identities_user_id_provider_index

22:18:26.017 [info] create index if not exists auth.user_identities_provider_provider_uid_index

22:18:26.019 [info] create index if not exists auth.user_identities_user_id_index

22:18:26.021 [info] == Migrated 20260529000000 in 0.0s

22:18:26.026 [info] == Running 20260607000000 Example.Repo.Migrations.CreateSigraBrandProfiles.up/0 forward

22:18:26.026 [info] execute "CREATE SCHEMA IF NOT EXISTS auth"

22:18:26.027 [info] schema "auth" already exists, skipping

22:18:26.027 [info] create table auth.sigra_brand_profiles

22:18:26.031 [info] create index auth.sigra_brand_profiles_scope_index

22:18:26.033 [info] == Migrated 20260607000000 in 0.0s

22:18:26.037 [info] == Running 20260623000000 Example.Repo.Migrations.AddObanJobsTable.up/0 forward

22:18:26.047 [info] execute "DO $$\nBEGIN\nIF NOT EXISTS (SELECT 1 FROM pg_type\n               WHERE typname = 'oban_job_state'\n                 AND typnamespace = 'public'::regnamespace::oid) THEN\n    CREATE TYPE \"public\".oban_job_state AS ENUM (\n      'available',\n      'suspended',\n      'scheduled',\n      'executing',\n      'retryable',\n      'completed',\n      'discarded',\n      'cancelled'\n    );\n  END IF;\nEND$$;\n"

22:18:26.049 [info] create table if not exists public.oban_jobs

22:18:26.052 [info] create index if not exists public.oban_jobs_queue_index

22:18:26.054 [info] create index if not exists public.oban_jobs_state_index

22:18:26.055 [info] create index if not exists public.oban_jobs_scheduled_at_index

22:18:26.057 [info] execute "CREATE OR REPLACE FUNCTION \"public\".oban_jobs_notify() RETURNS trigger AS $$\nDECLARE\n  channel text;\n  notice json;\nBEGIN\n  IF (TG_OP = 'INSERT') THEN\n    channel = 'public.oban_insert';\n    notice = json_build_object('queue', NEW.queue, 'state', NEW.state);\n\n    -- No point triggering for a job that isn't scheduled to run now\n    IF NEW.scheduled_at IS NOT NULL AND NEW.scheduled_at > now() AT TIME ZONE 'utc' THEN\n      RETURN null;\n    END IF;\n  ELSE\n    channel = 'public.oban_update';\n    notice = json_build_object('queue', NEW.queue, 'new_state', NEW.state, 'old_state', OLD.state);\n  END IF;\n\n  PERFORM pg_notify(channel, notice::text);\n\n  RETURN NULL;\nEND;\n$$ LANGUAGE plpgsql;\n"

22:18:26.058 [info] execute "DROP TRIGGER IF EXISTS oban_notify ON \"public\".oban_jobs"

22:18:26.059 [info] trigger "oban_notify" for relation "public.oban_jobs" does not exist, skipping

22:18:26.059 [info] execute "CREATE TRIGGER oban_notify\nAFTER INSERT OR UPDATE OF state ON \"public\".oban_jobs\nFOR EACH ROW EXECUTE PROCEDURE \"public\".oban_jobs_notify();\n"

22:18:26.060 [info] drop index if exists public.oban_jobs_scheduled_at_index

22:18:26.061 [info] create index public.oban_jobs_scheduled_at_index

22:18:26.063 [info] create check constraint worker_length on table public.oban_jobs

22:18:26.063 [info] create check constraint queue_length on table public.oban_jobs

22:18:26.064 [info] execute "CREATE OR REPLACE FUNCTION \"public\".oban_wrap_id(value bigint) RETURNS int AS $$\nBEGIN\n  RETURN (CASE WHEN value > 2147483647 THEN mod(value, 2147483647) ELSE value END)::int;\nEND;\n$$ LANGUAGE plpgsql IMMUTABLE;\n"

22:18:26.065 [info] alter table public.oban_jobs

22:18:26.066 [info] execute "DROP FUNCTION IF EXISTS \"public\".oban_wrap_id(value bigint)"

22:18:26.067 [info] drop index if exists public.oban_jobs_scheduled_at_index

22:18:26.069 [info] drop index if exists public.oban_jobs_queue_index

22:18:26.069 [info] drop index if exists public.oban_jobs_state_index

22:18:26.070 [info] create index if not exists public.oban_jobs_queue_state_scheduled_at_id_index

22:18:26.072 [info] create index if not exists public.oban_jobs_attempted_at_id_index

22:18:26.074 [info] alter table public.oban_jobs

22:18:26.075 [info] alter table public.oban_jobs

22:18:26.076 [info] drop index if exists public.oban_jobs_queue_state_scheduled_at_id_index

22:18:26.076 [info] create index if not exists public.oban_jobs_state_queue_priority_scheduled_at_id_index

22:18:26.078 [info] execute "CREATE OR REPLACE FUNCTION \"public\".oban_jobs_notify() RETURNS trigger AS $$\nDECLARE\n  channel text;\n  notice json;\nBEGIN\n  IF NEW.state = 'available' THEN\n    channel = 'public.oban_insert';\n    notice = json_build_object('queue', NEW.queue);\n\n    PERFORM pg_notify(channel, notice::text);\n  END IF;\n\n  RETURN NULL;\nEND;\n$$ LANGUAGE plpgsql;\n"

22:18:26.078 [info] execute "DROP TRIGGER IF EXISTS oban_notify ON \"public\".oban_jobs"

22:18:26.079 [info] execute "CREATE TRIGGER oban_notify\nAFTER INSERT ON \"public\".oban_jobs\nFOR EACH ROW EXECUTE PROCEDURE \"public\".oban_jobs_notify();\n"

22:18:26.081 [info] alter table public.oban_jobs

22:18:26.082 [info] execute "ALTER TYPE \"public\".oban_job_state ADD VALUE IF NOT EXISTS 'cancelled'"

22:18:26.082 [info] enum label "cancelled" already exists, skipping

22:18:26.082 [info] create index if not exists public.oban_jobs_state_queue_priority_scheduled_at_id_index

22:18:26.083 [info] relation "oban_jobs_state_queue_priority_scheduled_at_id_index" already exists, skipping

22:18:26.083 [info] alter table public.oban_jobs

22:18:26.085 [info] create check constraint priority_range on table public.oban_jobs

22:18:26.086 [info] create check constraint positive_max_attempts on table public.oban_jobs

22:18:26.087 [info] create check constraint attempt_range on table public.oban_jobs

22:18:26.088 [info] drop index if exists public.oban_jobs_args_vector

22:18:26.089 [info] index "oban_jobs_args_vector" does not exist, skipping

22:18:26.089 [info] drop index if exists public.oban_jobs_worker_gist

22:18:26.090 [info] index "oban_jobs_worker_gist" does not exist, skipping

22:18:26.090 [info] drop index if exists public.oban_jobs_attempted_at_id_index

22:18:26.090 [info] create index if not exists public.oban_jobs_args_index

22:18:26.091 [info] create index if not exists public.oban_jobs_meta_index

22:18:26.094 [info] create table if not exists public.oban_peers

22:18:26.097 [info] execute "ALTER TABLE \"public\".oban_peers SET UNLOGGED"

22:18:26.101 [info] drop constraint priority_range from table public.oban_jobs

22:18:26.102 [info] create check constraint non_negative_priority on table public.oban_jobs

22:18:26.103 [info] execute "DROP TRIGGER IF EXISTS oban_notify ON \"public\".oban_jobs"

22:18:26.104 [info] execute "DROP FUNCTION IF EXISTS \"public\".oban_jobs_notify()"

22:18:26.105 [info] execute "COMMENT ON TABLE \"public\".oban_jobs IS '12'"

22:18:26.106 [info] == Migrated 20260623000000 in 0.0s
[36m==> Seeding demo personas[0m
[debug] QUERY OK source="users" db=1.0ms decode=0.8ms queue=18.5ms idle=0.0ms
SELECT count(*) FROM "auth"."users" AS u0 WHERE (u0."email" LIKE 'loadtest-%') []
[90m↳ Example.Demo.Seeds.seed_bulk_users/0, at: lib/example/demo/seeds.ex:117[0m
[debug] QUERY OK db=0.6ms idle=13.8ms
begin []
[90m↳ Example.Demo.Seeds.seed_bulk_users/0, at: lib/example/demo/seeds.ex:124[0m
[debug] QUERY OK source="users" db=1.0ms
SELECT u0."id", u0."email", u0."display_name", u0."hashed_password", u0."confirmed_at", u0."failed_login_attempts", u0."locked_at", u0."password_changed_at", u0."pending_email", u0."deleted_at", u0."scheduled_deletion_at", u0."original_email", u0."must_change_password", u0."inserted_at", u0."updated_at" FROM "auth"."users" AS u0 WHERE (u0."email" = $1) ["loadtest-01-3e74a1a309cb5ee27f33e64bf5952fa6@demo.tasklane.test"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=2.7ms
INSERT INTO "auth"."users" ("email","hashed_password","display_name","failed_login_attempts","must_change_password","password_changed_at","inserted_at","updated_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9) ["loadtest-01-3e74a1a309cb5ee27f33e64bf5952fa6@demo.tasklane.test", "$argon2id$v=19$m=4096,t=2,p=4$x4ieUTiRHA+q7BOoM3FcLA$RlNnuEOIACeBW809sIy0iGHGosQ1Bb57y1ixhmKk7cA", "Load Test User 01 Very Long Display Name bulk-1-c87373d7", 0, false, ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "14148c03-4cf0-4848-8ff1-7c086c6f3e06"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=0.7ms
UPDATE "auth"."users" SET "confirmed_at" = $1, "updated_at" = $2 WHERE "id" = $3 [~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "14148c03-4cf0-4848-8ff1-7c086c6f3e06"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=1.3ms
SELECT u0."id", u0."email", u0."display_name", u0."hashed_password", u0."confirmed_at", u0."failed_login_attempts", u0."locked_at", u0."password_changed_at", u0."pending_email", u0."deleted_at", u0."scheduled_deletion_at", u0."original_email", u0."must_change_password", u0."inserted_at", u0."updated_at" FROM "auth"."users" AS u0 WHERE (u0."email" = $1) ["loadtest-02-5f66d26329186074f2795433a3b023f4@demo.tasklane.test"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=0.5ms
INSERT INTO "auth"."users" ("email","hashed_password","display_name","failed_login_attempts","must_change_password","password_changed_at","inserted_at","updated_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9) ["loadtest-02-5f66d26329186074f2795433a3b023f4@demo.tasklane.test", "$argon2id$v=19$m=4096,t=2,p=4$iZYWr/sI11LicD1/tT60yg$ke4TX5nxrCYT6HNccW7W1TlOr4gmYWFfxTdWTPw5vMA", "Load Test User 02 Very Long Display Name bulk-2-f732d8a5", 0, false, ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "3482a7ba-3628-4573-bcc0-5b268d64f553"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=0.4ms
UPDATE "auth"."users" SET "confirmed_at" = $1, "updated_at" = $2 WHERE "id" = $3 [~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "3482a7ba-3628-4573-bcc0-5b268d64f553"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=0.4ms
SELECT u0."id", u0."email", u0."display_name", u0."hashed_password", u0."confirmed_at", u0."failed_login_attempts", u0."locked_at", u0."password_changed_at", u0."pending_email", u0."deleted_at", u0."scheduled_deletion_at", u0."original_email", u0."must_change_password", u0."inserted_at", u0."updated_at" FROM "auth"."users" AS u0 WHERE (u0."email" = $1) ["loadtest-03-f6eda579f7bacd1481036834ff39955e@demo.tasklane.test"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=0.5ms
INSERT INTO "auth"."users" ("email","hashed_password","display_name","failed_login_attempts","must_change_password","password_changed_at","inserted_at","updated_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9) ["loadtest-03-f6eda579f7bacd1481036834ff39955e@demo.tasklane.test", "$argon2id$v=19$m=4096,t=2,p=4$Str2W2kKE5tx3He4wPp7QQ$a3F2tKYqqVB2m13bs9EdxEKlC7yiHD4+tCc0AZay3/k", "Load Test User 03 Very Long Display Name bulk-3-493512ba", 0, false, ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "b6d42baa-dda1-45c9-b367-0dc4f7c9e47d"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=0.4ms
UPDATE "auth"."users" SET "confirmed_at" = $1, "updated_at" = $2 WHERE "id" = $3 [~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "b6d42baa-dda1-45c9-b367-0dc4f7c9e47d"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=0.4ms
SELECT u0."id", u0."email", u0."display_name", u0."hashed_password", u0."confirmed_at", u0."failed_login_attempts", u0."locked_at", u0."password_changed_at", u0."pending_email", u0."deleted_at", u0."scheduled_deletion_at", u0."original_email", u0."must_change_password", u0."inserted_at", u0."updated_at" FROM "auth"."users" AS u0 WHERE (u0."email" = $1) ["loadtest-04-877d83e1a1f4dcf83307a9ea46a6390b@demo.tasklane.test"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=0.5ms
INSERT INTO "auth"."users" ("email","hashed_password","display_name","failed_login_attempts","must_change_password","password_changed_at","inserted_at","updated_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9) ["loadtest-04-877d83e1a1f4dcf83307a9ea46a6390b@demo.tasklane.test", "$argon2id$v=19$m=4096,t=2,p=4$6G3dBotCefdIpNJSnAOG/Q$rmnKpXhLTOEBLf9E/v0e6jFsHL/avD02cxcuYpYSrU0", "Load Test User 04 Very Long Display Name bulk-4-441d8c34", 0, false, ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "17c4fc3b-26e7-4aa5-8d6e-a1a1a064c09b"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=1.3ms
UPDATE "auth"."users" SET "confirmed_at" = $1, "updated_at" = $2 WHERE "id" = $3 [~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "17c4fc3b-26e7-4aa5-8d6e-a1a1a064c09b"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=0.3ms
SELECT u0."id", u0."email", u0."display_name", u0."hashed_password", u0."confirmed_at", u0."failed_login_attempts", u0."locked_at", u0."password_changed_at", u0."pending_email", u0."deleted_at", u0."scheduled_deletion_at", u0."original_email", u0."must_change_password", u0."inserted_at", u0."updated_at" FROM "auth"."users" AS u0 WHERE (u0."email" = $1) ["loadtest-05-3b607975cd9d58ea04f2884e9e126ec5@demo.tasklane.test"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=0.4ms
INSERT INTO "auth"."users" ("email","hashed_password","display_name","failed_login_attempts","must_change_password","password_changed_at","inserted_at","updated_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9) ["loadtest-05-3b607975cd9d58ea04f2884e9e126ec5@demo.tasklane.test", "$argon2id$v=19$m=4096,t=2,p=4$Tuc/zxOw/usfEvNbUJ037A$nSz/lxfKdvVyIPfeHdeJYf5Z3jr3vrJQGIVkq56Jo40", "Load Test User 05 Very Long Display Name bulk-5-defd8725", 0, false, ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "3a15b402-3732-42e8-ae21-88ee41b3a513"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=0.4ms
UPDATE "auth"."users" SET "confirmed_at" = $1, "updated_at" = $2 WHERE "id" = $3 [~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "3a15b402-3732-42e8-ae21-88ee41b3a513"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=0.3ms
SELECT u0."id", u0."email", u0."display_name", u0."hashed_password", u0."confirmed_at", u0."failed_login_attempts", u0."locked_at", u0."password_changed_at", u0."pending_email", u0."deleted_at", u0."scheduled_deletion_at", u0."original_email", u0."must_change_password", u0."inserted_at", u0."updated_at" FROM "auth"."users" AS u0 WHERE (u0."email" = $1) ["loadtest-06-a42508c571b590ee5e3012d06a7c00fd@demo.tasklane.test"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=0.6ms
INSERT INTO "auth"."users" ("email","hashed_password","display_name","failed_login_attempts","must_change_password","password_changed_at","inserted_at","updated_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9) ["loadtest-06-a42508c571b590ee5e3012d06a7c00fd@demo.tasklane.test", "$argon2id$v=19$m=4096,t=2,p=4$YzwVDXQb76Vkumy+bODiKg$nLiEdrgeo/tJaECQpGEy0LN6SZChAHSETZwGftH9pko", "Load Test User 06 Very Long Display Name bulk-6-b3f44b64", 0, false, ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "2dff9d7e-7026-477a-ac50-c2e8b520f006"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=0.4ms
UPDATE "auth"."users" SET "confirmed_at" = $1, "updated_at" = $2 WHERE "id" = $3 [~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "2dff9d7e-7026-477a-ac50-c2e8b520f006"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=0.2ms
SELECT u0."id", u0."email", u0."display_name", u0."hashed_password", u0."confirmed_at", u0."failed_login_attempts", u0."locked_at", u0."password_changed_at", u0."pending_email", u0."deleted_at", u0."scheduled_deletion_at", u0."original_email", u0."must_change_password", u0."inserted_at", u0."updated_at" FROM "auth"."users" AS u0 WHERE (u0."email" = $1) ["loadtest-07-1c137da2b63f1466b6a8e3218c538970@demo.tasklane.test"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=0.4ms
INSERT INTO "auth"."users" ("email","hashed_password","display_name","failed_login_attempts","must_change_password","password_changed_at","inserted_at","updated_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9) ["loadtest-07-1c137da2b63f1466b6a8e3218c538970@demo.tasklane.test", "$argon2id$v=19$m=4096,t=2,p=4$cG8WCZe8AOnSfH1V3BQIJA$uXQMRuKNAdr+KR6loB/WEFytOyonnfguHRarv3MEQKA", "Load Test User 07 Very Long Display Name bulk-7-3636e71e", 0, false, ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "769d55a7-61c1-4274-ab2c-82dd5d4c4ff8"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=1.1ms
UPDATE "auth"."users" SET "confirmed_at" = $1, "updated_at" = $2 WHERE "id" = $3 [~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "769d55a7-61c1-4274-ab2c-82dd5d4c4ff8"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=0.2ms
SELECT u0."id", u0."email", u0."display_name", u0."hashed_password", u0."confirmed_at", u0."failed_login_attempts", u0."locked_at", u0."password_changed_at", u0."pending_email", u0."deleted_at", u0."scheduled_deletion_at", u0."original_email", u0."must_change_password", u0."inserted_at", u0."updated_at" FROM "auth"."users" AS u0 WHERE (u0."email" = $1) ["loadtest-08-edcc3de78651dc45ecad74e1e264a70c@demo.tasklane.test"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=0.4ms
INSERT INTO "auth"."users" ("email","hashed_password","display_name","failed_login_attempts","must_change_password","password_changed_at","inserted_at","updated_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9) ["loadtest-08-edcc3de78651dc45ecad74e1e264a70c@demo.tasklane.test", "$argon2id$v=19$m=4096,t=2,p=4$RoCSLTm3kUMPq08a+k49BA$pB1TPq3zcOnHVYvkBCf8mcmPkrla1xzx8E5y6Xf/Tac", "Load Test User 08 Very Long Display Name bulk-8-a241912b", 0, false, ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "825208f7-61dd-40f4-8d72-e27873e481e3"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=0.3ms
UPDATE "auth"."users" SET "confirmed_at" = $1, "updated_at" = $2 WHERE "id" = $3 [~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "825208f7-61dd-40f4-8d72-e27873e481e3"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=0.2ms
SELECT u0."id", u0."email", u0."display_name", u0."hashed_password", u0."confirmed_at", u0."failed_login_attempts", u0."locked_at", u0."password_changed_at", u0."pending_email", u0."deleted_at", u0."scheduled_deletion_at", u0."original_email", u0."must_change_password", u0."inserted_at", u0."updated_at" FROM "auth"."users" AS u0 WHERE (u0."email" = $1) ["loadtest-09-f0e7ab9856753bba9930a2350b7054f1@demo.tasklane.test"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=0.3ms
INSERT INTO "auth"."users" ("email","hashed_password","display_name","failed_login_attempts","must_change_password","password_changed_at","inserted_at","updated_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9) ["loadtest-09-f0e7ab9856753bba9930a2350b7054f1@demo.tasklane.test", "$argon2id$v=19$m=4096,t=2,p=4$pqq7dTjcLN3O4DtTE92mBg$o4MwgDUQw96v0spBVR2tISXhKndzW/zYOKED4FecE2Q", "Load Test User 09 Very Long Display Name bulk-9-49fe6c23", 0, false, ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "0301c3c5-160a-41c5-bd35-c80f6a0f170c"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=0.3ms
UPDATE "auth"."users" SET "confirmed_at" = $1, "updated_at" = $2 WHERE "id" = $3 [~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "0301c3c5-160a-41c5-bd35-c80f6a0f170c"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=0.2ms
SELECT u0."id", u0."email", u0."display_name", u0."hashed_password", u0."confirmed_at", u0."failed_login_attempts", u0."locked_at", u0."password_changed_at", u0."pending_email", u0."deleted_at", u0."scheduled_deletion_at", u0."original_email", u0."must_change_password", u0."inserted_at", u0."updated_at" FROM "auth"."users" AS u0 WHERE (u0."email" = $1) ["loadtest-10-1d4b3e9842ebb9e8137805c9f1e2e84b@demo.tasklane.test"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=0.4ms
INSERT INTO "auth"."users" ("email","hashed_password","display_name","failed_login_attempts","must_change_password","password_changed_at","inserted_at","updated_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9) ["loadtest-10-1d4b3e9842ebb9e8137805c9f1e2e84b@demo.tasklane.test", "$argon2id$v=19$m=4096,t=2,p=4$1rIE00tGmc4fnuqskKGT1A$w+fNO7jpknk066K80J7wa56peIMnREXsJGRPQQWrTUY", "Load Test User 10 Very Long Display Name bulk-10-8453bf8b", 0, false, ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "4d8e2682-f686-4359-a0e3-f85abf9896b8"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=0.3ms
UPDATE "auth"."users" SET "confirmed_at" = $1, "updated_at" = $2 WHERE "id" = $3 [~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "4d8e2682-f686-4359-a0e3-f85abf9896b8"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=0.2ms
SELECT u0."id", u0."email", u0."display_name", u0."hashed_password", u0."confirmed_at", u0."failed_login_attempts", u0."locked_at", u0."password_changed_at", u0."pending_email", u0."deleted_at", u0."scheduled_deletion_at", u0."original_email", u0."must_change_password", u0."inserted_at", u0."updated_at" FROM "auth"."users" AS u0 WHERE (u0."email" = $1) ["loadtest-11-4c3a3a75d533cf22ca906b20fc6a9c2b@demo.tasklane.test"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=0.5ms
INSERT INTO "auth"."users" ("email","hashed_password","display_name","failed_login_attempts","must_change_password","password_changed_at","inserted_at","updated_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9) ["loadtest-11-4c3a3a75d533cf22ca906b20fc6a9c2b@demo.tasklane.test", "$argon2id$v=19$m=4096,t=2,p=4$9zWdjRwpUtrQAAJuFzKGlQ$OCpOOeUCt6V7b6PP4MdRlSeoOdMDJFVxawH5SK9xuUc", "Load Test User 11 Very Long Display Name bulk-11-4aff7904", 0, false, ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "aebd21c3-c1f0-41a7-ac85-2e16b8d9121d"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=0.3ms
UPDATE "auth"."users" SET "confirmed_at" = $1, "updated_at" = $2 WHERE "id" = $3 [~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "aebd21c3-c1f0-41a7-ac85-2e16b8d9121d"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=0.2ms
SELECT u0."id", u0."email", u0."display_name", u0."hashed_password", u0."confirmed_at", u0."failed_login_attempts", u0."locked_at", u0."password_changed_at", u0."pending_email", u0."deleted_at", u0."scheduled_deletion_at", u0."original_email", u0."must_change_password", u0."inserted_at", u0."updated_at" FROM "auth"."users" AS u0 WHERE (u0."email" = $1) ["loadtest-12-55590d846e85e7d4c8d8b25b2dd01f27@demo.tasklane.test"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=0.6ms
INSERT INTO "auth"."users" ("email","hashed_password","display_name","failed_login_attempts","must_change_password","password_changed_at","inserted_at","updated_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9) ["loadtest-12-55590d846e85e7d4c8d8b25b2dd01f27@demo.tasklane.test", "$argon2id$v=19$m=4096,t=2,p=4$e1EDAJXlyQIEJ0URkfBOyw$AtE+9um8ICHG5eDMr3nJxIwIpJto1EDCGbj+3LQ3Yvw", "Load Test User 12 Very Long Display Name bulk-12-6c10c306", 0, false, ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "bf871676-e913-49dc-821b-918466b18f5a"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=0.9ms
UPDATE "auth"."users" SET "confirmed_at" = $1, "updated_at" = $2 WHERE "id" = $3 [~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "bf871676-e913-49dc-821b-918466b18f5a"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=0.4ms
SELECT u0."id", u0."email", u0."display_name", u0."hashed_password", u0."confirmed_at", u0."failed_login_attempts", u0."locked_at", u0."password_changed_at", u0."pending_email", u0."deleted_at", u0."scheduled_deletion_at", u0."original_email", u0."must_change_password", u0."inserted_at", u0."updated_at" FROM "auth"."users" AS u0 WHERE (u0."email" = $1) ["loadtest-13-00f953a253918d756be984ba91974546@demo.tasklane.test"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=0.3ms
INSERT INTO "auth"."users" ("email","hashed_password","display_name","failed_login_attempts","must_change_password","password_changed_at","inserted_at","updated_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9) ["loadtest-13-00f953a253918d756be984ba91974546@demo.tasklane.test", "$argon2id$v=19$m=4096,t=2,p=4$XW0O02VpusMUDeW4ceT9hQ$nvmkjfQDHC6oWRw47TVg00J79zhjUSxeixClgBCFGWY", "Load Test User 13 Very Long Display Name bulk-13-cf23a294", 0, false, ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "49d229c1-bd3e-45b2-abe7-fc9177ab6847"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=0.5ms
UPDATE "auth"."users" SET "confirmed_at" = $1, "updated_at" = $2 WHERE "id" = $3 [~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "49d229c1-bd3e-45b2-abe7-fc9177ab6847"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=0.3ms
SELECT u0."id", u0."email", u0."display_name", u0."hashed_password", u0."confirmed_at", u0."failed_login_attempts", u0."locked_at", u0."password_changed_at", u0."pending_email", u0."deleted_at", u0."scheduled_deletion_at", u0."original_email", u0."must_change_password", u0."inserted_at", u0."updated_at" FROM "auth"."users" AS u0 WHERE (u0."email" = $1) ["loadtest-14-572c08d51909b9c471254c68a3fdc67c@demo.tasklane.test"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=0.5ms
INSERT INTO "auth"."users" ("email","hashed_password","display_name","failed_login_attempts","must_change_password","password_changed_at","inserted_at","updated_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9) ["loadtest-14-572c08d51909b9c471254c68a3fdc67c@demo.tasklane.test", "$argon2id$v=19$m=4096,t=2,p=4$68zfXFWcDHoIDmwaMn+8Mw$gSIGkjNaaXWr8Ug1v/e2RxlzE/iUKvxrCTkk4o85a5w", "Load Test User 14 Very Long Display Name bulk-14-b67cf400", 0, false, ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "61fbe07e-d742-4c46-9fbe-72ec82521432"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=0.3ms
UPDATE "auth"."users" SET "confirmed_at" = $1, "updated_at" = $2 WHERE "id" = $3 [~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "61fbe07e-d742-4c46-9fbe-72ec82521432"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=0.3ms
SELECT u0."id", u0."email", u0."display_name", u0."hashed_password", u0."confirmed_at", u0."failed_login_attempts", u0."locked_at", u0."password_changed_at", u0."pending_email", u0."deleted_at", u0."scheduled_deletion_at", u0."original_email", u0."must_change_password", u0."inserted_at", u0."updated_at" FROM "auth"."users" AS u0 WHERE (u0."email" = $1) ["loadtest-15-3051e976695b31af73591cded1bab73f@demo.tasklane.test"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=0.4ms
INSERT INTO "auth"."users" ("email","hashed_password","display_name","failed_login_attempts","must_change_password","password_changed_at","inserted_at","updated_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9) ["loadtest-15-3051e976695b31af73591cded1bab73f@demo.tasklane.test", "$argon2id$v=19$m=4096,t=2,p=4$goKLrpCxn8vcKg8TVwY/Mw$GzOARZ9Do5DwNnOTzoy40uKpVyliPzfAyXCe41src2c", "Load Test User 15 Very Long Display Name bulk-15-3f3f0167", 0, false, ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "5b91f2ba-943c-4a04-a0cd-991a00c0bb79"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=0.3ms
UPDATE "auth"."users" SET "confirmed_at" = $1, "updated_at" = $2 WHERE "id" = $3 [~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "5b91f2ba-943c-4a04-a0cd-991a00c0bb79"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=0.3ms
SELECT u0."id", u0."email", u0."display_name", u0."hashed_password", u0."confirmed_at", u0."failed_login_attempts", u0."locked_at", u0."password_changed_at", u0."pending_email", u0."deleted_at", u0."scheduled_deletion_at", u0."original_email", u0."must_change_password", u0."inserted_at", u0."updated_at" FROM "auth"."users" AS u0 WHERE (u0."email" = $1) ["loadtest-16-488ea2648ff83c37fe53cc7832152555@demo.tasklane.test"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=0.4ms
INSERT INTO "auth"."users" ("email","hashed_password","display_name","failed_login_attempts","must_change_password","password_changed_at","inserted_at","updated_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9) ["loadtest-16-488ea2648ff83c37fe53cc7832152555@demo.tasklane.test", "$argon2id$v=19$m=4096,t=2,p=4$0vWpjZDRpXOldd7mFAaLsQ$tYhkYjZFeOjU0mfA6m33SEqgKW0jwh92OWHovSvEI0g", "Load Test User 16 Very Long Display Name bulk-16-e54653be", 0, false, ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "d87fd8fd-bd61-4334-80ac-32c6988b9083"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=0.3ms
UPDATE "auth"."users" SET "confirmed_at" = $1, "updated_at" = $2 WHERE "id" = $3 [~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "d87fd8fd-bd61-4334-80ac-32c6988b9083"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=0.2ms
SELECT u0."id", u0."email", u0."display_name", u0."hashed_password", u0."confirmed_at", u0."failed_login_attempts", u0."locked_at", u0."password_changed_at", u0."pending_email", u0."deleted_at", u0."scheduled_deletion_at", u0."original_email", u0."must_change_password", u0."inserted_at", u0."updated_at" FROM "auth"."users" AS u0 WHERE (u0."email" = $1) ["loadtest-17-390bbc5f634e609140dca2b12048a5b3@demo.tasklane.test"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=0.4ms
INSERT INTO "auth"."users" ("email","hashed_password","display_name","failed_login_attempts","must_change_password","password_changed_at","inserted_at","updated_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9) ["loadtest-17-390bbc5f634e609140dca2b12048a5b3@demo.tasklane.test", "$argon2id$v=19$m=4096,t=2,p=4$SCzYl4wpV3ioBht0SEBSEQ$QPzyB0lVbc8UXZ44tJ60L9XJ44X3Nk+vGiNi3geDe/g", "Load Test User 17 Very Long Display Name bulk-17-58946f9b", 0, false, ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "02c096ac-1f07-4c6a-a343-fa8f107a206b"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=0.3ms
UPDATE "auth"."users" SET "confirmed_at" = $1, "updated_at" = $2 WHERE "id" = $3 [~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "02c096ac-1f07-4c6a-a343-fa8f107a206b"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=0.2ms
SELECT u0."id", u0."email", u0."display_name", u0."hashed_password", u0."confirmed_at", u0."failed_login_attempts", u0."locked_at", u0."password_changed_at", u0."pending_email", u0."deleted_at", u0."scheduled_deletion_at", u0."original_email", u0."must_change_password", u0."inserted_at", u0."updated_at" FROM "auth"."users" AS u0 WHERE (u0."email" = $1) ["loadtest-18-026ba0c0533a6f596edeb42d998c86dd@demo.tasklane.test"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=0.5ms
INSERT INTO "auth"."users" ("email","hashed_password","display_name","failed_login_attempts","must_change_password","password_changed_at","inserted_at","updated_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9) ["loadtest-18-026ba0c0533a6f596edeb42d998c86dd@demo.tasklane.test", "$argon2id$v=19$m=4096,t=2,p=4$sPM6gmiZFE02rTyC+YHwpA$1vCZ/CYRC/LNOIOm7oRNlCLMxdg1u7narP23e2nA2Co", "Load Test User 18 Very Long Display Name bulk-18-f0dcfb7b", 0, false, ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "3799eb97-084e-4d95-bf9f-9ab2f946cd18"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=0.3ms
UPDATE "auth"."users" SET "confirmed_at" = $1, "updated_at" = $2 WHERE "id" = $3 [~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "3799eb97-084e-4d95-bf9f-9ab2f946cd18"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=0.3ms
SELECT u0."id", u0."email", u0."display_name", u0."hashed_password", u0."confirmed_at", u0."failed_login_attempts", u0."locked_at", u0."password_changed_at", u0."pending_email", u0."deleted_at", u0."scheduled_deletion_at", u0."original_email", u0."must_change_password", u0."inserted_at", u0."updated_at" FROM "auth"."users" AS u0 WHERE (u0."email" = $1) ["loadtest-19-7e89e9d15a241f37218300430e6b356e@demo.tasklane.test"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=0.4ms
INSERT INTO "auth"."users" ("email","hashed_password","display_name","failed_login_attempts","must_change_password","password_changed_at","inserted_at","updated_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9) ["loadtest-19-7e89e9d15a241f37218300430e6b356e@demo.tasklane.test", "$argon2id$v=19$m=4096,t=2,p=4$ZWM/RUCIrMCUbjePE5pJfQ$M5D0NetAnewtmagFo66EiXgYCev49fcP7zdFuIJWRV8", "Load Test User 19 Very Long Display Name bulk-19-b5d7c5d1", 0, false, ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "eb3f7d0f-576c-4577-aed0-64f01d60d88e"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=0.2ms
UPDATE "auth"."users" SET "confirmed_at" = $1, "updated_at" = $2 WHERE "id" = $3 [~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "eb3f7d0f-576c-4577-aed0-64f01d60d88e"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=0.2ms
SELECT u0."id", u0."email", u0."display_name", u0."hashed_password", u0."confirmed_at", u0."failed_login_attempts", u0."locked_at", u0."password_changed_at", u0."pending_email", u0."deleted_at", u0."scheduled_deletion_at", u0."original_email", u0."must_change_password", u0."inserted_at", u0."updated_at" FROM "auth"."users" AS u0 WHERE (u0."email" = $1) ["loadtest-20-7e46a96c2dd44e6aa050f2069991cbbc@demo.tasklane.test"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=0.4ms
INSERT INTO "auth"."users" ("email","hashed_password","display_name","failed_login_attempts","must_change_password","password_changed_at","inserted_at","updated_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9) ["loadtest-20-7e46a96c2dd44e6aa050f2069991cbbc@demo.tasklane.test", "$argon2id$v=19$m=4096,t=2,p=4$gp5cqzl1VMOChhqm05GYfQ$j35SdkpS+3EBSTCSsOqGbt/2cz9e8b1qt3ec+4Shqrc", "Load Test User 20 Very Long Display Name bulk-20-5252179d", 0, false, ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "48144af5-276c-4e66-af36-aa3d2fda229a"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=0.8ms
UPDATE "auth"."users" SET "confirmed_at" = $1, "updated_at" = $2 WHERE "id" = $3 [~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "48144af5-276c-4e66-af36-aa3d2fda229a"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=0.2ms
SELECT u0."id", u0."email", u0."display_name", u0."hashed_password", u0."confirmed_at", u0."failed_login_attempts", u0."locked_at", u0."password_changed_at", u0."pending_email", u0."deleted_at", u0."scheduled_deletion_at", u0."original_email", u0."must_change_password", u0."inserted_at", u0."updated_at" FROM "auth"."users" AS u0 WHERE (u0."email" = $1) ["loadtest-21-089f4e786781d4301a8009e091125306@demo.tasklane.test"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=0.4ms
INSERT INTO "auth"."users" ("email","hashed_password","display_name","failed_login_attempts","must_change_password","password_changed_at","inserted_at","updated_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9) ["loadtest-21-089f4e786781d4301a8009e091125306@demo.tasklane.test", "$argon2id$v=19$m=4096,t=2,p=4$Etr9U6zJDSrAKNIjUJfgeQ$m2uAy9t9EcHh4sPQHaUo7wHMvHqvHxKnpfBTj6xn1EY", "Load Test User 21 Very Long Display Name bulk-21-f9224484", 0, false, ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "d2e9e2c0-61b7-46d0-aca8-8ce25d3b89c5"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=0.2ms
UPDATE "auth"."users" SET "confirmed_at" = $1, "updated_at" = $2 WHERE "id" = $3 [~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "d2e9e2c0-61b7-46d0-aca8-8ce25d3b89c5"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=0.3ms
SELECT u0."id", u0."email", u0."display_name", u0."hashed_password", u0."confirmed_at", u0."failed_login_attempts", u0."locked_at", u0."password_changed_at", u0."pending_email", u0."deleted_at", u0."scheduled_deletion_at", u0."original_email", u0."must_change_password", u0."inserted_at", u0."updated_at" FROM "auth"."users" AS u0 WHERE (u0."email" = $1) ["loadtest-22-0bb24370baabd313e8a9eb946f94d45b@demo.tasklane.test"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=0.4ms
INSERT INTO "auth"."users" ("email","hashed_password","display_name","failed_login_attempts","must_change_password","password_changed_at","inserted_at","updated_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9) ["loadtest-22-0bb24370baabd313e8a9eb946f94d45b@demo.tasklane.test", "$argon2id$v=19$m=4096,t=2,p=4$UMP5W9B2aDOLDcT2HUqMuw$cA7yyUyC5O0IDJZAdNANSd2+cnPCrXPZam8hse6VCAU", "Load Test User 22 Very Long Display Name bulk-22-2f52d47d", 0, false, ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "dcb6169d-eec4-4d48-91c3-aa52cedba444"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=0.4ms
UPDATE "auth"."users" SET "confirmed_at" = $1, "updated_at" = $2 WHERE "id" = $3 [~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "dcb6169d-eec4-4d48-91c3-aa52cedba444"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=0.2ms
SELECT u0."id", u0."email", u0."display_name", u0."hashed_password", u0."confirmed_at", u0."failed_login_attempts", u0."locked_at", u0."password_changed_at", u0."pending_email", u0."deleted_at", u0."scheduled_deletion_at", u0."original_email", u0."must_change_password", u0."inserted_at", u0."updated_at" FROM "auth"."users" AS u0 WHERE (u0."email" = $1) ["loadtest-23-c6017f9662cac029d0139f440fed85f9@demo.tasklane.test"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=0.5ms
INSERT INTO "auth"."users" ("email","hashed_password","display_name","failed_login_attempts","must_change_password","password_changed_at","inserted_at","updated_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9) ["loadtest-23-c6017f9662cac029d0139f440fed85f9@demo.tasklane.test", "$argon2id$v=19$m=4096,t=2,p=4$D6h5/aLN8o0w/O53ulXHKQ$QUMvVK2N8l6fb/pLezv+xL91o9nvw4H+3PbzP/ujKKM", "Load Test User 23 Very Long Display Name bulk-23-423b762b", 0, false, ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "4b65f7f9-2515-4b91-8cec-ccb9c8731218"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=0.4ms
UPDATE "auth"."users" SET "confirmed_at" = $1, "updated_at" = $2 WHERE "id" = $3 [~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "4b65f7f9-2515-4b91-8cec-ccb9c8731218"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=0.2ms
SELECT u0."id", u0."email", u0."display_name", u0."hashed_password", u0."confirmed_at", u0."failed_login_attempts", u0."locked_at", u0."password_changed_at", u0."pending_email", u0."deleted_at", u0."scheduled_deletion_at", u0."original_email", u0."must_change_password", u0."inserted_at", u0."updated_at" FROM "auth"."users" AS u0 WHERE (u0."email" = $1) ["loadtest-24-2dcb272906019e2a99599c95a742c65a@demo.tasklane.test"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=0.5ms
INSERT INTO "auth"."users" ("email","hashed_password","display_name","failed_login_attempts","must_change_password","password_changed_at","inserted_at","updated_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9) ["loadtest-24-2dcb272906019e2a99599c95a742c65a@demo.tasklane.test", "$argon2id$v=19$m=4096,t=2,p=4$b0t5CH2bpZQ2+Xuxj71KfQ$KRYMT0ztrfXu+aWfuA4dsDglG3jLNhFOhrZirgM6MvA", "Load Test User 24 Very Long Display Name bulk-24-c039ae17", 0, false, ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "1d2045ff-3530-4646-8935-3838ea15d474"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=0.4ms
UPDATE "auth"."users" SET "confirmed_at" = $1, "updated_at" = $2 WHERE "id" = $3 [~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "1d2045ff-3530-4646-8935-3838ea15d474"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=0.2ms
SELECT u0."id", u0."email", u0."display_name", u0."hashed_password", u0."confirmed_at", u0."failed_login_attempts", u0."locked_at", u0."password_changed_at", u0."pending_email", u0."deleted_at", u0."scheduled_deletion_at", u0."original_email", u0."must_change_password", u0."inserted_at", u0."updated_at" FROM "auth"."users" AS u0 WHERE (u0."email" = $1) ["loadtest-25-b2c34648dc6b936f4ae7b418bd13dfc4@demo.tasklane.test"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=0.3ms
INSERT INTO "auth"."users" ("email","hashed_password","display_name","failed_login_attempts","must_change_password","password_changed_at","inserted_at","updated_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9) ["loadtest-25-b2c34648dc6b936f4ae7b418bd13dfc4@demo.tasklane.test", "$argon2id$v=19$m=4096,t=2,p=4$gytUXoNvwArZgEpqo20DCA$2fIzdYkYTA7oqyjFqLMzYhppMe0yOMIqB2T3aNbH5ZE", "Load Test User 25 Very Long Display Name bulk-25-6203a666", 0, false, ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "6245bdf3-5d0e-4488-ad3f-673465b1eae8"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=0.3ms
UPDATE "auth"."users" SET "confirmed_at" = $1, "updated_at" = $2 WHERE "id" = $3 [~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "6245bdf3-5d0e-4488-ad3f-673465b1eae8"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=0.2ms
SELECT u0."id", u0."email", u0."display_name", u0."hashed_password", u0."confirmed_at", u0."failed_login_attempts", u0."locked_at", u0."password_changed_at", u0."pending_email", u0."deleted_at", u0."scheduled_deletion_at", u0."original_email", u0."must_change_password", u0."inserted_at", u0."updated_at" FROM "auth"."users" AS u0 WHERE (u0."email" = $1) ["loadtest-26-126fb1ace2b10b5b5d06a7eed3b6f08a@demo.tasklane.test"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=0.5ms
INSERT INTO "auth"."users" ("email","hashed_password","display_name","failed_login_attempts","must_change_password","password_changed_at","inserted_at","updated_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9) ["loadtest-26-126fb1ace2b10b5b5d06a7eed3b6f08a@demo.tasklane.test", "$argon2id$v=19$m=4096,t=2,p=4$3Fm1lcGHDIzidWdb9hXm8w$3h4TfFekz/8IJ+Y//TiBjumCetMVUnJxW2bEPFEz4Jw", "Load Test User 26 Very Long Display Name bulk-26-00b8de14", 0, false, ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "72485063-dce0-4470-bca6-08efd6593c30"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=0.3ms
UPDATE "auth"."users" SET "confirmed_at" = $1, "updated_at" = $2 WHERE "id" = $3 [~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "72485063-dce0-4470-bca6-08efd6593c30"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=0.3ms
SELECT u0."id", u0."email", u0."display_name", u0."hashed_password", u0."confirmed_at", u0."failed_login_attempts", u0."locked_at", u0."password_changed_at", u0."pending_email", u0."deleted_at", u0."scheduled_deletion_at", u0."original_email", u0."must_change_password", u0."inserted_at", u0."updated_at" FROM "auth"."users" AS u0 WHERE (u0."email" = $1) ["loadtest-27-403ab9be8b629e330ac96a7376a09198@demo.tasklane.test"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=0.4ms
INSERT INTO "auth"."users" ("email","hashed_password","display_name","failed_login_attempts","must_change_password","password_changed_at","inserted_at","updated_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9) ["loadtest-27-403ab9be8b629e330ac96a7376a09198@demo.tasklane.test", "$argon2id$v=19$m=4096,t=2,p=4$z2JAE6rez/m1ltUFrARU2w$fnbkbfxRXzTA7/wq2wxzGlxMg8yApNKVDv4o02mJMmU", "Load Test User 27 Very Long Display Name bulk-27-38d80188", 0, false, ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "e813a17a-043e-4dca-988f-987a8bcad069"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=1.5ms
UPDATE "auth"."users" SET "confirmed_at" = $1, "updated_at" = $2 WHERE "id" = $3 [~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "e813a17a-043e-4dca-988f-987a8bcad069"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=0.3ms
SELECT u0."id", u0."email", u0."display_name", u0."hashed_password", u0."confirmed_at", u0."failed_login_attempts", u0."locked_at", u0."password_changed_at", u0."pending_email", u0."deleted_at", u0."scheduled_deletion_at", u0."original_email", u0."must_change_password", u0."inserted_at", u0."updated_at" FROM "auth"."users" AS u0 WHERE (u0."email" = $1) ["loadtest-28-6d2ac485600c7f772a8c43fad85bd0e1@demo.tasklane.test"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=0.3ms
INSERT INTO "auth"."users" ("email","hashed_password","display_name","failed_login_attempts","must_change_password","password_changed_at","inserted_at","updated_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9) ["loadtest-28-6d2ac485600c7f772a8c43fad85bd0e1@demo.tasklane.test", "$argon2id$v=19$m=4096,t=2,p=4$0QeZYGgIEAFLFh3kscedvg$RJa0merhOlbwCDwynRI8MmlOUl0LWC7K7ODKLzA9Nsk", "Load Test User 28 Very Long Display Name bulk-28-ccece0a3", 0, false, ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "9a8459e8-fe7f-4272-956c-ec4fb2941177"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=0.2ms
UPDATE "auth"."users" SET "confirmed_at" = $1, "updated_at" = $2 WHERE "id" = $3 [~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "9a8459e8-fe7f-4272-956c-ec4fb2941177"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=0.2ms
SELECT u0."id", u0."email", u0."display_name", u0."hashed_password", u0."confirmed_at", u0."failed_login_attempts", u0."locked_at", u0."password_changed_at", u0."pending_email", u0."deleted_at", u0."scheduled_deletion_at", u0."original_email", u0."must_change_password", u0."inserted_at", u0."updated_at" FROM "auth"."users" AS u0 WHERE (u0."email" = $1) ["loadtest-29-38d8ddd10bd50a0ca1076223615cd81e@demo.tasklane.test"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=0.3ms
INSERT INTO "auth"."users" ("email","hashed_password","display_name","failed_login_attempts","must_change_password","password_changed_at","inserted_at","updated_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9) ["loadtest-29-38d8ddd10bd50a0ca1076223615cd81e@demo.tasklane.test", "$argon2id$v=19$m=4096,t=2,p=4$ADQ6PcnjmpzoZ8QTtnou6g$IbtAIRGRnrNFXA/ZT7tmbr31nIfQg8vkHSEhoYl+d9E", "Load Test User 29 Very Long Display Name bulk-29-96ce3877", 0, false, ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "dde3ae13-1666-4788-a1d6-0230866e239f"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=0.2ms
UPDATE "auth"."users" SET "confirmed_at" = $1, "updated_at" = $2 WHERE "id" = $3 [~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "dde3ae13-1666-4788-a1d6-0230866e239f"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=0.2ms
SELECT u0."id", u0."email", u0."display_name", u0."hashed_password", u0."confirmed_at", u0."failed_login_attempts", u0."locked_at", u0."password_changed_at", u0."pending_email", u0."deleted_at", u0."scheduled_deletion_at", u0."original_email", u0."must_change_password", u0."inserted_at", u0."updated_at" FROM "auth"."users" AS u0 WHERE (u0."email" = $1) ["loadtest-30-f53993728c22c0c00426eee4a15adbc7@demo.tasklane.test"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=0.3ms
INSERT INTO "auth"."users" ("email","hashed_password","display_name","failed_login_attempts","must_change_password","password_changed_at","inserted_at","updated_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9) ["loadtest-30-f53993728c22c0c00426eee4a15adbc7@demo.tasklane.test", "$argon2id$v=19$m=4096,t=2,p=4$pVIImwHC/xnW9wbxv/V+Og$ARurivPi16yjzZmd8CoM2jaMcrOtCqAcx4AMjyG8vJE", "Load Test User 30 Very Long Display Name bulk-30-153780a5", 0, false, ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "10927c2b-b8c9-44f5-a276-6bbe04010ffc"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=0.2ms
UPDATE "auth"."users" SET "confirmed_at" = $1, "updated_at" = $2 WHERE "id" = $3 [~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "10927c2b-b8c9-44f5-a276-6bbe04010ffc"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=0.3ms
SELECT u0."id", u0."email", u0."display_name", u0."hashed_password", u0."confirmed_at", u0."failed_login_attempts", u0."locked_at", u0."password_changed_at", u0."pending_email", u0."deleted_at", u0."scheduled_deletion_at", u0."original_email", u0."must_change_password", u0."inserted_at", u0."updated_at" FROM "auth"."users" AS u0 WHERE (u0."email" = $1) ["loadtest-31-381e3883288547540a0163f49ae0fbad@demo.tasklane.test"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=1.4ms
INSERT INTO "auth"."users" ("email","hashed_password","display_name","failed_login_attempts","must_change_password","password_changed_at","inserted_at","updated_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9) ["loadtest-31-381e3883288547540a0163f49ae0fbad@demo.tasklane.test", "$argon2id$v=19$m=4096,t=2,p=4$Jip4ET95HiwJRku932dLvg$lwSRNsplbEEZsEnHzw8aUzyj/24g/wfXv8g/3XV2cW0", "Load Test User 31 Very Long Display Name bulk-31-e04536c3", 0, false, ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "cda43403-65c2-4d4c-9183-a75e6d668dcb"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=0.3ms
UPDATE "auth"."users" SET "confirmed_at" = $1, "updated_at" = $2 WHERE "id" = $3 [~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "cda43403-65c2-4d4c-9183-a75e6d668dcb"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=0.3ms
SELECT u0."id", u0."email", u0."display_name", u0."hashed_password", u0."confirmed_at", u0."failed_login_attempts", u0."locked_at", u0."password_changed_at", u0."pending_email", u0."deleted_at", u0."scheduled_deletion_at", u0."original_email", u0."must_change_password", u0."inserted_at", u0."updated_at" FROM "auth"."users" AS u0 WHERE (u0."email" = $1) ["loadtest-32-a72681954389c865c6e505f7c1419b01@demo.tasklane.test"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=0.3ms
INSERT INTO "auth"."users" ("email","hashed_password","display_name","failed_login_attempts","must_change_password","password_changed_at","inserted_at","updated_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9) ["loadtest-32-a72681954389c865c6e505f7c1419b01@demo.tasklane.test", "$argon2id$v=19$m=4096,t=2,p=4$mece6FXnWIvd0bbwyH2dtA$ABEGjpYg173FZPDc1a+HzhnOo4xPsv9ZNVB0ntP/BvM", "Load Test User 32 Very Long Display Name bulk-32-3ac79ca8", 0, false, ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "8360868b-eee3-4184-b599-5395e4506330"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=0.3ms
UPDATE "auth"."users" SET "confirmed_at" = $1, "updated_at" = $2 WHERE "id" = $3 [~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "8360868b-eee3-4184-b599-5395e4506330"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=0.2ms
SELECT u0."id", u0."email", u0."display_name", u0."hashed_password", u0."confirmed_at", u0."failed_login_attempts", u0."locked_at", u0."password_changed_at", u0."pending_email", u0."deleted_at", u0."scheduled_deletion_at", u0."original_email", u0."must_change_password", u0."inserted_at", u0."updated_at" FROM "auth"."users" AS u0 WHERE (u0."email" = $1) ["loadtest-33-ec53dc99b3505c27066510a0b31aacbe@demo.tasklane.test"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=0.6ms
INSERT INTO "auth"."users" ("email","hashed_password","display_name","failed_login_attempts","must_change_password","password_changed_at","inserted_at","updated_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9) ["loadtest-33-ec53dc99b3505c27066510a0b31aacbe@demo.tasklane.test", "$argon2id$v=19$m=4096,t=2,p=4$sj/ooAanoZZcvKSYacYeGg$WoCE6TatJaSHbqRTeH/8romESc3XZ04X1obXaH0yLQU", "Load Test User 33 Very Long Display Name bulk-33-e76098e4", 0, false, ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "7f4afcf8-de9c-4189-97c7-e005e37c86dd"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=0.2ms
UPDATE "auth"."users" SET "confirmed_at" = $1, "updated_at" = $2 WHERE "id" = $3 [~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "7f4afcf8-de9c-4189-97c7-e005e37c86dd"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=0.3ms
SELECT u0."id", u0."email", u0."display_name", u0."hashed_password", u0."confirmed_at", u0."failed_login_attempts", u0."locked_at", u0."password_changed_at", u0."pending_email", u0."deleted_at", u0."scheduled_deletion_at", u0."original_email", u0."must_change_password", u0."inserted_at", u0."updated_at" FROM "auth"."users" AS u0 WHERE (u0."email" = $1) ["loadtest-34-f0573ebac67a1c404130d326706baaec@demo.tasklane.test"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=0.3ms
INSERT INTO "auth"."users" ("email","hashed_password","display_name","failed_login_attempts","must_change_password","password_changed_at","inserted_at","updated_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9) ["loadtest-34-f0573ebac67a1c404130d326706baaec@demo.tasklane.test", "$argon2id$v=19$m=4096,t=2,p=4$8KtTcGSmb1PzrG/Pl4DvWg$fMITnc0oSL5X9m33k/CWLGcHR+BNPPniE8clFbJpEPc", "Load Test User 34 Very Long Display Name bulk-34-e2121a97", 0, false, ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "e6eb185f-185f-4c13-83dd-b3526beee00f"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=0.2ms
UPDATE "auth"."users" SET "confirmed_at" = $1, "updated_at" = $2 WHERE "id" = $3 [~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "e6eb185f-185f-4c13-83dd-b3526beee00f"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=0.2ms
SELECT u0."id", u0."email", u0."display_name", u0."hashed_password", u0."confirmed_at", u0."failed_login_attempts", u0."locked_at", u0."password_changed_at", u0."pending_email", u0."deleted_at", u0."scheduled_deletion_at", u0."original_email", u0."must_change_password", u0."inserted_at", u0."updated_at" FROM "auth"."users" AS u0 WHERE (u0."email" = $1) ["loadtest-35-8cfd40b4a6ec4c202f342baf502c723a@demo.tasklane.test"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=1.6ms
INSERT INTO "auth"."users" ("email","hashed_password","display_name","failed_login_attempts","must_change_password","password_changed_at","inserted_at","updated_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9) ["loadtest-35-8cfd40b4a6ec4c202f342baf502c723a@demo.tasklane.test", "$argon2id$v=19$m=4096,t=2,p=4$xopgMePOAuv3B2lVD3TlIA$ykFJHePahA+UJRxv32mXKwsuwsioB4Kj6w0cvpSriuY", "Load Test User 35 Very Long Display Name bulk-35-81349439", 0, false, ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "71d8e21d-256d-44fd-9f0d-87205dd88293"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=0.4ms
UPDATE "auth"."users" SET "confirmed_at" = $1, "updated_at" = $2 WHERE "id" = $3 [~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "71d8e21d-256d-44fd-9f0d-87205dd88293"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=0.3ms
SELECT u0."id", u0."email", u0."display_name", u0."hashed_password", u0."confirmed_at", u0."failed_login_attempts", u0."locked_at", u0."password_changed_at", u0."pending_email", u0."deleted_at", u0."scheduled_deletion_at", u0."original_email", u0."must_change_password", u0."inserted_at", u0."updated_at" FROM "auth"."users" AS u0 WHERE (u0."email" = $1) ["loadtest-36-d766edaeb218564a7217313e4a7fc3a0@demo.tasklane.test"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=0.3ms
INSERT INTO "auth"."users" ("email","hashed_password","display_name","failed_login_attempts","must_change_password","password_changed_at","inserted_at","updated_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9) ["loadtest-36-d766edaeb218564a7217313e4a7fc3a0@demo.tasklane.test", "$argon2id$v=19$m=4096,t=2,p=4$GB46EoiKk8UimjElIYPMKg$VvjltI1mWcG3FsHSWE5/33wRr1grdsaNUjMLVsQBS1g", "Load Test User 36 Very Long Display Name bulk-36-b48e4850", 0, false, ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "2f08dbbc-de77-4420-a670-df86408f1978"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="users" db=0.4ms
UPDATE "auth"."users" SET "confirmed_at" = $1, "updated_at" = $2 WHERE "id" = $3 [~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "2f08dbbc-de77-4420-a670-df86408f1978"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK db=0.8ms
commit []
[90m↳ Example.Demo.Seeds.seed_bulk_users/0, at: lib/example/demo/seeds.ex:124[0m
[debug] QUERY OK source="users" db=1.3ms queue=1.0ms idle=155.7ms
SELECT count(*) FROM "auth"."users" AS u0 WHERE (u0."email" = $1) ["loadtest-i18n-rtl@demo.tasklane.test"]
[90m↳ Example.Demo.Seeds.seed_bulk_users/0, at: lib/example/demo/seeds.ex:177[0m
[debug] QUERY OK source="users" db=1.9ms idle=158.1ms
SELECT u0."id", u0."email", u0."display_name", u0."hashed_password", u0."confirmed_at", u0."failed_login_attempts", u0."locked_at", u0."password_changed_at", u0."pending_email", u0."deleted_at", u0."scheduled_deletion_at", u0."original_email", u0."must_change_password", u0."inserted_at", u0."updated_at" FROM "auth"."users" AS u0 WHERE (u0."email" = $1) ["loadtest-i18n-rtl@demo.tasklane.test"]
[90m↳ Example.Demo.Seeds.upsert_user/1, at: lib/example/demo/seeds.ex:229[0m
[debug] QUERY OK db=0.4ms idle=161.5ms
begin []
[90m↳ anonymous fn/3 in Sigra.Auth.register/3, at: lib/sigra/auth.ex:167[0m
[debug] QUERY OK source="users" db=0.8ms
INSERT INTO "auth"."users" ("email","hashed_password","display_name","failed_login_attempts","must_change_password","password_changed_at","inserted_at","updated_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9) ["loadtest-i18n-rtl@demo.tasklane.test", "$argon2id$v=19$m=4096,t=2,p=4$5JuWs21dO6aeUlM9yVra5w$uv2ntfmoTCoPQXTiPfnEreLKq0P11Cs/Lrqk12OneDc", "张三李四 مستخدم café résumé 🌏 Test", 0, false, ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "c4fe2a5b-ded4-4f1f-8503-0adca467e2b9"]
[90m↳ anonymous fn/3 in Sigra.Auth.register/3, at: lib/sigra/auth.ex:167[0m
[debug] QUERY OK db=0.6ms
commit []
[90m↳ anonymous fn/3 in Sigra.Auth.register/3, at: lib/sigra/auth.ex:167[0m
[debug] QUERY OK source="users" db=1.1ms queue=0.7ms idle=164.4ms
UPDATE "auth"."users" SET "confirmed_at" = $1, "updated_at" = $2 WHERE "id" = $3 [~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "c4fe2a5b-ded4-4f1f-8503-0adca467e2b9"]
[90m↳ Example.Demo.Seeds.seed_bulk_users/0, at: lib/example/demo/seeds.ex:190[0m
[debug] QUERY OK source="users" db=2.1ms idle=167.8ms
SELECT u0."id", u0."email", u0."display_name", u0."hashed_password", u0."confirmed_at", u0."failed_login_attempts", u0."locked_at", u0."password_changed_at", u0."pending_email", u0."deleted_at", u0."scheduled_deletion_at", u0."original_email", u0."must_change_password", u0."inserted_at", u0."updated_at" FROM "auth"."users" AS u0 WHERE (u0."email" = $1) ["admin@demo.tasklane.test"]
[90m↳ Example.Demo.Seeds.upsert_user/1, at: lib/example/demo/seeds.ex:229[0m
[debug] QUERY OK db=0.3ms idle=171.2ms
begin []
[90m↳ anonymous fn/3 in Sigra.Auth.register/3, at: lib/sigra/auth.ex:167[0m
[debug] QUERY OK source="users" db=0.7ms
INSERT INTO "auth"."users" ("email","hashed_password","display_name","failed_login_attempts","must_change_password","password_changed_at","inserted_at","updated_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9) ["admin@demo.tasklane.test", "$argon2id$v=19$m=4096,t=2,p=4$Gq/v+Ia2BMKGD2+WJcPvEw$fsekJY0KztlgqBzV4Czdf0QtLSzyofjq2YZDcKrj1/0", "Admin (operator)", 0, false, ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "eea6751a-66cf-4db7-9b42-7f645d94820c"]
[90m↳ anonymous fn/3 in Sigra.Auth.register/3, at: lib/sigra/auth.ex:167[0m
[debug] QUERY OK db=0.5ms
commit []
[90m↳ anonymous fn/3 in Sigra.Auth.register/3, at: lib/sigra/auth.ex:167[0m
[debug] QUERY OK source="users" db=1.1ms queue=0.7ms idle=173.8ms
UPDATE "auth"."users" SET "confirmed_at" = $1, "updated_at" = $2 WHERE "id" = $3 [~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "eea6751a-66cf-4db7-9b42-7f645d94820c"]
[90m↳ Example.Demo.Seeds.patch_user_state/2, at: lib/example/demo/seeds.ex:265[0m
[debug] QUERY OK source="users" db=1.6ms idle=175.7ms
SELECT u0."id", u0."email", u0."display_name", u0."hashed_password", u0."confirmed_at", u0."failed_login_attempts", u0."locked_at", u0."password_changed_at", u0."pending_email", u0."deleted_at", u0."scheduled_deletion_at", u0."original_email", u0."must_change_password", u0."inserted_at", u0."updated_at" FROM "auth"."users" AS u0 WHERE (u0."email" = $1) ["alice@demo.tasklane.test"]
[90m↳ Example.Demo.Seeds.upsert_user/1, at: lib/example/demo/seeds.ex:229[0m
[debug] QUERY OK db=0.4ms idle=176.6ms
begin []
[90m↳ anonymous fn/3 in Sigra.Auth.register/3, at: lib/sigra/auth.ex:167[0m
[debug] QUERY OK source="users" db=0.4ms
INSERT INTO "auth"."users" ("email","hashed_password","display_name","failed_login_attempts","must_change_password","password_changed_at","inserted_at","updated_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9) ["alice@demo.tasklane.test", "$argon2id$v=19$m=4096,t=2,p=4$EQmjk7vzZjVZJB0252obJw$uRKI5JVcl6UQni7zOCtVCCjhQMzrl9HTzYY8OUrdVm8", "Alice", 0, false, ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "de316a7d-9611-40d5-9b49-a6ed16435b1c"]
[90m↳ anonymous fn/3 in Sigra.Auth.register/3, at: lib/sigra/auth.ex:167[0m
[debug] QUERY OK db=0.5ms
commit []
[90m↳ anonymous fn/3 in Sigra.Auth.register/3, at: lib/sigra/auth.ex:167[0m
[debug] QUERY OK source="users" db=0.7ms idle=27.5ms
UPDATE "auth"."users" SET "confirmed_at" = $1, "updated_at" = $2 WHERE "id" = $3 [~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "de316a7d-9611-40d5-9b49-a6ed16435b1c"]
[90m↳ Example.Demo.Seeds.patch_user_state/2, at: lib/example/demo/seeds.ex:265[0m
[debug] QUERY OK source="users" db=0.9ms idle=24.1ms
SELECT u0."id", u0."email", u0."display_name", u0."hashed_password", u0."confirmed_at", u0."failed_login_attempts", u0."locked_at", u0."password_changed_at", u0."pending_email", u0."deleted_at", u0."scheduled_deletion_at", u0."original_email", u0."must_change_password", u0."inserted_at", u0."updated_at" FROM "auth"."users" AS u0 WHERE (u0."email" = $1) ["bob@demo.tasklane.test"]
[90m↳ Example.Demo.Seeds.upsert_user/1, at: lib/example/demo/seeds.ex:229[0m
[debug] QUERY OK db=0.4ms idle=24.3ms
begin []
[90m↳ anonymous fn/3 in Sigra.Auth.register/3, at: lib/sigra/auth.ex:167[0m
[debug] QUERY OK source="users" db=0.4ms
INSERT INTO "auth"."users" ("email","hashed_password","display_name","failed_login_attempts","must_change_password","password_changed_at","inserted_at","updated_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9) ["bob@demo.tasklane.test", "$argon2id$v=19$m=4096,t=2,p=4$Xbm63UTsKV1tzieeOUQdFw$SyzmttIdRIgfrq6Bl+p5APg1tgOv7IRk8/u+v7ewB+0", "Bob", 0, false, ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "dc0df233-a6a1-4b8b-8baa-63b409fb7ad9"]
[90m↳ anonymous fn/3 in Sigra.Auth.register/3, at: lib/sigra/auth.ex:167[0m
[debug] QUERY OK db=0.5ms
commit []
[90m↳ anonymous fn/3 in Sigra.Auth.register/3, at: lib/sigra/auth.ex:167[0m
[debug] QUERY OK source="users" db=0.9ms queue=0.4ms idle=22.3ms
UPDATE "auth"."users" SET "confirmed_at" = $1, "updated_at" = $2 WHERE "id" = $3 [~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "dc0df233-a6a1-4b8b-8baa-63b409fb7ad9"]
[90m↳ Example.Demo.Seeds.patch_user_state/2, at: lib/example/demo/seeds.ex:265[0m
[debug] QUERY OK source="users" db=1.1ms idle=21.8ms
SELECT u0."id", u0."email", u0."display_name", u0."hashed_password", u0."confirmed_at", u0."failed_login_attempts", u0."locked_at", u0."password_changed_at", u0."pending_email", u0."deleted_at", u0."scheduled_deletion_at", u0."original_email", u0."must_change_password", u0."inserted_at", u0."updated_at" FROM "auth"."users" AS u0 WHERE (u0."email" = $1) ["carol@demo.tasklane.test"]
[90m↳ Example.Demo.Seeds.upsert_user/1, at: lib/example/demo/seeds.ex:229[0m
[debug] QUERY OK db=0.4ms idle=20.6ms
begin []
[90m↳ anonymous fn/3 in Sigra.Auth.register/3, at: lib/sigra/auth.ex:167[0m
[debug] QUERY OK source="users" db=0.5ms
INSERT INTO "auth"."users" ("email","hashed_password","display_name","failed_login_attempts","must_change_password","password_changed_at","inserted_at","updated_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9) ["carol@demo.tasklane.test", "$argon2id$v=19$m=4096,t=2,p=4$v5QU80kyiWrjhJVtvN543A$NCpUk0P2L6Hc1g4B0ChplljFRR+lSnVqZXmfLqeXLzA", "Carol", 0, false, ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "85ec1ffb-18af-4470-8f14-ffcd74073ab9"]
[90m↳ anonymous fn/3 in Sigra.Auth.register/3, at: lib/sigra/auth.ex:167[0m
[debug] QUERY OK db=0.5ms
commit []
[90m↳ anonymous fn/3 in Sigra.Auth.register/3, at: lib/sigra/auth.ex:167[0m
[debug] QUERY OK source="users" db=0.9ms queue=0.4ms idle=19.0ms
UPDATE "auth"."users" SET "confirmed_at" = $1, "updated_at" = $2 WHERE "id" = $3 [~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "85ec1ffb-18af-4470-8f14-ffcd74073ab9"]
[90m↳ Example.Demo.Seeds.patch_user_state/2, at: lib/example/demo/seeds.ex:265[0m
[debug] QUERY OK source="users" db=0.9ms idle=18.6ms
SELECT u0."id", u0."email", u0."display_name", u0."hashed_password", u0."confirmed_at", u0."failed_login_attempts", u0."locked_at", u0."password_changed_at", u0."pending_email", u0."deleted_at", u0."scheduled_deletion_at", u0."original_email", u0."must_change_password", u0."inserted_at", u0."updated_at" FROM "auth"."users" AS u0 WHERE (u0."email" = $1) ["dave@demo.tasklane.test"]
[90m↳ Example.Demo.Seeds.upsert_user/1, at: lib/example/demo/seeds.ex:229[0m
[debug] QUERY OK db=0.3ms idle=19.1ms
begin []
[90m↳ anonymous fn/3 in Sigra.Auth.register/3, at: lib/sigra/auth.ex:167[0m
[debug] QUERY OK source="users" db=0.4ms
INSERT INTO "auth"."users" ("email","hashed_password","display_name","failed_login_attempts","must_change_password","password_changed_at","inserted_at","updated_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9) ["dave@demo.tasklane.test", "$argon2id$v=19$m=4096,t=2,p=4$JdxNea3SEEsXwfKJcc4dTg$VXdM9glmjmks4NthkGm2L/ebak53XxwNrztMYROPKEI", "Dave", 0, false, ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "b2159584-5930-4bc6-9a60-1f0339bd677a"]
[90m↳ anonymous fn/3 in Sigra.Auth.register/3, at: lib/sigra/auth.ex:167[0m
[debug] QUERY OK db=0.6ms
commit []
[90m↳ anonymous fn/3 in Sigra.Auth.register/3, at: lib/sigra/auth.ex:167[0m
[debug] QUERY OK source="users" db=0.8ms queue=0.4ms idle=17.3ms
UPDATE "auth"."users" SET "locked_at" = $1, "failed_login_attempts" = $2, "updated_at" = $3 WHERE "id" = $4 [~U[2026-05-14 09:00:00Z], 5, ~U[2026-11-20 03:18:27Z], "b2159584-5930-4bc6-9a60-1f0339bd677a"]
[90m↳ Example.Demo.Seeds.patch_user_state/2, at: lib/example/demo/seeds.ex:266[0m
[debug] QUERY OK source="users" db=0.4ms queue=0.3ms idle=17.9ms
UPDATE "auth"."users" SET "hashed_password" = $1, "updated_at" = $2 WHERE "id" = $3 [nil, ~U[2026-11-20 03:18:27Z], "b2159584-5930-4bc6-9a60-1f0339bd677a"]
[90m↳ anonymous fn/1 in Example.Demo.Seeds.seed_users/0, at: lib/example/demo/seeds.ex:203[0m
[debug] QUERY OK source="users" db=0.5ms idle=17.7ms
SELECT u0."id", u0."email", u0."display_name", u0."hashed_password", u0."confirmed_at", u0."failed_login_attempts", u0."locked_at", u0."password_changed_at", u0."pending_email", u0."deleted_at", u0."scheduled_deletion_at", u0."original_email", u0."must_change_password", u0."inserted_at", u0."updated_at" FROM "auth"."users" AS u0 WHERE (u0."email" = $1) ["frank@demo.tasklane.test"]
[90m↳ Example.Demo.Seeds.upsert_user/1, at: lib/example/demo/seeds.ex:229[0m
[debug] QUERY OK db=0.4ms idle=16.5ms
begin []
[90m↳ anonymous fn/3 in Sigra.Auth.register/3, at: lib/sigra/auth.ex:167[0m
[debug] QUERY OK source="users" db=0.4ms
INSERT INTO "auth"."users" ("email","hashed_password","display_name","failed_login_attempts","must_change_password","password_changed_at","inserted_at","updated_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9) ["frank@demo.tasklane.test", "$argon2id$v=19$m=4096,t=2,p=4$5uU8NB0kuIXI7kyj3UfFIw$/MR4HkBZDOKi9BO8ppTIi5Y9OZXLWDQRIvvGZmRaNkI", "Frank", 0, false, ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "c1661b8e-33aa-4d50-9252-48a2142fabc4"]
[90m↳ anonymous fn/3 in Sigra.Auth.register/3, at: lib/sigra/auth.ex:167[0m
[debug] QUERY OK db=0.6ms
commit []
[90m↳ anonymous fn/3 in Sigra.Auth.register/3, at: lib/sigra/auth.ex:167[0m
[debug] QUERY OK source="users" db=0.7ms idle=16.7ms
UPDATE "auth"."users" SET "confirmed_at" = $1, "updated_at" = $2 WHERE "id" = $3 [~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "c1661b8e-33aa-4d50-9252-48a2142fabc4"]
[90m↳ Example.Demo.Seeds.patch_user_state/2, at: lib/example/demo/seeds.ex:265[0m
[debug] QUERY OK source="users" db=0.4ms queue=0.3ms idle=16.3ms
UPDATE "auth"."users" SET "scheduled_deletion_at" = $1, "deleted_at" = $2, "updated_at" = $3 WHERE "id" = $4 [~U[2026-05-30 08:00:00Z], ~U[2026-05-16 08:00:00Z], ~U[2026-11-20 03:18:27Z], "c1661b8e-33aa-4d50-9252-48a2142fabc4"]
[90m↳ anonymous fn/1 in Example.Demo.Seeds.seed_users/0, at: lib/example/demo/seeds.ex:203[0m
[debug] QUERY OK source="users" db=0.4ms idle=13.8ms
SELECT u0."id", u0."email", u0."display_name", u0."hashed_password", u0."confirmed_at", u0."failed_login_attempts", u0."locked_at", u0."password_changed_at", u0."pending_email", u0."deleted_at", u0."scheduled_deletion_at", u0."original_email", u0."must_change_password", u0."inserted_at", u0."updated_at" FROM "auth"."users" AS u0 WHERE (u0."email" = $1) ["morgan@demo.tasklane.test"]
[90m↳ Example.Demo.Seeds.upsert_user/1, at: lib/example/demo/seeds.ex:229[0m
[debug] QUERY OK db=0.3ms idle=13.9ms
begin []
[90m↳ anonymous fn/3 in Sigra.Auth.register/3, at: lib/sigra/auth.ex:167[0m
[debug] QUERY OK source="users" db=0.4ms
INSERT INTO "auth"."users" ("email","hashed_password","display_name","failed_login_attempts","must_change_password","password_changed_at","inserted_at","updated_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9) ["morgan@demo.tasklane.test", "$argon2id$v=19$m=4096,t=2,p=4$41sl9fpw96OND4wnO+JAjA$VgzB1EpMzpGU80rZMdK8UyBGgYzKVJ86T/RALgmsgTU", "Morgan (org admin)", 0, false, ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "a7c26725-f542-4cc6-92be-0d3588d2fbd7"]
[90m↳ anonymous fn/3 in Sigra.Auth.register/3, at: lib/sigra/auth.ex:167[0m
[debug] QUERY OK db=0.4ms
commit []
[90m↳ anonymous fn/3 in Sigra.Auth.register/3, at: lib/sigra/auth.ex:167[0m
[debug] QUERY OK source="users" db=0.6ms idle=14.3ms
UPDATE "auth"."users" SET "confirmed_at" = $1, "updated_at" = $2 WHERE "id" = $3 [~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "a7c26725-f542-4cc6-92be-0d3588d2fbd7"]
[90m↳ Example.Demo.Seeds.patch_user_state/2, at: lib/example/demo/seeds.ex:265[0m
[debug] QUERY OK source="users" db=0.3ms idle=11.9ms
SELECT u0."id", u0."email", u0."display_name", u0."hashed_password", u0."confirmed_at", u0."failed_login_attempts", u0."locked_at", u0."password_changed_at", u0."pending_email", u0."deleted_at", u0."scheduled_deletion_at", u0."original_email", u0."must_change_password", u0."inserted_at", u0."updated_at" FROM "auth"."users" AS u0 WHERE (u0."email" = $1) ["pat@demo.tasklane.test"]
[90m↳ Example.Demo.Seeds.upsert_user/1, at: lib/example/demo/seeds.ex:229[0m
[debug] QUERY OK db=0.3ms idle=12.0ms
begin []
[90m↳ anonymous fn/3 in Sigra.Auth.register/3, at: lib/sigra/auth.ex:167[0m
[debug] QUERY OK source="users" db=1.3ms
INSERT INTO "auth"."users" ("email","hashed_password","display_name","failed_login_attempts","must_change_password","password_changed_at","inserted_at","updated_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9) ["pat@demo.tasklane.test", "$argon2id$v=19$m=4096,t=2,p=4$YN7D00XbHis7PMn+nhjxpA$hLQQ/BGO/Rak9Oip6PIeqnNFECcYGnNi/3/ppjnGIjc", "Pat", 0, false, ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "878c9e8f-6db7-4c67-9a72-188afbc52056"]
[90m↳ anonymous fn/3 in Sigra.Auth.register/3, at: lib/sigra/auth.ex:167[0m
[debug] QUERY OK db=0.6ms
commit []
[90m↳ anonymous fn/3 in Sigra.Auth.register/3, at: lib/sigra/auth.ex:167[0m
[debug] QUERY OK source="users" db=0.6ms queue=0.3ms idle=13.5ms
UPDATE "auth"."users" SET "confirmed_at" = $1, "updated_at" = $2 WHERE "id" = $3 [~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "878c9e8f-6db7-4c67-9a72-188afbc52056"]
[90m↳ Example.Demo.Seeds.patch_user_state/2, at: lib/example/demo/seeds.ex:265[0m
[debug] QUERY OK source="users" db=0.5ms idle=13.9ms
SELECT u0."id", u0."email", u0."display_name", u0."hashed_password", u0."confirmed_at", u0."failed_login_attempts", u0."locked_at", u0."password_changed_at", u0."pending_email", u0."deleted_at", u0."scheduled_deletion_at", u0."original_email", u0."must_change_password", u0."inserted_at", u0."updated_at" FROM "auth"."users" AS u0 WHERE (u0."email" = $1) ["grace@demo.tasklane.test"]
[90m↳ Example.Demo.Seeds.upsert_user/1, at: lib/example/demo/seeds.ex:229[0m
[debug] QUERY OK db=0.3ms idle=12.5ms
begin []
[90m↳ anonymous fn/3 in Sigra.Auth.register/3, at: lib/sigra/auth.ex:167[0m
[debug] QUERY OK source="users" db=0.4ms
INSERT INTO "auth"."users" ("email","hashed_password","display_name","failed_login_attempts","must_change_password","password_changed_at","inserted_at","updated_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9) ["grace@demo.tasklane.test", "$argon2id$v=19$m=4096,t=2,p=4$CobYsZNoUVz9KLz3ZnqDoA$XhDMkJcQKP3uNTzTNdBLcnO6IsAkJNsp9baFAHk+Rfs", "Grace", 0, false, ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "db2957c6-bd3c-450f-8e6f-89fbac4f0487"]
[90m↳ anonymous fn/3 in Sigra.Auth.register/3, at: lib/sigra/auth.ex:167[0m
[debug] QUERY OK db=0.4ms
commit []
[90m↳ anonymous fn/3 in Sigra.Auth.register/3, at: lib/sigra/auth.ex:167[0m
[debug] QUERY OK source="users" db=0.6ms idle=13.2ms
UPDATE "auth"."users" SET "confirmed_at" = $1, "updated_at" = $2 WHERE "id" = $3 [~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "db2957c6-bd3c-450f-8e6f-89fbac4f0487"]
[90m↳ Example.Demo.Seeds.patch_user_state/2, at: lib/example/demo/seeds.ex:265[0m
[debug] QUERY OK source="users" db=0.5ms idle=13.1ms
UPDATE "auth"."users" SET "scheduled_deletion_at" = $1, "deleted_at" = $2, "updated_at" = $3 WHERE "id" = $4 [~U[2026-05-30 08:00:00Z], ~U[2026-05-16 08:00:00Z], ~U[2026-11-20 03:18:27Z], "db2957c6-bd3c-450f-8e6f-89fbac4f0487"]
[90m↳ anonymous fn/1 in Example.Demo.Seeds.seed_users/0, at: lib/example/demo/seeds.ex:203[0m
[debug] QUERY OK source="users" db=0.4ms idle=13.3ms
SELECT u0."id", u0."email", u0."display_name", u0."hashed_password", u0."confirmed_at", u0."failed_login_attempts", u0."locked_at", u0."password_changed_at", u0."pending_email", u0."deleted_at", u0."scheduled_deletion_at", u0."original_email", u0."must_change_password", u0."inserted_at", u0."updated_at" FROM "auth"."users" AS u0 WHERE (u0."email" = $1) ["zoe@demo.tasklane.test"]
[90m↳ Example.Demo.Seeds.upsert_user/1, at: lib/example/demo/seeds.ex:229[0m
[debug] QUERY OK db=0.4ms idle=12.4ms
begin []
[90m↳ anonymous fn/3 in Sigra.Auth.register/3, at: lib/sigra/auth.ex:167[0m
[debug] QUERY OK source="users" db=0.3ms
INSERT INTO "auth"."users" ("email","hashed_password","display_name","failed_login_attempts","must_change_password","password_changed_at","inserted_at","updated_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9) ["zoe@demo.tasklane.test", "$argon2id$v=19$m=4096,t=2,p=4$KuOuxDAlnXJLGesudXhesw$hXOyWgpeB0wIC8g7Mw27dp6isyrC2wZceuGc/HlVEHE", "Zoe", 0, false, ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "1dca84e2-310e-4ec0-9d0b-436aac27d088"]
[90m↳ anonymous fn/3 in Sigra.Auth.register/3, at: lib/sigra/auth.ex:167[0m
[debug] QUERY OK db=0.4ms
commit []
[90m↳ anonymous fn/3 in Sigra.Auth.register/3, at: lib/sigra/auth.ex:167[0m
[debug] QUERY OK source="users" db=0.5ms idle=13.1ms
UPDATE "auth"."users" SET "confirmed_at" = $1, "updated_at" = $2 WHERE "id" = $3 [~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "1dca84e2-310e-4ec0-9d0b-436aac27d088"]
[90m↳ Example.Demo.Seeds.patch_user_state/2, at: lib/example/demo/seeds.ex:265[0m
[debug] QUERY OK source="organizations" db=0.5ms queue=0.5ms idle=14.3ms
SELECT o0."id", o0."name", o0."slug", o0."deleted_at", o0."personal", o0."owner_user_id", o0."inserted_at", o0."updated_at" FROM "auth"."organizations" AS o0 WHERE (o0."slug" = $1) ["acme-corp"]
[90m↳ Example.Demo.Seeds.upsert_organization/2, at: lib/example/demo/seeds.ex:349[0m
[debug] QUERY OK source="organizations" db=0.9ms queue=0.6ms idle=14.3ms
INSERT INTO "auth"."organizations" ("name","slug","personal","inserted_at","updated_at","id") VALUES ($1,$2,$3,$4,$5,$6) ON CONFLICT DO NOTHING ["Acme Corp", "acme-corp", false, ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "8934d878-9437-4055-8d17-5b692d924add"]
[90m↳ Example.Demo.Seeds.upsert_organization/2, at: lib/example/demo/seeds.ex:356[0m
[debug] QUERY OK source="organizations" db=0.8ms idle=15.0ms
SELECT o0."id", o0."name", o0."slug", o0."deleted_at", o0."personal", o0."owner_user_id", o0."inserted_at", o0."updated_at" FROM "auth"."organizations" AS o0 WHERE (o0."slug" = $1) ["beta-labs"]
[90m↳ Example.Demo.Seeds.upsert_organization/2, at: lib/example/demo/seeds.ex:349[0m
[debug] QUERY OK source="organizations" db=0.9ms queue=1.4ms idle=15.3ms
INSERT INTO "auth"."organizations" ("name","slug","personal","inserted_at","updated_at","id") VALUES ($1,$2,$3,$4,$5,$6) ON CONFLICT DO NOTHING ["Beta Labs", "beta-labs", false, ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "89944a62-392e-4a53-8de2-4524db7adf4e"]
[90m↳ Example.Demo.Seeds.upsert_organization/2, at: lib/example/demo/seeds.ex:356[0m
[debug] QUERY OK source="organizations" db=1.8ms idle=15.0ms
SELECT o0."id", o0."name", o0."slug", o0."deleted_at", o0."personal", o0."owner_user_id", o0."inserted_at", o0."updated_at" FROM "auth"."organizations" AS o0 WHERE (o0."slug" = $1) ["ghost-org"]
[90m↳ Example.Demo.Seeds.upsert_organization/2, at: lib/example/demo/seeds.ex:349[0m
[debug] QUERY OK source="organizations" db=0.6ms queue=0.4ms idle=16.2ms
INSERT INTO "auth"."organizations" ("name","slug","personal","inserted_at","updated_at","id") VALUES ($1,$2,$3,$4,$5,$6) ON CONFLICT DO NOTHING ["Ghost Org", "ghost-org", false, ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "b7add983-c62b-42f1-ae35-fd4de3c3bd89"]
[90m↳ Example.Demo.Seeds.upsert_organization/2, at: lib/example/demo/seeds.ex:356[0m
[debug] QUERY OK source="organization_memberships" db=1.0ms queue=0.5ms idle=17.7ms
INSERT INTO "auth"."organization_memberships" ("user_id","role","organization_id","inserted_at","updated_at","id") VALUES ($1,$2,$3,$4,$5,$6) ON CONFLICT ("user_id","organization_id") DO NOTHING ["eea6751a-66cf-4db7-9b42-7f645d94820c", :owner, "8934d878-9437-4055-8d17-5b692d924add", ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "b364c4b0-afb6-4a4f-97a4-b98c55dec7db"]
[90m↳ Example.Demo.Seeds.seed_memberships/3, at: lib/example/demo/seeds.ex:377[0m
[debug] QUERY OK source="organization_memberships" db=1.1ms queue=0.4ms idle=18.8ms
INSERT INTO "auth"."organization_memberships" ("user_id","role","organization_id","inserted_at","updated_at","id") VALUES ($1,$2,$3,$4,$5,$6) ON CONFLICT ("user_id","organization_id") DO NOTHING ["a7c26725-f542-4cc6-92be-0d3588d2fbd7", :admin, "8934d878-9437-4055-8d17-5b692d924add", ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "cb9764f4-22b6-46a6-aa6b-61e640427387"]
[90m↳ Example.Demo.Seeds.seed_memberships/3, at: lib/example/demo/seeds.ex:378[0m
[debug] QUERY OK source="organization_memberships" db=0.9ms queue=0.4ms idle=17.8ms
INSERT INTO "auth"."organization_memberships" ("user_id","role","organization_id","inserted_at","updated_at","id") VALUES ($1,$2,$3,$4,$5,$6) ON CONFLICT ("user_id","organization_id") DO NOTHING ["de316a7d-9611-40d5-9b49-a6ed16435b1c", :member, "8934d878-9437-4055-8d17-5b692d924add", ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "8af11514-2993-4d03-8e6f-2249ee5ace3a"]
[90m↳ Example.Demo.Seeds.seed_memberships/3, at: lib/example/demo/seeds.ex:379[0m
[debug] QUERY OK source="organization_memberships" db=0.9ms queue=0.4ms idle=18.7ms
INSERT INTO "auth"."organization_memberships" ("user_id","role","organization_id","inserted_at","updated_at","id") VALUES ($1,$2,$3,$4,$5,$6) ON CONFLICT ("user_id","organization_id") DO NOTHING ["85ec1ffb-18af-4470-8f14-ffcd74073ab9", :member, "8934d878-9437-4055-8d17-5b692d924add", ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "dcdbfece-e1fe-41c1-86c4-8b712ead1346"]
[90m↳ Example.Demo.Seeds.seed_memberships/3, at: lib/example/demo/seeds.ex:380[0m
[debug] QUERY OK source="organization_memberships" db=0.8ms queue=0.5ms idle=18.2ms
INSERT INTO "auth"."organization_memberships" ("user_id","role","organization_id","inserted_at","updated_at","id") VALUES ($1,$2,$3,$4,$5,$6) ON CONFLICT ("user_id","organization_id") DO NOTHING ["b2159584-5930-4bc6-9a60-1f0339bd677a", :member, "8934d878-9437-4055-8d17-5b692d924add", ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "faa42ded-15b2-4ef5-89e3-e33f85669d97"]
[90m↳ Example.Demo.Seeds.seed_memberships/3, at: lib/example/demo/seeds.ex:381[0m
[debug] QUERY OK source="organization_memberships" db=0.7ms queue=0.4ms idle=15.6ms
INSERT INTO "auth"."organization_memberships" ("user_id","role","organization_id","inserted_at","updated_at","id") VALUES ($1,$2,$3,$4,$5,$6) ON CONFLICT ("user_id","organization_id") DO NOTHING ["db2957c6-bd3c-450f-8e6f-89fbac4f0487", :member, "8934d878-9437-4055-8d17-5b692d924add", ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "288f02ca-1543-4d9d-8469-2faf68206587"]
[90m↳ Example.Demo.Seeds.seed_memberships/3, at: lib/example/demo/seeds.ex:382[0m
[debug] QUERY OK source="organization_memberships" db=0.7ms queue=0.3ms idle=15.8ms
INSERT INTO "auth"."organization_memberships" ("user_id","role","organization_id","inserted_at","updated_at","id") VALUES ($1,$2,$3,$4,$5,$6) ON CONFLICT ("user_id","organization_id") DO NOTHING ["eea6751a-66cf-4db7-9b42-7f645d94820c", :member, "89944a62-392e-4a53-8de2-4524db7adf4e", ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "e04b9f61-cddc-4a4f-b514-a77002efa6bb"]
[90m↳ Example.Demo.Seeds.seed_memberships/3, at: lib/example/demo/seeds.ex:391[0m
[debug] QUERY OK source="organization_memberships" db=0.9ms queue=0.4ms idle=14.6ms
INSERT INTO "auth"."organization_memberships" ("user_id","role","organization_id","inserted_at","updated_at","id") VALUES ($1,$2,$3,$4,$5,$6) ON CONFLICT ("user_id","organization_id") DO NOTHING ["dc0df233-a6a1-4b8b-8baa-63b409fb7ad9", :owner, "89944a62-392e-4a53-8de2-4524db7adf4e", ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "309957c3-5c52-4599-9c0c-8ecd169f011a"]
[90m↳ Example.Demo.Seeds.run/0, at: lib/example/demo/seeds.ex:71[0m
[debug] QUERY OK source="organization_invitations" db=0.6ms queue=0.6ms idle=14.0ms
SELECT o0."id", o0."email", o0."role", o0."hashed_token", o0."accepted_at", o0."revoked_at", o0."expires_at", o0."organization_id", o0."invited_by_id", o0."accepted_by_id", o0."revoked_by_id", o0."inserted_at", o0."updated_at" FROM "auth"."organization_invitations" AS o0 WHERE ((((o0."organization_id" = $1) AND (o0."email" = $2)) AND (o0."accepted_at" IS NULL)) AND (o0."revoked_at" IS NULL)) ["8934d878-9437-4055-8d17-5b692d924add", "invited@demo.tasklane.test"]
[90m↳ Example.Demo.Seeds.seed_invitation/1, at: lib/example/demo/seeds.ex:411[0m
[debug] QUERY OK source="organization_invitations" db=0.9ms queue=0.4ms idle=14.3ms
INSERT INTO "auth"."organization_invitations" ("role","expires_at","email","organization_id","inserted_at","updated_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7) [:member, ~U[2099-06-30 00:00:00Z], "invited@demo.tasklane.test", "8934d878-9437-4055-8d17-5b692d924add", ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "dfbe010c-dd7c-4c51-8e2b-283bf922bda4"]
[90m↳ Example.Demo.Seeds.seed_invitation/1, at: lib/example/demo/seeds.ex:429[0m
[debug] QUERY OK source="organization_invitations" db=1.1ms idle=13.1ms
SELECT o0."id", o0."email", o0."role", o0."hashed_token", o0."accepted_at", o0."revoked_at", o0."expires_at", o0."organization_id", o0."invited_by_id", o0."accepted_by_id", o0."revoked_by_id", o0."inserted_at", o0."updated_at" FROM "auth"."organization_invitations" AS o0 WHERE ((((o0."organization_id" = $1) AND (o0."email" = $2)) AND (o0."accepted_at" IS NULL)) AND (o0."revoked_at" IS NULL)) ["8934d878-9437-4055-8d17-5b692d924add", "expired-invite@demo.tasklane.test"]
[90m↳ Example.Demo.Seeds.seed_invitation/1, at: lib/example/demo/seeds.ex:439[0m
[debug] QUERY OK source="organization_invitations" db=0.9ms queue=0.5ms idle=12.7ms
INSERT INTO "auth"."organization_invitations" ("role","expires_at","email","organization_id","inserted_at","updated_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7) [:member, ~U[2026-01-01 00:00:00Z], "expired-invite@demo.tasklane.test", "8934d878-9437-4055-8d17-5b692d924add", ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "589ff933-3e0c-415e-b60a-98d38159c188"]
[90m↳ Example.Demo.Seeds.run/0, at: lib/example/demo/seeds.ex:72[0m
[debug] QUERY OK source="user_mfa_credentials" db=0.9ms queue=0.6ms idle=13.6ms
INSERT INTO "auth"."user_mfa_credentials" ("type","user_id","enabled_at","encrypted_secret","failed_attempts","inserted_at","updated_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7,$8) ON CONFLICT ("user_id","type") DO NOTHING ["totp", "eea6751a-66cf-4db7-9b42-7f645d94820c", ~U[2026-04-01 10:00:00.000000Z], <<20, 144, 191, 228, 105, 252, 77, 113, 154, 241, 50, 43, 184, 120, 89, 64, 92, 73, 76, 86>>, 0, ~U[2026-11-20 03:18:27.258547Z], ~U[2026-11-20 03:18:27.258547Z], "8cbab3e3-2089-40c7-8302-8d60d05d674e"]
[90m↳ Example.Demo.Seeds.seed_mfa_credentials/1, at: lib/example/demo/seeds.ex:469[0m
[debug] QUERY OK source="user_mfa_credentials" db=0.6ms queue=0.4ms idle=13.9ms
INSERT INTO "auth"."user_mfa_credentials" ("type","user_id","enabled_at","encrypted_secret","failed_attempts","inserted_at","updated_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7,$8) ON CONFLICT ("user_id","type") DO NOTHING ["totp", "dc0df233-a6a1-4b8b-8baa-63b409fb7ad9", ~U[2026-04-01 10:00:00.000000Z], <<20, 144, 191, 228, 105, 252, 77, 113, 154, 241, 50, 43, 184, 120, 89, 64, 92, 73, 76, 86>>, 0, ~U[2026-11-20 03:18:27.260374Z], ~U[2026-11-20 03:18:27.260374Z], "ad153f42-0acd-4b59-b9c9-cdc6ca2af4de"]
[90m↳ Example.Demo.Seeds.run/0, at: lib/example/demo/seeds.ex:73[0m
[debug] QUERY OK source="user_passkeys" db=1.2ms queue=0.5ms idle=14.4ms
INSERT INTO "auth"."user_passkeys" ("user_id","public_key","credential_id","nickname","sign_count","transports","inserted_at","updated_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9) ON CONFLICT ("credential_id") DO NOTHING ["eea6751a-66cf-4db7-9b42-7f645d94820c", <<228, 249, 17, 127, 20, 136, 219, 247, 171, 44, 228, 214, 102, 156, 113, 14, 181, 13, 228, 236, 111, 30, 227, 33, 224, 59, 217, 213, 232, 31, 193, 235>>, <<141, 160, 58, 31, 98, 191, 255, 234, 4, 169, 103, 22, 146, 211, 153, 182, 69, 19, 179, 176, 99, 98, 108, 235, 235, 102, 172, 220, 6, 8, 245, 64>>, "Demo Security Key", 0, [], ~U[2026-11-20 03:18:27.262434Z], ~U[2026-11-20 03:18:27.262434Z], "0ef3cb13-5966-4856-81a8-9803ba7c841c"]
[90m↳ Example.Demo.Seeds.seed_passkey/1, at: lib/example/demo/seeds.ex:493[0m
[debug] QUERY OK source="user_passkeys" db=0.8ms queue=0.5ms idle=15.1ms
INSERT INTO "auth"."user_passkeys" ("user_id","public_key","credential_id","nickname","sign_count","transports","inserted_at","updated_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9) ON CONFLICT ("credential_id") DO NOTHING ["878c9e8f-6db7-4c67-9a72-188afbc52056", <<118, 72, 179, 53, 32, 231, 138, 148, 236, 87, 129, 240, 9, 187, 165, 218, 77, 237, 167, 128, 226, 7, 10, 119, 118, 24, 94, 23, 107, 202, 182, 142>>, <<117, 73, 189, 29, 40, 176, 223, 95, 225, 95, 103, 130, 227, 186, 116, 97, 115, 126, 253, 237, 251, 254, 78, 178, 230, 166, 2, 99, 114, 162, 249, 29>>, "Demo Security Key", 0, [], ~U[2026-11-20 03:18:27.264384Z], ~U[2026-11-20 03:18:27.264384Z], "d4e4120a-9380-4ff6-b42d-0736e3110556"]
[90m↳ Example.Demo.Seeds.run/0, at: lib/example/demo/seeds.ex:74[0m
[debug] QUERY OK source="user_sessions" db=1.1ms queue=0.6ms idle=16.9ms
INSERT INTO "auth"."user_sessions" ("type","ip","user_id","user_agent","hashed_token","inserted_at","last_active_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7,$8) ON CONFLICT ("hashed_token") DO NOTHING ["standard", "203.0.113.10", "eea6751a-66cf-4db7-9b42-7f645d94820c", "Mozilla/5.0 (Macintosh; Intel Mac OS X 14_4) AppleWebKit/605.1.15", <<98, 131, 137, 105, 76, 250, 136, 34, 26, 225, 45, 46, 9, 71, 68, 27, 46, 13, 100, 80, 95, 98, 42, 48, 107, 75, 112, 103, 199, 116, 26, 83>>, ~U[2026-05-15 12:00:00.000000Z], ~U[2026-05-15 12:00:00.000000Z], "9df6cb78-c90c-46d2-b3fe-01c95b01bfaf"]
[90m↳ Enum."-each/2-lists^foreach/1-0-"/2, at: lib/enum.ex:961[0m
[debug] QUERY OK source="user_sessions" db=0.8ms queue=0.4ms idle=17.4ms
INSERT INTO "auth"."user_sessions" ("type","ip","user_id","user_agent","hashed_token","inserted_at","last_active_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7,$8) ON CONFLICT ("hashed_token") DO NOTHING ["standard", "198.51.100.22", "eea6751a-66cf-4db7-9b42-7f645d94820c", "Mozilla/5.0 (Windows NT 10.0; Win64; x64) Chrome/124.0", <<109, 80, 77, 160, 73, 41, 248, 5, 246, 215, 39, 192, 87, 71, 163, 21, 193, 87, 74, 58, 40, 98, 203, 135, 193, 159, 0, 207, 13, 33, 160, 206>>, ~U[2026-05-14 12:00:00.000000Z], ~U[2026-05-14 12:00:00.000000Z], "06aa6f54-ebf1-4fde-9ecc-0947ae8bf668"]
[90m↳ Enum."-each/2-lists^foreach/1-0-"/2, at: lib/enum.ex:961[0m
[debug] QUERY OK source="user_sessions" db=0.8ms queue=0.3ms idle=17.3ms
INSERT INTO "auth"."user_sessions" ("type","ip","user_id","user_agent","hashed_token","inserted_at","last_active_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7,$8) ON CONFLICT ("hashed_token") DO NOTHING ["standard", "192.0.2.44", "eea6751a-66cf-4db7-9b42-7f645d94820c", "Mozilla/5.0 (X11; Linux x86_64) Firefox/125.0", <<50, 0, 228, 116, 37, 248, 141, 112, 215, 143, 97, 34, 182, 219, 116, 219, 170, 159, 119, 52, 108, 153, 166, 134, 134, 13, 43, 156, 36, 47, 184, 166>>, ~U[2026-05-12 12:00:00.000000Z], ~U[2026-05-12 12:00:00.000000Z], "832feb51-2181-486f-99d9-e75e9f70c6af"]
[90m↳ Enum."-each/2-lists^foreach/1-0-"/2, at: lib/enum.ex:961[0m
[debug] QUERY OK source="enterprise_connections" db=0.6ms queue=1.2ms idle=18.0ms
SELECT e0."id", e0."protocol", e0."status", e0."display_name", e0."login_hint_domains", e0."last_validated_at", e0."last_validation_error", e0."organization_id", e0."oidc_settings", e0."inserted_at", e0."updated_at" FROM "auth"."enterprise_connections" AS e0 WHERE (((e0."organization_id" = $1) AND (e0."display_name" = $2)) AND (e0."status" = $3)) ["8934d878-9437-4055-8d17-5b692d924add", "Acme Corp SSO", :active]
[90m↳ Example.Demo.Seeds.seed_enterprise_connection/1, at: lib/example/demo/seeds.ex:586[0m
[debug] QUERY OK db=0.5ms idle=19.7ms
begin []
[90m↳ Example.Demo.Seeds.run/0, at: lib/example/demo/seeds.ex:76[0m
[debug] QUERY OK source="enterprise_connections" db=3.2ms
INSERT INTO "auth"."enterprise_connections" ("status","protocol","organization_id","display_name","oidc_settings","login_hint_domains","inserted_at","updated_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9) [:active, :oidc, "8934d878-9437-4055-8d17-5b692d924add", "Acme Corp SSO", %Example.Accounts.EnterpriseConnectionOIDCSettings{id: "97748768-e370-4ca4-80ae-2e844437c9fb", issuer: "https://sso.acme-demo.example", discovery_document_uri: nil, client_id: "acme-demo-client", encrypted_client_secret: "demo-secret-not-real", client_authentication_method: "client_secret_basic", scopes: ["openid", "profile", "email"]}, [], ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "457697f3-597a-4654-b9e5-0399b7948663"]
[90m↳ Example.Demo.Seeds.run/0, at: lib/example/demo/seeds.ex:76[0m
[debug] QUERY OK db=0.7ms
commit []
[90m↳ Example.Demo.Seeds.run/0, at: lib/example/demo/seeds.ex:76[0m
[debug] QUERY OK source="user_identities" db=1.2ms queue=1.5ms idle=25.8ms
INSERT INTO "auth"."user_identities" ("metadata","user_id","provider","provider_email","provider_uid","inserted_at","updated_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7,$8) ON CONFLICT ("user_id","provider") DO NOTHING [%{}, "85ec1ffb-18af-4470-8f14-ffcd74073ab9", "github", "carol@demo.tasklane.test", "carol-gh-demo-uid", ~U[2026-11-20 03:18:27Z], ~U[2026-11-20 03:18:27Z], "14389b8e-5d1d-4dea-99a8-869afdc7b202"]
[90m↳ Example.Demo.Seeds.run/0, at: lib/example/demo/seeds.ex:77[0m
[debug] QUERY OK source="audit_events" db=0.9ms queue=0.9ms idle=27.4ms
SELECT count(*) FROM "auth"."audit_events" AS a0 WHERE (a0."effective_user_id" = ANY($1)) [["eea6751a-66cf-4db7-9b42-7f645d94820c", "de316a7d-9611-40d5-9b49-a6ed16435b1c", "dc0df233-a6a1-4b8b-8baa-63b409fb7ad9", "85ec1ffb-18af-4470-8f14-ffcd74073ab9", "b2159584-5930-4bc6-9a60-1f0339bd677a", "c1661b8e-33aa-4d50-9252-48a2142fabc4", "db2957c6-bd3c-450f-8e6f-89fbac4f0487", "a7c26725-f542-4cc6-92be-0d3588d2fbd7", "878c9e8f-6db7-4c67-9a72-188afbc52056", "1dca84e2-310e-4ec0-9d0b-436aac27d088"]]
[90m↳ Example.Demo.Seeds.seed_audit_events/2, at: lib/example/demo/seeds.ex:817[0m
[debug] QUERY OK db=1.1ms idle=28.2ms
begin []
[90m↳ Example.Demo.Seeds.insert_audit_batch/3, at: lib/example/demo/seeds.ex:833[0m
[debug] QUERY OK source="audit_events" db=0.7ms
INSERT INTO "auth"."audit_events" ("metadata","action","actor_type","actor_id","outcome","effective_user_id","occurred_at","inserted_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9) [%{}, "auth.login.success", "user", "eea6751a-66cf-4db7-9b42-7f645d94820c", "success", "eea6751a-66cf-4db7-9b42-7f645d94820c", ~U[2026-05-15 12:00:00.000000Z], ~U[2026-11-20 03:18:27.292058Z], "fc548d0b-683d-451d-8eaa-1a2c57858559"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="audit_events" db=0.3ms
INSERT INTO "auth"."audit_events" ("metadata","action","actor_type","actor_id","outcome","effective_user_id","occurred_at","inserted_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9) [%{}, "auth.login.success", "user", "eea6751a-66cf-4db7-9b42-7f645d94820c", "success", "eea6751a-66cf-4db7-9b42-7f645d94820c", ~U[2026-05-14 12:00:00.000000Z], ~U[2026-11-20 03:18:27.293739Z], "2b0bbfdd-339b-451f-9d13-287c18199b99"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="audit_events" db=0.3ms
INSERT INTO "auth"."audit_events" ("metadata","action","actor_type","actor_id","outcome","effective_user_id","occurred_at","inserted_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9) [%{}, "auth.login.success", "user", "eea6751a-66cf-4db7-9b42-7f645d94820c", "success", "eea6751a-66cf-4db7-9b42-7f645d94820c", ~U[2026-05-13 12:00:00.000000Z], ~U[2026-11-20 03:18:27.294194Z], "3ae11f0a-5fec-4f4c-accf-57004a72583b"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="audit_events" db=1.2ms
INSERT INTO "auth"."audit_events" ("metadata","action","actor_type","actor_id","outcome","effective_user_id","occurred_at","inserted_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9) [%{}, "auth.login.failure", "user", "eea6751a-66cf-4db7-9b42-7f645d94820c", "failure", "eea6751a-66cf-4db7-9b42-7f645d94820c", ~U[2026-05-12 12:00:00.000000Z], ~U[2026-11-20 03:18:27.294589Z], "3fec2c1f-2bb3-4052-9815-da2f0f582dd6"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="audit_events" db=0.3ms
INSERT INTO "auth"."audit_events" ("metadata","action","actor_type","actor_id","outcome","effective_user_id","occurred_at","inserted_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9) [%{}, "auth.login.failure", "user", "eea6751a-66cf-4db7-9b42-7f645d94820c", "failure", "eea6751a-66cf-4db7-9b42-7f645d94820c", ~U[2026-05-11 12:00:00.000000Z], ~U[2026-11-20 03:18:27.295878Z], "cba691c5-dd24-4c65-9bee-bd38d206d572"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="audit_events" db=0.3ms
INSERT INTO "auth"."audit_events" ("metadata","action","actor_type","actor_id","outcome","effective_user_id","occurred_at","inserted_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9) [%{}, "mfa.enroll.success", "user", "eea6751a-66cf-4db7-9b42-7f645d94820c", "success", "eea6751a-66cf-4db7-9b42-7f645d94820c", ~U[2026-05-10 12:00:00.000000Z], ~U[2026-11-20 03:18:27.296251Z], "3c408f99-0f14-4d27-868a-569f99a9369f"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="audit_events" db=0.2ms
INSERT INTO "auth"."audit_events" ("metadata","action","actor_type","actor_id","outcome","effective_user_id","occurred_at","inserted_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9) [%{}, "session.create", "user", "eea6751a-66cf-4db7-9b42-7f645d94820c", "success", "eea6751a-66cf-4db7-9b42-7f645d94820c", ~U[2026-05-09 12:00:00.000000Z], ~U[2026-11-20 03:18:27.296625Z], "3db422e7-44f4-454b-8488-176175ff3bb9"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="audit_events" db=0.2ms
INSERT INTO "auth"."audit_events" ("metadata","action","actor_type","actor_id","outcome","effective_user_id","occurred_at","inserted_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9) [%{}, "session.create", "user", "eea6751a-66cf-4db7-9b42-7f645d94820c", "success", "eea6751a-66cf-4db7-9b42-7f645d94820c", ~U[2026-05-08 12:00:00.000000Z], ~U[2026-11-20 03:18:27.296953Z], "aee32ef2-d4cb-4aaf-8f5c-a35df4972742"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="audit_events" db=0.3ms
INSERT INTO "auth"."audit_events" ("metadata","action","actor_type","actor_id","outcome","effective_user_id","occurred_at","inserted_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9) [%{}, "session.revoke_all", "user", "eea6751a-66cf-4db7-9b42-7f645d94820c", "success", "eea6751a-66cf-4db7-9b42-7f645d94820c", ~U[2026-05-07 12:00:00.000000Z], ~U[2026-11-20 03:18:27.297293Z], "6e990892-8d61-40e2-92c7-3ea6a430fd23"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="audit_events" db=0.2ms
INSERT INTO "auth"."audit_events" ("metadata","action","actor_type","actor_id","outcome","effective_user_id","occurred_at","inserted_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9) [%{}, "admin.impersonation.start", "user", "eea6751a-66cf-4db7-9b42-7f645d94820c", "success", "eea6751a-66cf-4db7-9b42-7f645d94820c", ~U[2026-05-06 12:00:00.000000Z], ~U[2026-11-20 03:18:27.297698Z], "a3c28cf7-6a2c-4f60-9191-12adf24d9105"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="audit_events" db=0.2ms
INSERT INTO "auth"."audit_events" ("metadata","action","actor_type","actor_id","outcome","effective_user_id","occurred_at","inserted_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9) [%{}, "admin.impersonation.stop", "user", "eea6751a-66cf-4db7-9b42-7f645d94820c", "success", "eea6751a-66cf-4db7-9b42-7f645d94820c", ~U[2026-05-05 12:00:00.000000Z], ~U[2026-11-20 03:18:27.298034Z], "24c6dcc9-26d3-445a-9312-25b679493832"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="audit_events" db=0.2ms
INSERT INTO "auth"."audit_events" ("metadata","action","actor_type","actor_id","outcome","effective_user_id","occurred_at","inserted_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9) [%{}, "mfa.disable", "user", "eea6751a-66cf-4db7-9b42-7f645d94820c", "success", "eea6751a-66cf-4db7-9b42-7f645d94820c", ~U[2026-05-04 12:00:00.000000Z], ~U[2026-11-20 03:18:27.298332Z], "67636c78-5c2f-46c8-940e-cf6543980d88"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="audit_events" db=0.2ms
INSERT INTO "auth"."audit_events" ("metadata","action","actor_type","actor_id","outcome","effective_user_id","occurred_at","inserted_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9) [%{}, "mfa.regenerate_backup_codes", "user", "eea6751a-66cf-4db7-9b42-7f645d94820c", "success", "eea6751a-66cf-4db7-9b42-7f645d94820c", ~U[2026-05-03 12:00:00.000000Z], ~U[2026-11-20 03:18:27.298698Z], "c0edcdb6-e625-4cf1-ac2d-f211d2266807"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="audit_events" db=0.3ms
INSERT INTO "auth"."audit_events" ("metadata","action","actor_type","actor_id","outcome","effective_user_id","occurred_at","inserted_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9) [%{}, "auth.login.failure", "user", "eea6751a-66cf-4db7-9b42-7f645d94820c", "failure", "eea6751a-66cf-4db7-9b42-7f645d94820c", ~U[2026-05-02 12:00:00.000000Z], ~U[2026-11-20 03:18:27.299007Z], "8b3151c8-5427-4bcd-9345-710be24c18c4"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="audit_events" db=0.2ms
INSERT INTO "auth"."audit_events" ("metadata","action","actor_type","actor_id","outcome","effective_user_id","occurred_at","inserted_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9) [%{}, "session.create", "user", "eea6751a-66cf-4db7-9b42-7f645d94820c", "success", "eea6751a-66cf-4db7-9b42-7f645d94820c", ~U[2026-05-01 12:00:00.000000Z], ~U[2026-11-20 03:18:27.299398Z], "26ec9ef6-bebd-4462-a2ba-1d9952752ac8"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="audit_events" db=0.2ms
INSERT INTO "auth"."audit_events" ("metadata","action","actor_type","actor_id","outcome","effective_user_id","occurred_at","inserted_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9) [%{}, "mfa.enroll.success", "user", "eea6751a-66cf-4db7-9b42-7f645d94820c", "success", "eea6751a-66cf-4db7-9b42-7f645d94820c", ~U[2026-04-30 12:00:00.000000Z], ~U[2026-11-20 03:18:27.299721Z], "b9442ca9-66d7-4717-b00f-6be9c69e8d16"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="audit_events" db=0.2ms
INSERT INTO "auth"."audit_events" ("metadata","action","actor_type","actor_id","outcome","effective_user_id","occurred_at","inserted_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9) [%{}, "auth.login.success", "user", "eea6751a-66cf-4db7-9b42-7f645d94820c", "success", "eea6751a-66cf-4db7-9b42-7f645d94820c", ~U[2026-04-29 12:00:00.000000Z], ~U[2026-11-20 03:18:27.300046Z], "cfc18b36-3011-4aee-b374-4714027a6127"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="audit_events" db=0.2ms
INSERT INTO "auth"."audit_events" ("metadata","action","actor_type","actor_id","outcome","effective_user_id","occurred_at","inserted_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9) [%{}, "session.revoke_all", "user", "eea6751a-66cf-4db7-9b42-7f645d94820c", "success", "eea6751a-66cf-4db7-9b42-7f645d94820c", ~U[2026-04-28 12:00:00.000000Z], ~U[2026-11-20 03:18:27.300325Z], "66c1e399-f894-4931-b9d8-d57e794c0521"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="audit_events" db=0.2ms
INSERT INTO "auth"."audit_events" ("metadata","action","actor_type","actor_id","outcome","effective_user_id","occurred_at","inserted_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9) [%{}, "auth.login.success", "user", "eea6751a-66cf-4db7-9b42-7f645d94820c", "success", "eea6751a-66cf-4db7-9b42-7f645d94820c", ~U[2026-04-11 12:00:00.000000Z], ~U[2026-11-20 03:18:27.300658Z], "c6f384d5-db54-4f35-8572-6f685f2f5b20"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="audit_events" db=0.2ms
INSERT INTO "auth"."audit_events" ("metadata","action","actor_type","actor_id","outcome","effective_user_id","occurred_at","inserted_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9) [%{}, "session.create", "user", "eea6751a-66cf-4db7-9b42-7f645d94820c", "success", "eea6751a-66cf-4db7-9b42-7f645d94820c", ~U[2026-04-10 12:00:00.000000Z], ~U[2026-11-20 03:18:27.300939Z], "d3ebcaa6-ccd6-426c-b940-872569439d42"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="audit_events" db=0.2ms
INSERT INTO "auth"."audit_events" ("metadata","action","actor_type","actor_id","outcome","effective_user_id","occurred_at","inserted_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9) [%{}, "mfa.regenerate_backup_codes", "user", "eea6751a-66cf-4db7-9b42-7f645d94820c", "success", "eea6751a-66cf-4db7-9b42-7f645d94820c", ~U[2026-04-09 12:00:00.000000Z], ~U[2026-11-20 03:18:27.301234Z], "66cc9413-7650-452e-a20b-e97d4852b4f0"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="audit_events" db=1.2ms
INSERT INTO "auth"."audit_events" ("metadata","action","actor_type","actor_id","outcome","effective_user_id","occurred_at","inserted_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9) [%{}, "admin.impersonation.start", "user", "eea6751a-66cf-4db7-9b42-7f645d94820c", "success", "eea6751a-66cf-4db7-9b42-7f645d94820c", ~U[2026-04-08 12:00:00.000000Z], ~U[2026-11-20 03:18:27.301557Z], "46ac2add-ac73-4187-9def-ce342dcd5aae"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="audit_events" db=0.2ms
INSERT INTO "auth"."audit_events" ("metadata","action","actor_type","actor_id","outcome","effective_user_id","occurred_at","inserted_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9) [%{}, "auth.login.failure", "user", "eea6751a-66cf-4db7-9b42-7f645d94820c", "failure", "eea6751a-66cf-4db7-9b42-7f645d94820c", ~U[2026-04-07 12:00:00.000000Z], ~U[2026-11-20 03:18:27.302810Z], "5ba1adc1-d1ef-4122-bcb4-ab17a1bf0087"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="audit_events" db=0.4ms
INSERT INTO "auth"."audit_events" ("metadata","action","actor_type","actor_id","outcome","effective_user_id","occurred_at","inserted_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9) [%{}, "session.revoke_all", "user", "eea6751a-66cf-4db7-9b42-7f645d94820c", "success", "eea6751a-66cf-4db7-9b42-7f645d94820c", ~U[2026-04-06 12:00:00.000000Z], ~U[2026-11-20 03:18:27.303137Z], "af4a3139-85d3-47fc-b443-814446c19e77"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="audit_events" db=0.3ms
INSERT INTO "auth"."audit_events" ("metadata","action","actor_type","actor_id","outcome","effective_user_id","occurred_at","inserted_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9) [%{}, "auth.login.failure", "user", "eea6751a-66cf-4db7-9b42-7f645d94820c", "error", "eea6751a-66cf-4db7-9b42-7f645d94820c", ~U[2026-04-05 12:00:00.000000Z], ~U[2026-11-20 03:18:27.303675Z], "fbcf6c9d-1b81-4bfe-8777-6a5bd44a28f8"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="audit_events" db=0.3ms
INSERT INTO "auth"."audit_events" ("metadata","action","actor_type","actor_id","outcome","effective_user_id","occurred_at","inserted_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9) [%{}, "mfa.disable", "user", "eea6751a-66cf-4db7-9b42-7f645d94820c", "success", "eea6751a-66cf-4db7-9b42-7f645d94820c", ~U[2026-04-04 12:00:00.000000Z], ~U[2026-11-20 03:18:27.304134Z], "dfd8161a-6e2d-453b-a3b8-f31232c120bc"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="audit_events" db=0.3ms
INSERT INTO "auth"."audit_events" ("metadata","action","actor_type","actor_id","outcome","effective_user_id","occurred_at","inserted_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9) [%{}, "admin.impersonation.stop", "user", "eea6751a-66cf-4db7-9b42-7f645d94820c", "success", "eea6751a-66cf-4db7-9b42-7f645d94820c", ~U[2026-04-03 12:00:00.000000Z], ~U[2026-11-20 03:18:27.304487Z], "64b1baaf-3aa0-499c-92ea-8ef1b2bc5f20"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="audit_events" db=0.4ms
INSERT INTO "auth"."audit_events" ("metadata","action","actor_type","actor_id","outcome","organization_id","effective_user_id","occurred_at","target_id","target_type","inserted_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12) [%{}, "auth.login.success", "user", "de316a7d-9611-40d5-9b49-a6ed16435b1c", "success", "8934d878-9437-4055-8d17-5b692d924add", "de316a7d-9611-40d5-9b49-a6ed16435b1c", ~U[2026-04-27 12:00:00.000000Z], "de316a7d-9611-40d5-9b49-a6ed16435b1c", "user", ~U[2026-11-20 03:18:27.304850Z], "7445bd6a-9bdd-4bbb-bcfb-97d2cc87e8b8"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="audit_events" db=0.4ms
INSERT INTO "auth"."audit_events" ("metadata","action","actor_type","actor_id","outcome","organization_id","effective_user_id","occurred_at","target_id","target_type","inserted_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12) [%{}, "admin.impersonation.start", "user", "eea6751a-66cf-4db7-9b42-7f645d94820c", "success", "8934d878-9437-4055-8d17-5b692d924add", "de316a7d-9611-40d5-9b49-a6ed16435b1c", ~U[2026-04-26 12:00:00.000000Z], "de316a7d-9611-40d5-9b49-a6ed16435b1c", "user", ~U[2026-11-20 03:18:27.305658Z], "0ea63794-6b92-4318-8210-c766ca4df9f8"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="audit_events" db=0.3ms
INSERT INTO "auth"."audit_events" ("metadata","action","actor_type","actor_id","outcome","organization_id","effective_user_id","occurred_at","target_id","target_type","inserted_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12) [%{}, "admin.impersonation.stop", "user", "eea6751a-66cf-4db7-9b42-7f645d94820c", "success", "8934d878-9437-4055-8d17-5b692d924add", "de316a7d-9611-40d5-9b49-a6ed16435b1c", ~U[2026-04-25 12:00:00.000000Z], "de316a7d-9611-40d5-9b49-a6ed16435b1c", "user", ~U[2026-11-20 03:18:27.306153Z], "c884ff10-684c-48f5-801c-846a1cb87f82"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="audit_events" db=0.3ms
INSERT INTO "auth"."audit_events" ("metadata","action","actor_type","actor_id","outcome","organization_id","effective_user_id","occurred_at","target_id","target_type","inserted_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12) [%{}, "mfa.enroll.success", "user", "dc0df233-a6a1-4b8b-8baa-63b409fb7ad9", "success", "89944a62-392e-4a53-8de2-4524db7adf4e", "dc0df233-a6a1-4b8b-8baa-63b409fb7ad9", ~U[2026-04-24 12:00:00.000000Z], "dc0df233-a6a1-4b8b-8baa-63b409fb7ad9", "user", ~U[2026-11-20 03:18:27.306591Z], "b52d50ec-c9bc-4958-9c87-259e9e7461e7"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="audit_events" db=0.4ms
INSERT INTO "auth"."audit_events" ("metadata","action","actor_type","actor_id","outcome","organization_id","effective_user_id","occurred_at","target_id","target_type","inserted_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12) [%{}, "auth.login.success", "user", "dc0df233-a6a1-4b8b-8baa-63b409fb7ad9", "success", "89944a62-392e-4a53-8de2-4524db7adf4e", "dc0df233-a6a1-4b8b-8baa-63b409fb7ad9", ~U[2026-04-23 12:00:00.000000Z], "dc0df233-a6a1-4b8b-8baa-63b409fb7ad9", "user", ~U[2026-11-20 03:18:27.307011Z], "8f37bce3-cd59-4345-aeff-c31fed02922c"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="audit_events" db=0.3ms
INSERT INTO "auth"."audit_events" ("metadata","action","actor_type","actor_id","outcome","organization_id","effective_user_id","occurred_at","target_id","target_type","inserted_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12) [%{}, "auth.oauth.link", "user", "85ec1ffb-18af-4470-8f14-ffcd74073ab9", "success", "8934d878-9437-4055-8d17-5b692d924add", "85ec1ffb-18af-4470-8f14-ffcd74073ab9", ~U[2026-04-22 12:00:00.000000Z], "85ec1ffb-18af-4470-8f14-ffcd74073ab9", "user", ~U[2026-11-20 03:18:27.307501Z], "84390c1e-54e2-4c9a-9ee6-103841d2f09e"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="audit_events" db=0.3ms
INSERT INTO "auth"."audit_events" ("metadata","action","actor_type","actor_id","outcome","organization_id","effective_user_id","occurred_at","target_id","target_type","inserted_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12) [%{}, "auth.login.success", "user", "85ec1ffb-18af-4470-8f14-ffcd74073ab9", "success", "8934d878-9437-4055-8d17-5b692d924add", "85ec1ffb-18af-4470-8f14-ffcd74073ab9", ~U[2026-04-21 12:00:00.000000Z], "85ec1ffb-18af-4470-8f14-ffcd74073ab9", "user", ~U[2026-11-20 03:18:27.307901Z], "be6080dc-20fb-462a-80bb-429a5d6c6c0b"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="audit_events" db=0.3ms
INSERT INTO "auth"."audit_events" ("metadata","action","actor_type","actor_id","outcome","organization_id","effective_user_id","occurred_at","target_id","target_type","inserted_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12) [%{}, "auth.login.failure", "user", "b2159584-5930-4bc6-9a60-1f0339bd677a", "failure", "8934d878-9437-4055-8d17-5b692d924add", "b2159584-5930-4bc6-9a60-1f0339bd677a", ~U[2026-04-20 12:00:00.000000Z], "b2159584-5930-4bc6-9a60-1f0339bd677a", "user", ~U[2026-11-20 03:18:27.308295Z], "a3fe3590-c9f4-4b32-ac29-b542ebb572e6"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="audit_events" db=0.3ms
INSERT INTO "auth"."audit_events" ("metadata","action","actor_type","actor_id","outcome","organization_id","effective_user_id","occurred_at","target_id","target_type","inserted_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12) [%{}, "auth.lockout.start", "user", "b2159584-5930-4bc6-9a60-1f0339bd677a", "failure", "8934d878-9437-4055-8d17-5b692d924add", "b2159584-5930-4bc6-9a60-1f0339bd677a", ~U[2026-04-19 12:00:00.000000Z], "b2159584-5930-4bc6-9a60-1f0339bd677a", "user", ~U[2026-11-20 03:18:27.308717Z], "5faaf171-69b3-41e1-8f92-1f333c40ccba"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="audit_events" db=0.2ms
INSERT INTO "auth"."audit_events" ("metadata","action","actor_type","actor_id","outcome","effective_user_id","occurred_at","target_id","target_type","inserted_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11) [%{}, "account.deletion.schedule", "user", "c1661b8e-33aa-4d50-9252-48a2142fabc4", "success", "c1661b8e-33aa-4d50-9252-48a2142fabc4", ~U[2026-04-18 12:00:00.000000Z], "c1661b8e-33aa-4d50-9252-48a2142fabc4", "user", ~U[2026-11-20 03:18:27.309082Z], "ac6ee88e-2f00-4392-a477-b28d9075c3a6"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="audit_events" db=0.2ms
INSERT INTO "auth"."audit_events" ("metadata","action","actor_type","actor_id","outcome","organization_id","effective_user_id","occurred_at","target_id","target_type","inserted_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12) [%{}, "session.create", "user", "eea6751a-66cf-4db7-9b42-7f645d94820c", "success", "8934d878-9437-4055-8d17-5b692d924add", "eea6751a-66cf-4db7-9b42-7f645d94820c", ~U[2026-04-17 12:00:00.000000Z], "eea6751a-66cf-4db7-9b42-7f645d94820c", "user", ~U[2026-11-20 03:18:27.309721Z], "4bc328f9-14f1-44ba-98d4-8014f6c4d885"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="audit_events" db=0.3ms
INSERT INTO "auth"."audit_events" ("metadata","action","actor_type","actor_id","outcome","organization_id","effective_user_id","occurred_at","target_id","target_type","inserted_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12) [%{}, "session.create", "user", "eea6751a-66cf-4db7-9b42-7f645d94820c", "success", "89944a62-392e-4a53-8de2-4524db7adf4e", "eea6751a-66cf-4db7-9b42-7f645d94820c", ~U[2026-04-16 12:00:00.000000Z], "eea6751a-66cf-4db7-9b42-7f645d94820c", "user", ~U[2026-11-20 03:18:27.310300Z], "76a6a556-0ca3-43d8-859a-b2f6ad4b9b03"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="audit_events" db=0.2ms
INSERT INTO "auth"."audit_events" ("metadata","action","actor_type","actor_id","outcome","effective_user_id","occurred_at","target_id","target_type","inserted_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11) [%{}, "auth.password.change", "user", "878c9e8f-6db7-4c67-9a72-188afbc52056", "success", "878c9e8f-6db7-4c67-9a72-188afbc52056", ~U[2026-04-15 12:00:00.000000Z], "878c9e8f-6db7-4c67-9a72-188afbc52056", "user", ~U[2026-11-20 03:18:27.310708Z], "07a1dff6-a17b-4e19-af1f-d94fdcaa09c0"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="audit_events" db=0.2ms
INSERT INTO "auth"."audit_events" ("metadata","action","actor_type","actor_id","outcome","effective_user_id","occurred_at","target_id","target_type","inserted_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11) [%{}, "auth.magic_link.sent", "user", "878c9e8f-6db7-4c67-9a72-188afbc52056", "success", "878c9e8f-6db7-4c67-9a72-188afbc52056", ~U[2026-04-14 12:00:00.000000Z], "878c9e8f-6db7-4c67-9a72-188afbc52056", "user", ~U[2026-11-20 03:18:27.311936Z], "1367c3e4-bb2f-4d74-b1c5-942105543c10"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="audit_events" db=0.2ms
INSERT INTO "auth"."audit_events" ("metadata","action","actor_type","actor_id","outcome","organization_id","effective_user_id","occurred_at","target_id","target_type","inserted_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12) [%{}, "api.token.create", "user", "db2957c6-bd3c-450f-8e6f-89fbac4f0487", "success", "8934d878-9437-4055-8d17-5b692d924add", "db2957c6-bd3c-450f-8e6f-89fbac4f0487", ~U[2026-04-13 12:00:00.000000Z], "db2957c6-bd3c-450f-8e6f-89fbac4f0487", "user", ~U[2026-11-20 03:18:27.312257Z], "aa81fc6d-bf5d-4b87-ad4f-da6fd14e148e"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m
[debug] QUERY OK source="audit_events" db=0.3ms
INSERT INTO "auth"."audit_events" ("metadata","action","actor_type","actor_id","outcome","organization_id","effective_user_id","occurred_at","target_id","target_type","inserted_at","id") VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12) [%{}, "auth.oauth.link", "user", "85ec1ffb-18af-4470-8f14-ffcd74073ab9", "success", "8934d878-9437-4055-8d17-5b692d924add", "85ec1ffb-18af-4470-8f14-ffcd74073ab9", ~U[2026-04-12 12:00:00.000000Z], "85ec1ffb-18af-4470-8f14-ffcd74073ab9", "user", ~U[2026-11-20 03:18:27.312920Z], "8f866b83-773c-448a-b63d-e2c3edbf823d"]
[90m↳ anonymous fn/3 in Ecto.Adapters.SQL.checkout_or_transaction/4, at: lib/ecto/adapters/sql.ex:1473[0m

=== Demo Credentials ===
[debug] QUERY OK db=0.5ms
commit []
[90m↳ Example.Demo.Seeds.insert_audit_batch/3, at: lib/example/demo/seeds.ex:833[0m
[admin]  admin@demo.tasklane.test  DemoAdmin1!SecurePass  (Admin — TOTP MFA, passkey display row, multi-org owner, rich audit trail)
[alice]  alice@demo.tasklane.test  AliceDemoPass1!  (Standard confirmed user — happy path login, Acme Corp member)
[bob]  bob@demo.tasklane.test  BobDemoPass1!Beta  (TOTP MFA enrolled — org owner (Beta Labs))
[carol]  carol@demo.tasklane.test  CarolDemoPass1!Github  (OAuth identity — GitHub-linked login (carol@demo.tasklane.test))
[dave]  dave@demo.tasklane.test  DaveDemoPass1!Locked  (Locked account — failed login attempts exhausted, unconfirmed)
[frank]  frank@demo.tasklane.test  FrankDemoPass1!Deleted  (Scheduled deletion — account marked for deletion)
[morgan]  morgan@demo.tasklane.test  MorganDemo1!OrgAdmin  (Org admin — Acme Corp admin, non-platform, org-scoped console)
[pat]  pat@demo.tasklane.test  PatDemoPass1!Passkey  (Passkey-only user — no MFA, passkey display row, demonstrates Passkeys pill on users index)
[grace]  grace@demo.tasklane.test  GraceDemoPass1!Acme  (Deletion-scheduled Acme member — demonstrates in-roster Deletion scheduled pill)
[zoe]  zoe@demo.tasklane.test  ZoeDemoPass1!Empty  (Zero-state user — confirmed, no MFA/passkey/identity/org/sessions/audit; drives empty panels on user detail)
[36m==> Starting host-run Phoenix (logs: /private/tmp/sigra-phase264-state-uat-d83251f162d2/tmp/uat-phoenix.log)[0m
[36m==> Waiting for http://127.0.0.1:4011 to respond (up to 120s)[0m
[32m    Up — http://127.0.0.1:4011 responded after 1s[0m
[32m==> Wrote UAT env to /private/tmp/sigra-phase264-state-uat-d83251f162d2/tmp/uat.env[0m

────────────────────────────────────────────────────────────
 Sigra UAT  ·  project: sigra-phase264-d83251f162d2
────────────────────────────────────────────────────────────

 PRIMARY URL   http://127.0.0.1:4011

 AUTH ROUTES   (copy-paste)
   Register    http://127.0.0.1:4011/users/register
   Log in      http://127.0.0.1:4011/users/log_in
   Sessions    http://127.0.0.1:4011/users/sessions
   Settings    http://127.0.0.1:4011/users/settings
   MFA / TOTP  http://127.0.0.1:4011/users/settings/mfa
   Sudo        http://127.0.0.1:4011/users/sudo
   Reactivate  http://127.0.0.1:4011/users/reactivation

 ADMIN ROUTES  (sign in as admin@demo.vaultr.test)
   Dashboard   http://127.0.0.1:4011/admin
   Users       http://127.0.0.1:4011/admin/users
   Audit       http://127.0.0.1:4011/admin/audit
   Branding    http://127.0.0.1:4011/admin/auth-branding
   Design      http://127.0.0.1:4011/admin/_design
   Org-scoped  http://127.0.0.1:4011/admin/organizations/acme-corp

 OPS
   Mailbox     http://127.0.0.1:4011/dev/mailbox
   Demo creds  http://127.0.0.1:4011/demo/credentials
   Postgres    127.0.0.1:59010  (user postgres / pw postgres / db example_dev)

 COMMANDS  (copy-paste)
 Logs          tail -f /private/tmp/sigra-phase264-state-uat-d83251f162d2/tmp/uat-phoenix.log  ·  Attach IEx: cd test/example && PGHOST=127.0.0.1 PGPORT=59010 PGUSER=postgres PGPASSWORD=postgres PGDATABASE=example_dev PORT=4011 SIGRA_EXAMPLE_BIND=127.0.0.1 SIGRA_EXAMPLE_URL=http://127.0.0.1:4011 iex -S mix phx.server
   Playwright  cd test/example/priv/playwright && SIGRA_EXAMPLE_URL=http://127.0.0.1:4011 npx playwright test
   Env         scripts/uat/up.sh --print-env
   Runbook     scripts/uat/RUNBOOK.md
   Teardown    scripts/uat/down.sh
────────────────────────────────────────────────────────────
NAME                                     IMAGE                COMMAND                  SERVICE    CREATED          STATUS                    PORTS
sigra-phase264-d83251f162d2-postgres-1   postgres:16-alpine   "docker-entrypoint.s…"   postgres   30 seconds ago   Up 29 seconds (healthy)   127.0.0.1:59010->5432/tcp
```
- Startup stderr:
```text
 Network sigra-phase264-d83251f162d2_default Creating
 Network sigra-phase264-d83251f162d2_default Created
 Volume sigra-phase264-d83251f162d2_pgdata Creating
 Volume sigra-phase264-d83251f162d2_pgdata Created
 Container sigra-phase264-d83251f162d2-postgres-1 Creating
 Container sigra-phase264-d83251f162d2-postgres-1 Created
 Container sigra-phase264-d83251f162d2-postgres-1 Starting
 Container sigra-phase264-d83251f162d2-postgres-1 Started
    warning: :asn1ct.compile/2 is undefined (module :asn1ct is not available or is yet to be defined)
    │
 74 │       :asn1ct.compile(to_charlist(input), options)
    │               ~
    │
    └─ lib/mix/tasks/compile.asn1.ex:74:15: Mix.Tasks.Compile.Asn1.run/1
```
- `scripts/uat/up.sh --print-env` exit: `0`; its exact output was captured at `/private/tmp/sigra-phase264-state-uat-d83251f162d2/tmp/phase264-print-env.env`; the single emitted `SIGRA_EXAMPLE_URL` was `http://127.0.0.1:4011`.
- Phoenix live identity captured before teardown: `pid=71915
start=Thu Nov 19 22:18:27 2026
command=/Users/jon/.asdf/installs/erlang/28.5/erts-16.4/bin/beam.smp -- -root /Users/jon/.asdf/installs/erlang/28.5 -bindir /Users/jon/.asdf/installs/erlang/28.5/erts-16.4/bin -progname erl -- -home /Users/jon -- -noshell -elixir_root /Users/jon/.asdf/installs/elixir/1.19.5-otp-28/bin/../lib -pa /Users/jon/.asdf/installs/elixir/1.19.5-otp-28/bin/../lib/elixir/ebin -s elixir start_cli -- -- -extra /Users/jon/.asdf/installs/elixir/1.19.5-otp-28/bin/mix phx.server`.
- Browser command from `/private/tmp/sigra-phase264-state-uat-d83251f162d2/test/example/priv/playwright`: `PLAYWRIGHT_SKIP_BROWSER_DOWNLOAD=1 PLAYWRIGHT_BROWSERS_PATH=/Users/jon/Library/Caches/ms-playwright SIGRA_EXAMPLE_URL=http://127.0.0.1:4011 npx --no-install playwright test tests/admin-design.spec.ts --project=admin-design-chromium --project=admin-design-mobile --grep=Phase 264 UI state coverage --retries=0`; exit: `1`.
- Browser stdout:
```text

Running 8 tests using 1 worker

  ✓  1 [admin-design-setup-mobile] › tests/admin-design.setup.ts:50:6 › authenticate admin design mobile (2.6s)
  ✓  2 [admin-design-setup-chromium] › tests/admin-design.setup.ts:42:6 › authenticate admin design chromium (2.2s)
  ✘  3 [admin-design-chromium] › tests/admin-design.spec.ts:504:7 › Design gallery board snapshots › Phase 264 UI state coverage: route loading and error stay shell-owned (4.5s)
  ✘  4 [admin-design-chromium] › tests/admin-design.spec.ts:573:7 › Design gallery board snapshots › Phase 264 UI state coverage: long organization labels fit navigation and scope (4.0s)
  ✘  5 [admin-design-chromium] › tests/admin-design.spec.ts:616:7 › Design gallery board snapshots › Phase 264 UI state coverage: command palette cardinality and long-label keyboard selection (4.2s)
  ✘  6 [admin-design-mobile] › tests/admin-design.spec.ts:504:7 › Design gallery board snapshots › Phase 264 UI state coverage: route loading and error stay shell-owned (3.9s)
  ✘  7 [admin-design-mobile] › tests/admin-design.spec.ts:573:7 › Design gallery board snapshots › Phase 264 UI state coverage: long organization labels fit navigation and scope (3.6s)
  ✘  8 [admin-design-mobile] › tests/admin-design.spec.ts:616:7 › Design gallery board snapshots › Phase 264 UI state coverage: command palette cardinality and long-label keyboard selection (18.4s)


  1) [admin-design-chromium] › tests/admin-design.spec.ts:504:7 › Design gallery board snapshots › Phase 264 UI state coverage: route loading and error stay shell-owned

    Error: [2mexpect([22m[31mreceived[39m[2m).[22mtoBe[2m([22m[32mexpected[39m[2m) // Object.is equality[22m

    Expected: [32m0[39m
    Received: [31m2[39m

      554 |     expect(await navigationLink.isEnabled()).toBe(true);
      555 |     expect(await scopeSummary.evaluate((node) => node.tagName.toLowerCase())).toBe('summary');
    > 556 |     expect(await page.locator('.sg-scope-switch__item').count()).toBe(0);
          |                                                                  ^
      557 |     await attachStateCoverage(testInfo, 'UI-02', {
      558 |       state: 'route-error-reset',
      559 |       shell_busy: await shell.getAttribute('aria-busy'),
        at /private/tmp/sigra-phase264-state-uat-d83251f162d2/test/example/priv/playwright/tests/admin-design.spec.ts:556:66

    attachment #3: screenshot (image/png) ──────────────────────────────────────────────────────────
    test-results/admin-design-Design-galler-dcb99--and-error-stay-shell-owned-admin-design-chromium/test-failed-1.png
    ────────────────────────────────────────────────────────────────────────────────────────────────

    attachment #4: video (video/webm) ──────────────────────────────────────────────────────────────
    test-results/admin-design-Design-galler-dcb99--and-error-stay-shell-owned-admin-design-chromium/video.webm
    ────────────────────────────────────────────────────────────────────────────────────────────────

    Error Context: test-results/admin-design-Design-galler-dcb99--and-error-stay-shell-owned-admin-design-chromium/error-context.md

  2) [admin-design-chromium] › tests/admin-design.spec.ts:573:7 › Design gallery board snapshots › Phase 264 UI state coverage: long organization labels fit navigation and scope

    Error: document horizontal overflow

    [2mexpect([22m[31mreceived[39m[2m).[22mtoBeLessThanOrEqual[2m([22m[32mexpected[39m[2m)[22m

    Expected: <= [32m1281[39m
    Received:    [31m4466[39m

      239 |   for (const [surface, measurement] of Object.entries(geometry)) {
      240 |     if (!measurement) continue;
    > 241 |     expect(measurement.scrollWidth, `${surface} horizontal overflow`).toBeLessThanOrEqual(
          |                                                                       ^
      242 |       measurement.clientWidth + 1,
      243 |     );
      244 |   }
        at assertNoHorizontalOverflow (/private/tmp/sigra-phase264-state-uat-d83251f162d2/test/example/priv/playwright/tests/admin-design.spec.ts:241:71)
        at /private/tmp/sigra-phase264-state-uat-d83251f162d2/test/example/priv/playwright/tests/admin-design.spec.ts:576:5

    attachment #1: screenshot (image/png) ──────────────────────────────────────────────────────────
    test-results/admin-design-Design-galler-f7212-ls-fit-navigation-and-scope-admin-design-chromium/test-failed-1.png
    ────────────────────────────────────────────────────────────────────────────────────────────────

    attachment #2: video (video/webm) ──────────────────────────────────────────────────────────────
    test-results/admin-design-Design-galler-f7212-ls-fit-navigation-and-scope-admin-design-chromium/video.webm
    ────────────────────────────────────────────────────────────────────────────────────────────────

    Error Context: test-results/admin-design-Design-galler-f7212-ls-fit-navigation-and-scope-admin-design-chromium/error-context.md

  3) [admin-design-chromium] › tests/admin-design.spec.ts:616:7 › Design gallery board snapshots › Phase 264 UI state coverage: command palette cardinality and long-label keyboard selection

    Error: document horizontal overflow

    [2mexpect([22m[31mreceived[39m[2m).[22mtoBeLessThanOrEqual[2m([22m[32mexpected[39m[2m)[22m

    Expected: <= [32m1281[39m
    Received:    [31m4463[39m

      239 |   for (const [surface, measurement] of Object.entries(geometry)) {
      240 |     if (!measurement) continue;
    > 241 |     expect(measurement.scrollWidth, `${surface} horizontal overflow`).toBeLessThanOrEqual(
          |                                                                       ^
      242 |       measurement.clientWidth + 1,
      243 |     );
      244 |   }
        at assertNoHorizontalOverflow (/private/tmp/sigra-phase264-state-uat-d83251f162d2/test/example/priv/playwright/tests/admin-design.spec.ts:241:71)
        at /private/tmp/sigra-phase264-state-uat-d83251f162d2/test/example/priv/playwright/tests/admin-design.spec.ts:663:5

    attachment #4: screenshot (image/png) ──────────────────────────────────────────────────────────
    test-results/admin-design-Design-galler-27168-ng-label-keyboard-selection-admin-design-chromium/test-failed-1.png
    ────────────────────────────────────────────────────────────────────────────────────────────────

    attachment #5: video (video/webm) ──────────────────────────────────────────────────────────────
    test-results/admin-design-Design-galler-27168-ng-label-keyboard-selection-admin-design-chromium/video.webm
    ────────────────────────────────────────────────────────────────────────────────────────────────

    Error Context: test-results/admin-design-Design-galler-27168-ng-label-keyboard-selection-admin-design-chromium/error-context.md

  4) [admin-design-mobile] › tests/admin-design.spec.ts:504:7 › Design gallery board snapshots › Phase 264 UI state coverage: route loading and error stay shell-owned

    Error: [2mexpect([22m[31mreceived[39m[2m).[22mtoBe[2m([22m[32mexpected[39m[2m) // Object.is equality[22m

    Expected: [32m0[39m
    Received: [31m2[39m

      554 |     expect(await navigationLink.isEnabled()).toBe(true);
      555 |     expect(await scopeSummary.evaluate((node) => node.tagName.toLowerCase())).toBe('summary');
    > 556 |     expect(await page.locator('.sg-scope-switch__item').count()).toBe(0);
          |                                                                  ^
      557 |     await attachStateCoverage(testInfo, 'UI-02', {
      558 |       state: 'route-error-reset',
      559 |       shell_busy: await shell.getAttribute('aria-busy'),
        at /private/tmp/sigra-phase264-state-uat-d83251f162d2/test/example/priv/playwright/tests/admin-design.spec.ts:556:66

    attachment #3: screenshot (image/png) ──────────────────────────────────────────────────────────
    test-results/admin-design-Design-galler-dcb99--and-error-stay-shell-owned-admin-design-mobile/test-failed-1.png
    ────────────────────────────────────────────────────────────────────────────────────────────────

    attachment #4: video (video/webm) ──────────────────────────────────────────────────────────────
    test-results/admin-design-Design-galler-dcb99--and-error-stay-shell-owned-admin-design-mobile/video.webm
    ────────────────────────────────────────────────────────────────────────────────────────────────

    Error Context: test-results/admin-design-Design-galler-dcb99--and-error-stay-shell-owned-admin-design-mobile/error-context.md

  5) [admin-design-mobile] › tests/admin-design.spec.ts:573:7 › Design gallery board snapshots › Phase 264 UI state coverage: long organization labels fit navigation and scope

    Error: document horizontal overflow

    [2mexpect([22m[31mreceived[39m[2m).[22mtoBeLessThanOrEqual[2m([22m[32mexpected[39m[2m)[22m

    Expected: <= [32m391[39m
    Received:    [31m4917[39m

      239 |   for (const [surface, measurement] of Object.entries(geometry)) {
      240 |     if (!measurement) continue;
    > 241 |     expect(measurement.scrollWidth, `${surface} horizontal overflow`).toBeLessThanOrEqual(
          |                                                                       ^
      242 |       measurement.clientWidth + 1,
      243 |     );
      244 |   }
        at assertNoHorizontalOverflow (/private/tmp/sigra-phase264-state-uat-d83251f162d2/test/example/priv/playwright/tests/admin-design.spec.ts:241:71)
        at /private/tmp/sigra-phase264-state-uat-d83251f162d2/test/example/priv/playwright/tests/admin-design.spec.ts:576:5

    attachment #1: screenshot (image/png) ──────────────────────────────────────────────────────────
    test-results/admin-design-Design-galler-f7212-ls-fit-navigation-and-scope-admin-design-mobile/test-failed-1.png
    ────────────────────────────────────────────────────────────────────────────────────────────────

    attachment #2: video (video/webm) ──────────────────────────────────────────────────────────────
    test-results/admin-design-Design-galler-f7212-ls-fit-navigation-and-scope-admin-design-mobile/video.webm
    ────────────────────────────────────────────────────────────────────────────────────────────────

    Error Context: test-results/admin-design-Design-galler-f7212-ls-fit-navigation-and-scope-admin-design-mobile/error-context.md

  6) [admin-design-mobile] › tests/admin-design.spec.ts:616:7 › Design gallery board snapshots › Phase 264 UI state coverage: command palette cardinality and long-label keyboard selection

    TimeoutError: locator.click: Timeout 15000ms exceeded.
    Call log:
    [2m  - waiting for getByRole('button', { name: 'Open command palette' })[22m
    [2m    - locator resolved to <button type="button" id="admin-cmdk" phx-hook="CmdK" data-phx-loc="116" class="sg-cmdk__trigger" aria-label="Open command palette" data-overview-href="/admin/organizations/phase-264-4f8969f1" data-users-href="/admin/organizations/phase-264-4f8969f1/users" data-audit-href="/admin/organizations/phase-264-4f8969f1/audit" data-overview-label="Phase 264 4f8969f1 🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀🚀…>…</button>[22m
    [2m  - attempting click action[22m
    [2m    2 × waiting for element to be visible, enabled and stable[22m
    [2m      - element is visible, enabled and stable[22m
    [2m      - scrolling into view if needed[22m
    [2m      - done scrolling[22m
    [2m      - <a data-phx-loc="3096" data-phx-link="redirect" data-phx-link-state="push" class="sg-bottom-nav__item " data-phx-id="m13-phx-GOmioafNiF1uUwcF" href="/admin/organizations/phase-264-4f8969f1/audit">…</a> from <nav data-phx-loc="263" aria-label="Admin bottom nav" class="sg-bottom-nav sg-show-mobile">…</nav> subtree intercepts pointer events[22m
    [2m    - retrying click action[22m
    [2m    - waiting 20ms[22m
    [2m    2 × waiting for element to be visible, enabled and stable[22m
    [2m      - element is visible, enabled and stable[22m
    [2m      - scrolling into view if needed[22m
    [2m      - done scrolling[22m
    [2m      - <a data-phx-loc="3096" data-phx-link="redirect" data-phx-link-state="push" class="sg-bottom-nav__item " data-phx-id="m13-phx-GOmioafNiF1uUwcF" href="/admin/organizations/phase-264-4f8969f1/audit">…</a> from <nav data-phx-loc="263" aria-label="Admin bottom nav" class="sg-bottom-nav sg-show-mobile">…</nav> subtree intercepts pointer events[22m
    [2m    - retrying click action[22m
    [2m      - waiting 100ms[22m
    [2m    29 × waiting for element to be visible, enabled and stable[22m
    [2m       - element is visible, enabled and stable[22m
    [2m       - scrolling into view if needed[22m
    [2m       - done scrolling[22m
    [2m       - <a data-phx-loc="3096" data-phx-link="redirect" data-phx-link-state="push" class="sg-bottom-nav__item " data-phx-id="m13-phx-GOmioafNiF1uUwcF" href="/admin/organizations/phase-264-4f8969f1/audit">…</a> from <nav data-phx-loc="263" aria-label="Admin bottom nav" class="sg-bottom-nav sg-show-mobile">…</nav> subtree intercepts pointer events[22m
    [2m     - retrying click action[22m
    [2m       - waiting 500ms[22m


      617 |     const { name, slug } = await createLongOrganization(page);
      618 |     const paletteTrigger = page.getByRole('button', { name: 'Open command palette' });
    > 619 |     await paletteTrigger.click();
          |                          ^
      620 |     const dialog = page.getByRole('dialog', { name: 'Command palette' });
      621 |     const input = dialog.getByRole('textbox', { name: 'Find a user or jump to a page' });
      622 |     const options = dialog.getByRole('option');
        at /private/tmp/sigra-phase264-state-uat-d83251f162d2/test/example/priv/playwright/tests/admin-design.spec.ts:619:26

    attachment #1: screenshot (image/png) ──────────────────────────────────────────────────────────
    test-results/admin-design-Design-galler-27168-ng-label-keyboard-selection-admin-design-mobile/test-failed-1.png
    ────────────────────────────────────────────────────────────────────────────────────────────────

    attachment #2: video (video/webm) ──────────────────────────────────────────────────────────────
    test-results/admin-design-Design-galler-27168-ng-label-keyboard-selection-admin-design-mobile/video.webm
    ────────────────────────────────────────────────────────────────────────────────────────────────

    Error Context: test-results/admin-design-Design-galler-27168-ng-label-keyboard-selection-admin-design-mobile/error-context.md

  6 failed
    [admin-design-chromium] › tests/admin-design.spec.ts:504:7 › Design gallery board snapshots › Phase 264 UI state coverage: route loading and error stay shell-owned
    [admin-design-chromium] › tests/admin-design.spec.ts:573:7 › Design gallery board snapshots › Phase 264 UI state coverage: long organization labels fit navigation and scope
    [admin-design-chromium] › tests/admin-design.spec.ts:616:7 › Design gallery board snapshots › Phase 264 UI state coverage: command palette cardinality and long-label keyboard selection
    [admin-design-mobile] › tests/admin-design.spec.ts:504:7 › Design gallery board snapshots › Phase 264 UI state coverage: route loading and error stay shell-owned
    [admin-design-mobile] › tests/admin-design.spec.ts:573:7 › Design gallery board snapshots › Phase 264 UI state coverage: long organization labels fit navigation and scope
    [admin-design-mobile] › tests/admin-design.spec.ts:616:7 › Design gallery board snapshots › Phase 264 UI state coverage: command palette cardinality and long-label keyboard selection
  2 passed (46.9s)
```
- Browser stderr:
```text
(node:72214) [DEP0205] DeprecationWarning: `module.register()` is deprecated. Use `module.registerHooks()` instead.
(Use `node --trace-deprecation ...` to show where the warning was created)
(node:72215) Warning: The 'NO_COLOR' env is ignored due to the 'FORCE_COLOR' env being set.
(Use `node --trace-warnings ...` to show where the warning was created)
(node:72215) [DEP0205] DeprecationWarning: `module.register()` is deprecated. Use `module.registerHooks()` instead.
(node:72215) Warning: The 'NO_COLOR' env is ignored due to the 'FORCE_COLOR' env being set.
(Use `node --trace-warnings ...` to show where the warning was created)
(node:72250) Warning: The 'NO_COLOR' env is ignored due to the 'FORCE_COLOR' env being set.
(Use `node --trace-warnings ...` to show where the warning was created)
(node:72250) [DEP0205] DeprecationWarning: `module.register()` is deprecated. Use `module.registerHooks()` instead.
(node:72250) Warning: The 'NO_COLOR' env is ignored due to the 'FORCE_COLOR' env being set.
(Use `node --trace-warnings ...` to show where the warning was created)
(node:72281) Warning: The 'NO_COLOR' env is ignored due to the 'FORCE_COLOR' env being set.
(Use `node --trace-warnings ...` to show where the warning was created)
(node:72281) [DEP0205] DeprecationWarning: `module.register()` is deprecated. Use `module.registerHooks()` instead.
(node:72281) Warning: The 'NO_COLOR' env is ignored due to the 'FORCE_COLOR' env being set.
(Use `node --trace-warnings ...` to show where the warning was created)
(node:72308) Warning: The 'NO_COLOR' env is ignored due to the 'FORCE_COLOR' env being set.
(Use `node --trace-warnings ...` to show where the warning was created)
(node:72308) [DEP0205] DeprecationWarning: `module.register()` is deprecated. Use `module.registerHooks()` instead.
(node:72308) Warning: The 'NO_COLOR' env is ignored due to the 'FORCE_COLOR' env being set.
(Use `node --trace-warnings ...` to show where the warning was created)
(node:72407) Warning: The 'NO_COLOR' env is ignored due to the 'FORCE_COLOR' env being set.
(Use `node --trace-warnings ...` to show where the warning was created)
(node:72407) [DEP0205] DeprecationWarning: `module.register()` is deprecated. Use `module.registerHooks()` instead.
(node:72407) Warning: The 'NO_COLOR' env is ignored due to the 'FORCE_COLOR' env being set.
(Use `node --trace-warnings ...` to show where the warning was created)
(node:72770) Warning: The 'NO_COLOR' env is ignored due to the 'FORCE_COLOR' env being set.
(Use `node --trace-warnings ...` to show where the warning was created)
(node:72770) [DEP0205] DeprecationWarning: `module.register()` is deprecated. Use `module.registerHooks()` instead.
(node:72770) Warning: The 'NO_COLOR' env is ignored due to the 'FORCE_COLOR' env being set.
(Use `node --trace-warnings ...` to show where the warning was created)
(node:73107) Warning: The 'NO_COLOR' env is ignored due to the 'FORCE_COLOR' env being set.
(Use `node --trace-warnings ...` to show where the warning was created)
(node:73107) [DEP0205] DeprecationWarning: `module.register()` is deprecated. Use `module.registerHooks()` instead.
(node:73107) Warning: The 'NO_COLOR' env is ignored due to the 'FORCE_COLOR' env being set.
(Use `node --trace-warnings ...` to show where the warning was created)
(node:73146) Warning: The 'NO_COLOR' env is ignored due to the 'FORCE_COLOR' env being set.
(Use `node --trace-warnings ...` to show where the warning was created)
(node:73146) [DEP0205] DeprecationWarning: `module.register()` is deprecated. Use `module.registerHooks()` instead.
(node:73146) Warning: The 'NO_COLOR' env is ignored due to the 'FORCE_COLOR' env being set.
(Use `node --trace-warnings ...` to show where the warning was created)
```
- Diagnosis: the route-error assertion counted the two normal scope targets in the closed menu as absent; it must compare the unchanged closed state instead. The long-label geometry assertions measured document overflow of 4466px at desktop and 4917px at mobile (limit is viewport width + 1px), which demonstrates a real contract gap for the required 255-character organization name. The mobile command-palette click was intercepted by the fixed bottom navigation; keyboard activation is the in-scope deterministic path.
- The proposed visual constraint requires changing the shipped admin CSS plus its example and golden copies. Phase 264 D-01 explicitly requires those three copies to remain byte-identical and forbids layout changes; the plan also says to stop if a correction requires a golden rebless or crosses the frozen boundary. No CSS or product-source change was made. Browser attachments and screenshots generated on failure were in the disposable checkout and were removed; no screenshot comparison or pixel-parity claim was made.
- Teardown fallback command was project-scoped `env SIGRA_UAT_PROJECT=sigra-phase264-d83251f162d2 COMPOSE_PROJECT_NAME=sigra-phase264-d83251f162d2 SIGRA_UAT_REAP=0 scripts/uat/down.sh --purge`.
- Fallback teardown stdout:
```text
Stopping containers and removing volumes for Compose project sigra-phase264-d83251f162d2...
Stopping host-run Phoenix (pid 71915)...
```
- Fallback teardown stderr:
```text
 Container sigra-phase264-d83251f162d2-postgres-1 Stopping
 Container sigra-phase264-d83251f162d2-postgres-1 Stopped
 Container sigra-phase264-d83251f162d2-postgres-1 Removing
 Container sigra-phase264-d83251f162d2-postgres-1 Removed
 Network sigra-phase264-d83251f162d2_default Removing
 Volume sigra-phase264-d83251f162d2_pgdata Removing
 Volume sigra-phase264-d83251f162d2_pgdata Removed
 Network sigra-phase264-d83251f162d2_default Removed
```
- Post-teardown checks: containers 0, networks 0, volumes 0; Phoenix PID is gone; disposable checkout is absent; worktree registration is absent; source status matches `264-source-status-before-uat.txt`.
- `lifecycle handoff: blocked — required long-label geometry fails and the only apparent correction crosses D-01 frozen CSS/golden-copy constraints.`


## Owner-approved D-01 overflow amendment — 2026-11-20

The owner approved one narrow CSS fix after this run measured document overflow of 4,466px at desktop and 4,917px at mobile with a 255-character organization name. D-01 now permits wrapping/constraining only the existing scope summary/menu and command-palette option labels. Complete visible/accessibility text, selectors, routes, typography, tokens, themes, and hierarchy remain unchanged. The one allowed golden rebless must change only `test/fixtures/install_golden/tree/priv/static/assets/sigra_admin.css`.

The two unrelated browser assertion defects are test-only: the closed scope menu retains its existing hidden targets, and mobile command-palette activation must use keyboard input because fixed bottom navigation intercepts pointer clicks.

Planning preflight passed: `gsd-tools phase-plan-index 264` reports exactly one active gap-closure plan and Plan 06 has 10 declared paths with three tasks; `gsd-tools validate consistency` reports no errors or warnings; `git diff --check` is clean for the amended context, discussion, UI spec, and plan. The UI checker approved all seven dimensions. The final plan recheck passed without blockers, warnings, or advisories after Task 1 was made explicitly evidence-only and Task 2’s disposable patch was expanded to include all three CSS files.


## Final focused UAT browser run (headless; elevated process permission)

Command: `PLAYWRIGHT_SKIP_BROWSER_DOWNLOAD=1 PLAYWRIGHT_BROWSERS_PATH=/Users/jon/Library/Caches/ms-playwright SIGRA_EXAMPLE_URL=http://127.0.0.1:4011 npx --no-install playwright test tests/admin-design.spec.ts --project=admin-design-chromium --project=admin-design-mobile --grep="Phase 264 UI state coverage" --retries=0`
Exit status: 0

(node:8053) [DEP0205] DeprecationWarning: `module.register()` is deprecated. Use `module.registerHooks()` instead.
(Use `node --trace-deprecation ...` to show where the warning was created)

Running 8 tests using 1 worker

(node:8054) Warning: The 'NO_COLOR' env is ignored due to the 'FORCE_COLOR' env being set.
(Use `node --trace-warnings ...` to show where the warning was created)
(node:8054) [DEP0205] DeprecationWarning: `module.register()` is deprecated. Use `module.registerHooks()` instead.
(node:8054) Warning: The 'NO_COLOR' env is ignored due to the 'FORCE_COLOR' env being set.
(Use `node --trace-warnings ...` to show where the warning was created)
  ✓  1 [admin-design-setup-mobile] › tests/admin-design.setup.ts:50:6 › authenticate admin design mobile (2.5s)
(node:8084) Warning: The 'NO_COLOR' env is ignored due to the 'FORCE_COLOR' env being set.
(Use `node --trace-warnings ...` to show where the warning was created)
(node:8084) [DEP0205] DeprecationWarning: `module.register()` is deprecated. Use `module.registerHooks()` instead.
(node:8084) Warning: The 'NO_COLOR' env is ignored due to the 'FORCE_COLOR' env being set.
(Use `node --trace-warnings ...` to show where the warning was created)
  ✓  2 [admin-design-setup-chromium] › tests/admin-design.setup.ts:42:6 › authenticate admin design chromium (2.3s)
(node:8097) Warning: The 'NO_COLOR' env is ignored due to the 'FORCE_COLOR' env being set.
(Use `node --trace-warnings ...` to show where the warning was created)
(node:8097) [DEP0205] DeprecationWarning: `module.register()` is deprecated. Use `module.registerHooks()` instead.
(node:8097) Warning: The 'NO_COLOR' env is ignored due to the 'FORCE_COLOR' env being set.
(Use `node --trace-warnings ...` to show where the warning was created)
  ✓  3 [admin-design-chromium] › tests/admin-design.spec.ts:504:7 › Design gallery board snapshots › Phase 264 UI state coverage: route loading and error stay shell-owned (4.7s)
  ✓  4 [admin-design-chromium] › tests/admin-design.spec.ts:574:7 › Design gallery board snapshots › Phase 264 UI state coverage: long organization labels fit navigation and scope (4.3s)
  ✓  5 [admin-design-chromium] › tests/admin-design.spec.ts:617:7 › Design gallery board snapshots › Phase 264 UI state coverage: command palette cardinality and long-label keyboard selection (5.5s)
(node:8263) Warning: The 'NO_COLOR' env is ignored due to the 'FORCE_COLOR' env being set.
(Use `node --trace-warnings ...` to show where the warning was created)
(node:8263) [DEP0205] DeprecationWarning: `module.register()` is deprecated. Use `module.registerHooks()` instead.
(node:8263) Warning: The 'NO_COLOR' env is ignored due to the 'FORCE_COLOR' env being set.
(Use `node --trace-warnings ...` to show where the warning was created)
  ✓  6 [admin-design-mobile] › tests/admin-design.spec.ts:504:7 › Design gallery board snapshots › Phase 264 UI state coverage: route loading and error stay shell-owned (3.5s)
  ✓  7 [admin-design-mobile] › tests/admin-design.spec.ts:574:7 › Design gallery board snapshots › Phase 264 UI state coverage: long organization labels fit navigation and scope (4.3s)
  ✓  8 [admin-design-mobile] › tests/admin-design.spec.ts:617:7 › Design gallery board snapshots › Phase 264 UI state coverage: command palette cardinality and long-label keyboard selection (5.5s)

  8 passed (34.1s)


JSON evidence rerun: exit status 0; machine report at `264-playwright-report.json`; stderr at `264-playwright-json-stderr.log`.

Task 2 browser evidence normalized from the JSON reporter into `264-STATE-COVERAGE.json`: 12 unique covered rows, two observations per row (desktop Chromium and mobile), 24 attachments total, all six behavior specs passed in both projects, and `pixel_parity: false`.
Stopping containers and removing volumes for Compose project sigra-phase264-d83251f162d2...
 Container sigra-phase264-d83251f162d2-postgres-1 Stopping
 Container sigra-phase264-d83251f162d2-postgres-1 Stopped
 Container sigra-phase264-d83251f162d2-postgres-1 Removing
 Container sigra-phase264-d83251f162d2-postgres-1 Removed
 Volume sigra-phase264-d83251f162d2_pgdata Removing
 Network sigra-phase264-d83251f162d2_default Removing
 Volume sigra-phase264-d83251f162d2_pgdata Removed
 Network sigra-phase264-d83251f162d2_default Removed

browser exit status: 0
post-teardown containers: none
post-teardown networks: none
post-teardown volumes: none
Phoenix test server stopped through its owned execution session; PID 6818 is gone.
UAT checkout removed and worktree metadata pruned.
SOURCE_ROOT status unchanged: yes
lifecycle handoff: complete

## Final source preflight — 5d5b40c6ca3bcbfa5a6a5793e6e7f81ddae64252

- Diff check from the previous commit, Elixir format check, and both admin hook syntax checks passed.
- Admin CSS conformance passed; token completeness reported 112 tokens with the root values matching the documentation; installer, example, and golden admin CSS copies are byte-identical.
- Focused root ExUnit: 49 tests passed, including the state contract, asset parity, and fixture rebless CLI safety.
- Focused example ExUnit: 22 admin shell and branding LiveView tests passed.
- Playwright discovery: all 8 expected setup/desktop/mobile tests listed; no browser launch was part of discovery.
- Tracked source tree is clean at this SHA; only the pre-existing local dependency directories remain untracked.


## Final exact-head local gate and PR update — 2026-11-20

- Tested source: `5d5b40c6ca3bcbfa5a6a5793e6e7f81ddae64252`; tracked source tree is clean and `git diff --check HEAD` passes.
- Cheap diagnosis first: the default restricted run exited 2 because two pre-existing Phase 235 contract tests spawn `bash`, whose nested `sandbox-exec` was denied with exit 71. No source failure was indicated.
- Focused confirmation with approved process permission: `MIX_ENV=test mix test test/sigra/planning/phase_235_fast_01_source_complete_contract_test.exs` — 16 tests, 0 failures.
- Full local gate with the same process permission: `HEX_HOME=/private/tmp/sigra-phase264-hex MIX_ENV=test mix ci` — exit 0 in 17 seconds; 33 doctests, 3 properties, 3,554 tests, 0 failures, and the follow-up 69-test group also passed. Full output: `264-mix-ci-final.log`; restricted-run diagnostic copy: `264-mix-ci-final-sandbox.log`.
- PR #384 was open at predecessor `06d536a6f011adf5c252619612fc5ed65a199755`; that SHA is an ancestor of the tested commit. The branch was fast-forward pushed without force. A fresh PR read confirms it is open on the tested SHA.
- Required `pull_request` CI run `44673285938` is running on the same SHA. Final delivery remains pending until that run completes and is read back.

## State-coverage matrix reconciliation

The browser run produced its planned 12 desktop/mobile browser rows. The final matrix now also joins UI-10's passing LiveView invalid-profile test and the seven source-contract N/A invariants (UI-08, UI-09, UI-11, UI-12, UI-14, UI-15, UI-17). The exact final JSON guard passes: 20 unique rows, 13 covered, 7 not applicable, every row has its required test reference, and `claims.pixel_parity` is false. This is evidence assembly only; no source files changed after the local gate.

## CI failure diagnosis and focused rerun (2026-11-20)

The required pull-request run at source `5d5b40c6ca3bcbfa5a6a5793e6e7f81ddae64252` failed only in the Phase 264 audited-control test setup. The test navigated to `/organizations` and assumed the zero-membership branch's inline create field. CI's seeded admin account already had organization membership, so it rendered the picker branch and the locator timed out before any audited control was reached.

The test now shares the existing organization setup path, which opens the create route from the picker or disclosure when needed. The control-audit test uses a short organization name; the 255-character label remains reserved for the dedicated overflow tests because on mobile that long nav label can cover the unrelated theme radio.

Preflight: `git diff --check HEAD` passed and Playwright `--list` found the three project cases plus their auth setup. The first restricted browser attempt was blocked by the local process sandbox before app navigation. A later attempt launched browsers but ran after its short-lived host process had exited. The final attempt kept startup, browser execution, and teardown in one supervised process and passed all 6 tests across Chromium, mobile WebKit, and dark Chromium.

- Focused browser log: `264-06-audited-controls-recheck-final.log`.
- Start and teardown logs: `264-06-recheck-final-start.log`, `264-06-recheck-final-down.log`.
- Command and environment record: `264-06-recheck-final-command.txt`.
- Captured Phoenix identity: `264-06-recheck-host-identity.txt`; it was absent after teardown.
- Docker containers, networks, and volumes for the isolated project: none after teardown.
- Disposable checkout: removed and pruned; tracked/untracked source status before and after cleanup matched.

This was a test-fixture correction only; no product source changed in response to the CI failure.

## Exact final test revision and delivery gate — 2026-11-20

- Test-only correction committed as `51da2a5a8c960f43ce407dfebaace89a98839777` (`test(264-06): handle existing organization state`). It makes organization creation handle the seeded picker state and keeps the audited-control case on a short name; the dedicated overflow coverage retains the 255-character case.
- Cheap preflight passed at this exact source head: diff check, format, both hook syntax checks, eight root state-contract tests, 22 focused example tests, CSS conformance, 112-token completeness, 41 installer parity/rebless tests, and Playwright discovery.
- Full local `HEX_HOME=/private/tmp/sigra-phase264-hex MIX_ENV=test mix ci` passed at the exact head in 17 seconds: 33 doctests, 3 properties, 3,554 tests, 0 failures, 12 skipped (28 excluded), plus the 69-test follow-up group with 0 failures. The complete output and source-state comparison are recorded in `264-mix-ci-final.log`, `264-mix-ci-final-result.txt`, and the `264-ci-final-status-*` files.
- PR #384 remained open and was fast-forward updated from `5d5b40c6ca3bcbfa5a6a5793e6e7f81ddae64252` to this exact source head without force.
- Required workflow run `44678933251` completed successfully for `pull_request` at this exact head. The design-gallery, admin-behavior, install, library, and other required smoke jobs passed; the aggregate `ci-gate` passed. The run was read back once after the single 60-second-interval watch.
- Final PR read: OPEN at `51da2a5a8c960f43ce407dfebaace89a98839777`; remote branch ref and local tested head match.
- No merge, release, tag, publication, auto-merge, branch deletion, or repository-setting change occurred.
