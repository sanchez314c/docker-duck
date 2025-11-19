# Contributing to DockerBar

Thanks for your interest in contributing to DockerBar. This document covers the guidelines and setup you'll need.

## Getting Started

### Prerequisites

- macOS 12.0 or later
- Xcode 15.0 or later
- Swift 6.0 or later
- Docker Desktop for Mac
- Git

### Development Setup

1. **Fork the Repository**
   ```bash
   # Fork on GitHub, then clone your fork
   git clone https://github.com/YOUR_USERNAME/docker-duck.git
   cd docker-duck
   ```

2. **Install Dependencies**
   ```bash
   # Ensure Docker is running
   open /Applications/Docker.app
   
   # Verify Swift tools
   swift --version
   ```

3. **Set Up Development Environment**
   ```bash
   # Run from source for development
   ./Scripts/run-source-macos.sh
   ```

## Project Structure

```
docker-duck/
├── Sources/DockerBar/           # Swift source files
│   ├── DockerBarApp.swift       # Main app entry point
│   ├── ContentView.swift        # Main SwiftUI view
│   ├── ContainerRowView.swift   # Container row component
│   ├── DockerContainer.swift    # Data models
│   └── DockerManager.swift      # Business logic
├── DockerCLI/                   # Standalone Docker wrapper library
├── Resources/                   # App resources
├── Scripts/                     # Build and utility scripts
├── docs/                        # Technical docs
└── .github/                     # GitHub configuration
```

## Coding Standards

### Swift Guidelines

- **Swift 6.0**: Use modern Swift features and concurrency
- **SwiftUI**: Use SwiftUI for all UI components
- **MVVM Pattern**: Separate views, models, and business logic
- **Error Handling**: Use proper error types and Result types
- **Async/Await**: Use modern concurrency patterns

#### Code Style

```swift
// ✅ GOOD: Clear naming and async/await
func startContainer(_ container: DockerContainer) async throws {
    try await dockerCLI.performAction(.start, on: container.id)
}

// ❌ AVOID: Completion handlers when async/await is available
func startContainer(_ container: DockerContainer, completion: @escaping (Error?) -> Void) {
    // Old pattern - avoid in new code
}
```

### Documentation

- **Public APIs**: Document all public functions and types
- **Complex Logic**: Add comments for non-obvious code
- **TODO Comments**: Use `// TODO:` for temporary solutions

```swift
/// Starts a Docker container with the specified ID
/// - Parameter container: The container to start
/// - Throws: DockerError if the operation fails
func startContainer(_ container: DockerContainer) async throws {
    // Implementation here
}
```

## Testing

### Running Tests

```bash
# Build and run from source (includes basic validation)
./Scripts/run-source-macos.sh

# Type check all Swift files
swiftc -parse-as-library -typecheck Sources/DockerBar/*.swift

# SPM test suite
swift test
```

### Test Coverage

When adding new features, ensure:

1. **Happy Path**: Feature works as expected
2. **Error Cases**: Proper error handling and user feedback
3. **Edge Cases**: Empty states, network issues, Docker not running
4. **Performance**: No memory leaks or excessive CPU usage

### Manual Testing Checklist

- [ ] Docker Desktop running
- [ ] Docker Desktop not running
- [ ] No containers exist
- [ ] Multiple containers running
- [ ] Mixed container states
- [ ] Network connectivity issues
- [ ] Permission issues

## Build and Release

### Development Build

```bash
# Build and run from source (creates universal binary)
./Scripts/run-source-macos.sh

# Build only, don't launch
./Scripts/run-source-macos.sh --build

# The app lands in build/DockerBar.app
open build/DockerBar.app
```

### Release Build

```bash
# Create distribution package (DMG + ZIP)
./Scripts/deploy.sh 1.0.0
```

## Bug Reports

### Creating Issues

1. **Search Existing Issues**: Check if the issue already exists
2. **Use Templates**: Use provided issue templates
3. **Provide Information**: Include:
   - macOS version
   - Docker Desktop version
   - Steps to reproduce
   - Expected vs actual behavior
   - Console logs (if applicable)

### Issue Template

```markdown
## Bug Description
Brief description of the issue

## Environment
- macOS: [e.g., 14.0]
- Docker Desktop: [e.g., 4.25.0]
- DockerBar: [e.g., 1.0.0]

## Steps to Reproduce
1. Step one
2. Step two
3. Step three

## Expected Behavior
What should happen

## Actual Behavior
What actually happens

## Additional Information
Console logs, screenshots, etc.
```

## Feature Requests

### Proposing Features

1. **Check Roadmap**: Review existing plans and issues
2. **Use Templates**: Use feature request template
3. **Provide Context**: Explain the use case and benefits

### Feature Request Template

```markdown
## Feature Description
Clear description of the proposed feature

## Problem Statement
What problem does this solve?

## Proposed Solution
How should this work?

## Alternatives Considered
What other approaches were considered?

## Additional Context
Any other relevant information
```

## Pull Request Process

### Before Submitting

1. **Create Feature Branch**: `git checkout -b feature/your-feature-name`
2. **Write Tests**: Add tests for new functionality
3. **Update Documentation**: Update README and code comments
4. **Run Tests**: Ensure all tests pass
5. **Lint Code**: Check code style and type checking

### Submitting PRs

1. **Update Branch**: Keep your branch up to date
   ```bash
   git checkout main
   git pull upstream main
   git checkout feature/your-feature-name
   git rebase main
   ```

2. **Create Pull Request**:
   - Use descriptive title
   - Reference related issues
   - Include screenshots for UI changes
   - Describe testing performed

### PR Template

```markdown
## Description
Brief description of changes

## Type of Change
- [ ] Bug fix
- [ ] New feature
- [ ] Breaking change
- [ ] Documentation update

## Testing
- [ ] Manual testing completed
- [ ] All tests pass
- [ ] Code linted successfully

## Checklist
- [ ] Code follows project style guidelines
- [ ] Self-review of code completed
- [ ] Documentation updated
- [ ] Tests added/updated
```

## UI/UX Guidelines

### SwiftUI Best Practices

- **Native Feel**: Use standard macOS controls and patterns
- **Accessibility**: Include accessibility labels and hints
- **Responsive**: Handle different window sizes
- **Performance**: Efficient view updates and data binding

### Menu Bar App Guidelines

- **Minimal Interface**: Keep popover focused and clean
- **Quick Actions**: Primary actions should be one-click
- **Status Indicators**: Use clear visual feedback
- **Error States**: Provide helpful error messages

## Resources

### Documentation

- [Swift Documentation](https://swift.org/documentation/)
- [SwiftUI Documentation](https://developer.apple.com/documentation/swiftui/)
- [macOS HIG](https://developer.apple.com/design/human-interface-guidelines/macos/)
- [Docker API Documentation](https://docs.docker.com/engine/api/v1.41/)

### Tools

- [Xcode](https://developer.apple.com/xcode/)
- [SwiftLint](https://github.com/realm/SwiftLint)
- [SwiftFormat](https://github.com/nicklockwood/SwiftFormat)

## Community

### Code of Conduct

- Be respectful and inclusive
- Welcome newcomers and help them learn
- Focus on constructive feedback
- Assume good intentions

### Getting Help

- **GitHub Issues**: For bug reports and feature requests
- **Discussions**: For questions and ideas

## License

By contributing to DockerBar, you agree that your contributions will be licensed under the MIT License.

---

Thanks for contributing to DockerBar.