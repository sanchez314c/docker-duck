# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

**DockerBar** is a minimalist macOS menu bar application for Docker container management. It provides a SwiftUI-based interface for viewing and controlling Docker containers directly from the menu bar.

## Build Commands

```bash
# From repository root

# Build and run from source (creates universal binary)
./Scripts/run-source-macos.sh

# Build only (no run)
./Scripts/run-source-macos.sh --build

# Create distribution package (DMG + ZIP)
./Scripts/deploy.sh 1.0.0

# Swift Package Manager build
swift build -c release

# Run tests
swift test

# Type-check/lint Swift code
swiftc -parse-as-library -typecheck Sources/DockerBar/*.swift

# Xcode build
xcodebuild -project DockerBar.xcodeproj -scheme DockerBar -configuration Release build
```

### Auto-Start Configuration
```bash
./Scripts/install-autostart.sh --install    # Enable auto-start
./Scripts/install-autostart.sh --status     # Check status
./Scripts/install-autostart.sh --uninstall  # Disable auto-start
```

### Debug Mode
```bash
export DOCKERBAR_DEBUG=1
./Scripts/run-source-macos.sh
```

## Architecture

### Tech Stack
- **Language**: Swift 6.0
- **UI Framework**: SwiftUI
- **Platform**: macOS 12.0+ (Universal Binary - Intel + Apple Silicon)
- **Design Pattern**: MVVM with `ObservableObject`
- **Docker Integration**: CLI wrapper with JSON parsing via `Process`

### Source Structure (`Sources/DockerBar/`)

| File | Purpose |
|------|---------|
| `DockerBarApp.swift` | App entry point, `NSStatusItem` menu bar setup, `NSPopover` management |
| `ContentView.swift` | Main SwiftUI view displaying container list |
| `ContainerRowView.swift` | Individual container row component with action buttons |
| `DockerContainer.swift` | Data models: `DockerContainer`, `ContainerStatus`, `ContainerAction` |
| `DockerManager.swift` | `ObservableObject` state manager + `DockerCLI` command wrapper |

### Key Components

**DockerManager** (ViewModel)
- Publishes `containers: [DockerContainer]`, `isLoading`, `error`
- Auto-refreshes every 10 seconds via `Timer`
- Delegates to `DockerCLI` for command execution

**DockerCLI** (Docker Integration)
- Executes Docker CLI at `/usr/local/bin/docker`
- Parses `docker ps -a --format "{{json .}}"` JSON output
- Supports actions: `start`, `stop`, `restart`, `kill`

**AppDelegate** (Menu Bar)
- Creates `NSStatusItem` with 🐳 icon
- Manages `NSPopover` containing SwiftUI `ContentView`
- Sets app as `LSUIElement` (no dock icon)

### Container Status Mapping

| Status | Indicator | Parsed From |
|--------|-----------|-------------|
| Running | 🟢 Green | `"up"` |
| Exited | ⚫ Gray | `"exited"` |
| Paused | 🟠 Orange | `"paused"` |
| Created | ⚪ Gray | `"created"` |
| Restarting | ⚪ Gray | `"restarting"` |

### DockerCLI Library (`DockerCLI/`)

Separate Swift wrapper library providing type-safe Docker API:
- Container, Image, Volume, Network management
- Async/await with comprehensive error handling
- Can be used independently via Swift Package Manager

## Requirements

- macOS 12.0+
- Xcode 15.0+ / Swift 6.0+
- Docker Desktop for Mac (CLI at `/usr/local/bin/docker`)

## Web Interface Access

After starting Docker containers, the app shows status. The Docker web interfaces are typically:
- Container ports mapped to localhost (e.g., `http://localhost:8080`)

## Code Style

- Follow Swift API Design Guidelines
- Use SwiftUI for all UI components
- Use `async/await` for asynchronous operations
- Implement error handling with `Result` types
- Follow macOS Human Interface Guidelines
