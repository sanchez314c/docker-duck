#!/bin/bash

# DockerBar - Run from Source Script
# This script builds and runs DockerBar from source code for development/testing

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
APP_NAME="DockerBar"
EXECUTABLE_NAME="DockerBar"

echo -e "${BLUE}🐳 DockerBar - Development Runner${NC}"
echo -e "${BLUE}=====================================${NC}"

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

# Function to check if Docker is running
check_docker() {
    print_status "info" "Checking Docker daemon..."
    
    if command -v docker >/dev/null 2>&1; then
        if docker info >/dev/null 2>&1; then
            print_status "success" "Docker daemon is running"
            return 0
        else
            print_status "warning" "Docker daemon is not running"
            echo -e "${YELLOW}Please start Docker Desktop and try again${NC}"
            return 1
        fi
    else
        print_status "error" "Docker CLI not found"
        echo -e "${RED}Please install Docker Desktop for Mac${NC}"
        return 1
    fi
}

# Function to check Swift tools
check_swift() {
    print_status "info" "Checking Swift tools..."
    
    if command -v swift >/dev/null 2>&1; then
        SWIFT_VERSION=$(swift --version | head -n1 | cut -d' ' -f2)
        print_status "success" "Swift $SWIFT_VERSION found"
        return 0
    else
        print_status "error" "Swift not found"
        echo -e "${RED}Please install Xcode Command Line Tools${NC}"
        return 1
    fi
}

# Function to clean build directory
clean_build() {
    print_status "info" "Cleaning build directory..."
    rm -rf "$BUILD_DIR"
    mkdir -p "$BUILD_DIR"
}

# Function to build the executable
build_executable() {
    print_status "info" "Building DockerBar universal executable..."
    
    cd "$PROJECT_ROOT"
    
    # Create architecture-specific build directories
    mkdir -p "$BUILD_DIR/x86_64"
    mkdir -p "$BUILD_DIR/arm64"
    
    # Build for Intel (x86_64)
    print_status "info" "Building for Intel (x86_64)..."
    swiftc -target x86_64-apple-macos12.0 \
        -o "$BUILD_DIR/x86_64/$EXECUTABLE_NAME" \
        Sources/DockerBar/*.swift \
        -framework SwiftUI \
        -framework AppKit \
        -framework Combine \
        -framework Foundation \
        2>&1 | tee -a "$BUILD_DIR/build.log"
    
    if [ $? -ne 0 ]; then
        print_status "error" "Intel build failed"
        echo -e "${RED}Check build log: $BUILD_DIR/build.log${NC}"
        exit 1
    fi
    
    # Build for Apple Silicon (arm64)
    print_status "info" "Building for Apple Silicon (arm64)..."
    swiftc -target arm64-apple-macos12.0 \
        -o "$BUILD_DIR/arm64/$EXECUTABLE_NAME" \
        Sources/DockerBar/*.swift \
        -framework SwiftUI \
        -framework AppKit \
        -framework Combine \
        -framework Foundation \
        2>&1 | tee -a "$BUILD_DIR/build.log"
    
    if [ $? -ne 0 ]; then
        print_status "error" "Apple Silicon build failed"
        echo -e "${RED}Check build log: $BUILD_DIR/build.log${NC}"
        exit 1
    fi
    
    # Create universal binary using lipo
    print_status "info" "Creating universal binary..."
    lipo -create \
        "$BUILD_DIR/x86_64/$EXECUTABLE_NAME" \
        "$BUILD_DIR/arm64/$EXECUTABLE_NAME" \
        -output "$BUILD_DIR/$EXECUTABLE_NAME" \
        2>&1 | tee -a "$BUILD_DIR/build.log"
    
    if [ $? -eq 0 ]; then
        print_status "success" "Universal build completed successfully"
        
        # Show build info
        EXECUTABLE_SIZE=$(ls -lh "$BUILD_DIR/$EXECUTABLE_NAME" | awk '{print $5}')
        print_status "info" "Universal executable size: $EXECUTABLE_SIZE"
        
        # Verify universal binary
        ARCHITECTURES=$(lipo -info "$BUILD_DIR/$EXECUTABLE_NAME")
        print_status "info" "Architectures: $ARCHITECTURES"
        
        # Clean up architecture-specific files
        rm -rf "$BUILD_DIR/x86_64" "$BUILD_DIR/arm64"
    else
        print_status "error" "Universal binary creation failed"
        echo -e "${RED}Check build log: $BUILD_DIR/build.log${NC}"
        exit 1
    fi
}

# Function to create minimal app bundle
create_app_bundle() {
    print_status "info" "Creating app bundle..."
    
    APP_BUNDLE="$BUILD_DIR/$APP_NAME.app"
    CONTENTS_DIR="$APP_BUNDLE/Contents"
    MACOS_DIR="$CONTENTS_DIR/MacOS"
    RESOURCES_DIR="$CONTENTS_DIR/Resources"
    
    # Create directory structure
    mkdir -p "$MACOS_DIR"
    mkdir -p "$RESOURCES_DIR"
    
    # Copy executable
    cp "$BUILD_DIR/$EXECUTABLE_NAME" "$MACOS_DIR/"
    
    # Copy resources
    cp -R Resources/* "$RESOURCES_DIR/" 2>/dev/null || true
    
    # Create Info.plist
    cat > "$CONTENTS_DIR/Info.plist" << EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleDevelopmentRegion</key>
    <string>en</string>
    <key>CFBundleExecutable</key>
    <string>$EXECUTABLE_NAME</string>
    <key>CFBundleIconFile</key>
    <string>AppIcon</string>
    <key>CFBundleIdentifier</key>
    <string>com.dockerbar.app</string>
    <key>CFBundleInfoDictionaryVersion</key>
    <string>6.0</string>
    <key>CFBundleName</key>
    <string>$APP_NAME</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>1.0</string>
    <key>CFBundleVersion</key>
    <string>1</string>
    <key>LSMinimumSystemVersion</key>
    <string>12.0</string>
    <key>LSUIElement</key>
    <true/>
    <key>NSHumanReadableCopyright</key>
    <string>Copyright © 2024 DockerBar. All rights reserved.</string>
    <key>NSPrincipalClass</key>
    <string>NSApplication</string>
    <key>NSSupportsAutomaticGraphicsSwitching</key>
    <true/>
</dict>
</plist>
EOF
    
    print_status "success" "App bundle created"
}

# Function to run the app
run_app() {
    print_status "info" "Launching DockerBar..."
    
    # Set debug mode if environment variable is set
    if [ "$DOCKERBAR_DEBUG" = "1" ]; then
        export DOCKERBAR_DEBUG=1
        print_status "info" "Debug mode enabled"
    fi
    
    # Run the app
    open "$BUILD_DIR/$APP_NAME.app"
    
    print_status "success" "DockerBar launched from source"
    print_status "info" "Check your menu bar for the DockerBar icon"
}

# Function to show help
show_help() {
    cat << EOF
DockerBar Development Runner

USAGE:
    $0 [OPTIONS]

OPTIONS:
    -h, --help      Show this help message
    -c, --clean     Clean build directory only
    -b, --build     Build executable only
    -r, --run       Run existing build
    -d, --debug      Enable debug mode
    -v, --verbose    Verbose output

EXAMPLES:
    $0                  # Full build and run
    $0 --clean          # Clean build directory
    $0 --build          # Build only
    $0 --run            # Run existing build
    $0 --debug          # Build and run with debug

ENVIRONMENT VARIABLES:
    DOCKERBAR_DEBUG=1    Enable debug logging

EOF
}

# Main execution flow
main() {
    local clean_only=false
    local build_only=false
    local run_only=false
    local debug_mode=false
    
    # Parse command line arguments
    while [[ $# -gt 0 ]]; do
        case $1 in
            -h|--help)
                show_help
                exit 0
                ;;
            -c|--clean)
                clean_only=true
                shift
                ;;
            -b|--build)
                build_only=true
                shift
                ;;
            -r|--run)
                run_only=true
                shift
                ;;
            -d|--debug)
                debug_mode=true
                export DOCKERBAR_DEBUG=1
                shift
                ;;
            -v|--verbose)
                set -x
                shift
                ;;
            *)
                print_status "error" "Unknown option: $1"
                show_help
                exit 1
                ;;
        esac
    done
    
    # Show banner
    echo -e "${GREEN}🐳 DockerBar Development Runner${NC}"
    echo -e "${BLUE}Project: $PROJECT_ROOT${NC}"
    echo -e "${BLUE}Build:   $BUILD_DIR${NC}"
    echo ""
    
    # Execute based on options
    if [ "$clean_only" = true ]; then
        clean_build
        exit 0
    fi
    
    if [ "$run_only" = true ]; then
        if [ -f "$BUILD_DIR/$APP_NAME.app" ]; then
            run_app
        else
            print_status "error" "No build found. Run '$0 --build' first."
            exit 1
        fi
        exit 0
    fi
    
    # Default flow: check prerequisites, build, and run
    check_swift || exit 1
    check_docker || exit 1
    
    clean_build
    build_executable
    create_app_bundle
    
    if [ "$build_only" = false ]; then
        run_app
    fi
    
    print_status "success" "Done! 🎉"
}

# Trap for cleanup
trap 'print_status "warning" "Build interrupted"; exit 130' INT

# Run main function
main "$@"