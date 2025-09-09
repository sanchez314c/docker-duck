# DockerDuck Project Overview

## Project Purpose
DockerDuck is a comprehensive Swift/SwiftUI application for managing Docker containers with real-time updates and monitoring capabilities. The project consists of two main components:

1. **DockerBar** - A macOS menu bar application built with SwiftUI
2. **DockerCLI** - A Swift package providing a complete Docker CLI wrapper

## Tech Stack
- **Language**: Swift 5.7+
- **UI Framework**: SwiftUI (for DockerBar)
- **Platform**: macOS 12.0+ / iOS 15.0+
- **Package Manager**: Swift Package Manager (SPM)
- **Build System**: SwiftPM with Xcode integration
- **Testing**: XCTest framework

## Project Structure
```
DockerDuck/
├── DockerBar/                    # macOS menu bar app (SwiftUI)
│   ├── ContainerManager.swift      # Observable container state management
│   ├── ContainerListView.swift     # Main container list UI
│   ├── ContainerInspectView.swift  # Container details view
│   ├── ContainerLogsView.swift     # Container logs viewer
│   ├── DockerAPIClient.swift      # Docker API client
│   └── DockerContainer.swift      # Container data model
├── DockerCLI/                    # Swift package for Docker CLI wrapper
│   ├── Sources/DockerCLI/
│   │   ├── DockerCLI.swift       # Main CLI wrapper (775+ lines)
│   │   ├── DockerError.swift      # Comprehensive error system
│   │   └── ContainerActionHandlers.swift
│   ├── Tests/DockerCLITests/
│   │   └── BasicDockerCLITests.swift
│   └── Package.swift
└── README.md
```

## Key Features

### DockerCLI Package
- **Full Docker API Coverage**: Containers, images, volumes, networks
- **Async/Await Support**: Modern Swift concurrency patterns
- **Comprehensive Error Handling**: Custom error types with severity levels
- **Real-time Monitoring**: Container statistics and status updates
- **Cross-platform**: macOS and iOS support

### DockerBar Application
- **Real-time Updates**: Auto-refresh every 5 seconds
- **Container Lifecycle**: Start, stop, restart, pause, resume, remove
- **Search & Filter**: Find containers by name, image, or status
- **Resource Monitoring**: CPU, memory, network I/O statistics
- **Modern UI**: SwiftUI with accessibility support

## Current Status
✅ **DockerCLI Package**: Complete and functional
- All 6 unit tests passing
- Clean compilation with Swift 5.9
- Full Docker API integration
- Comprehensive error handling system

🔄 **DockerBar Application**: Development in progress
- Core components implemented
- SwiftUI views created
- Container management logic in place

## Development Environment
- **Platform**: macOS Darwin 24.0.0
- **Shell**: ZSH with Conda environment
- **Build Tools**: Xcode 14.0+, SwiftPM
- **Testing**: XCTest with 6 passing tests
- **Git**: Version control (not yet initialized)