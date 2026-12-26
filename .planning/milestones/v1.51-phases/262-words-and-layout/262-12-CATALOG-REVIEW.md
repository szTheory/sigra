# Phase 262 Plan 12 Catalog Review

The generated `after` catalog was captured from the fresh host under `tmp/catalog-after/` and compared with `test/fixtures/brand/before/` using `scripts/brand/catalog-diff.sh`.

## Result

- The before catalog remained unchanged. Its manifest SHA-256 is `07d65fd53ab8cc17002bbcdb34c5c99f17afd190467cede01739ac93de5243c9`.
- The diff reports 55 changed files, with no added or removed paths: 17 generated-host email builders, 2 generated-host anonymous auth pages, 16 library admin pages, and 20 example admin pages.
- The 17 generated-host email diffs put the action/link before the outcome text in both HTML and text bodies. Three text branches had a second copy of a URL after the leading action link; those redundant copies were removed while retaining the actionable URL. Subjects, expiry details, sender behavior, and remaining msgids are unchanged. The two generated auth page differences are limited to the approved sign-in link and stable input IDs from earlier Phase 262 work.
- Every generated-host email contains both HTML and text output. Visible text and accessible labels in the generated host pages and emails contain no standalone Sigra or Kiln identity.
- The full changed-file diff was reviewed at capture time; the report can be regenerated with `bash scripts/brand/catalog-diff.sh`.

## Generated-Host Catalog Coverage

The committed before catalog contains five anonymous generated auth pages and 18 generated email builders. The after capture covers that complete file set. Authenticated organization screens and passkey-enabled page states do not exist in the committed before catalog; their rendered browser coverage remains with the phase's Plan 13 verification, and they are not represented as before/after catalog comparisons here.

The diff also includes the 16 tier-1 library admin and 20 tier-2 example admin files captured after the preceding 4a/4b work. Those are catalog outputs from the broader phase, not edits made by Plan 12. A request to `/users/reset-password` without a token is intentionally not rendered as a normal page; the catalog includes the invalid-token state. The producer logs that empty-token request as a 500, while its invalid-token capture and required generated-host outputs complete successfully.
