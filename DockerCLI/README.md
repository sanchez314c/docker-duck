# DockerCLI - Swift Docker Wrapper

A comprehensive Swift wrapper for Docker CLI commands that provides type-safe interfaces for container, image, volume, and network management.

## Features

- 🐳 **Complete Docker API Coverage**: Containers, images, volumes, networks, and system operations
- 🛡️ **Type-Safe Interface**: Strongly typed models for all Docker entities
- ⚡ **Async/Await Support**: Modern Swift concurrency with proper error handling
- 🔍 **Detailed Error Handling**: Comprehensive error types with descriptive messages
- 📊 **JSON Parsing**: Automatic parsing of Docker JSON output into Swift structs
- 🧪 **Testable**: Full unit test suite with mocking support
- 📚 **Well Documented**: Extensive documentation and examples

## Requirements

- macOS 12.0+
- Swift 5.9+
- Docker Desktop or Docker Engine installed and accessible via `/usr/local/bin/docker`

## Installation

### Swift Package Manager

Add `DockerCLI` to your `Package.swift` dependencies:

```swift
dependencies: [
    .package(url: "https://github.com/yourusername/DockerCLI.git", from: "1.0.0")
]
```

### Xcode

1. Go to File → Add Package Dependencies
2. Enter the repository URL: `https://github.com/yourusername/DockerCLI.git`
3. Add `DockerCLI` to your target

## Quick Start

```swift
import DockerCLI

let docker = DockerCLI()

do {
    // List all containers
    let containers = try await docker.listContainers()
    for container in containers {
        print("Container: \(container.name) - \(container.status)")
    }
    
    // Pull an image
    try await docker.pullImage(image: "alpine:latest")
    
    // Create and start a container
    let containerId = try await docker.createContainer(
        image: "alpine:latest",
        name: "my-container",
        environment: ["ENV_VAR=value"]
    )
    try await docker.startContainer(idOrName: containerId)
    
} catch {
    print("Error: \(error.localizedDescription)")
}
```

## API Reference

### Container Management

#### List Containers
```swift
// List running containers
let runningContainers = try await docker.listContainers()

// List all containers (including stopped)
let allContainers = try await docker.listContainers(all: true)
```

#### Container Lifecycle
```swift
// Create container
let containerId = try await docker.createContainer(
    image: "nginx:latest",
    name: "web-server",
    ports: ["80": "8080"],
    environment: ["NGINX_HOST=localhost"],
    volumes: ["host-path:/container-path"]
)

// Start container
try await docker.startContainer(idOrName: containerId)

// Stop container (with timeout)
try await docker.stopContainer(idOrName: containerId, timeout: 10)

// Restart container
try await docker.restartContainer(idOrName: containerId)

// Remove container
try await docker.removeContainer(idOrName: containerId, force: true, volumes: true)
```

#### Container Information
```swift
// Get detailed container information
let container = try await docker.inspectContainer(idOrName: "my-container")
print("Status: \(container.state.rawValue)")
print("Image: \(container.image)")
print("Ports: \(container.ports)")
```

### Image Management

#### List Images
```swift
let images = try await docker.listImages()
for image in images {
    print("\(image.repository):\(image.tag) - \(image.size) bytes")
}
```

#### Image Operations
```swift
// Pull image
try await docker.pullImage(image: "redis:alpine")

// Remove image
try await docker.removeImage(image: "redis:alpine", force: true)
```

### Volume Management

#### Volume Lifecycle
```swift
// Create volume
let volume = try await docker.createVolume(name: "my-data", driver: "local")

// List volumes
let volumes = try await docker.listVolumes()

// Remove volume
try await docker.removeVolume(name: "my-data")
```

### Network Management

#### Network Lifecycle
```swift
// Create network
let network = try await docker.createNetwork(name: "my-network", driver: "bridge")

// List networks
let networks = try await docker.listNetworks()

// Remove network
try await docker.removeNetwork(name: "my-network")
```

### System Operations

#### System Information
```swift
// Get Docker system info
let info = try await docker.systemInfo()
print(info)

// Get Docker version
let version = try await docker.version()
print(version)

// System cleanup
let pruneResult = try await docker.systemPrune(all: true, volumes: true)
print(pruneResult)
```

## Data Models

### DockerContainer
```swift
public struct DockerContainer {
    public let id: String
    public let name: String
    public let image: String
    public let status: String
    public let ports: [String]
    public let created: Date
    public let state: ContainerState
}
```

### DockerImage
```swift
public struct DockerImage {
    public let id: String
    public let repository: String
    public let tag: String
    public let size: Int64
    public let created: Date
}
```

### DockerVolume
```swift
public struct DockerVolume {
    public let name: String
    public let driver: String
    public let mountpoint: String
    public let created: Date
    public let size: Int64?
}
```

### DockerNetwork
```swift
public struct DockerNetwork {
    public let id: String
    public let name: String
    public let driver: String
    public let scope: String
    public let internal: Bool
    public let containers: [String]
}
```

## Error Handling

`DockerCLI` provides comprehensive error handling with specific error types:

```swift
public enum DockerError: Error {
    case commandNotFound                    // Docker not installed
    case executionFailed(Int, String)       // Command failed with exit code
    case invalidOutput(String)              // JSON parsing failed
    case containerNotFound(String)          // Container doesn't exist
    case imageNotFound(String)              // Image doesn't exist
    case networkError(String)               // Network-related error
    case timeout                           // Command timed out
}
```

### Error Handling Example

```swift
do {
    let containers = try await docker.listContainers()
} catch DockerError.commandNotFound {
    print("Please install Docker Desktop")
} catch DockerError.executionFailed(let code, let message) {
    print("Docker command failed: \(message) (code: \(code))")
} catch DockerError.containerNotFound(let id) {
    print("Container '\(id)' not found")
} catch {
    print("Unexpected error: \(error)")
}
```

## Configuration

### Custom Docker Path
```swift
let docker = DockerCLI(executablePath: "/custom/path/to/docker")
```

### Custom Timeout
```swift
let docker = DockerCLI(timeout: 60.0) // 60 seconds timeout
```

## Examples

### Basic Usage
See `Examples/BasicUsage.swift` for a comprehensive introduction to the DockerCLI wrapper.

### Advanced Multi-Container Setup
See `Examples/AdvancedUsage.swift` for complex scenarios including:
- Multi-container applications
- Network and volume management
- Concurrent operations
- Error handling patterns

### Running Examples

```bash
# Basic usage example
swift run -c release BasicUsage

# Advanced usage example
swift run -c release AdvancedUsage
```

## Testing

Run the test suite:

```bash
swift test
```

The test suite includes:
- Unit tests for all major functionality
- Error handling validation
- Performance tests
- Integration tests (require Docker to be installed)

## Performance Considerations

- **Concurrent Operations**: Use `async let` for parallel Docker operations
- **Timeout Management**: Adjust timeout values for long-running operations
- **Resource Usage**: The wrapper uses a dedicated queue for process execution

## Thread Safety

`DockerCLI` is designed to be thread-safe:
- All command executions use a dedicated serial queue
- Async/await ensures proper synchronization
- Multiple concurrent operations are supported

## Contributing

1. Fork the repository
2. Create a feature branch
3. Add tests for new functionality
4. Ensure all tests pass
5. Submit a pull request

## License

This project is licensed under the MIT License. See `LICENSE` for details.

## Changelog

### v1.0.0
- Initial release
- Complete Docker API coverage
- Async/await support
- Comprehensive error handling
- Full test suite

## Support

- 📖 [Documentation](https://github.com/yourusername/DockerCLI/docs)
- 🐛 [Issue Tracker](https://github.com/yourusername/DockerCLI/issues)
- 💬 [Discussions](https://github.com/yourusername/DockerCLI/discussions)

## Acknowledgments

- Docker team for the excellent CLI tool
- Swift community for async/await patterns
- Contributors and testers