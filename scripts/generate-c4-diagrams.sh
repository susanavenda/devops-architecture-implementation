#!/usr/bin/env bash
# Generate C4 diagrams from Structurizr DSL. Requires Docker.
# Output: workflows/spec-driven/02-design/c4/diagrams/
# Run from repo root.
#
# Usage: bash scripts/generate-c4-diagrams.sh
# CI: validates DSL parses; local: generates PlantUML files when structurizr/cli available.

set -e
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"
DSL="workflows/spec-driven/02-design/c4/structurizr.dsl"
OUT="workflows/spec-driven/02-design/c4/diagrams"

if [ ! -f "$DSL" ]; then
  echo "ERROR: $DSL not found"
  exit 1
fi

echo "==> Validating Structurizr DSL..."
if docker run --rm -v "$ROOT:/workspace" -w /workspace structurizr/cli validate -workspace "$DSL"; then
  echo "  DSL valid"
else
  echo "  FAIL: Structurizr DSL validation failed"
  exit 1
fi

echo "==> Exporting to PlantUML..."
mkdir -p "$OUT"
if docker run --rm -v "$ROOT:/workspace" -w /workspace structurizr/cli export \
  -workspace "$DSL" \
  -format plantuml \
  -output "$OUT"; then
  echo "==> Diagrams written to $OUT"
  ls -la "$OUT" 2>/dev/null || true
fi
