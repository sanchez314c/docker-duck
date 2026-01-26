# Architecture

## Overview

DockerBar is a native macOS menu bar application built with SwiftUI that provides quick access to Docker container management.

## System Design

### Components

```
┌─────────────────────────────────────────┐
│           MenuBar Extra                 │
│  ┌─────────────────────────────────┐   │
│  │      ContentView (SwiftUI)       │   │
│  │  ┌──────────┐  ┌──────────────┐ │   │
│  │  │ Header  │  │ ContainerList│ │   │
│  │  └──────────┘  └──────────────┘ │   │
│  └─────────────────────────────────┘   │
└─────────────────────────────────────────┘
           │                    │
           ▼                    ▼
    ┌──────────┐        ┌──────────────┐
    │DockerMgr │        │DockerManager│
    └──────────┘        └──────────────┘
           │                    │
           └────────┬───────────┘
                    ▼
           ┌──────────────────┐
           │  DockerCLI       │
           │  (CLI Wrapper)   │
           └──────────────────┘
                    │
                    ▼
           ┌──────────────────┐
           │ Process/subprocess│
           │ `docker` binary  │
           └──────────────────┘
```

### Data Flow

1. **User Action** → Menu bar interaction
2. **View Update** → SwiftUI state management
3. **Manager Request** → DockerManager processes action
4. **CLI Call** → DockerCLI wrapper executes `docker` binary via Process subprocess
5. **Docker Response** → stdout/stderr parsed and updated in UI

### Technology Stack

- **UI Framework**: SwiftUI
- **Language**: Swift 6.0
- **Build System**: Xcode + Swift Package Manager
- **Docker Integration**: CLI wrapper via Process subprocess

## Architecture Patterns

### MVVM Pattern

- **Model**: `DockerContainer`, Container data structures
- **View**: SwiftUI views (`ContentView`, `ContainerRowView`)
- **ViewModel**: `DockerManager` (ObservableObject)

### Key Files

| File | Purpose |
|------|---------|
| `DockerBarApp.swift` | App entry point |
| `ContentView.swift` | Main UI view |
| `DockerManager.swift` | Container management logic |
| `DockerContainer.swift` | Container data model |
| `ContainerRowView.swift` | Individual container view |

## External Dependencies

- **Docker Engine**: Required for container operations
- **macOS**: Native APIs for menu bar integration

## Security Considerations

- Docker CLI binary must be accessible on the system PATH
- No authentication tokens stored
- Read-only operations by default

## Performance Considerations

- Polling for container status updates
- Lazy loading of container logs
- Efficient SwiftUI diffing for UI updates

## Deployment Architecture

### Build Outputs

- **Xcode Archive**: `.xcarchive` for App Store distribution
- **Signed App**: `.app` bundle for direct distribution
- **Autostart**: launchd agent configuration

### Installation

1. Build app with Xcode
2. Copy to `/Applications/`
3. Configure launchd agent for autostart
4. Ensure Docker CLI binary is installed and accessible

---

*Last updated:* 2025-12-25
