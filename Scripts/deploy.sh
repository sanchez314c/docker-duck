#!/bin/bash

# DockerBar - Deployment Script
# This script creates a distributable package of DockerBar

set -e  # Exit on any error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Script configuration
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
BUILD_DIR="$PROJECT_ROOT/build"
DIST_DIR="$PROJECT_ROOT/dist"
APP_NAME="DockerBar"
VERSION=${1:-"1.0.0"}

echo -e "${BLUE}🐳 DockerBar - Deployment Script${NC}"
echo -e "${BLUE}=================================${NC}"

# Function to print colored status
print_status() {
    local status=$1
    local message=$2
    case $status in
        "info")
            echo -e "${BLUE}ℹ️  $message${NC}"
            ;;
        "success")
            echo -e "${GREEN}✅ $message${NC}"
            ;;
        "warning")
            echo -e "${YELLOW}⚠️  $message${NC}"
            ;;
        "error")
            echo -e "${RED}❌ $message${NC}"
            ;;
    esac
}

# Function to clean and prepare
prepare_build() {
    print_status "info" "Preparing build environment..."
    
    # Clean previous builds
    rm -rf "$BUILD_DIR"
    rm -rf "$DIST_DIR"
    mkdir -p "$BUILD_DIR"
    mkdir -p "$DIST_DIR"
    
    print_status "success" "Build environment prepared"
}

# Function to build app
build_app() {
    print_status "info" "Building DockerBar universal app..."
    
    cd "$PROJECT_ROOT"
    
    # Build using our run script
    ./Scripts/run-source-macos.sh --build
    
    if [ ! -d "$BUILD_DIR/$APP_NAME.app" ]; then
        print_status "error" "Build failed - app bundle not found"
        print_status "error" "Expected: $BUILD_DIR/$APP_NAME.app"
        print_status "error" "Build directory contents:"
        ls -la "$BUILD_DIR/"
        exit 1
    fi
    
    # Verify universal binary
    if lipo -info "$BUILD_DIR/$APP_NAME.app/Contents/MacOS/$APP_NAME" | grep -q "x86_64.*arm64"; then
        print_status "success" "Universal app built successfully"
        ARCHITECTURES=$(lipo -info "$BUILD_DIR/$APP_NAME.app/Contents/MacOS/$APP_NAME")
        print_status "info" "Architectures: $ARCHITECTURES"
    else
        print_status "error" "Universal binary not created properly"
        exit 1
    fi
}

# Function to create DMG
create_dmg() {
    print_status "info" "Creating DMG package..."
    
    DMG_NAME="$APP_NAME-$VERSION"
    DMG_PATH="$DIST_DIR/$DMG_NAME.dmg"
    
    # Create temporary directory for DMG
    TEMP_DMG_DIR="$BUILD_DIR/dmg"
    mkdir -p "$TEMP_DMG_DIR/$APP_NAME"
    
    # Copy app to temporary directory
    cp -R "$BUILD_DIR/$APP_NAME.app" "$TEMP_DMG_DIR/$APP_NAME/"
    
    # Create symbolic link to Applications
    ln -s /Applications "$TEMP_DMG_DIR/Applications"
    
    # Create DMG
    hdiutil create -volname "$APP_NAME" \
        -srcfolder "$TEMP_DMG_DIR" \
        -ov -format UDZO \
        -imagekey zlib-level=9 \
        "$DMG_PATH"
    
    # Clean up temporary directory
    rm -rf "$TEMP_DMG_DIR"
    
    print_status "success" "DMG created: $DMG_PATH"
}

# Function to create ZIP
create_zip() {
    print_status "info" "Creating ZIP package..."
    
    ZIP_NAME="$APP_NAME-$VERSION"
    ZIP_PATH="$DIST_DIR/$ZIP_NAME.zip"
    
    cd "$BUILD_DIR"
    zip -r "$ZIP_PATH" "$APP_NAME.app"
    
    print_status "success" "ZIP created: $ZIP_PATH"
}

# Function to create installer script
create_installer() {
    print_status "info" "Creating installer script..."
    
    INSTALLER_SCRIPT="$DIST_DIR/install.sh"
    
    cat > "$INSTALLER_SCRIPT" << EOF
#!/bin/bash

# DockerBar Installer Script
# Version: $VERSION

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

APP_NAME="DockerBar"
INSTALL_DIR="/Applications"

echo -e "\${BLUE}🐳 DockerBar Installer v$VERSION\${NC}"
echo -e "\${BLUE}============================\${NC}"

# Check if running on macOS
if [[ "\$(uname)" != "Darwin" ]]; then
    echo -e "\${RED}❌ This installer is for macOS only\${NC}"
    exit 1
fi

# Check if app already exists
if [ -d "\$INSTALL_DIR/\$APP_NAME.app" ]; then
    echo -e "\${YELLOW}⚠️  DockerBar is already installed\${NC}"
    read -p "Do you want to replace it? (y/N): " -n 1 -r
    echo
    if [[ ! \$REPLY =~ ^[Yy]\$ ]]; then
        echo -e "\${BLUE}Installation cancelled\${NC}"
        exit 0
    fi
    echo -e "\${YELLOW}Removing existing installation...\${NC}"
    rm -rf "\$INSTALL_DIR/\$APP_NAME.app"
fi

# Extract app from DMG or ZIP
DMG_FILE="\$(dirname "\$0")/$APP_NAME-$VERSION.dmg"
ZIP_FILE="\$(dirname "\$0")/$APP_NAME-$VERSION.zip"

if [ -f "\$DMG_FILE" ]; then
    echo -e "\${BLUE}Installing from DMG...\${NC}"
    
    # Mount DMG
    MOUNT_DIR="/Volumes/\$APP_NAME"
    hdiutil attach "\$DMG_FILE" -nobrowse -quiet
    
    # Copy app
    cp -R "\$MOUNT_DIR/\$APP_NAME.app" "\$INSTALL_DIR/"
    
    # Unmount DMG
    hdiutil detach "\$MOUNT_DIR" -quiet
    
elif [ -f "\$ZIP_FILE" ]; then
    echo -e "\${BLUE}Installing from ZIP...\${NC}"
    
    # Extract ZIP
    unzip -q "\$ZIP_FILE" -d "\$INSTALL_DIR/"
    
else
    echo -e "\${RED}❌ Neither DMG nor ZIP found\${NC}"
    exit 1
fi

# Set permissions
chmod -R 755 "\$INSTALL_DIR/\$APP_NAME.app"

echo -e "\${GREEN}✅ DockerBar installed successfully!\${NC}"
echo -e "\${BLUE}Location: \$INSTALL_DIR/\$APP_NAME.app\${NC}"
echo ""
echo -e "\${YELLOW}Next steps:\${NC}"
echo "1. Launch DockerBar from Applications"
echo "2. Grant necessary permissions when prompted"
echo "3. Configure auto-start (optional):"
echo "   ./Scripts/install-autostart.sh --install"
echo ""
echo -e "\${GREEN}🎉 Enjoy managing Docker containers from your menu bar!\${NC}"

EOF
    
    chmod +x "$INSTALLER_SCRIPT"
    
    print_status "success" "Installer script created: $INSTALLER_SCRIPT"
}

# Function to show package info
show_package_info() {
    print_status "info" "Package information:"
    
    echo -e "${BLUE}Version:${NC} $VERSION"
    echo -e "${BLUE}Build directory:${NC} $BUILD_DIR"
    echo -e "${BLUE}Distribution directory:${NC} $DIST_DIR"
    echo ""
    
    if [ -f "$DIST_DIR/$APP_NAME-$VERSION.dmg" ]; then
        DMG_SIZE=$(ls -lh "$DIST_DIR/$APP_NAME-$VERSION.dmg" | awk '{print $5}')
        echo -e "${GREEN}DMG size:${NC} $DMG_SIZE"
    fi
    
    if [ -f "$DIST_DIR/$APP_NAME-$VERSION.zip" ]; then
        ZIP_SIZE=$(ls -lh "$DIST_DIR/$APP_NAME-$VERSION.zip" | awk '{print $5}')
        echo -e "${GREEN}ZIP size:${NC} $ZIP_SIZE"
    fi
    
    echo ""
    echo -e "${BLUE}Files created:${NC}"
    ls -la "$DIST_DIR/"
}

# Function to show help
show_help() {
    cat << EOF
DockerBar Deployment Script

USAGE:
    $0 [VERSION]

ARGUMENTS:
    VERSION        Version string for the package (default: 1.0.0)

EXAMPLES:
    $0              # Build with version 1.0.0
    $0 1.2.3       # Build with version 1.2.3

OUTPUT:
    Creates distributable packages in dist/ directory:
    - DockerBar-VERSION.dmg  (macOS disk image)
    - DockerBar-VERSION.zip  (zip archive)
    - install.sh             (installer script)

EOF
}

# Main execution flow
main() {
    # Parse command line arguments
    if [[ "$1" == "-h" || "$1" == "--help" ]]; then
        show_help
        exit 0
    fi
    
    # Show banner
    echo -e "${GREEN}🐳 DockerBar Deployment${NC}"
    echo -e "${BLUE}Version: $VERSION${NC}"
    echo -e "${BLUE}Project: $PROJECT_ROOT${NC}"
    echo ""
    
    # Execute deployment steps
    prepare_build
    build_app
    create_dmg
    create_zip
    create_installer
    show_package_info
    
    print_status "success" "Deployment completed! 🎉"
    echo -e "${BLUE}Check the dist/ directory for packages${NC}"
}

# Trap for cleanup
trap 'print_status "warning" "Deployment interrupted"; exit 130' INT

# Run main function
main "$@"