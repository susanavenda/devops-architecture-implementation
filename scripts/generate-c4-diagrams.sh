#!/usr/bin/env bash
# Generate C4 diagrams from Structurizr DSL per project. No Docker needed when .structurizr-cli is present.
# Output: workflows/spec-driven/<project>/02-design/c4/diagrams/
# Run from repo root.
#
# Prerequisites: .structurizr-cli (auto-downloaded), structurizr-cli (brew), or Docker. Java 17+ for local.
# Usage: bash scripts/generate-c4-diagrams.sh

set -e
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"
SPEC_DIR="workflows/spec-driven"

# Projects (each has 02-design/c4/structurizr.dsl)
PROJECTS=( "secure-document-api" "automation-platform" )

# Choose runner: bundled CLI (no Docker) > Homebrew > Docker
structurizr_cmd() {
  local args=("$@")
  if [ -x "$ROOT/.structurizr-cli/structurizr.sh" ]; then
    "$ROOT/.structurizr-cli/structurizr.sh" "${args[@]}"
  elif command -v structurizr &>/dev/null; then
    structurizr "${args[@]}"
  elif command -v structurizr.sh &>/dev/null; then
    structurizr.sh "${args[@]}"
  elif command -v docker &>/dev/null; then
    docker run --rm -v "$ROOT:/workspace" -w /workspace structurizr/cli "${args[@]}"
  else
    echo "ERROR: Need .structurizr-cli (run scripts/bootstrap-structurizr.sh), structurizr-cli (brew), or Docker. Aborting."
    exit 1
  fi
}

echo "==> Validating Structurizr DSLs..."
for project in "${PROJECTS[@]}"; do
  path="$SPEC_DIR/$project/02-design/c4/structurizr.dsl"
  if [ ! -f "$path" ]; then
    echo "  SKIP: $path not found"
    continue
  fi
  if structurizr_cmd validate -workspace "$path"; then
    echo "  $project: valid"
  else
    echo "  FAIL: $path validation failed"
    exit 1
  fi
done

echo "==> Exporting to PlantUML..."
for project in "${PROJECTS[@]}"; do
  path="$SPEC_DIR/$project/02-design/c4/structurizr.dsl"
  subout="$SPEC_DIR/$project/02-design/c4/diagrams"
  if [ ! -f "$path" ]; then
    continue
  fi
  mkdir -p "$subout"
  if structurizr_cmd export -workspace "$path" -format plantuml -output "$subout"; then
    echo "  $project -> $subout"
  fi
done
echo "==> Diagrams written to project 02-design/c4/diagrams/"
for project in "${PROJECTS[@]}"; do
  dir="$SPEC_DIR/$project/02-design/c4/diagrams"
  [ -d "$dir" ] && ls -la "$dir" 2>/dev/null | head -8
done
