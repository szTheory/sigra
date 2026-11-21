# Isolated UAT attempt 1

The first runner stopped before creating a disposable checkout or starting Docker, Phoenix, or Playwright. Its CSS-diff parser mistakenly treated Git `---` and `+++` file headers as content lines, so its exact-hunk preflight rejected the authorized four-line deletion. The trap's `source CSS hunk changed during UAT` message was therefore a false diagnosis; the product checkout still has exactly four deletions in the approved app.css file, with no additions.

The unique Compose project `sigra-phase264-90744` had no containers, networks, or volumes. No UAT worktree registration was created. The empty temporary runner directory was retained because of that false cleanup blocker and is removed before retry.

The runner is corrected to skip diff headers, and process cleanup now uses a PID-targeted macOS `libproc` query because this sandbox denies broad `ps`/`pgrep` process-table access. It compares the captured kernel start timestamp and executable identity before signaling.
