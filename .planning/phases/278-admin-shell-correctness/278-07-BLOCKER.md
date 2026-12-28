# Phase 278 privacy preflight

The tracked-tree scan against the pull request base 8ab038970c64a11a0eec3cd688b791ac31695209 failed. The first finding is a synthetic path in a historical grep test. A separate read-only comparison of current findings with the tracked exceptions identified 182 unreviewed entries across 135 files. These are scanner findings, including test controls. They do not represent 182 confirmed disclosures.

| Location | Home-path matches | Maintainer-token matches |
| --- | ---: | ---: |
| Archived milestones | 168 | 0 |
| Other tracked files | 13 | 1 |

There are genuine home-directory strings in historical material, including an archived Phase 263 plan. The binary match requires independent classification. The guard and its exception baseline are unchanged. The historical files must remain byte-identical under the current plan. The privacy tracer stops here.

The catalog preflight reproduced 15 failures in 69 tests, with a shared missing list_error assign. The catalog repair follows the privacy tracer.

## Decision needed

Recommend authorizing a separately reviewed redaction plan for confirmed exposures, with the original revisions retained as provenance and an explicit mapping from original to sanitized evidence. Recheck historical proof and affected pins before approval. Preserve the guard and its baseline. Any change to published history requires a separate decision.
