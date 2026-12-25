#!/usr/bin/env bash
# Builds the kit and publishes it as the latest release of this repository, which is what install.sh downloads.
# Run it after changing kit/manifest, bashrc, or init.lua and pushing. Needs the GitHub CLI, signed in.
set -euo pipefail
cd "$(dirname "$0")/.."
[ -z "$(git status --porcelain)" ] || { echo "Commit and push first: the release should match the repository." >&2; exit 1; }
kit/build.sh
n=$(gh release list --limit 200 --json tagName -q '.[].tagName' | grep -c "^kit-$(date -u +%Y%m%d)-" || true)
gh release create "kit-$(date -u +%Y%m%d)-$((n + 1))" dist/* --latest --title "Kit $(date -u +%Y-%m-%d)" \
    --notes "$(grep -v '^ *#' kit/manifest | grep -v '^ *$' | cut -c1-20 | sort -u)"
