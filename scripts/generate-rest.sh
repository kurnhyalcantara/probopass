#!/usr/bin/env bash
# Regenerate gen/rest from every openapi/<domain>/v<N>/openapi.yaml, using the
# oapi-codegen.yaml next to it. Run from the repository root; commit the result.
set -euo pipefail

OAPI_CODEGEN="go run github.com/oapi-codegen/oapi-codegen/v2/cmd/oapi-codegen@v2.9.0"

for cfg in openapi/*/v*/oapi-codegen.yaml; do
  spec="$(dirname "$cfg")/openapi.yaml"
  echo "oapi-codegen: $spec"
  $OAPI_CODEGEN -config "$cfg" "$spec"
done
