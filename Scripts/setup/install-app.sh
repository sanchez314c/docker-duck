#!/bin/bash

# DockerBar Installer Script
# Version: 1.0.0

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

APP_NAME="DockerBar"
INSTALL_DIR="/Applications"

echo -e "${BLUE}🐳 DockerBar Installer v1.0.0${NC}"
echo -e "${BLUE}============================${NC}"

# Check if running on macOS
if [[ "$(uname)" != "Darwin" ]]; then
    echo -e "${RED}❌ This installer is for macOS only${NC}"
    exit 1
fi

# Check if app already exists
if [ -d "$INSTALL_DIR/$APP_NAME.app" ]; then
    echo -e "${YELLOW}⚠️  DockerBar is already installed${NC}"
    read -p "Do you want to replace it? (y/N): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        echo -e "${BLUE}Installation cancelled${NC}"
        exit 0
    fi
    echo -e "${YELLOW}Removing existing installation...${NC}"
    rm -rf "$INSTALL_DIR/$APP_NAME.app"
fi

# Extract app from DMG or ZIP
DMG_FILE="$(dirname "$0")/DockerBar-1.0.0.dmg"
ZIP_FILE="$(dirname "$0")/DockerBar-1.0.0.zip"

if [ -f "$DMG_FILE" ]; then
    echo -e "${BLUE}Installing from DMG...${NC}"
    
    # Mount DMG
    MOUNT_DIR="/Volumes/$APP_NAME"
    hdiutil attach "$DMG_FILE" -nobrowse -quiet
    
    # Copy app
    cp -R "$MOUNT_DIR/$APP_NAME.app" "$INSTALL_DIR/"
    
    # Unmount DMG
    hdiutil detach "$MOUNT_DIR" -quiet
    
elif [ -f "$ZIP_FILE" ]; then
    echo -e "${BLUE}Installing from ZIP...${NC}"
    
    # Extract ZIP
    unzip -q "$ZIP_FILE" -d "$INSTALL_DIR/"
    
else
    echo -e "${RED}❌ Neither DMG nor ZIP found${NC}"
    exit 1
fi

# Set permissions
chmod -R 755 "$INSTALL_DIR/$APP_NAME.app"

echo -e "${GREEN}✅ DockerBar installed successfully!${NC}"
echo -e "${BLUE}Location: $INSTALL_DIR/$APP_NAME.app${NC}"
echo ""
echo -e "${YELLOW}Next steps:${NC}"
echo "1. Launch DockerBar from Applications"
echo "2. Grant necessary permissions when prompted"
echo "3. Configure auto-start (optional):"
echo "   ./Scripts/install-autostart.sh --install"
echo ""
echo -e "${GREEN}🎉 Enjoy managing Docker containers from your menu bar!${NC}"

