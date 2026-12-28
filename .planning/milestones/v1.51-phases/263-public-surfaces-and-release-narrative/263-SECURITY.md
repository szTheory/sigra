---
phase: "263"
slug: "public-surfaces-and-release-narrative"
status: verified
threats_open: 0
asvs_level: 1
created: "2026-11-17"
---

# Phase 263 — Security

> No high or critical threats remain open. Nine lower-severity rows remain explicitly open and non-blocking; no owner risk acceptance is inferred.

## Trust Boundaries

| Boundary | Description | Data Crossing |
|---|---|---|
| Source checkout to GitHub pull request | A filtered Phase 263 product diff is pushed for review. | Tracked code, docs, and assets; planning files are excluded. |
| GitHub Actions to Hex registry | Pull-request CI resolves the approved Sigra requirement in a temporary scratch project. | Package identity and version metadata. |
| Repository assets to public docs/package | ExDoc and the package builder copy selected assets into generated outputs. | Logos, screenshots, fonts, docs, and package metadata. |
| Public README to immutable repository assets | README image URLs point at a pinned repository revision. | Public image requests and repository paths. |

## Threat Register

| Threat ID | Category | Component | Severity | Disposition | Mitigation | Status |
|---|---|---|---|---|---|---|
| T-263-01 | Tampering | docs asset copies | medium | mitigate | Source/copy byte-parity and ExDoc path contracts (`test/sigra/brand/vendored_assets_test.exs`). | closed |
| T-263-02 | Information Disclosure | packaged font and favicon assets | medium | mitigate | Pinned-source scan and copy parity (`test/sigra/brand/source_pin_test.exs`, `test/sigra/brand/vendored_assets_test.exs`). | closed |
| T-263-03 | Tampering | packaged logos and screenshots | medium | mitigate | Asset parity and guide destination assertions (`test/sigra/brand/vendored_assets_test.exs`). | closed |
| T-263-04 | Information Disclosure | public brand and screenshot assets | medium | mitigate | The source-pin scanner covers `brand/`, but not screenshot source assets; binary image metadata is not scanned by the added-text privacy script. | open — below high threshold (non-blocking) |
| T-263-05 | Tampering | README identity assets | medium | mitigate | Approved source snippet, immutable merge SHA, and README vocabulary/claim contracts. | closed |
| T-263-06 | Tampering | scratch resolver script | medium | mitigate | Resolver rejects non-PR execution, isolates scratch files and `HEX_HOME`, and CI invokes it only under `pull_request`. | closed |
| T-263-07 | Tampering | upgrade guide migration tables | medium | mitigate | Policy-doc contracts pin table structure and rows (`test/sigra/brand/policy_docs_test.exs`). | closed |
| T-263-08 | Information Disclosure | published library claims | medium | mitigate | Claims contract binds public library prose to registered evidence (`test/sigra/brand/claims_docs_test.exs`). | closed |
| T-263-09 | Tampering | legacy source retirement | medium | mitigate | Retargeted consumers and pointer/accessibility contracts pass (`test/sigra/brand/instruction_pointers_test.exs`). | closed |
| T-263-10 | Information Disclosure | Hex package contents | medium | mitigate | The package was inspected, but no persisted archive assertion checks exclusion of `brand/` and `.ttf` files. | open — below high threshold (non-blocking) |
| T-263-11 | Information Disclosure | announcement draft | medium | mitigate | Local-draft, claims, vocabulary, and name-clearance contracts pass. | closed |
| T-263-12 | Information Disclosure | public Hex metadata | medium | mitigate | Metadata contract pins approved description, links, and package file list. | closed |
| T-263-13 | Tampering | Phase 263 PR diff | medium | mitigate | PR #384 has the exact 150-path delivery inventory, updated-main base, and zero planning paths or deletions. | closed |
| T-263-SC (263-01) | Tampering | package-manager installs in plan 263-01 | low | accept | Plan records no npm/pip/cargo install; no owner acceptance entry exists. | open — below high threshold (non-blocking) |
| T-263-SC (263-02) | Tampering | package-manager installs in plan 263-02 | low | accept | Plan records no npm/pip/cargo install; no owner acceptance entry exists. | open — below high threshold (non-blocking) |
| T-263-SC (263-03) | Tampering | package-manager installs in plan 263-03 | low | accept | Plan records no npm/pip/cargo install; no owner acceptance entry exists. | open — below high threshold (non-blocking) |
| T-263-SC (263-04) | Tampering | package-manager installs in plan 263-04 | low | accept | Plan records no npm/pip/cargo install; no owner acceptance entry exists. | open — below high threshold (non-blocking) |
| T-263-SC (263-05) | Tampering | package-manager installs in plan 263-05 | low | accept | Plan records no npm/pip/cargo install; no owner acceptance entry exists. | open — below high threshold (non-blocking) |
| T-263-SC (263-06) | Tampering | package-manager installs in plan 263-06 | low | accept | Plan records no npm/pip/cargo install; no owner acceptance entry exists. | open — below high threshold (non-blocking) |
| T-263-SC (263-07) | Tampering | package-manager installs in plan 263-07 | low | accept | Plan records no npm/pip/cargo install; no owner acceptance entry exists. | open — below high threshold (non-blocking) |
| T-263-SC (263-08) | Tampering | Hex dependency resolution in PR CI | high | mitigate | PR-only resolver guard, isolated scratch project, version/retirement checks, and successful matching CI run 44184311664. | closed |

*Status: open · closed · open — below high threshold (non-blocking)*  
*Severity order: critical > high > medium > low; only high and critical open threats count toward `threats_open`.*

## Accepted Risks Log

No risks are recorded as explicitly owner-accepted. The seven low-severity plan entries with `disposition: accept` remain open and non-blocking rather than being represented as owner approval.

## Security Audit Trail

| Audit Date | Threats Total | Closed | Open | Run By |
|---|---:|---:|---:|---|
| 2026-11-17 | 21 | 12 | 9 below threshold; 0 blocking | Codex with gsd-security-auditor |

## Sign-Off

- [x] All threats have a recorded disposition.
- [x] Accepted-risk state is documented; no owner acceptance is claimed.
- [x] `threats_open: 0` confirmed for the configured `high` block threshold.
- [x] `status: verified` set in frontmatter.

**Approval:** Security verification recorded 2026-11-17; no owner risk acceptance recorded.
