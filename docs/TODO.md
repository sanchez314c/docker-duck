# TODO

Known issues, planned work, and technical debt.

## Known Issues

- [ ] Docker CLI path is hardcoded to `/usr/local/bin/docker` -- won't work if Docker is installed elsewhere (e.g., Homebrew at `/opt/homebrew/bin/docker`)
- [ ] Auto-refresh timer runs even when popover is closed (wastes CPU cycles)
- [ ] No graceful handling when Docker Desktop is uninstalled mid-session
- [ ] Port display parsing could be more robust for containers with many port mappings

## Planned Features

### P1 (High Priority)
- [ ] Container search/filter bar in the popover
- [ ] Resource monitoring -- show CPU and memory usage per container
- [ ] Configurable refresh interval (currently hardcoded at 10 seconds)
- [ ] Keyboard shortcuts for common actions

### P2 (Medium Priority)
- [ ] Docker image management (list, pull, remove)
- [ ] Batch operations -- select multiple containers, act on all
- [ ] Container status change notifications (macOS notification center)
- [ ] Docker Compose integration -- show compose project grouping
- [ ] Container logs viewer (tail last N lines)

### P3 (Nice to Have)
- [ ] User preferences panel (refresh interval, theme, Docker path)
- [ ] Light/dark theme support beyond system default
- [ ] VoiceOver accessibility support
- [ ] Multi-language localization
- [ ] Right-click context menu on container rows
- [ ] Container inspect details view

## Technical Debt

- [ ] DockerCLI library (`DockerCLI/`) and inline CLI in `DockerManager.swift` overlap -- should consolidate
- [ ] `DockerService.swift` uses `/bin/bash -c` for command execution while `DockerCLI.swift` uses `Process` with argument arrays -- inconsistent and the bash approach is less safe
- [ ] Test coverage is minimal -- `BasicDockerCLITests.swift` only covers error types, not actual Docker operations
- [ ] No integration tests that verify against a real Docker daemon
- [ ] `@unchecked Sendable` annotations are a workaround -- should properly handle concurrency
- [ ] Build script references old `DockerDuck_v0.0.1` directory name in some places

## Completed

- [x] Initial release with core container management
- [x] Universal binary support
- [x] Auto-start via launchd
- [x] GitHub Actions CI/CD pipeline
- [x] DockerCLI standalone library
- [x] Error handling with typed errors
- [x] Documentation standardization

---
*Updated: 2026-03-13*
