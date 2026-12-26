---
created: 2026-11-19T00:29:13.797Z
status: pending
title: Review the Cloak dependency surface against published advisories
area: security
severity: major
source: Scrypath handoff, 2026-11-18; verified against EEF CVE-2026-95105 and CVE-2026-94206
files:
  - mix.exs
  - mix.lock
  - test/example/mix.lock
  - priv/templates/sigra.install/core/vault.ex
  - priv/templates/sigra.gen.oauth/vault.ex
audit_acknowledged:
  milestone: v1.53
  at: 2026-12-21
---

## Problem

Sigra requires `cloak_ecto ~> 1.3`; the root lock contains `cloak_ecto 1.3.0` and `cloak 1.1.4`. EEF CVE-2026-95105 affects Cloak's AES-CTR cipher because ciphertext has no authentication. EEF CVE-2026-94206 affects the `Cloak.Ecto.PBKDF2` field because it uses `:size` instead of the configured iteration count.

The generated Sigra vault uses AES-GCM, and the inspected Sigra sources do not use the PBKDF2 field, so these findings do not demonstrate an exploit in Sigra's generated defaults. They do leave an affected crypto dependency available to host applications and make the dependency's continued required status worth reviewing. A separately named `cloaked_ecto` fork reports fixes for both issues, but compatibility with Sigra's setup, cipher migration and stored ciphertext has not been proven.

Primary records: [EEF CVE-2026-95105](https://cna.erlef.org/cves/CVE-2026-95105.html), [EEF CVE-2026-94206](https://cna.erlef.org/cves/CVE-2026-94206.html), and [cloaked_ecto 1.3.1 changelog](https://hex.pm/packages/cloaked_ecto/1.3.1/files/CHANGELOG.md).

## Solution

Establish which ciphers and encrypted field types Sigra promises to support, whether the required dependency can be replaced or narrowed, and how existing AES-CTR ciphertext would be migrated without losing decryptability. Keep AES-GCM as the generated default unless a separately verified migration changes that contract. Then record the supported path and clear the dependency audit finding.
