# Installation Guide

## Prerequisites

- macOS 11.0 (Big Sur) or later
- Docker Desktop for Mac installed and running
- Xcode 14+ (for building from source)

## Installation Methods

### Method 1: Build from Source

```bash
# Clone repository
git clone https://github.com/sanchez314c/docker-duck.git
cd docker-duck

# Open in Xcode
open DockerBar.xcodeproj

# Build and run (⌘R)
```

### Method 2: Pre-built Binary

```bash
# Download latest release
curl -L https://github.com/sanchez314c/docker-duck/releases/latest/download/DockerBar.dmg -o DockerBar.dmg

# Open DMG and drag to Applications
open DockerBar.dmg

# Launch the app
open /Applications/DockerBar.app
```

### Method 3: Using Installation Script

```bash
# Run install script
./dist/install.sh

# The script will:
# - Build the app
# - Copy to /Applications
# - Configure autostart
```

## Configuration

### Grant Docker Permissions

```bash
# Add your user to docker group (if using Docker Desktop)
sudo dseditgroup -o edit -a $USER -t user docker
```

### Enable Autostart

```bash
# Copy launchd agent
cp Resources/com.dockerbar.agent.plist ~/Library/LaunchAgents/

# Load agent
launchctl load ~/Library/LaunchAgents/com.dockerbar.agent.plist
```

## Verification

```bash
# Check if app is running
ps aux | grep DockerBar

# Check menu bar status
# Look for Docker icon in menu bar
```

## Troubleshooting

### App won't start

- Ensure Docker Desktop is running
- Check Console.app for error logs
- Verify socket permissions: `ls -l /var/run/docker.sock`

### Containers not showing

- Check Docker connection: `docker ps`
- Verify socket path in DockerAPIClient.swift
- Check firewall settings

### Autostart not working

- Verify launchd agent is loaded: `launchctl list | grep dockerbar`
- Check agent plist file syntax
- Check Console.app for launchd errors

## Uninstallation

```bash
# Quit app
pkill DockerBar

# Remove app
rm -rf /Applications/DockerBar.app

# Remove autostart
launchctl unload ~/Library/LaunchAgents/com.dockerbar.agent.plist
rm ~/Library/LaunchAgents/com.dockerbar.agent.plist
```

---

*Last updated:* 2025-12-25
