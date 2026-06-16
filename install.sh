#!/usr/bin/env bash
set -euo pipefail

SKILLS_SRC="$(cd "$(dirname "$0")/skills" && pwd)"
SKILLS_DEST="${HOME}/.claude/skills"

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m'

echo ""
echo -e "${CYAN}hh-estimator — UCP Skill Installer${NC}"
echo "────────────────────────────────────"
echo ""

# Check Claude Code installation
if [ ! -d "${HOME}/.claude" ]; then
  echo "Error: ~/.claude not found. Install Claude Code first: https://claude.ai/code"
  exit 1
fi

# Create skills dir if missing
mkdir -p "$SKILLS_DEST"

# Skills to install
SKILLS=(
  "hh-estimator"
  "ucp-discovery"
  "ucp-context"
  "ucp-calculator"
  "_shared"
)

INSTALLED=0
SKIPPED=0

for skill in "${SKILLS[@]}"; do
  src="${SKILLS_SRC}/${skill}"
  dest="${SKILLS_DEST}/${skill}"

  if [ -d "$dest" ]; then
    echo -e "${YELLOW}↺ Updating${NC}  ${skill}"
    rm -rf "$dest"
  else
    echo -e "${GREEN}✓ Installing${NC} ${skill}"
  fi

  cp -r "$src" "$dest"
  ((INSTALLED++))
done

echo ""
echo "────────────────────────────────────"
echo -e "${GREEN}Done.${NC} ${INSTALLED} skills installed to ${SKILLS_DEST}"
echo ""
echo "Usage:"
echo "  /hh-estimator             — full flow (asks mode)"
echo "  /hh-estimator greenfield  — new system estimation"
echo "  /hh-estimator existing    — value an existing system"
echo ""
echo "Requires: Claude Code + Engram plugin (https://github.com/your-org/engram)"
echo ""
