#!/usr/bin/env bash
# Validate OpenAPI spec syntax and best practices.
# Run from repo root. Exit 0 on success, 1 on failure.

set -e
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"
FAIL=0

echo "==> Validating OpenAPI spec..."

for spec in workflows/spec-driven/05-build/api/openapi.yaml; do
  if [ ! -f "$spec" ]; then
    echo "SKIP: $spec not found"
    continue
  fi
  if npx --yes @redocly/cli lint "$spec" --config .redocly.yaml; then
    echo "  OK: $spec"
  else
    echo "  FAIL: $spec"
    FAIL=1
  fi
done

if [ $FAIL -eq 1 ]; then
  echo "==> OpenAPI validation failed"
  exit 1
fi

echo "==> OpenAPI validation passed"
exit 0
