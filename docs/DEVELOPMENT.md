# Development Guide

## Getting Started

### Prerequisites

- Xcode 14+
- macOS 11.0+
- Docker Desktop

### Setup

```bash
# Clone repository
git clone https://github.com/sanchez314c/docker-duck.git
cd docker-duck

# Open in Xcode
open DockerBar.xcodeproj

# Run (⌘R)
```

## Project Structure

```
docker-duck/
├── Sources/DockerBar/          # Main app source
│   ├── DockerBarApp.swift      # App entry
│   ├── ContentView.swift       # Main view
│   ├── DockerManager.swift     # Container manager
│   ├── DockerContainer.swift   # Container model
│   └── ContainerRowView.swift  # Row component
├── DockerCLI/                  # CLI package
│   ├── Sources/DockerCLI/
│   └── Tests/
├── DockerBar.xcodeproj/        # Xcode project
├── Resources/                  # Resources
│   ├── Assets.xcassets/        # Images/icons
│   └── *.plist files           # Configuration
└── Package.swift               # SPM package
```

## Coding Standards

### Swift Style

- Follow Swift API Design Guidelines
- Use `MARK` comments for code organization
- Document public APIs with documentation comments

### Naming

- **Types**: PascalCase (`struct Container`)
- **Functions/Variables**: camelCase (`func fetchContainers()`)
- **Constants**: camelCase or lowerCamelCase

### File Organization

- One type per file
- File name matches type name
- Group related files in same directory

## Building

### Debug Build

```bash
# From Xcode: ⌘B
# From CLI:
xcodebuild -project DockerBar.xcodeproj -scheme DockerBar build
```

### Release Build

```bash
# From Xcode: Product > Archive
# From CLI:
xcodebuild archive -archivePath build/DockerBar.xcarchive
```

## Testing

```bash
# Run unit tests
xcodebuild test -project DockerBar.xcodeproj -scheme DockerBar

# Run specific test
xcodebuild test -only-testing:DockerBarTests/ContainerTests
```

## Debugging

### View Logs

```bash
# Console.app
# Filter for "DockerBar"
```

### Breakpoints

Set breakpoints in Xcode by clicking the line number gutter.

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests if applicable
5. Submit a pull request

See [CONTRIBUTING.md](../CONTRIBUTING.md) for details.

---

*Last updated:* 2025-12-25
