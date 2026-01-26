# API Reference

DockerBar has no HTTP API. It's a native macOS menu bar app that wraps the Docker CLI. This document covers the internal Swift APIs.

## DockerCLI Library

The `DockerCLI/` directory contains a standalone, reusable Swift package for interacting with Docker.

### DockerCLI Class

**Location:** `DockerCLI/Sources/DockerCLI/DockerCLI.swift`

```swift
let cli = DockerCLI()
// or with custom path:
let cli = DockerCLI(executablePath: "/opt/homebrew/bin/docker", timeout: 60)
```

#### Container Operations

| Method | Returns | Description |
|--------|---------|-------------|
| `listContainers(all: Bool)` | `[DockerContainer]` | List containers. `all: true` includes stopped. |
| `inspectContainer(idOrName:)` | `DockerContainer` | Detailed container inspection |
| `startContainer(idOrName:)` | `Void` | Start a stopped container |
| `stopContainer(idOrName:, timeout:)` | `Void` | Gracefully stop a container |
| `restartContainer(idOrName:, timeout:)` | `Void` | Restart a container |
| `removeContainer(idOrName:, force:, volumes:)` | `Void` | Remove a container |
| `createContainer(image:, name:, ports:, environment:, volumes:)` | `String` | Create container, returns ID |

#### Image Operations

| Method | Returns | Description |
|--------|---------|-------------|
| `listImages()` | `[DockerImage]` | List all local images |
| `pullImage(image:)` | `Void` | Pull image from registry |
| `removeImage(image:, force:)` | `Void` | Remove a local image |

#### Volume Operations

| Method | Returns | Description |
|--------|---------|-------------|
| `listVolumes()` | `[DockerVolume]` | List all volumes |
| `createVolume(name:, driver:)` | `DockerVolume` | Create a named volume |
| `removeVolume(name:, force:)` | `Void` | Remove a volume |

#### Network Operations

| Method | Returns | Description |
|--------|---------|-------------|
| `listNetworks()` | `[DockerNetwork]` | List all networks |
| `createNetwork(name:, driver:)` | `DockerNetwork` | Create a network |
| `removeNetwork(name:)` | `Void` | Remove a network |

#### System Operations

| Method | Returns | Description |
|--------|---------|-------------|
| `systemInfo()` | `String` | Docker system information |
| `version()` | `String` | Docker version (JSON) |
| `systemPrune(all:, volumes:)` | `String` | Clean up unused resources |

### Data Models

#### DockerContainer
```swift
struct DockerContainer: Identifiable, Codable, Hashable {
    let id: String
    let name: String
    let image: String
    let status: ContainerStatus
    let created: String
    let ports: [String]
}
```

#### ContainerStatus
```swift
enum ContainerStatus: String, Codable {
    case running, exited, created, paused, restarting, removing, dead
}
```

#### ContainerAction
```swift
enum ContainerAction {
    case start, stop, restart, kill
}
```

#### DockerError
```swift
enum DockerError: LocalizedError, Equatable {
    case daemonNotRunning
    case commandFailed(String)
    case invalidResponse
    case networkError
    case permissionDenied
    case containerNotFound
    case imageNotFound
    case timeoutError
    case parseError(String)
    case invalidOutput(String)
    case executionFailed(String)
    case unknownError(String)
}
```

### Error Severity

```swift
enum ErrorSeverity {
    case low       // blue -- informational
    case medium    // yellow -- warning
    case high      // orange -- action needed
    case critical  // red -- immediate attention
}
```

## DockerManager (App ViewModel)

**Location:** `Sources/DockerBar/DockerManager.swift`

The main app's view model. Not part of the reusable library.

```swift
class DockerManager: ObservableObject {
    @Published var containers: [DockerContainer]
    @Published var isLoading: Bool
    @Published var error: DockerError?

    func refreshContainers() async    // Reload container list
    func performAction(_ action: ContainerAction, on container: DockerContainer) async
}
```

- Auto-refreshes every 10 seconds via Timer
- Sorts containers by name
- Updates UI on MainActor

## DockerService (Actor)

**Location:** `DockerCLI/Sources/DockerCLI/DockerService.swift`

Actor-based service for process-safe Docker operations.

```swift
actor DockerService {
    static let shared: DockerService

    func isDockerRunning() async -> Bool
    func getDockerVersion() async -> String
    func getContainers() async throws -> [Container]
    func startContainer(_ id: String) async throws
    func stopContainer(_ id: String) async throws
    func restartContainer(_ id: String) async throws
    func killContainer(_ id: String) async throws
}
```

## Docker CLI Commands Used

DockerBar executes these Docker CLI commands via `Process`:

| Operation | Command |
|-----------|---------|
| List containers | `docker ps -a --format "{{json .}}"` |
| Start | `docker start <id>` |
| Stop | `docker stop <id>` |
| Restart | `docker restart <id>` |
| Kill | `docker kill <id>` |
| Inspect | `docker inspect <id>` |
| List images | `docker images --format "{{json .}}"` |
| Pull image | `docker pull <image>` |
| System info | `docker info` |
| Version | `docker version --format "{{json .}}"` |
| Prune | `docker system prune -f` |

All commands use array-based arguments (no shell interpolation) for safety.

---
*Updated: 2026-03-13*
