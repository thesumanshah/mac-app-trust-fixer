#!/bin/bash

# ──────────────────────────────────────────────
#  fix_app_trust.sh
#  Removes macOS quarantine/malware flags and
#  re-signs any .app so it launches without warnings.
#
#  USAGE:
#    ./fix_app_trust.sh                          ← picks from /Applications
#    ./fix_app_trust.sh /Applications/Stremio.app
# ──────────────────────────────────────────────

set -e

# ── Colour helpers ──────────────────────────────
RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'; NC='\033[0m'
info()    { echo -e "${GREEN}[✔]${NC} $1"; }
warn()    { echo -e "${YELLOW}[!]${NC} $1"; }
err_exit(){ echo -e "${RED}[✘]${NC} $1"; exit 1; }

# ── Resolve the target app ──────────────────────
if [[ -n "$1" ]]; then
    APP_PATH="$1"
else
    # Let the user pick from installed apps
    echo ""
    echo "Apps found in /Applications:"
    echo "──────────────────────────────"
    APPS=($(ls /Applications | grep "\.app$" | sed 's/\.app$//'))
    for i in "${!APPS[@]}"; do
        printf "  [%2d] %s\n" "$((i+1))" "${APPS[$i]}"
    done
    echo ""
    read -rp "Enter number of the app to fix: " CHOICE
    INDEX=$((CHOICE - 1))
    [[ $INDEX -lt 0 || $INDEX -ge ${#APPS[@]} ]] && err_exit "Invalid selection."
    APP_PATH="/Applications/${APPS[$INDEX]}.app"
fi

# ── Validate path ───────────────────────────────
[[ -d "$APP_PATH" ]] || err_exit "Not found: $APP_PATH"
APP_NAME=$(basename "$APP_PATH")
echo ""
warn "Fixing: $APP_PATH"
echo ""

# ── Step 1 – Remove extended attributes (quarantine flag) ──
info "Removing extended attributes..."
sudo xattr -cr "$APP_PATH"

# ── Step 2 – Clean up junk metadata files ──────
info "Removing ._ metadata files..."
find "$APP_PATH" -name "._*" -delete

info "Removing .DS_Store files..."
find "$APP_PATH" -name ".DS_Store" -delete

# ── Step 3 – Re-sign the app ad-hoc ────────────
info "Re-signing app with ad-hoc signature..."
sudo codesign --force --deep --sign - "$APP_PATH"

# ── Done ────────────────────────────────────────
echo ""
echo -e "${GREEN}────────────────────────────────────────${NC}"
echo -e "${GREEN}  Done! Try launching $APP_NAME now.${NC}"
echo -e "${GREEN}────────────────────────────────────────${NC}"
echo ""
