#!/bin/bash
#
# DockerBar - macOS Source Runner
# Wrapper that calls the main build script
#

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

GREEN='\033[0;32m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${GREEN}╔═══════════════════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║          DockerBar - macOS Source Runner                  ║${NC}"
echo -e "${GREEN}╚═══════════════════════════════════════════════════════════╝${NC}"
echo ""

# Check requirements
if ! command -v swift &> /dev/null; then
    echo "Swift is not installed. Install Xcode or Swift toolchain."
    exit 1
fi
echo -e "${BLUE}[OK]${NC} Swift $(swift --version 2>&1 | head -1)"

if ! command -v docker &> /dev/null; then
    echo "Docker CLI not found. Install Docker Desktop for Mac."
    exit 1
fi
echo -e "${BLUE}[OK]${NC} Docker $(docker --version)"
echo ""

# Delegate to the main build script
if [ -f "Scripts/run-source-macos.sh" ]; then
    echo "Delegating to Scripts/run-source-macos.sh..."
    echo ""
    exec ./Scripts/run-source-macos.sh "$@"
else
    echo "Building with Swift Package Manager..."
    swift build
    echo ""
    echo "Running DockerBar..."
    swift run DockerBar
fi
