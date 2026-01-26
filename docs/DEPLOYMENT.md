# DockerBar Deployment Guide

## Distribution Options

### 1. GitHub Release (Recommended)

**Prerequisites:**
- Clean build (release configuration)
- Version tagged in git
- CHANGELOG.md updated

**Steps:**

```bash
# Build release
swift build -c release

# Create distribution package
./Scripts/deploy.sh 1.0.0

# This creates:
# - build/DockerBar-1.0.0.dmg
# - build/DockerBar-1.0.0.zip
```

**Create GitHub Release:**

1. Go to GitHub → Releases → "Create a new release"
2. Tag: `v1.0.0`
3. Title: `DockerBar v1.0.0`
4. Description: Copy from CHANGELOG.md
5. Attach: `DockerBar-1.0.0.dmg` and `DockerBar-1.0.0.zip`

### 2. Direct Download

Host files on your own server:
1. Build release bundle
2. Upload to server
3. Update download links in README.md

## App Distribution

### Code Signing

**For development:**
```bash
codesign --force --deep --sign - build/DockerBar.app
```

**For distribution:**
```bash
# Get certificate from Apple Developer
codesign --force --deep --sign "Developer ID Application: Your Name" build/DockerBar.app

# Verify signature
codesign -vvv --deep --strict build/DockerBar.app
```

### Notarization (macOS 10.15+)

Required for distribution outside App Store:

```bash
# Upload for notarization
xcrun notarytool submit build/DockerBar-1.0.0.dmg \
  --apple-id "your@email.com" \
  --password "app-specific-password" \
  --team-id "YOUR_TEAM_ID" \
  --wait

# Staple notarization ticket
xcrun stapler staple build/DockerBar-1.0.0.dmg
```

## Automated Deployment

### GitHub Actions Workflow

Create `.github/workflows/release.yml`:

```yaml
name: Release

on:
  push:
    tags:
      - 'v*'

jobs:
  release:
    runs-on: macos-latest
    steps:
      - uses: actions/checkout@v3
      - name: Build
        run: |
          swift build -c release
          ./Scripts/deploy.sh ${{ github.ref_name }}
      - name: Create Release
        uses: softprops/action-gh-release@v1
        with:
          files: |
            build/*.dmg
            build/*.zip
```

## Homebrew Cask (Optional)

Create a Homebrew cask for easy installation:

**File:** `homebrew-cask/Casks/dockebar.rb`

```ruby
cask "dockebar" do
  version "1.0.0"
  sha256 "digest_of_dmg"

  url "https://github.com/sanchez314c/docker-duck/releases/download/v#{version}/DockerBar-#{version}.dmg"
  name "DockerBar"
  desc "Minimalist macOS menu bar app for Docker container management"
  homepage "https://github.com/sanchez314c/docker-duck"

  app "DockerBar.app"
end
```

## Installation Methods for Users

| Method | Command | Notes |
|--------|---------|-------|
| Direct Download | Download DMG from releases | Manual install |
| Homebrew Cask | `brew install --cask dockebar` | Requires cask |
| Build from Source | `./Scripts/run-source-macos.sh` | Requires Swift |

## Versioning Strategy

Follow Semantic Versioning:
- **MAJOR**: Breaking changes
- **MINOR**: New features, backward compatible
- **PATCH**: Bug fixes, backward compatible

Example: `1.2.3`
- 1 = Major version
- 2 = Minor version
- 3 = Patch version

## Release Checklist

- [ ] All tests pass
- [ ] CHANGELOG.md updated
- [ ] Version bumped in Package.swift
- [ ] Git tag created
- [ ] Release build successful
- [ ] Code signed
- [ ] Notarized (if distributing)
- [ ] GitHub release created
- [ ] Download links verified
- [ ] Installation tested on clean macOS

## Post-Release

1. Monitor GitHub Issues for bugs
2. Track download metrics
3. Gather user feedback
4. Plan next version

---

*Last Updated: 2026-02-07*
