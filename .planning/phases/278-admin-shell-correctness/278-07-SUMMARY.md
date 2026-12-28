---
phase: 278-admin-shell-correctness
plan: "07"
completed: 2026-12-25
---

# Privacy and catalog repairs

The approved local patch changed 134 text files and two scanner files. The [provenance map](278-07-PROVENANCE.json) links original blobs and sanitized copies. Historical verdicts refer to the original evidence. The privacy scan against origin/main passed with the original exception policy. The regression suite passed the image, malformed stream, metadata, binary and text controls. The approved image tree is byte-identical. The milestone inventory gate passed.

The catalog suite reproduced 15 failures in 69 tests. Supplying the missing list_error assign restored rendering and exposed three stale markers. The checks now require the filtered empty state and recovery text, MFA and passkey details, and a populated audit event. The complete catalog suite passed all 69 tests, including the export and privacy controls. Format checks passed. The glossary still specifies different filtered-state wording. That copy issue needs separate reconciliation.

The focused library and example checks passed 116 and 65 tests respectively. The hosted gate remains open. Continue with Plan 08.
