#!/bin/bash
# Update GitHub repository descriptions and topics to match REPOS.md structure.
# Uses GITHUB_TOKEN from .env or .env.local (or gh auth login).
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
for f in .env .env.local; do
  [ -f "$ROOT/$f" ] && set -a && . "$ROOT/$f" && set +a && break
done

OWNER="susanavenda"

get_desc() {
  case "$1" in
    devops-architecture-implementation) echo "Main hub: RFP→Architecture→Implementation flow, docs-as-code, services" ;;
    devops-libs) echo "Reusable Terraform, GitHub workflows, Ansible, Docker/K8s templates" ;;
    professional-portfolio) echo "Personal portfolio (React, Vite)" ;;
    *) echo "" ;;
  esac
}

get_topics() {
  case "$1" in
    devops-architecture-implementation) echo "architecture devops spec-driven documentation terraform" ;;
    devops-libs) echo "devops terraform ansible docker kubernetes github-actions" ;;
    professional-portfolio) echo "portfolio react vite" ;;
    *) echo "" ;;
  esac
}

if [ -z "$GITHUB_TOKEN" ] && [ -z "$GH_TOKEN" ]; then
  gh auth status 2>/dev/null || { echo "Set GITHUB_TOKEN in .env or run 'gh auth login'."; exit 1; }
else
  export GITHUB_TOKEN="${GITHUB_TOKEN:-$GH_TOKEN}"
fi

for repo in devops-architecture-implementation devops-libs professional-portfolio; do
  desc=$(get_desc "$repo")
  echo ""
  echo "Updating $OWNER/$repo..."
  args=(--description "$desc")
  for t in $(get_topics "$repo"); do
    args+=(--add-topic "$t")
  done
  gh repo edit "$OWNER/$repo" "${args[@]}"
  echo "  ✓ description + topics set"
done

echo ""
echo "Done. View at: https://github.com/$OWNER?tab=repositories"
