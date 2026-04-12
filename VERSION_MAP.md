# Version Map

## Repository: docker-duck

**Project Name:** DockerBar
**Description:** Lightweight macOS menu bar application for Docker container management

## Active Version

| Version | Location | Status | Technology |
|---------|----------|--------|------------|
| v1.0.0 | `/` (root) | Active | Swift 6.0 / SwiftUI |

### Details

- **Version:** 1.0.0
- **Initial Release:** 2024-11-26
- **Platform:** macOS 12.0+ (Universal Binary: Intel + Apple Silicon)
- **Status:** Production Ready
- **Build Output:** `build/DockerBar.app`

### Key Features
- Menu bar integration via NSStatusItem
- Docker container status monitoring (running, stopped, paused, dead, etc.)
- One-click container actions (start, stop, restart, kill)
- Auto-refresh every 10 seconds
- Error handling with typed DockerError enum
- Standalone DockerCLI Swift library

### Build Commands
```bash
# Dev build + run
./Scripts/run-source-macos.sh

# Release build only
swift build -c release

# Distribution (DMG + ZIP)
./Scripts/deploy.sh 1.0.0
```

## Version History

| Version | Date | Description |
|---------|------|-------------|
| v1.0.0 | 2024-11-26 | Initial production release |
| v0.1.0-v0.9.0 | Pre-release | Development phases (setup through docs/testing) |

## Archive Locations

- **Pre-standardization backup:** `archive/pre_standardization_20260130_154336.zip`
- **Pre-flatten backup:** `archive/pre-flatten_20260207_021357.zip`
- **Original archive:** `archive/original_archive_20251225_204925.zip`

## Legacy Versions

No separate legacy versions. All history is tracked via git.

---
*Updated: 2026-03-13*
