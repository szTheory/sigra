---
phase: "263"
slug: "public-surfaces-and-release-narrative"
status: validated
nyquist_compliant: true
wave_0_complete: true
created: "2026-11-17"
---

# Phase 263 — Validation Strategy

> Per-phase validation contract for feedback sampling during execution.

---

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | ExUnit; existing shell and Node contract checks; no new framework |
| **Config file** | `test/test_helper.exs`; root `mix.exs`; existing brand contracts in `test/sigra/brand/` |
| **Quick run command** | `HEX_HOME=/private/tmp/sigra-phase262-hex-home mix test test/sigra/brand/install_snippet_test.exs test/sigra/brand/vendored_assets_test.exs test/sigra/brand/package_metadata_test.exs test/sigra/brand/claims_docs_test.exs test/sigra/brand/vocabulary_docs_test.exs` |
| **Full suite command** | Run affected focused brand tests, `HEX_HOME=/private/tmp/sigra-phase262-hex-home mix hex.build --unpack --output tmp/phase263-hex-inspect`, then `HEX_HOME=/private/tmp/sigra-phase262-hex-home mix docs --warnings-as-errors` and inspect generated HTML/assets in light and dark modes. Scratch dependency resolution runs only in remote PR CI. Do not run `mix ci` for this phase. |
| **Estimated runtime** | Not measured; establish focused-test and docs/package timings during execution. |

---

## Sampling Rate

- **After every task commit:** Run the smallest relevant existing contract test, prefixed with `HEX_HOME=/private/tmp/sigra-phase262-hex-home` for every Mix command.
- **Before any long build:** Run `git diff --check HEAD`, changed-path and `mix.exs` file-list invariance checks, asset byte-parity, install-pin equality, lexicon/claims, and privacy checks.
- **After package changes:** Build and inspect the unpacked Hex archive before the docs build; verify `files:` remains unchanged and the archive contains neither `brand/` nor `.ttf` files.
- **Before phase completion:** Run all affected focused contracts, the required unpack and warnings-as-errors docs build, inspect emitted assets/HTML and both theme states, then record remote CI evidence for the scratch resolver proof.
- **Max feedback latency:** Record actual timings during execution; keep per-task feedback on focused tests and static checks.

---

## Per-Task Verification Map

The rows below map each requirement to its implementing tasks, plans, execution waves, and the corresponding threat register entry.

| Task ID | Plan | Wave | Requirement | Threat Ref | Secure Behavior | Test Type | Automated Command | File Exists | Status |
|---------|------|------|-------------|------------|-----------------|-----------|-------------------|-------------|--------|
| 263-03-T1 | 263-03 | 1 | BPUB-01 | T-263-05 | Keep approved claims and vocabulary; use the demo name Tasklane and the source-pinned logo URLs. | Contract | `HEX_HOME=/private/tmp/sigra-phase262-hex-home mix test test/sigra/brand/vocabulary_docs_test.exs test/sigra/brand/install_snippet_test.exs` plus cheap header/URL/lexicon checks | Current README and install-pin contracts passed | ✅ passed |
| 263-01-T1, 263-01-T2; 263-05-T1, 263-05-T2; 263-06-T3 | 263-01, 263-05, 263-06 | 1, 3 | BPUB-02 | T-263-01, T-263-08, T-263-10 | Preserve the Mermaid head block; require 4.5:1 for authored light/dark text, links, code, and syntax tokens, 3:1 focus on both page surfaces, and verify emitted light/dark CSS and Makeup selectors against generated markup. | Contract + generated-output inspection | `HEX_HOME=/private/tmp/sigra-phase262-hex-home mix test test/sigra/brand/vendored_assets_test.exs` then `HEX_HOME=/private/tmp/sigra-phase262-hex-home mix docs --warnings-as-errors` plus explicit generated CSS/theme/markup checks in 263-06-T3 | Asset contract, generated-output checks, and recorded headless ExDoc evidence | ✅ passed |
| 263-01-T3, 263-06-T3 | 263-01, 263-06 | 1, 3 | BPUB-03 | T-263-12, T-263-10 | Use the exact approved package description and canonical links; preserve package.files and exclude brand/ and TTFs. | Metadata contract + package inspection | `HEX_HOME=/private/tmp/sigra-phase262-hex-home mix test test/sigra/brand/package_metadata_test.exs` before `HEX_HOME=/private/tmp/sigra-phase262-hex-home mix hex.build --unpack --output tmp/phase263-hex-inspect`; compare `files:` and inspect required/forbidden archive paths | Focused metadata contract and existing unpack gate | ✅ passed |
| 263-02-T1, 263-02-T2, 263-02-T3; 263-06-T1, 263-06-T2, 263-06-T3 | 263-02, 263-06 | 2, 3 | BPUB-04 | T-263-03, T-263-09, T-263-10 | Copy only approved assets byte-for-byte; retarget consumers before retiring `brandbook/`. | Contract + package inspection | `HEX_HOME=/private/tmp/sigra-phase262-hex-home mix test test/sigra/brand/vendored_assets_test.exs test/sigra/brand/instruction_pointers_test.exs` once after the screenshot-copy batch plus source/copy parity; rerun after legacy-tree retirement | Current asset and instruction-pointer contracts passed | ✅ passed |
| 263-03-T2, 263-03-T3 | 263-03 | 1 | BPUB-05 | T-263-06 | Keep all Sigra pins aligned and three-segment; prove active resolution without local dependency resolution. | Contract + remote integration | `HEX_HOME=/private/tmp/sigra-phase262-hex-home mix test test/sigra/brand/install_snippet_test.exs`; scratch `mix deps.get` proof only in remote PR CI | Existing contract; remote CI evidence required | ✅ passed — current-head PR CI gate succeeded |
| 263-04-T2 | 263-04 | 2 | BPUB-06 | T-263-07 | Keep adopter-facing vocabulary within the approved brand and claims register. | Contract | `HEX_HOME=/private/tmp/sigra-phase262-hex-home mix test test/sigra/brand/vocabulary_docs_test.exs` | Yes | ✅ passed |
| 263-04-T1 | 263-04 | 2 | BREL-01 | T-263-07 | Preserve exact upgrade lanes, msgid rename rows, token values, and generated changelog boundaries. | Docs contract | `HEX_HOME=/private/tmp/sigra-phase262-hex-home mix test test/sigra/brand/policy_docs_test.exs` plus `git diff --check HEAD` | Yes | ✅ passed |
| 263-07-T1 | 263-07 | 4 | BPUB-04, BREL-02 | T-263-11 | Record the deferred social-preview setup, then keep the announcement local as the final authored product artifact within approved claims; include no trademark symbol. | Docs contract + privacy | `HEX_HOME=/private/tmp/sigra-phase262-hex-home mix test test/sigra/brand/vocabulary_docs_test.exs test/sigra/brand/claims_docs_test.exs` plus `perl scripts/brand/check-public-diff-privacy.pl 8ab038970c64a11a0eec3cd688b791ac31695209 --include docs/launch/v1.51/announcement.md` | Existing tests; include the announcement path in the runtime-derived privacy gate | ✅ passed |
| 263-08-T1 | 263-08 | 5 | BPUB-05 | T-263-13, T-263-SC | Pull-request CI proves the isolated scratch resolver selects a non-retired Sigra release; PR remains open/unmerged and contains no planning changes. | Remote integration + delivery evidence | [PR CI run 44446861522](https://github.com/szTheory/sigra/actions/runs/44446861522) passed on head `4a44593b1d7779e73262dbf0189ad73204a0a28c`, including the Library tests shard that runs the required scratch resolver. Evidence: `263-PR-DELIVERY.json` and `263-VERIFICATION.md`. | Remote PR CI evidence; no local dependency resolution | ✅ passed |

---

## Wave 0 Requirements

- [x] Existing focused contracts cover install snippets, vendored assets, claims, vocabulary, instruction pointers, and upgrade policy tables.
- [x] The plan adds focused checks for copied asset parity, archive asset allow/deny paths, generated ExDoc theme rules, and selector matches against generated markup.
- [x] Every task maps to an automated verification command and preserves cheap-before-long ordering.

---

## Manual-Only Verifications

| Behavior | Requirement | Why Manual | Test Instructions |
|----------|-------------|------------|-------------------|
| Record the future GitHub social-preview setup in 263-DELIVERY.md; do not change GitHub settings in this phase. | BPUB-04 | The setting is external to the repository and is explicitly deferred. | Verify 263-DELIVERY.md contains the pinned raw asset URL, the Settings > General > Social preview action, and the separate-approval boundary. Treat it as a documented follow-up, not a reason to publish or change external settings. |

---

## Validation Sign-Off

- [x] All tasks have `<automated>` verify or Wave 0 dependencies
- [x] Sampling continuity: no 3 consecutive tasks without automated verify
- [x] Wave 0 covers all MISSING references
- [x] No watch-mode flags
- [ ] Feedback latency recorded and below 120 seconds for focused feedback
- [x] `nyquist_compliant: true` set in frontmatter

**Validation status:** Refreshed 2026-11-18. All eight requirements have automated verification. The Phase 263 release and delivery records preserve the original package inspection, warnings-as-errors ExDoc build, privacy checks and owner decisions.

## Current coverage evidence

- The local consistency preflight and 277 focused contracts passed. These cover the install pin, vendored assets, package metadata, vocabulary, instruction pointers, upgrade policy, public claims, name record and copy rules. The tests took 0.4 seconds after startup. A full phase-wide latency record remains unavailable.
- The rendered documentation checks are preserved in [headless ExDoc evidence](263-HEADLESS-EXDOC-EVIDENCE.json) and [user acceptance results](263-UAT.md). Headless Chromium confirmed the branded shell in light and dark, local fonts, the favicon, the single visible wordmark and no page-wide overflow at 375 px. This audit used no visible browser or desktop interaction.
- Required PR CI passed on the current head. The resolver-containing library shard and the warnings-as-errors docs build lane passed. The GSD regression-runner detector executed no tests and contributes no evidence.
- The GitHub social preview remains deferred in the delivery notes. The current PR remains open and unmerged. No additional tests were needed.

## Validation Audit

| Gaps found | Resolved | Escalated |
|------------:|---------:|----------:|
| 1 | 1 | 0 |

Plan 263-08 closed the sole remaining validation gap with successful required PR CI on head `4a30f0aee6e123874039091f487d85edb8d131fb`. The PR remains open and unmerged. The social-preview setting remains deferred as documented.

## Validation Audit 2026-11-17

| Metric | Count |
|---|---|
| Gaps found | 1 |
| Resolved | 1 |
| Escalated | 0 |

## Validation Audit 2026-11-18

| Metric | Count |
|---|---|
| Gaps found | 0 |
| Resolved | 0 |
| Escalated | 0 |
