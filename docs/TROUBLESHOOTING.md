# DockerBar Troubleshooting Guide

## Common Issues and Solutions

### Docker Connection Issues

#### "Docker daemon not running"

**Symptoms:** No containers appear, error message about Docker daemon

**Solutions:**
1. Start Docker Desktop from Applications
2. Wait for Docker Desktop to fully initialize
3. Verify Docker is running: `docker ps`

#### "Permission denied accessing Docker socket"

**Symptoms:** Error when executing Docker commands

**Solutions:**
1. Ensure your user is in the `docker` group:
   ```bash
   sudo dseditgroup -o edit -a $USER -t user docker
   ```
2. Log out and log back in
3. Restart Docker Desktop

#### "Docker CLI not found"

**Symptoms:** Error about `/usr/local/bin/docker`

**Solutions:**
1. Install Docker Desktop for Mac
2. Create symlink if needed:
   ```bash
   sudo ln -s /Applications/Docker.app/Contents/Resources/bin/docker /usr/local/bin/docker
   ```

### Application Issues

#### App won't launch

**Symptoms:** Clicking DockerBar does nothing

**Solutions:**
1. Check System Console.app for crash logs
2. Verify macOS version is 12.0+
3. Rebuild from source:
   ```bash
   ./Scripts/run-source-macos.sh --build
   ```

#### Menu bar icon doesn't appear

**Symptoms:** App runs but no icon in menu bar

**Solutions:**
1. Check if app is in Force Quit menu (Cmd+Option+Esc)
2. Check System Console for errors
3. Restart the app

#### Containers not refreshing

**Symptoms:** Container status doesn't update

**Solutions:**
1. Manual refresh: Quit and relaunch app
2. Check if Docker is responding: `docker ps`
3. Enable debug mode:
   ```bash
   export DOCKERBAR_DEBUG=1
   ./Scripts/run-source-macos.sh
   ```

### Build Issues

#### "Swift version too old"

**Symptoms:** Build fails with Swift version error

**Solutions:**
1. Install Xcode 15.0+ from App Store
2. Update Swift toolchain:
   ```bash
   sudo xcode-select --switch /Applications/Xcode.app
   ```

#### "Module not found"

**Symptoms:** Build fails with module errors

**Solutions:**
1. Clean build folder:
   ```bash
   rm -rf .build
   swift build
   ```
2. Update Xcode Command Line Tools:
   ```bash
   xcode-select --install
   ```

### Permission Issues

#### "App can't be opened"

**Symptoms:** macOS blocks app from launching

**Solutions:**
1. Right-click app → Open
2. Or allow in System Preferences → Security & Privacy
3. For development: Disable Gatekeeper (not recommended)

#### Code signing errors

**Symptoms:** Build fails with code signing errors

**Solutions:**
1. Sign the app bundle:
   ```bash
   codesign --force --deep --sign - build/DockerBar.app
   ```
2. Or disable signing for development

### Performance Issues

#### High CPU usage

**Symptoms:** DockerBar using excessive CPU

**Solutions:**
1. Check refresh interval (default 10 seconds)
2. Reduce number of containers
3. Check Docker daemon performance

#### Memory leaks

**Symptoms:** Memory usage grows over time

**Solutions:**
1. Restart DockerBar
2. Check for container leaks
3. Report issue on GitHub

## Debug Mode

Enable debug logging:

```bash
export DOCKERBAR_DEBUG=1
./Scripts/run-source-macos.sh
```

Check logs in Console.app:
1. Open Console.app
2. Search for "DockerBar"
3. Filter for "Process: DockerBar"

## Getting Help

If none of these solutions work:

1. Check [FAQ.md](FAQ.md) for common questions
2. Search existing [GitHub Issues](https://github.com/sanchez314c/docker-duck/issues)
3. [Create a new issue](https://github.com/sanchez314c/docker-duck/issues/new) with:
   - macOS version
   - Docker Desktop version
   - Error messages
   - Steps to reproduce

---

*Last Updated: 2026-02-07*
