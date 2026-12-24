# Phase 278 privacy repair for owner review

## Decision requested

Approve preparation of a private, reviewable patch to sanitize confirmed exposures in the current tree. Keep original revisions as historical evidence. Review the proposed file list, proof mapping and guard changes before applying the patch. This plan does not authorize changing published history, publishing original bytes, adding exceptions or regenerating screenshots.

## Read-only preflight

The scan used the pull request base `8ab038970c64a11a0eec3cd688b791ac31695209` and local revision `1b67beda02023688df969c789da1b3e90cf19f85`. Both resolved locally. All 135 flagged files matched their committed blobs. The existing configuration edit was outside the flagged set.

| Scope | Files | Unreviewed matches |
| --- | ---: | ---: |
| Archived milestones | 121 | 168 |
| Current phase documents and a todo | 13 | 13 |
| Approved checkpoint PNG | 1 | 1 |

The 182 findings include genuine paths, synthetic scanner inputs and a binary match. The final redaction count depends on classification. Seventeen verification documents mention one or more flagged filenames. A search for the exact current SHA-256 digests of the flagged files found no literal matches in the scanned tracked text. This leaves computed fingerprints, indirect references and historical pins to check.

The PNG match is in compressed IDAT bytes. The file contains only IHDR, IDAT and IEND chunks. The approved image tree at `7b82230d3faae4650cc854837a226864ae9485de` matches the current PNGs. Preserve the approved image and investigate the scanner separately.

## Proposed work after approval

1. **Classify the complete inventory.** Resolve the current base, target revision and guard policy again. Compare the guard's current findings with its existing exceptions in memory. Record the rule, repository-relative file, location, classification and proposed action for each finding. Keep raw values and original excerpts out of logs, reports and commits. Review actual home paths, test literals, regular expressions and binary data separately. Hold any uncertain case for review.
2. **Map the historical proof before editing.** For each proposed change, resolve the original revision, blob, file digest, dependent verification reports, manifests, archive indexes, ledger checks and test pins. Verify the original against its recorded source. Record missing sources or mismatched evidence as blockers. Identify any published copies outside the current tree for a separate owner decision.
3. **Prepare a disposable candidate.** Use a private task directory and an isolated checkout. Replace only confirmed sensitive spans with neutral placeholders appropriate to the file format. Preserve relative paths, commands, test intent, timestamps and unrelated bytes. For active plans, use portable skill references and verify that their targets still resolve. For archived files, preserve the original revision and label the new copy as sanitized in a separate provenance record. Keep historical verdicts and original digests tied to the original source.
4. **Prove the scanner distinction.** For synthetic inputs, use narrowly tested recognition of the actual test construct. For the PNG, validate framing, CRCs, decoding and the rendered content. Demonstrate that any proposed scanner change still detects real paths and names in text, binary fixtures, metadata and trailing bytes. Reject malformed or ambiguous images. Preserve the existing exception list and approved PNG bytes. If the distinction cannot be made safely, stop for review.
5. **Present the candidate for review.** Provide counts by action, affected files, original and proposed digests, proof dependencies, sanitized excerpts and verification results. Show the exact guard and test changes separately. Keep the raw patch private because deleted lines may contain the very values being removed. Obtain approval before applying the candidate to the working branch.

## Acceptance checks

- Each finding has an explicit disposition. No unresolved match is counted as cleared. Every altered byte is accounted for by a reviewed replacement or a separately approved proof update.
- Run the guard syntax check, planted controls and full tracked-tree scan against the actual pull request base. Require zero unreviewed findings, unchanged exception policy and passing negative controls. Include a real path adjacent to a synthetic example and a binary containing both image data and a planted disclosure.
- Validate structured files, references and historical checks against their original revisions. Re-run affected current checks and refresh stale Phase 277 and 278 verification with current evidence. Preserve any failed or missing proof as an open blocker.
- Compare the approved 39-image change, six canaries and both empty allowlists. Check for unintended changes, including the existing local configuration edit. Record verification outcomes, remove private scratch data and verify cleanup.

## Resume boundary

After the candidate is approved, applied and verified, resume Phase 278 plan 07 at the catalog repair. The 15 catalog failures remain open. Phase 279 depends on the remaining delivery gates. A current-tree cleanup cannot remove values from past commits, published artifacts or existing clones. Any historical removal requires separate authorization and a distribution plan.
