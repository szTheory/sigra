---
phase: "277"
slug: "authority-consolidation"
status: verified
# threats_open = count of OPEN threats at or above workflow.security_block_on severity (the blocking gate)
threats_open: 0
asvs_level: 1
created: "2026-12-22"
---

# Phase 277 — Security

> Per-phase security contract: threat register, accepted risks, and audit trail.

---

## Trust Boundaries

| Boundary | Description | Data Crossing |
|----------|-------------|---------------|
| rubric → compiled catalog | The rubric markdown is read at compile time and its parsed steps become rendered catalog content | Flow step ids, titles, screens, instructions |
| glossary → shipped admin copy | The glossary is the authority the shipped surfaces are checked against | Canonical terms, banned synonyms, code anchors |
| glossary → published guide | The glossary renders on HexDocs and GitHub; anything written there is public and permanent | Prose, `path:line` anchors, citations |
| test → enforcement claim | A green test is read as "the rule holds"; a test that cannot fail is false assurance | Test outcomes |

---

## Threat Register

| Threat ID | Category | Component | Severity | Disposition | Mitigation | Status |
|-----------|----------|-----------|----------|-------------|------------|--------|
| T-277-01 | Tampering | `FlowParser.parse!/2` | high | mitigate | Every malformed shape raises `ArgumentError` at compile time naming the rubric path and the block's opening line. Verified: removing a required `title:` header failed the build with `ArgumentError … admin-persona-jtbd-rubric.md:73 is missing the title key`; restore returned to green. | closed |
| T-277-02 | Tampering | `@external_resource` staleness | high | mitigate | `@external_resource @rubric` is declared at `flows.ex:15`, after `@rubric` (line 8) and before `@flows` (line 17) that reads it. The rubric path is in both example CI cache keys (verified: 2 occurrences in `ci.yml`). A real content edit recompiles (`Compiling 1 file (.ex)`); a bare `touch` does not, and the plan records that. | closed |
| T-277-03 | Tampering | rubric → catalog divergence | medium | mitigate | The contract test asserts each story source contains its `Flows.` call and none of its flow's step titles, so a story that restates the authority fails. 12 tests, 0 failures. | closed |
| T-277-04 | Repudiation | flow ids vs ledger cells | medium | mitigate | `flow-support-investigator` and `flow-org-admin` keep the ids the rubric's lens table already names; the ledger cross-reference cannot dangle. | closed |
| T-277-05 | Denial of service | `scripts/uat/Dockerfile.example` | medium | mitigate | One `COPY` of the rubric before `RUN mix compile`; proved by a real `docker compose -f scripts/uat/docker-compose.yml build web` → exit 0, image built. | closed |
| T-277-06 | Tampering | `unverified_anchors/2` and `row_anchor_violations/2` | high | mitigate | The assertion requires file existence, an in-range line, and the row's own registered term on that line. Verified by mutation: one inserted blank line above `status_label(:active)` produced `{:unbound, 56/57/58, "components.ex", 1473/1474/1471}`; revert → green. 33 tests, 0 failures. | closed |
| T-277-07 | Repudiation | documentation claiming enforcement it does not have | high | mitigate | Anchor checks run over the whole document, and a registry-coverage assertion fails when an anchored row has no registration. `@min_document_anchors 18` holds; 18 full-path anchors, zero short-form. | closed |
| T-277-08 | Tampering | planted controls | medium | mitigate | Each control is asserted to report exactly its planted violation, and the plan's acceptance criteria require a test count that only rises (27 → 33), so a control cannot be deleted to reach green. | closed |
| T-277-09 | Information disclosure | published guide | low | accept | The glossary is a published guide; this plan adds no path literal beyond the repo-relative anchors already present, and `forbidden_citations/1` keeps `.planning` and plan numbers out of the published section. | closed |
| T-277-10 | Tampering | `glossary_test.exs` scope | high | mitigate | The scan moved to `CopyScan.copy_segments/3` (heredocs, `~H` templates, copy attributes, auth-replica carve-out); scope widened 9 → 11 files; a synthetic HEEx expression no longer produces a false positive. 9 tests, 0 failures. | closed |
| T-277-11 | Tampering | copy baseline masking a violation | high | mitigate | Entries move only where the same string moved, or are removed. `:admin` now matches its baseline exactly; `copy_contract_test.exs` reports exactly one failure — the pre-existing `:generated` scope recorded in the baseline file. | closed |
| T-277-12 | Repudiation | undocumented carve-out | medium | mitigate | Two carve-outs, each written into the glossary with the file and the segment it exempts: `Org ·` in `scope_switcher.ex`, and the catalog-only `Suspended` specimen in `components.ex`. Both keyed on file + exact trimmed segment. | closed |
| T-277-13 | Tampering | a carve-out wider than the specimen it exists for | medium | mitigate | The guard still fails on a `Suspended` segment in any other in-scope file. Proved by a planted control that added `<p class="sg-muted">Suspended</p>` to `users_index_live.ex` → the guard reported it; revert → 0 failures. A permanent control also pins that `Account takeover attempt blocked.` is clean while `Account settings` is a violation. | closed |
| T-277-14 | Repudiation | LANG-01 claimed but unverifiable | high | mitigate | The coverage rule is committed in the glossary with its exclusion list, and the test holds both directions: every domain noun resolves to a cell, and every excluded word still appears in shipped copy. 10 tests, 0 failures. | closed |
| T-277-15 | Spoofing | `suspicious sign-in` vs `sign-in report` | high | mitigate | Two separate rows with separate predicates; the test asserts the definitions differ, that the report row does not describe detection, that the shipped label at `audit/presenter.ex:48` is pinned, and that no admin surface says "sign-in report". Both terms present (1 occurrence each). | closed |
| T-277-16 | Repudiation | Enforcement column overclaiming | medium | mitigate | Both new detection rows take `editorial` because no surface displays "sign-in report" yet; the existing enforcement test still requires every section row to name a real test path or `editorial`. | closed |
| T-277-17 | Tampering | exclusion list rotting | medium | mitigate | Anti-staleness assertion: every excluded word must still occur in at least one admin copy segment, with a planted control for a word that appears nowhere. This is why `back` was dropped — it occurs only in a `@doc` example that `CopyScan` correctly skips, so listing it would have made the assertion unsatisfiable. | closed |
| T-277-18 | Tampering | phase gate widened to hide a regression | high | mitigate | The allowed pre-existing-red set is the file captured before any phase edit, compared by set membership. Verified independently: 3683 tests, 31 failures, **0 new**, 5 baseline entries now passing. | closed |
| T-277-19 | Tampering | Flow opener | high | mitigate | Compilation rejects a malformed second opener at line 9. | closed |
| T-277-20 | Spoofing | Fenced examples | high | mitigate | Nested openers fail at the inner line across both delimiter types. | closed |
| T-277-SC | Tampering | npm/pip/cargo installs | low | accept | No plan installs a package or adds a dependency. | closed |

*Status: open · closed · open — below high threshold (non-blocking)*
*Severity: critical > high > medium > low — only open threats at or above workflow.security_block_on count toward threats_open*
*Disposition: mitigate (implementation required) · accept (documented risk) · transfer (third-party)*

---

## Accepted Risks Log

| Risk ID | Threat Ref | Rationale | Accepted By | Date |
|---------|------------|-----------|-------------|------|
| R-277-01 | T-277-09 | The glossary is a published guide by design. It carries repo-relative `path:line` anchors, which are intentional and machine-checked; `forbidden_citations/1` keeps `.planning` paths and plan numbers out. | phase plan (accepted at plan time) | 2026-12-22 |
| R-277-02 | T-277-SC | This phase ships no dependency and runs no package manager, so the package-legitimacy gate has nothing to evaluate. | phase plan (accepted at plan time) | 2026-12-22 |

*Accepted risks do not resurface in future audit runs.*

---

## Security Audit Trail

| Audit Date | Threats Total | Closed | Open | Run By |
|------------|---------------|--------|------|--------|
| 2026-12-22 | 17 | 17 | 0 | orchestrator (ASVS L1 short-circuit; register authored at plan time) |

---

## Sign-Off

- [x] All threats have a disposition (mitigate / accept / transfer)
- [x] Accepted risks documented in Accepted Risks Log
- [x] `threats_open: 0` confirmed
- [x] `status: verified` set in frontmatter

**Approval:** verified 2026-12-22
