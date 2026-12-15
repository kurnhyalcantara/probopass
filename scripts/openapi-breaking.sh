#!/usr/bin/env bash
# Fail on breaking changes in any openapi.yaml compared with a base git ref
# (default: origin/main). A spec that does not exist at the base is new and
# skipped.
set -euo pipefail

BASE="${1:-origin/main}"
OASDIFF="go run github.com/oasdiff/oasdiff@v1.41.0"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

status=0
for spec in openapi/*/v*/openapi.yaml; do
  base="$tmp/${spec//\//_}"
  if ! git show "$BASE:$spec" >"$base" 2>/dev/null; then
    echo "new spec, skipped: $spec"
    continue
  fi
  echo "oasdiff breaking: $spec"
  $OASDIFF breaking --fail-on ERR "$base" "$spec" || status=1
done
exit "$status"
