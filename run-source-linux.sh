#!/bin/bash
#
# DockerBar - Linux Source Runner
# NOTE: DockerBar is a macOS-only application (SwiftUI + AppKit)
# This script exists for completeness but cannot build/run on Linux.
#

set -e

RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo ""
echo -e "${RED}DockerBar is a macOS-only application.${NC}"
echo ""
echo "It uses SwiftUI, AppKit, and NSStatusItem which are Apple-only frameworks."
echo "This app cannot be built or run on Linux."
echo ""
echo -e "${YELLOW}To build on macOS:${NC}"
echo "  ./Scripts/run-source-macos.sh"
echo ""
echo "Or with Swift Package Manager:"
echo "  swift build"
echo "  swift run DockerBar"
echo ""
exit 1
