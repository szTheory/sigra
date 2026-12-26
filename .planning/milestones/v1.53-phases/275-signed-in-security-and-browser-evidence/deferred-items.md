# Deferred Items

- **Pre-existing GSD config warning:** GSD reports that `.planning/config.json` contains the unrecognized `sigra_defaults` key and ignores it. The key predates Plan 275-01 and was preserved; defer any config migration or removal for owner review.
- **Windows ledger inconsistency:** Optional deviation appends were rejected because the rendered table disagrees with the fenced JSON for row 12. `.planning/WINDOWS.md` was left unchanged; defer repair and append for owner review.
  status: acknowledged
