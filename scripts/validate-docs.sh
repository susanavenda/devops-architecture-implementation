#!/usr/bin/env bash
# Validate documentation structure and links
# Run from repo root. Exit 0 on success, 1 on failure.

set -e
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"
FAIL=0

echo "==> Validating docs structure..."

# Diátaxis: tutorials, how-to, reference, explanation
for dir in tutorials how-to reference explanation; do
  if [ ! -d "docs/$dir" ]; then
    echo "FAIL: docs/$dir missing"
    FAIL=1
  fi
done

# Required reference files
for f in docs/reference/GOVERNANCE-FLOW.md docs/reference/constitution.md docs/reference/adr-index.md; do
  if [ ! -f "$f" ]; then
    echo "FAIL: $f missing"
    FAIL=1
  fi
done

# Workflow stages exist
for d in 01-ingest 02-design 03-lld 04-license 05-build; do
  if [ ! -d "workflows/spec-driven/$d" ]; then
    echo "FAIL: workflows/spec-driven/$d missing"
    FAIL=1
  fi
done

echo "==> Checking ADR index references..."
if ! grep -q "adr-001" docs/reference/adr-index.md; then
  echo "WARN: adr-index may not reference ADR-001"
fi

if [ $FAIL -eq 1 ]; then
  echo "==> Validation failed"
  exit 1
fi

echo "==> Docs validation passed"
exit 0
