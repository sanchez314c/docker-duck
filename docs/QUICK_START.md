# Quick Start

Get DockerBar running in under 5 minutes.

## Prerequisites

- macOS 12.0+ (Intel or Apple Silicon)
- Docker Desktop for Mac installed and running
- Xcode 15.0+ or Swift 6.0+ (for building from source)

## Steps

### 1. Clone

```bash
git clone https://github.com/sanchez314c/docker-duck.git
cd docker-duck
```

### 2. Build and Run

```bash
./Scripts/run-source-macos.sh
```

### 3. Use It

Look for the whale icon (🐳) in your menu bar. Click it.

You should see a list of all your Docker containers with color-coded status:
- **Green** -- running
- **Red** -- exited
- **Orange** -- paused
- **Gray** -- created/other

### 4. Manage Containers

Click the action buttons next to any container:
- **Start** -- boot a stopped container
- **Stop** -- gracefully stop a running container
- **Restart** -- stop and start again
- **Kill** -- force stop immediately

The list auto-refreshes every 10 seconds, or hit the refresh button manually.

## If Something Goes Wrong

**No containers showing?**
Make sure Docker Desktop is running: `docker ps` in terminal.

**Build fails?**
Install Xcode CLI tools: `xcode-select --install`

**Can't find the app?**
It's a menu bar app (no dock icon). Look for the 🐳 in your menu bar, top-right of screen.

## Next Steps

- [Full installation guide](INSTALLATION.md) -- download releases, auto-start setup
- [Development setup](DEVELOPMENT.md) -- contribute to the project
- [Architecture overview](ARCHITECTURE.md) -- how it works under the hood

---
*Updated: 2026-03-13*
