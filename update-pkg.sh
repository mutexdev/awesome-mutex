#!/bin/bash

# ============================================
#  update-packages.sh
#  Updates all Homebrew and global npm packages
# ============================================

set -euo pipefail

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
RED='\033[0;31m'
NC='\033[0m' # No Color

divider() {
  echo -e "${BLUE}────────────────────────────────────────${NC}"
}

echo ""
divider
echo -e "  ${GREEN}🍺  Homebrew Update${NC}"
divider

if command -v brew &>/dev/null; then
  echo -e "${YELLOW}→ Updating Homebrew itself...${NC}"
  brew update

  echo -e "${YELLOW}→ Upgrading all formulae and casks...${NC}"
  brew upgrade

  echo -e "${YELLOW}→ Cleaning up old versions...${NC}"
  brew cleanup

  echo -e "${GREEN}✔ Homebrew done.${NC}"
else
  echo -e "${RED}✘ Homebrew not found. Skipping.${NC}"
fi

echo ""
divider
echo -e "  ${GREEN}📦  npm Global Packages Update${NC}"
divider

if command -v npm &>/dev/null; then
  echo -e "${YELLOW}→ Checking for outdated global npm packages...${NC}"

  # List outdated globals (suppress error if none are outdated)
  OUTDATED=$(npm outdated -g --parseable 2>/dev/null || true)

  if [ -z "$OUTDATED" ]; then
    echo -e "${GREEN}✔ All global npm packages are already up to date.${NC}"
  else
    echo -e "${YELLOW}→ Updating all global npm packages...${NC}"
    npm update -g

    echo -e "${GREEN}✔ npm global packages done.${NC}"
  fi
else
  echo -e "${RED}✘ npm not found. Skipping.${NC}"
fi

echo ""
divider
echo -e "  ${GREEN}✅  All done! Your packages are up to date.${NC}"
divider
echo ""
