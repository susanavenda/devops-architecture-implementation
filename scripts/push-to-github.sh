#!/usr/bin/env bash
# Create devops-architecture-implementation on GitHub and push.
# Run from repo root. Requires: gh auth login (or GH_TOKEN set)

set -e
cd "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

if ! gh auth status &>/dev/null; then
  echo "Run: gh auth login"
  exit 1
fi

gh repo create susanavenda/devops-architecture-implementation --public --source=. --remote=origin --push
echo "Done: https://github.com/susanavenda/devops-architecture-implementation"
