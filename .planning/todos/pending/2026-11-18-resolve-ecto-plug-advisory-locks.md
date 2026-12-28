---
created: 2026-11-19T00:29:13.797Z
status: pending
title: Resolve advisory-affected Ecto and Plug lock versions
area: dependencies
severity: moderate
source: Scrypath handoff, 2026-11-18; verified against EEF CVE-2026-118391 and CVE-2026-120287
files:
  - mix.lock
  - test/example/mix.lock
  - test/example/lib/example_web/endpoint.ex
audit_acknowledged:
  milestone: v1.53
  at: 2026-12-21
---

## Problem

The root lock pins Ecto 3.14.2 and Plug 1.20.3; the nested example lock pins Ecto 3.13.5 and Plug 1.19.1. EEF CVE-2026-118391 affects Ecto before 3.14.3 when a request-controlled JSON path or `splice/1` list reaches a cached query. No such `json_extract_path` or `splice/1` call was found in the inspected Sigra and example sources, so the package-version match alone does not prove a reachable Ecto exploit.

EEF CVE-2026-120287 affects Plug before 1.20.4 when multipart parsing is enabled. `test/example/lib/example_web/endpoint.ex` registers the `:multipart` parser. The affected locks are repository/example state; Hex does not publish these lockfiles, so they do not fix or pin downstream adopters' dependency selections.

Primary records: [EEF CVE-2026-118391](https://cna.erlef.org/cves/CVE-2026-118391.html) and [EEF CVE-2026-120287](https://cna.erlef.org/cves/CVE-2026-120287.html).

## Solution

Update the root and example resolution to patched Ecto and Plug releases within the existing compatibility ranges where possible. Check the multipart endpoint's exposure assumptions, run the dependency audit, and verify the affected CI/example suites. Preserve the distinction between the local lock fix and downstream adopter guidance.
