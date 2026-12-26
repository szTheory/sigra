---
phase: "268"
slug: "close-stale-brand-references-and-copy-scanner-gaps"
status: verified
threats_open: 0
asvs_level: 1
register_authored_at_plan_time: true
created: "2026-11-21"
---

# Phase 268 — Security

> Per-phase security contract: threat register, accepted risks, and audit trail.

## Trust Boundaries

| Boundary | Description | Data Crossing |
|----------|-------------|---------------|
| Source text → `CopyScan` | The test-only scanner parses untrusted source text without evaluating it. | Elixir strings, comments, calls, HEEx tags, and static/dynamic attributes |
| Repository tree → admin scan scope | File discovery determines which library admin messages are checked. | Relative source paths and discovered template paths |
| Scanner output → reviewed fixtures | Findings are compared with shrink-only copy baselines and inventory files. | Banned-copy hits and reviewed fixture rows |
| Live brand sources → completion record | Source checks support a durable statement about current references. | File paths, canonical references, and ownership wording |

## Threat Register

| Threat ID | Category | Component | Severity | Disposition | Mitigation | Status |
|-----------|----------|-----------|----------|-------------|------------|--------|
| T-268-01 | Tampering | Entity and direct-message extraction | medium | mitigate | Planted positive/negative controls cover entity separators, call comments, static string expressions, captures, and direct calls; all admitted copy passes through existing normalization and matching. `268-01-SUMMARY.md`; `268-REVIEW.md`. | closed |
| T-268-02 | Denial of service | Purpose-built source scanner | medium | mitigate | Malformed string/tag tests preserve fail-closed parser errors; source is parsed as text and never evaluated. The fixed entity map avoids a general decoder. `test/sigra/brand/copy_contract_test.exs`; 178 focused tests pass. | closed |
| T-268-03 | Tampering | `files_for(:admin)` | high | mitigate | An independent sorted wildcard equality check covers all 24 `lib/sigra/admin/**/*.ex` sources, includes the omitted presenter, and excludes raw `lib/sigra/error.ex`. | closed |
| T-268-04 | Tampering | Copy baseline and inventory | medium | mitigate | Existing exact-parity tests pass; `copy-baseline.json` and `copy-inventory/library.tsv` remain byte-identical. | closed |
| T-268-05 | Repudiation | Completed brand-pointer record | low | mitigate | The three canonical-reference, Kiln, and type-boundary checks pass; the completion record states that the legacy `brandbook/` tree was not retired. | closed |
| T-268-SC | Tampering | Dependency installation | high | mitigate | No package manager was run, no dependency was added, and package manifests are unchanged. | closed |

*Status: open · closed · open — below high threshold (non-blocking)*  
*Severity: critical > high > medium > low — only open threats at or above the configured threshold count toward `threats_open`.*  
*Disposition: mitigate (implementation required) · accept (documented risk) · transfer (third-party).*

## Accepted Risks Log

No accepted risks.

## Security Audit Trail

| Audit Date | Threats Total | Closed | Open | Run By |
|------------|---------------|--------|------|--------|
| 2026-11-21 | 6 | 6 | 0 | Codex, ASVS level 1 plan-time register check |

## Sign-Off

- [x] All threats have a disposition (mitigate / accept / transfer)
- [x] Accepted risks documented in Accepted Risks Log
- [x] `threats_open: 0` confirmed
- [x] `status: verified` set in frontmatter

**Approval:** verified 2026-11-21
