# DockerBar

<div align="center">

![DockerBar Icon](resources/icons/icon_128x128.png)

**A lightweight macOS menu bar app for managing Docker containers**

[![Swift 6.0](https://img.shields.io/badge/Swift-6.0-orange.svg)](https://swift.org)
[![macOS 12.0+](https://img.shields.io/badge/macOS-12.0+-blue.svg)](https://developer.apple.com/macos/)
[![Universal Binary](https://img.shields.io/badge/Architecture-Universal%20Binary-green.svg)](https://developer.apple.com/macos/)
[![MIT License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

</div>

---

DockerBar sits in your macOS menu bar and gives you quick access to all your Docker containers. Start, stop, restart, or kill containers without opening a terminal or Docker Desktop. It auto-refreshes every 10 seconds, so you always see the current state of things.

## Features

- **Menu bar native** -- click the whale icon to see all your containers
- **Color-coded status** -- green for running, red for exited, orange for paused, gray for everything else
- **One-click actions** -- start, stop, restart, or force-kill any container
- **Auto-refresh** -- polls Docker every 10 seconds, or hit refresh manually
- **Universal binary** -- runs on both Intel and Apple Silicon Macs
- **Lightweight** -- no Electron, no web views, just native Swift and SwiftUI
- **No dock icon** -- runs as a pure menu bar utility (LSUIElement)

## Tech Stack

| Component | Technology |
|-----------|------------|
| Language | Swift 6.0 |
| UI | SwiftUI |
| Platform | macOS 12.0+ |
| Pattern | MVVM with `ObservableObject` |
| Docker integration | CLI wrapper (auto-detects Docker path) with JSON parsing |
| Build system | Swift Package Manager + `swiftc` with `lipo` for universal binaries |
| CI/CD | GitHub Actions (build, lint, security scan) |

## Requirements

- macOS 12.0 or later (Intel or Apple Silicon)
- Docker Desktop for Mac (or any Docker installation with CLI at `/usr/local/bin/docker`)
- Xcode 15.0+ / Swift 6.0+ (only if building from source)

## Installation

### Download a Release

1. Grab the latest [release](https://github.com/sanchez314c/docker-duck/releases)
2. Drag `DockerBar.app` into `/Applications`
3. Launch it -- look for the whale in your menu bar

### Build from Source

```bash
git clone https://github.com/sanchez314c/docker-duck.git
cd docker-duck

# Build and run (creates a universal binary app bundle)
./Scripts/run-source-macos.sh

# Build only, don't launch
./Scripts/run-source-macos.sh --build

# The app lands in build/DockerBar.app
```

### Create a Distribution Package

```bash
./Scripts/deploy.sh 1.0.0
# Outputs: dist/DockerBar-1.0.0.dmg and dist/DockerBar-1.0.0.zip
```

## Usage

1. Click the whale icon in your menu bar
2. You'll see a list of all containers with their current status
3. Use the action buttons on each container:
   - **Play** -- start a stopped container
   - **Stop** -- gracefully stop a running container
   - **Restart** -- stop and start again
   - **Kill** -- force-stop an unresponsive container
4. The footer shows a total container count and a Quit button

### Container Status Colors

| Status | Color | When |
|--------|-------|------|
| Running | Green | Container is up and active |
| Exited / Dead | Red | Container has stopped |
| Paused | Orange | Container is suspended |
| Created / Restarting / Removing | Gray | Transitional states |

### Auto-Start on Login (Optional)

If you want DockerBar to launch automatically when you log in:

```bash
# Install the launchd agent
./Scripts/install-autostart.sh --install

# Check if it's active
./Scripts/install-autostart.sh --status

# Remove it
./Scripts/install-autostart.sh --uninstall
```

## Project Structure

```
docker-duck/
├── Sources/DockerBar/              # Main app source
│   ├── DockerBarApp.swift          # Entry point, NSStatusItem + NSPopover setup
│   ├── ContentView.swift           # Main view with header, list, footer
│   ├── ContainerRowView.swift      # Individual container row + action buttons
│   ├── DockerContainer.swift       # Data models (ContainerStatus, ContainerAction, DockerContainer)
│   └── DockerManager.swift         # ViewModel + DockerCLI command wrapper
├── DockerCLI/                      # Standalone Swift Docker wrapper library
│   ├── Sources/DockerCLI/
│   │   ├── DockerCLI.swift         # Full Docker API: containers, images, volumes, networks
│   │   ├── DockerService.swift     # Actor-based service with process execution
│   │   ├── Container.swift         # Container and ContainerState models
│   │   └── DockerError.swift       # Error types, severity levels, error reporter
│   ├── Examples/                   # Usage examples (BasicUsage, AdvancedUsage)
│   └── Tests/                      # Unit tests
├── Resources/                      # App icons and xcassets
├── Scripts/
│   ├── run-source-macos.sh         # Dev build + run script
│   ├── deploy.sh                   # Creates DMG + ZIP distributables
│   └── install-autostart.sh        # launchd agent management
├── .github/workflows/              # CI, code quality, and release workflows
├── Package.swift                   # SPM config for the main app
├── CONTRIBUTING.md                 # How to contribute
├── SECURITY.md                     # Security policy and reporting
├── LICENSE                         # MIT
└── CHANGELOG.md                    # Version history
```

## Architecture

DockerBar follows MVVM:

- **DockerBarApp** creates an `NSStatusItem` (the menu bar icon) and an `NSPopover` containing the SwiftUI view hierarchy. The app runs as `LSUIElement` so it has no dock icon.
- **DockerManager** is the `ObservableObject` that publishes `containers`, `isLoading`, and `error`. It owns a `DockerCLI` instance and runs a 10-second auto-refresh timer.
- **DockerCLI** (in `DockerManager.swift`) executes Docker commands via `Process`, running `/usr/local/bin/docker ps -a --format "{{json .}}"` and parsing the JSON output into `DockerContainer` structs.
- **ContentView** displays the container list, empty state, and footer. **ContainerRowView** handles per-container display and action buttons.

### DockerCLI Library

The `DockerCLI/` directory contains a separate, reusable Swift package that wraps the Docker CLI with a type-safe async/await API. It covers containers, images, volumes, networks, and system operations. It includes its own error handling system with severity levels and an `ErrorReporter` singleton. This library can be used independently in other Swift projects.

## Development

### Build Commands

```bash
# Build and run from source
./Scripts/run-source-macos.sh

# Build only
./Scripts/run-source-macos.sh --build

# Clean build directory
./Scripts/run-source-macos.sh --clean

# Debug mode (extra logging)
DOCKERBAR_DEBUG=1 ./Scripts/run-source-macos.sh

# SPM build
swift build -c release

# Run tests
swift test

# Type-check Swift files
swiftc -parse-as-library -typecheck Sources/DockerBar/*.swift
```

### Code Style

- Swift API Design Guidelines
- SwiftUI for all UI
- async/await for async work
- Error handling with typed errors and `Result`
- macOS Human Interface Guidelines

## Troubleshooting

**"Docker daemon is not running"**
Open Docker Desktop and wait for it to finish starting. DockerBar will pick it up on the next refresh.

**"docker command not found"**
Make sure Docker CLI is at `/usr/local/bin/docker`. If it's somewhere else, you'll need to symlink or adjust the path in the source.

**App doesn't show in the menu bar**
Check System Settings > Privacy & Security. Make sure DockerBar has whatever permissions it needs. Try restarting the app.

**Build fails**
You need Xcode 15+ with Swift 6.0. Run `swift --version` to verify. Also make sure Command Line Tools are installed: `xcode-select --install`.

## Security

- Runs as the current user, no root access needed
- All Docker commands go through the CLI binary as subprocesses -- no shell interpolation, no injection risk
- Does not connect to the Docker socket directly
- Stores no credentials or tokens
- See [SECURITY.md](SECURITY.md) for the full policy and how to report vulnerabilities

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) for the full guide. The short version:

1. Fork the repo
2. Create a feature branch
3. Make your changes
4. Test with `./Scripts/run-source-macos.sh`
5. Open a PR

## License

MIT -- see [LICENSE](LICENSE) for details.

Copyright (c) 2026 J. Michaels ([sanchez314c](https://github.com/sanchez314c))

## Changelog

See [CHANGELOG.md](CHANGELOG.md) for the full version history.
