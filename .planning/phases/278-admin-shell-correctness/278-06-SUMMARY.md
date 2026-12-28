---
phase: 278-admin-shell-correctness
plan: "06"
subsystem: admin-shell
completed: 2026-12-24
requirements-completed: [SHELL-03, SHELL-04, SHELL-05, SHELL-06, SHELL-07]
---

# Phase 278 shell repairs

UTC attributes and the clipboard preserve the input's fractional precision. The visible timestamp remains 19 characters. The catalog scrub handles fractional capture stamps and preserves seeded timestamps. The formatter restores missing titles and markers after attribute-only patches and makes zero writes when replayed on a settled element.

The five ID and IP locations share a native copy button with an accessible name. Missing IPs render as plain text. The example, installer and golden CSS copies match byte for byte. The design contract now specifies full ISO precision. The user ID parity check covers both static gallery specimens and mounted buttons.

## TDD Gate Compliance

Four ExUnit failures were verified by OpenGSD using TAP reports before the repairs. The keyboard review found that the initial code chips lacked keyboard activation. The corresponding LiveView check failed on the expected missing button before the native control was added. The final Chromium checks exercised Enter, Space and mouse clicks, a single toast, clipboard contents, and the inert missing-IP case. See [machine-readable evidence](278-06-EVIDENCE.json).

## Verification

The full example suite passed 497 tests. All six clipboard cases, three selected Storybook checks and the desktop/mobile gallery equivalence test passed after the keyboard changes. The earlier complete Chromium theme run passed 37 cases with three recorded failures involving the locked-user metric, breadcrumb and topbar height. The generated host passed the theme and reload check. Its header selector and collapsed Actor filter still fail. A separate login navigation race passed on one isolated rerun.

The generated-host smoke used a temporary script copy with the test database port and output directory redirected to disposable resources. The complete local root gate had 30 baseline failures and two sandbox failures that passed separately. Three glossary anchors shifted with the session markup and were repaired. The isolated installer run had the four known fixture and passkey failures plus three upgrade failures at database setup. The generated upgrade apps could not find their development databases. The upgrade gate remains open.

The approved 39-image change remains intact. All six canaries match and both allowlists have zero active entries. No snapshots were regenerated locally. The wider CI failures remain open.
