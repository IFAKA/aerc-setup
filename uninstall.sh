#!/usr/bin/env bash
set -euo pipefail

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${GREEN}    aerc Uninstaller${NC}"
echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}\n"

# Detect OS
if [[ "$OSTYPE" == "darwin"* ]]; then
    OS="macos"
    CONFIG_DIR="$HOME/Library/Preferences/aerc"
elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
    OS="linux"
    CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/aerc"
else
    echo -e "${RED}Error: Unsupported OS${NC}"
    exit 1
fi

# Detect if running in a pipe (non-interactive)
if [ -t 0 ]; then
    INTERACTIVE=true
else
    INTERACTIVE=false
fi

# Backup config if it exists
if [[ -d "$CONFIG_DIR" ]]; then
    BACKUP_FILE="$HOME/aerc-backup-$(date +%Y%m%d-%H%M%S).tar.gz"
    
    if $INTERACTIVE; then
        read -p "Backup config to $BACKUP_FILE? (Y/n) " -n 1 -r
        echo
        if [[ ! $REPLY =~ ^[Nn]$ ]]; then
            tar -czf "$BACKUP_FILE" -C "$(dirname "$CONFIG_DIR")" "$(basename "$CONFIG_DIR")"
            echo -e "${GREEN}✓ Config backed up to $BACKUP_FILE${NC}\n"
        fi
    else
        # Auto-backup in non-interactive mode
        tar -czf "$BACKUP_FILE" -C "$(dirname "$CONFIG_DIR")" "$(basename "$CONFIG_DIR")" 2>/dev/null || true
        if [[ -f "$BACKUP_FILE" ]]; then
            echo -e "${GREEN}✓ Config backed up to $BACKUP_FILE${NC}\n"
        fi
    fi
    
    # Remove config directory
    rm -rf "$CONFIG_DIR"
    echo -e "${GREEN}✓ Config removed${NC}\n"
fi

# Uninstall aerc
if command -v aerc &> /dev/null; then
    if [[ "$OS" == "macos" ]]; then
        if command -v brew &> /dev/null; then
            brew uninstall aerc
            echo -e "${GREEN}✓ aerc uninstalled${NC}\n"
        fi
    else
        echo -e "${YELLOW}Please uninstall aerc using your package manager:${NC}"
        echo -e "  Arch: ${GREEN}sudo pacman -R aerc${NC}"
        echo -e "  Debian/Ubuntu: ${GREEN}sudo apt remove aerc${NC}"
        echo -e "  Fedora: ${GREEN}sudo dnf remove aerc${NC}\n"
    fi
fi

echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${GREEN}    Uninstall Complete${NC}"
echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}\n"
