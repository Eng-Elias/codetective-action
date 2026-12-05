#!/usr/bin/env bash
set -euo pipefail

ENGINE_VERSION="${1:?usage: prepare-action-release.sh <codetective-version> <action-version>}"
ACTION_VERSION="${2:?usage: prepare-action-release.sh <codetective-version> <action-version>}"

printf '%s' "$ENGINE_VERSION" | grep -Eq '^v[0-9]+\.[0-9]+\.[0-9]+$' || {
  echo "invalid codetective version: $ENGINE_VERSION" >&2
  exit 2
}
printf '%s' "$ACTION_VERSION" | grep -Eq '^v1\.[0-9]+\.[0-9]+$' || {
  echo "invalid action version: $ACTION_VERSION" >&2
  exit 2
}

ASSET="codetective_${ENGINE_VERSION#v}_linux_amd64.tar.gz"
CHECKSUMS_URL="https://github.com/Eng-Elias/codetective/releases/download/${ENGINE_VERSION}/checksums.txt"
CHECKSUMS="$(mktemp)"
trap 'rm -f "$CHECKSUMS"' EXIT

echo "▸ verifying engine release asset ${ASSET}"
curl -fLsS "$CHECKSUMS_URL" -o "$CHECKSUMS"
grep -F "  ${ASSET}" "$CHECKSUMS" >/dev/null || {
  echo "engine release asset ${ASSET} is not present in checksums.txt" >&2
  exit 2
}

python3 - "$ENGINE_VERSION" <<'PY'
from pathlib import Path
import sys

version = sys.argv[1]
replacements = {
    Path('action.yml'): None,
    Path('action/install-codetective.sh'): None,
    Path('README.md'): None,
}
for path in replacements:
    text = path.read_text()
    import re
    text = re.sub(r'v\d+\.\d+\.\d+', version, text)
    path.write_text(text)
PY

bash -n action/install-codetective.sh action/run-scan.sh scripts/prepare-action-release.sh
grep -F "default: ${ENGINE_VERSION}" action.yml >/dev/null
grep -F "VERSION=\"\${CODETECTIVE_VERSION:-${ENGINE_VERSION}}\"" action/install-codetective.sh >/dev/null
grep -F "\`version\` | \`${ENGINE_VERSION}\`" README.md >/dev/null

echo "▸ action prepared for codetective ${ENGINE_VERSION}"
