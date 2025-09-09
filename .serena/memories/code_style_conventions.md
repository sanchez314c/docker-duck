# DockerDuck Code Style & Conventions

## Swift Coding Standards

### Naming Conventions
- **Classes**: PascalCase (e.g., `ContainerManager`, `DockerCLI`)
- **Structs**: PascalCase (e.g., `DockerContainer`, `DockerImage`)
- **Functions**: camelCase (e.g., `listContainers()`, `startContainer()`)
- **Variables**: camelCase (e.g., `executablePath`, `timeout`)
- **Constants**: UPPER_SNAKE_CASE for static constants
- **Enums**: PascalCase with camelCase cases (e.g., `ContainerState.running`)

### Type Hints & Documentation
- **Public APIs**: Full type annotations required
- **Internal APIs**: Type annotations recommended for clarity
- **Documentation**: Public methods have comprehensive doc comments
- **Access Control**: Explicit `public`, `internal`, `private` modifiers

### Error Handling Patterns
```swift
// Comprehensive error enum with LocalizedError
public enum DockerError: LocalizedError, Equatable {
    case daemonNotRunning
    case commandFailed(String, Int32)
    // ... other cases
    
    public var errorDescription: String? {
        switch self {
        case .daemonNotRunning:
            return "Docker daemon is not running. Please start Docker Desktop."
        // ... other cases
        }
    }
}

// Error reporting with centralized ErrorReporter
ErrorReporter.shared.report(error)
```

### Async/Await Patterns
```swift
// Modern Swift concurrency
public func listContainers(all: Bool = false) async throws -> [DockerContainer] {
    let result = try await executeCommand(arguments: arguments)
    // Process result...
}

// TaskGroup for parallel operations
await withTaskGroup(of: Result.self) { group in
    for container in containers {
        group.addTask {
            return await self.processContainer(container)
        }
    }
}
```

### SwiftUI Patterns
```swift
// ObservableObject for state management
@StateObject private var containerManager = ContainerManager()

// Proper async handling in UI
Task {
    await containerManager.refreshContainers()
}

// Error handling in UI
.alert("Error", isPresented: $showError) {
    Button("OK") { showError = false }
} message: {
    Text(errorMessage)
}
```

## File Organization

### Swift Package Structure
```
Sources/DockerCLI/
├── DockerCLI.swift           # Main public API
├── DockerError.swift          # Error types and reporting
└── ContainerActionHandlers.swift  # Specialized handlers

Tests/DockerCLITests/
└── BasicDockerCLITests.swift   # Unit tests
```

### Import Organization
```swift
import Foundation
import SwiftUI
import Combine
```

## Code Quality Standards

### Performance Considerations
- **Memory Management**: Proper cleanup of timers and network resources
- **Background Processing**: Network operations on background threads
- **Efficient Data Structures**: Use `Identifiable` and `Hashable` for SwiftUI
- **Caching**: Local caching to reduce API calls

### Security Best Practices
- **Input Validation**: Validate all user inputs
- **Error Sanitization**: Don't expose sensitive information in errors
- **Permission Handling**: Proper Docker permission checks

### Testing Standards
- **Unit Tests**: All public APIs must have tests
- **Error Scenarios**: Test all error conditions
- **Async Testing**: Proper async/await test patterns
- **Mock Objects**: Use mocks for external dependencies

## Build & Development Commands

### Swift Package Commands
```bash
# Build the package
swift build

# Run tests
swift test

# Build for release
swift build -c release

# Clean build artifacts
swift package clean
```

### Code Quality Commands
```bash
# Format code (if SwiftFormat is available)
swift format .

# Lint code (if SwiftLint is available)
swiftlint

# Static analysis (if available)
swift analyze
```

## Git Workflow
- **Feature Branches**: Separate branches for each feature
- **Commit Messages**: Conventional commits format
- **Code Review**: All changes require review
- **Testing**: Tests must pass before merge

## Documentation Requirements
- **Public APIs**: Full documentation comments
- **README**: Comprehensive usage examples
- **Code Comments**: Complex logic explained (>3 lines)
- **CHANGELOG**: Track all significant changes