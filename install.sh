#!/usr/bin/env bash
set -euo pipefail

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${GREEN}    aerc Email Client Installer${NC}"
echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}\n"

# Detect OS
if [[ "$OSTYPE" == "darwin"* ]]; then
    OS="macos"
elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
    OS="linux"
else
    echo -e "${RED}Error: Unsupported OS${NC}"
    exit 1
fi

# Install aerc
if command -v aerc &> /dev/null; then
    echo -e "${GREEN}✓ aerc already installed${NC}\n"
else
    echo -e "${YELLOW}Installing aerc...${NC}\n"
    
    if [[ "$OS" == "macos" ]]; then
        if ! command -v brew &> /dev/null; then
            echo -e "${YELLOW}Installing Homebrew...${NC}"
            /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
        fi
        brew install aerc
    elif [[ "$OS" == "linux" ]]; then
        echo -e "${YELLOW}Please install aerc using your package manager:${NC}"
        echo -e "  Arch: ${GREEN}sudo pacman -S aerc${NC}"
        echo -e "  Debian/Ubuntu: ${GREEN}sudo apt install aerc${NC}"
        echo -e "  Fedora: ${GREEN}sudo dnf install aerc${NC}"
        exit 1
    fi
    
    echo -e "\n${GREEN}✓ aerc installed${NC}\n"
fi

# Set config directory based on OS
if [[ "$OS" == "macos" ]]; then
    CONFIG_DIR="$HOME/Library/Preferences/aerc"
else
    CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/aerc"
fi

# Check if already configured
if [[ -f "$CONFIG_DIR/accounts.conf" ]]; then
    echo -e "${GREEN}✓ aerc already configured${NC}\n"
    echo -e "Launch aerc: ${GREEN}aerc${NC}\n"
    exit 0
fi

echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${GREEN}    Setup Your Email Account${NC}"
echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}\n"

# Create config directory if needed
mkdir -p "$CONFIG_DIR"

# Initialize aerc to create default configs (suppress errors)
aerc > /dev/null 2>&1 || true
sleep 1
killall aerc 2>/dev/null || true

# Detect if running in a pipe (non-interactive)
if [ -t 0 ]; then
    INTERACTIVE=true
else
    INTERACTIVE=false
fi

if $INTERACTIVE; then
    # Interactive mode - ask for email details
    echo -e "${YELLOW}Gmail Setup${NC}\n"
    
    echo -e "${YELLOW}IMPORTANT: Gmail requires an App Password!${NC}"
    echo -e "  1. Visit: ${GREEN}https://myaccount.google.com/apppasswords${NC}"
    echo -e "  2. Create an app password for 'Mail'"
    echo -e "  3. Copy the 16-character password\n"
    
    read -p "Email address: " EMAIL
    read -sp "App Password (hidden): " APP_PASSWORD
    echo -e "\n"
    
    # URL encode email for IMAP/SMTP URLs
    EMAIL_ENCODED=$(echo "$EMAIL" | sed 's/@/%40/g')
    # Remove spaces from app password
    APP_PASSWORD_CLEAN=$(echo "$APP_PASSWORD" | tr -d ' ')
    
    # Detect provider and set defaults
    if [[ "$EMAIL" == *"@gmail.com"* ]]; then
        IMAP_HOST="imap.gmail.com"
        IMAP_PORT="993"
        SMTP_HOST="smtp.gmail.com"
        SMTP_PORT="465"
        SENT_FOLDER="[Gmail]/Sent Mail"
        DRAFTS_FOLDER="[Gmail]/Drafts"
    elif [[ "$EMAIL" == *"@outlook.com"* ]] || [[ "$EMAIL" == *"@hotmail.com"* ]]; then
        IMAP_HOST="outlook.office365.com"
        IMAP_PORT="993"
        SMTP_HOST="smtp-mail.outlook.com"
        SMTP_PORT="587"
        SENT_FOLDER="Sent"
        DRAFTS_FOLDER="Drafts"
    else
        IMAP_HOST="imap.${EMAIL#*@}"
        IMAP_PORT="993"
        SMTP_HOST="smtp.${EMAIL#*@}"
        SMTP_PORT="465"
        SENT_FOLDER="Sent"
        DRAFTS_FOLDER="Drafts"
    fi
    
    # Create accounts.conf
    cat > "$CONFIG_DIR/accounts.conf" <<EOF
[default]
source = imaps://${EMAIL_ENCODED}:${APP_PASSWORD_CLEAN}@${IMAP_HOST}:${IMAP_PORT}
outgoing = smtps://${EMAIL_ENCODED}:${APP_PASSWORD_CLEAN}@${SMTP_HOST}:${SMTP_PORT}
default = INBOX
from = ${EMAIL}
copy-to = ${SENT_FOLDER}
postpone = ${DRAFTS_FOLDER}
EOF
    
    echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${GREEN}    Setup Complete!${NC}"
    echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}\n"
    
    echo -e "Launch aerc: ${GREEN}aerc${NC}\n"
    echo -e "${YELLOW}Vim keybindings:${NC}"
    echo -e "  ${GREEN}j/k${NC}     - Move up/down"
    echo -e "  ${GREEN}Enter${NC}   - Open email"
    echo -e "  ${GREEN}c${NC}       - Compose"
    echo -e "  ${GREEN}r${NC}       - Reply"
    echo -e "  ${GREEN}d${NC}       - Delete"
    echo -e "  ${GREEN}:q${NC}      - Quit\n"
    
else
    # Non-interactive mode
    echo -e "${YELLOW}Running in non-interactive mode${NC}\n"
    echo -e "To configure aerc manually, edit:"
    echo -e "${GREEN}$CONFIG_DIR/accounts.conf${NC}\n"
    echo -e "Example for Gmail:"
    echo -e "${GREEN}[default]${NC}"
    echo -e "${GREEN}source = imaps://you%40gmail.com:yourapppassword@imap.gmail.com:993${NC}"
    echo -e "${GREEN}outgoing = smtps://you%40gmail.com:yourapppassword@smtp.gmail.com:465${NC}"
    echo -e "${GREEN}default = INBOX${NC}"
    echo -e "${GREEN}from = you@gmail.com${NC}"
    echo -e "${GREEN}copy-to = [Gmail]/Sent Mail${NC}"
    echo -e "${GREEN}postpone = [Gmail]/Drafts${NC}\n"
fi
