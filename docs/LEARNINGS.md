# Learnings

Development insights and gotchas discovered while building DockerBar.

## Architecture Decisions

### CLI Wrapper vs Docker Socket
We went with subprocess execution (`Process` + `/usr/local/bin/docker`) instead of direct socket access (`/var/run/docker.sock`). This means:
- No special permissions needed (no socket group membership)
- Works with any Docker installation that has a CLI
- Slightly slower than socket, but the 10-second polling interval makes this irrelevant
- Safer: no risk of accidentally sending malformed requests to the daemon

### Timer-Based Polling vs Event-Driven
A 10-second `Timer` polls `docker ps`. We considered using Docker events (`docker events --format json`) for real-time updates, but:
- Timer is simpler and handles all edge cases (daemon restart, network hiccups)
- 10 seconds is fast enough for a status monitor
- Event streams need reconnection logic and error recovery

### Inline DockerCLI vs Library
The main app has its own simple Docker CLI wrapper inside `DockerManager.swift`. The separate `DockerCLI/` library is more full-featured (images, volumes, networks, actor-based). The app uses the simple inline version because it only needs container listing and basic actions.

## Swift/macOS Gotchas

### LSUIElement for Menu Bar Apps
Setting `LSUIElement = true` in Info.plist hides the app from the dock. Without this, the app shows both a dock icon and menu bar icon, which is confusing for a utility app. The build script generates this plist dynamically.

### NSPopover Behavior
Using `.transient` behavior means the popover closes when clicking anywhere else. This is the right UX for a menu bar utility. Using `.semitransient` or `.applicationDefined` causes the popover to stick around when switching apps.

### SwiftUI in NSPopover
SwiftUI views inside an NSPopover work fine, but sizing can be tricky. Fixed size (400x500) works better than trying to auto-size based on content, which causes jumpy resizing as containers load.

### Universal Binary with SPM
`swift build` on macOS builds for the host architecture only. To get a true universal binary, the build script compiles twice (once for x86_64, once for arm64) and combines via `lipo`. This adds build time but ensures the app runs natively on all Macs.

### MainActor for UI Updates
All `@Published` property updates must happen on the main thread. Using `@MainActor` on the refresh method ensures SwiftUI doesn't crash with "Publishing changes from background threads is not allowed."

## Docker CLI Parsing

### Status String Matching
Docker's status field returns strings like "Up 2 hours", "Exited (0) 3 days ago", "Created". We parse these with substring matching (`contains("up")` for running). This is more resilient than exact matching because Docker's output format varies between versions.

### JSON Output Format
Using `--format "{{json .}}"` gives one JSON object per line. Each line is parsed independently, so a malformed line doesn't break the entire listing. Fields like `Ports` come as a string that needs further parsing (e.g., "0.0.0.0:8080->80/tcp").

## Things That Didn't Work

### Docker API via URLSession
Early prototype tried hitting Docker's REST API via Unix socket with URLSession. macOS sandboxing and socket permissions made this unreliable. The CLI subprocess approach just works everywhere.

### Dynamic Popover Sizing
Tried using `.fixedSize()` and `GeometryReader` to auto-size the popover based on container count. The result was a popover that jumped around as containers loaded. Fixed dimensions are better UX.

### SwiftLint in CI Without Xcode
GitHub Actions macOS runners have Xcode pre-installed, but SwiftLint sometimes fails to find Swift libraries. The CI workflow installs SwiftLint via Homebrew to avoid this.

---
*Updated: 2026-03-13*
