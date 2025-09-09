#!/bin/bash

# DockerBar - Auto-start Installation Script
# This script installs/uninstalls DockerBar as a launchd agent for auto-start functionality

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
APP_NAME="DockerBar"
LAUNCH_AGENT_LABEL="com.dockerbar.agent"
LAUNCH_AGENTS_DIR="$HOME/Library/LaunchAgents"
PLIST_FILE="$PROJECT_ROOT/Resources/com.dockerbar.agent.plist"
INSTALLED_PLIST="$LAUNCH_AGENTS_DIR/com.dockerbar.agent.plist"

echo -e "${BLUE}🐳 DockerBar - Auto-start Configuration${NC}"
echo -e "${BLUE}======================================${NC}"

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

# Function to check if DockerBar is installed
check_installation() {
    print_status "info" "Checking DockerBar installation..."
    
    if [ -d "/Applications/$APP_NAME.app" ]; then
        print_status "success" "DockerBar found in /Applications"
        return 0
    else
        print_status "warning" "DockerBar not found in /Applications"
        echo -e "${YELLOW}Please build and install DockerBar first${NC}"
        return 1
    fi
}

# Function to install launch agent
install_autostart() {
    print_status "info" "Installing auto-start agent..."
    
    # Create LaunchAgents directory if it doesn't exist
    mkdir -p "$LAUNCH_AGENTS_DIR"
    
    # Copy plist file
    cp "$PLIST_FILE" "$INSTALLED_PLIST"
    
    # Load the launch agent
    launchctl load "$INSTALLED_PLIST"
    
    # Start the agent
    launchctl start "$LAUNCH_AGENT_LABEL"
    
    print_status "success" "Auto-start agent installed and started"
    print_status "info" "DockerBar will now start automatically on login"
}

# Function to uninstall launch agent
uninstall_autostart() {
    print_status "info" "Uninstalling auto-start agent..."
    
    # Stop the agent if running
    if launchctl list | grep -q "$LAUNCH_AGENT_LABEL"; then
        launchctl stop "$LAUNCH_AGENT_LABEL" 2>/dev/null || true
        print_status "info" "Stopped running agent"
    fi
    
    # Unload the agent
    if [ -f "$INSTALLED_PLIST" ]; then
        launchctl unload "$INSTALLED_PLIST" 2>/dev/null || true
        rm "$INSTALLED_PLIST"
        print_status "success" "Removed launch agent plist"
    else
        print_status "warning" "No launch agent plist found"
    fi
    
    print_status "success" "Auto-start agent uninstalled"
}

# Function to check status
check_status() {
    print_status "info" "Checking auto-start status..."
    
    if [ -f "$INSTALLED_PLIST" ]; then
        print_status "success" "Launch agent plist is installed"
        
        if launchctl list | grep -q "$LAUNCH_AGENT_LABEL"; then
            print_status "success" "Launch agent is loaded and running"
        else
            print_status "warning" "Launch agent plist exists but not loaded"
        fi
    else
        print_status "info" "Auto-start agent is not installed"
    fi
}

# Function to show help
show_help() {
    cat << EOF
DockerBar Auto-start Configuration

USAGE:
    $0 [OPTIONS]

OPTIONS:
    -h, --help      Show this help message
    -i, --install   Install auto-start agent
    -u, --uninstall Uninstall auto-start agent
    -s, --status    Check auto-start status
    -f, --force     Force operation (skip installation check)

EXAMPLES:
    $0 --install     # Install auto-start
    $0 --uninstall   # Remove auto-start
    $0 --status      # Check current status

REQUIREMENTS:
    - DockerBar must be installed in /Applications/DockerBar.app
    - User must have permission to modify ~/Library/LaunchAgents

EOF
}

# Main execution flow
main() {
    local install=false
    local uninstall=false
    local status=false
    local force=false
    
    # Parse command line arguments
    while [[ $# -gt 0 ]]; do
        case $1 in
            -h|--help)
                show_help
                exit 0
                ;;
            -i|--install)
                install=true
                shift
                ;;
            -u|--uninstall)
                uninstall=true
                shift
                ;;
            -s|--status)
                status=true
                shift
                ;;
            -f|--force)
                force=true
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
    echo -e "${GREEN}🐳 DockerBar Auto-start Configuration${NC}"
    echo -e "${BLUE}Launch Agents: $LAUNCH_AGENTS_DIR${NC}"
    echo ""
    
    # Execute based on options
    if [ "$status" = true ]; then
        check_status
        exit 0
    fi
    
    if [ "$uninstall" = true ]; then
        uninstall_autostart
        exit 0
    fi
    
    if [ "$install" = true ]; then
        if [ "$force" = false ]; then
            check_installation || exit 1
        fi
        install_autostart
        exit 0
    fi
    
    # Default: show help
    show_help
}

# Trap for cleanup
trap 'print_status "warning" "Operation interrupted"; exit 130' INT

# Run main function
main "$@"