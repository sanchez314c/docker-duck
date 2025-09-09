# Technology Stack

## Project Information
- **Project Name**: DockerBar
- **Project Type**: swift-xcode
- **Repository Structure**: single_app
- **Creation Date**: 2024

## Core Technologies

### Programming Language
- **Language**: Swift
- **Version**: 6.0.3 (swiftlang-6.0.3.1.10 clang-1600.0.30.1)
- **Package Manager**: Swift Package Manager (SPM)

### Frameworks & Libraries
- **UI Framework**: SwiftUI
- **Build System**: Xcode + SPM
- **Platform**: macOS (MenuBar Extra)

## Architecture

### Project Architecture
- **Pattern**: MVVM (Model-View-ViewModel)
- **Deployment Type**: Native macOS Application (MenuBar Extra)
- **Platform**: macOS only

### Technology Stack Components

### Backend
- **Runtime**: Swift
- **API Style**: REST (Docker Engine API via Unix socket)
- **Communication**: HTTP to Docker Unix socket

### Frontend
- **Framework**: SwiftUI
- **Styling**: SwiftUI native components
- **State Management**: @State, @StateObject, ObservableObject

### DevOps & Infrastructure
- **CI/CD**: GitHub Actions
- **Package Distribution**: Local scripts
- **Installation**: Shell scripts with autostart configuration

## Key Dependencies

### Production Dependencies
- SwiftUI (Apple framework)
- Docker Engine API (via Unix socket)

### Development Dependencies
- Xcode
- Swift Package Manager

## Development Tools

### Code Quality
- **Linter**: SwiftLint (recommended)
- **Formatter**: SwiftFormat (recommended)
- **Type Checker**: Swift compiler

### Testing
- **Unit Testing**: XCTest
- **Integration Testing**: Manual testing with Docker

### Build & Packaging
- **Build System**: Xcode + swift build
- **Package Manager**: Swift Package Manager
- **Distribution**: Custom shell scripts

## Project Classification

### Type
- **Category**: Application (MenuBar Utility)

### Scope
- **Scale**: Personal/Open Source
- **Target Users**: macOS developers using Docker
- **Use Cases**: Quick Docker container management from menu bar

### Platform Support

### Operating Systems
- **Primary Platform**: macOS
- **Cross-Platform**: No (macOS only)
- **Platforms Supported**: macOS 11+

## Special Considerations
- Requires Docker Desktop to be installed and running
- Communicates with Docker via Unix socket at /var/run/docker.sock
- Uses launchd/launchctl for autostart configuration
- MenuBar Extra (not a standard windowed app)

---

*Generated on: 2025-12-25*
*Framework version: Ultimate Repository Perfection Framework v2.0*
