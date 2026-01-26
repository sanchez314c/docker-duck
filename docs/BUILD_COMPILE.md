# Build & Compile

## Build Requirements

- macOS 12.0 or later
- Xcode 15.0+ or Swift 6.0+
- Command Line Tools for Xcode (`xcode-select --install`)

## Quick Build

### Using Run Script (Recommended)

```bash
./Scripts/run-source-macos.sh
```

This will:
1. Check for Swift tools and Docker daemon
2. Build for both x86_64 and arm64 architectures
3. Create universal binary via `lipo`
4. Generate app bundle at `build/DockerBar.app`
5. Launch the application

### Build Only (No Launch)

```bash
./Scripts/run-source-macos.sh --build
```

### Clean Build

```bash
./Scripts/run-source-macos.sh --clean
```

### Debug Mode

```bash
DOCKERBAR_DEBUG=1 ./Scripts/run-source-macos.sh
```

## Swift Package Manager

### Debug Build

```bash
swift build
```

### Release Build

```bash
swift build -c release
```

### Build Output

| Config | Location |
|--------|----------|
| Debug | `.build/debug/DockerBar` |
| Release | `.build/release/DockerBar` |

## Xcode Build

```bash
xcodebuild -project DockerBar.xcodeproj \
  -scheme DockerBar \
  -configuration Release \
  build
```

## Creating App Bundle Manually

```bash
swift build -c release

mkdir -p build/DockerBar.app/Contents/MacOS
mkdir -p build/DockerBar.app/Contents/Resources
cp .build/release/DockerBar build/DockerBar.app/Contents/MacOS/
cp Resources/Info.plist build/DockerBar.app/Contents/
cp Resources/com.dockerbar.agent.plist build/DockerBar.app/Contents/Resources/
```

## Universal Binary

The build script (`run-source-macos.sh`) automatically creates a Universal Binary:

1. Detects host CPU architecture
2. Builds separately for `x86_64-apple-macosx12.0` and `arm64-apple-macosx12.0`
3. Combines via `lipo -create` into a fat binary

This is also handled by SPM on macOS by default.

## Distribution Build

### Create DMG + ZIP

```bash
./Scripts/deploy.sh 1.0.0
```

This creates:
- `dist/DockerBar-1.0.0.dmg` -- Disk image with drag-to-Applications
- `dist/DockerBar-1.0.0.zip` -- ZIP archive
- `dist/install.sh` -- Installer script

### DMG Details
- UDZO compression (zlib level 9)
- Includes symlink to `/Applications` for drag-install
- Created via `hdiutil`

## Compilation Flags

| Flag | Purpose |
|------|---------|
| `-c release` | Optimized release build |
| `-c debug` | Debug build with symbols |
| `--enable-test-discovery` | Enable test auto-discovery |
| `-target x86_64-apple-macosx12.0` | Intel-only build |
| `-target arm64-apple-macosx12.0` | Apple Silicon-only build |

## Build Troubleshooting

**"Module 'SwiftUI' not found"**
- Install Xcode Command Line Tools: `xcode-select --install`

**"Cannot find 'docker' in PATH"**
- Install Docker Desktop for Mac
- Verify: `which docker` (should show `/usr/local/bin/docker`)

**Build fails on arm64**
- Update to Xcode 15.0+
- Use Swift 6.0+

**Permission denied on build script**
- `chmod +x Scripts/run-source-macos.sh`

---
*Updated: 2026-03-13*
