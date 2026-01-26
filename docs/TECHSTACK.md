# Technology Stack

## Core Technologies

| Component | Technology | Version | Purpose |
|-----------|-----------|---------|---------|
| Language | Swift | 6.0 | Primary development language |
| UI Framework | SwiftUI | Native | Declarative UI |
| Platform | macOS | 12.0+ (Monterey) | Target OS |
| Architecture | Universal Binary | arm64 + x86_64 | Intel + Apple Silicon |
| Design Pattern | MVVM | -- | Model-View-ViewModel with ObservableObject |
| Package Manager | Swift Package Manager | Built-in | Dependency management and builds |

## Apple Frameworks Used

| Framework | Purpose |
|-----------|---------|
| SwiftUI | All UI views (ContentView, ContainerRowView) |
| AppKit | NSStatusItem (menu bar), NSPopover (popover window), NSApplication |
| Combine | ObservableObject protocol, @Published properties |
| Foundation | Process (subprocess), Pipe (I/O), JSONSerialization, Timer, date formatting |

## System Integration

| Component | Technology | Details |
|-----------|-----------|---------|
| Menu Bar | NSStatusItem | Whale emoji icon in system menu bar |
| Popover | NSPopover | 400x500 transient popover window |
| Dock | LSUIElement | Hidden from dock (menu bar only) |
| Auto-start | launchd | LaunchAgent plist for login startup |
| Docker CLI | Process + Pipe | Subprocess execution of `/usr/local/bin/docker` |

## Docker Integration

| Aspect | Implementation |
|--------|----------------|
| CLI Path | `/usr/local/bin/docker` |
| Output Parsing | JSON format via `--format "{{json .}}"` |
| Communication | Subprocess execution (no direct socket access) |
| Timeout | 30 seconds (configurable in DockerCLI library) |
| Polling | Timer-based, 10-second interval |

## Build & Distribution

| Tool | Purpose | Output |
|------|---------|--------|
| swiftc | Compilation | Architecture-specific binaries |
| lipo | Universal binary | Fat binary (Intel + ARM) |
| hdiutil | DMG creation | `DockerBar-{version}.dmg` |
| zip | Archive | `DockerBar-{version}.zip` |

## CI/CD

| Tool | Purpose |
|------|---------|
| GitHub Actions | Automated build, test, lint, security scan |
| SwiftLint | Code style enforcement (strict mode) |
| swift test | Unit test execution |
| llvm-cov | Code coverage reporting |
| Codecov | Coverage tracking |

## Project Structure

| Component | Location | Lines |
|-----------|----------|-------|
| Main App | `Sources/DockerBar/` (5 files) | ~666 |
| DockerCLI Library | `DockerCLI/Sources/DockerCLI/` (4 files) | ~1,612 |
| Build Scripts | `Scripts/` (3 files) | ~868 |
| Examples | `DockerCLI/Examples/` (2 files) | ~321 |
| Tests | `Tests/`, `DockerCLI/Tests/` | ~96 |

## Third-Party Dependencies

**None.** DockerBar uses only Apple-native frameworks. Zero external packages.

This was a deliberate choice for:
- Minimal attack surface (no supply chain risk)
- No version conflicts or dependency updates
- Smaller binary size
- Faster compilation

## Minimum Requirements

| Requirement | Version | Why |
|-------------|---------|-----|
| macOS | 12.0 (Monterey) | SwiftUI features, NSStatusItem API |
| Xcode | 15.0 | Swift 6.0 support |
| Swift | 6.0 | Main app target (DockerCLI library needs 5.9+) |
| Docker | Any with CLI | `/usr/local/bin/docker` must exist |

---
*Updated: 2026-03-13*
