#!/usr/bin/env bash
# Lint markdown files in docs and workflows. Exit 0 on success, 1 on failure.
# Run from repo root. Uses .markdownlint.jsonc.

set -e
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

echo "==> Linting markdown (docs, workflows, ADRs)..."
npx --yes markdownlint-cli2 "docs/**/*.md" "workflows/spec-driven/**/*.md" "*.md" --config .markdownlint.jsonc
echo "==> Markdown lint passed"
