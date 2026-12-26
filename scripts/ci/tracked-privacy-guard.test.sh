#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
GUARD="$SCRIPT_DIR/tracked-privacy-guard.pl"
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
REPO="$TMP/repo"
MAINTAINER_TOKEN=jo
MAINTAINER_TOKEN+=n
USER_PATH_PREFIX=/Users
HOME_PATH_PREFIX=/home
mkdir -p "$REPO"
git -C "$REPO" init -q
git -C "$REPO" config user.name Tester
git -C "$REPO" config user.email tester@example.test
mkdir -p "$REPO/.planning/milestones/archive" "$REPO/.planning/execution"
printf 'Legacy public path: %s/%s/private/project/\n' "$USER_PATH_PREFIX" "$MAINTAINER_TOKEN" > "$REPO/legacy.txt"
perl -e 'print "x" x 65537' > "$REPO/.planning/milestones/archive/OLD-RECEIPTS.json"
git -C "$REPO" add legacy.txt .planning
git -C "$REPO" commit -qm base
BASE=$(git -C "$REPO" rev-parse HEAD)
BASELINE="$REPO/test/fixtures/ci/tracked-privacy-exceptions.tsv"
mkdir -p "$(dirname "$BASELINE")"
printf '# tracked-privacy-exceptions-v1 maintainer-token=%s\n' "$MAINTAINER_TOKEN" > "$BASELINE"

pass() {
  if ! perl "$GUARD" --root "$REPO" --base "$BASE" --baseline "$BASELINE" >/dev/null 2>&1; then
    perl "$GUARD" --root "$REPO" --base "$BASE" --baseline "$BASELINE" >"$TMP/out" 2>&1 || true
    echo "expected guard pass: $*" >&2; cat "$TMP/out" >&2; exit 1
  fi
}
fail() {
  if perl "$GUARD" --root "$REPO" --base "$BASE" --baseline "$BASELINE" >"$TMP/out" 2>&1; then
    echo "expected guard failure: $*" >&2; exit 1
  fi
}

# Bootstrap from findings and ledger sizes computed from the actual base tree.
perl "$GUARD" --root "$REPO" --base "$BASE" --baseline "$BASELINE" --print-base-baseline > "$TMP/generated-baseline.tsv"
cp "$TMP/generated-baseline.tsv" "$BASELINE"
pass 'merge-base-derived privacy and ledger baseline'
git -C "$REPO" add test
git -C "$REPO" commit -qm 'review base findings'
BASELINE_BASE=$(git -C "$REPO" rev-parse HEAD)

# Plain-name matching is boundary based; substring matches stay clean.
printf 'Jonathan conjunx\n' > "$REPO/clean.txt"
git -C "$REPO" add clean.txt
pass 'clean and unrelated substrings'

# New home paths are found in both ordinary text and arbitrary binary bytes.
printf 'new path %s/alice/private/\n' "$HOME_PATH_PREFIX" > "$REPO/new-home.txt"
git -C "$REPO" add new-home.txt
fail 'Linux home path in text'
printf '\211PNG\r\n\032\nmetadata %s/alice/secrets/\000tail' "$USER_PATH_PREFIX" > "$REPO/image.bin"
git -C "$REPO" add image.bin
fail 'macOS home path in binary'
printf 'Maintainer %s wrote this\n' "$MAINTAINER_TOKEN" > "$REPO/name.txt"
git -C "$REPO" add name.txt
fail 'boundary-delimited maintainer token'
rm "$REPO/new-home.txt" "$REPO/image.bin" "$REPO/name.txt"
git -C "$REPO" reset -q

# The approved PNG contains a coincidental token in compressed image data.
# This real, approved screenshot is a positive control for the decoder.
cp "$SCRIPT_DIR/../../test/example/priv/playwright/tests/admin-checkpoints.spec.ts-snapshots/user-audit-admin-checkpoints-chromium.png" "$REPO/pixels.png"
git -C "$REPO" add pixels.png
pass 'token in the compressed bytes of a valid screenshot'
git -C "$REPO" reset -q -- pixels.png
rm "$REPO/pixels.png"
# This screenshot has three token-shaped RGB prediction residuals. The
# reconstructed pixels at those locations contain different color values.
cp "$SCRIPT_DIR/../../test/example/priv/playwright/tests/admin-design.spec.ts-snapshots/board-mg-1-admin-design-dark.png" "$REPO/filtered.png"
git -C "$REPO" add filtered.png
pass 'prediction residuals in a valid screenshot'
git -C "$REPO" reset -q -- filtered.png
rm "$REPO/filtered.png"
python3 - "$REPO" "$MAINTAINER_TOKEN" <<'PYPNG'
from pathlib import Path
import struct
import sys
import zlib

root = Path(sys.argv[1])
token = sys.argv[2].encode()
def chunk(kind, payload):
    return struct.pack(">I", len(payload)) + kind + payload + struct.pack(">I", zlib.crc32(kind + payload))

def image(raw, meta=b"", suffix=b"", level=0):
    header = struct.pack(">IIBBBBB", (len(raw) - 1) // 3, 1, 8, 2, 0, 0, 0)
    return b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", header) + meta + chunk(b"IDAT", zlib.compress(raw, level) + suffix) + chunk(b"IEND", b"")

raw = b"\0!" + token + b"!"
# A literal token in decoded bytes remains a finding.
data = image(raw)
(root / "decoded.png").write_bytes(data)
(root / "extra-stream.png").write_bytes(image(b"\0abc", suffix=b"!" + token + b"!"))
(root / "bad-filter.png").write_bytes(image(b"\x05!" + token + b"!"))
(root / "metadata.png").write_bytes(image(b"\0abc", chunk(b"tEXt", b"Author\0" + token)))
(root / "trailing.png").write_bytes(image(b"\0abc") + b"!" + token + b"!")
(root / "bad-crc.png").write_bytes(data[:-1] + b"\0")
(root / "home.png").write_bytes(image(b"\0abc", chunk(b"tEXt", b"Path\0" + b"/" + b"home" + b"/example/")))
for name, text in [("compressed-name", b"!" + token + b"!"), ("compressed-home", b"/" + b"home" + b"/example/")]:
    raw = b"\0" + (text * 120)
    raw += b"x" * ((1 - len(raw)) % 3)
    data = image(raw, level=9)
    assert text not in data
    (root / (name + ".png")).write_bytes(data)
    # Sub-filtered RGB hides the literal in both the compressed stream and
    # the inflated differences. Only the reconstructed pixels contain it.
    rgb = raw[1:]
    residuals = bytes((value - (rgb[i - 3] if i >= 3 else 0)) % 256
                      for i, value in enumerate(rgb))
    filtered = image(b"\x01" + residuals, level=9)
    assert text not in filtered and text not in residuals
    (root / ("filtered-" + name + ".png")).write_bytes(filtered)
PYPNG
for name in decoded extra-stream bad-filter metadata trailing bad-crc home compressed-name compressed-home filtered-compressed-name filtered-compressed-home; do
  git -C "$REPO" add "$name.png"
  fail "PNG $name remains scanned"
  git -C "$REPO" reset -q -- "$name.png"
  rm "$REPO/$name.png"
done

# A PR-only finding cannot be blessed into a bootstrap baseline.
printf 'new path %s/alice/pr-only/\n' "$HOME_PATH_PREFIX" > "$REPO/pr-only.txt"
git -C "$REPO" add pr-only.txt
perl "$GUARD" --root "$REPO" --base "$BASELINE_BASE" --baseline "$BASELINE" --print-current-findings > "$TMP/current"
cp "$BASELINE" "$TMP/valid.tsv"
grep $'\tpr-only.txt$' "$TMP/current" | while IFS= read -r row; do printf 'finding\t%s\n' "$row"; done >> "$BASELINE"
if perl "$GUARD" --root "$REPO" --base "$BASELINE_BASE" --baseline "$BASELINE" >"$TMP/out" 2>&1; then
  echo 'PR-only baseline entry unexpectedly passed' >&2; exit 1
fi
grep -q 'baseline finding is not present in merge-base' "$TMP/out"
cp "$TMP/valid.tsv" "$BASELINE"
rm "$REPO/pr-only.txt"
git -C "$REPO" reset -q

# Malformed and duplicate baseline rows fail closed.
cp "$BASELINE" "$TMP/valid.tsv"
printf 'bogus\trow\n' >> "$BASELINE"
fail 'malformed baseline row'
cp "$TMP/valid.tsv" "$BASELINE"
first=$(sed -n '2p' "$BASELINE")
printf '%s\n' "$first" >> "$BASELINE"
fail 'duplicate fingerprint'
cp "$TMP/valid.tsv" "$BASELINE"

# Historical exact ledger exception is shrink-only; new files have a 64 KiB cap.
perl -e 'print "x" x 65536' > "$REPO/.planning/execution/within.json"
git -C "$REPO" add .planning/execution/within.json
pass '64 KiB ledger boundary'
perl -e 'print "x" x 65537' > "$REPO/.planning/execution/over.json"
git -C "$REPO" add .planning/execution/over.json
fail 'one byte over ledger boundary'
rm "$REPO/.planning/execution/over.json"
git -C "$REPO" reset -q
perl -e 'print "x" x 65536' > "$REPO/.planning/milestones/archive/OLD-RECEIPTS.json"
pass 'historical ledger shrank'
perl -e 'print "x" x 65538' > "$REPO/.planning/milestones/archive/OLD-RECEIPTS.json"
fail 'historical ledger growth'
perl -e 'print "x" x 65537' > "$REPO/.planning/milestones/archive/OLD-RECEIPTS.json"

# Baseline regeneration is deterministic and contains no duplicate rows.
perl "$GUARD" --root "$REPO" --base "$BASE" --baseline "$BASELINE" --print-base-baseline > "$TMP/regenerated"
cmp "$BASELINE" "$TMP/regenerated"
test "$(sort "$BASELINE" | uniq -d | wc -l | tr -d ' ')" = 0

echo 'tracked privacy guard controls passed'
