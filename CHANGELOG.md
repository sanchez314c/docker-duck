# Changelog

All notable changes to DockerBar will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Fixed (2026-03-13 21:30) -- Ship Security Remediation
- CRITICAL: Eliminated /bin/bash -c shell execution in DockerService.swift -- Process now uses executableURL + argument arrays directly
- HIGH: Fixed continuation double-resume race condition with NSLock + DispatchWorkItem cancellation
- HIGH: Replaced no-op CI secret scan (|| true) with real secret pattern detection (AWS keys, GitHub PATs, private keys)
- WARNING: Added `final` to DockerCLI class to prevent Sendable safety bypass via subclassing
- WARNING: Truncated raw Docker stderr in error messages to 200 chars max
- WARNING: Replaced pipe-delimited container parsing with JSON format ({{json .}})
- INFO: Changed example credential from "changeme" to "<your-password-here>"

### Fixed (2026-03-13 21:19) -- Deferred Findings Remediation
- M2: Moved ErrorHandlingTest.swift from Sources/DockerCLI to Tests/DockerCLITests (was in library target, not test target)
- M4: Set CFBundleIconFile to "AppIcon" in Info.plist (was empty string)
- M6: Replaced hardcoded /usr/local/bin/docker with dynamic PATH search across common install locations (both DockerCLI library and DockerManager)
- M7: Fixed mismatched error enum cases in BasicUsage.swift (commandNotFound -> daemonNotRunning) and AdvancedUsage.swift (commandNotFound -> daemonNotRunning, timeout -> timeoutError)
- L1: Auto-refresh timer now only runs when popover is visible (added startRefreshing/stopRefreshing lifecycle)
- L2: Port display now shows "+N more" count when truncated, with tooltip showing all ports
- L3: Date parsing fallback now logs a warning via ErrorReporter instead of silently returning Date()
- L4: LaunchAgent SoftResourceLimits NumberOfFiles raised from 256 to 2048
- L5: Extracted popover dimensions (400x500) and refresh interval (10.0s) into named constants
- L6: Corrected ARCHITECTURE.md to reference CLI wrapper via Process subprocess instead of Docker Unix socket

### Changed (2026-03-13) -- Forensic Audit Remediation (repo-audit)
- CRITICAL: Fixed command injection vulnerability in DockerService.swift -- added input sanitization for container IDs
- HIGH: Removed 2,476 lines of dead code (DockerCLI/temp/ scratch files)
- HIGH: Removed duplicate scripts (Scripts/deploy/deploy.sh, Scripts/setup/install-autostart.sh)
- HIGH: Fixed 8 placeholder URLs in docs (yourusername -> sanchez314c)
- HIGH: Fixed 5 outdated directory references (DockerDuck_v0.0.1 removed)
- HIGH: Fixed CI/CD coverage reporting (debug binary instead of release for profdata)
- MEDIUM: Fixed example credential (secretpassword -> changeme)
- Removed empty placeholder directories (config/, data/, examples/, tools/)

### Changed (2026-03-13) -- Repository Compliance (repo-prep)
- Consolidated assets/ into resources/ (icons, fonts, images, screenshots)
- Created run-source-linux.sh, run-source-mac.sh, run-source-windows.bat at root
- Created tests/ and legacy/ directories with .gitkeep
- Removed empty directories: .vscode/, docs/legacy/, .serena/cache/swift/, .github/PULL_REQUEST_TEMPLATE/
- Updated .gitignore with missing patterns (secrets, cache, OS junk, logs)
- Synced AGENTS.md with CLAUDE.md

### Changed (2026-03-13) -- Documentation Standardization
- Created VERSION_MAP.md at project root
- Created docs/API.md -- DockerCLI library and internal API reference
- Created docs/BUILD_COMPILE.md -- build system, universal binary, distribution packaging
- Created docs/TECHSTACK.md -- full technology stack breakdown
- Created docs/WORKFLOW.md -- branching strategy, commit conventions, CI/CD, release process
- Created docs/QUICK_START.md -- 5-minute clone-to-running guide
- Created docs/LEARNINGS.md -- development insights, gotchas, things that didn't work
- Created docs/PRD.md -- product requirements, goals, scope, non-goals
- Created docs/TODO.md -- known issues, planned features, technical debt
- Updated docs/README.md -- complete index linking all 15 docs files
- All 27 standard documentation files now present

### Changed (2026-03-07)
- Rewrote README.md from scratch -- accurate project description, real tech stack details, proper repo URLs, human-readable writing throughout
- Updated CHANGELOG.md -- cleaned up formatting, removed placeholder URLs, added this documentation pass entry
- CONTRIBUTING.md cleanup -- removed emoji spam from all section headings, fixed placeholder clone URL (YOUR_USERNAME/DockerBar -> YOUR_USERNAME/docker-duck), replaced references to nonexistent build.sh/notarize.sh with actual scripts (run-source-macos.sh, deploy.sh), fixed project structure (Documentation/ -> docs/, added DockerCLI/), removed vague Discord/Slack reference

### Changed (2026-02-07)
- Repository compliance audit and fixes
- New Docker-themed app icons in multiple sizes (16-1024px) in PNG, SVG, ICO, and ICNS formats
- Added documentation files: ARCHITECTURE.md, DEPLOYMENT.md, DEVELOPMENT.md, FAQ.md, INSTALLATION.md, TROUBLESHOOTING.md
- Created AGENTS.md (synced with CLAUDE.md)
- Updated license copyright to J. Michaels (sanchez314c)
- Added legacy/ pattern to .gitignore
- Added .gitkeep to 20+ empty directories

### Planned
- Container search and filtering
- Resource monitoring (CPU, memory, network)
- Docker image management
- Batch operations on multiple containers
- Light/dark theme support
- User preferences panel
- Container status change notifications
- Docker Compose integration
- Full unit and integration test suite
- VoiceOver accessibility support
- Multi-language localization

---

## [1.0.0] - 2024-11-26

### Added
- Initial release of DockerBar
- Docker CLI integration with JSON parsing (`docker ps -a --format "{{json .}}"`)
- Native macOS menu bar interface using SwiftUI and NSPopover
- Container listing with color-coded status indicators (running/stopped/paused/etc.)
- One-click container actions: start, stop, restart, kill
- Auto-refresh every 10 seconds
- Docker daemon and command error handling with typed errors
- Universal binary support (Intel x86_64 + Apple Silicon arm64)
- Build scripts: `run-source-macos.sh` for dev, `deploy.sh` for DMG/ZIP distribution
- Optional auto-start via launchd agent (`install-autostart.sh`)
- DockerCLI standalone Swift wrapper library with full Docker API coverage
- GitHub Actions CI/CD (build, lint, security scan, release)
- Issue and PR templates
- MIT license

### Development Phase History
- v0.1.0 -- Project setup and basic structure
- v0.2.0 -- Core Docker CLI integration
- v0.3.0 -- SwiftUI menu bar interface
- v0.4.0 -- Container management features
- v0.5.0 -- Error handling and stability
- v0.6.0 -- Auto-refresh functionality
- v0.7.0 -- Build and deployment scripts
- v0.8.0 -- GitHub workflows and templates
- v0.9.0 -- Documentation and testing
- v1.0.0 -- Production release

---

## Links

- [README](README.md)
- [Issues](https://github.com/sanchez314c/docker-duck/issues)
- [License](LICENSE)