# FAQ

## General Questions

### What is DockerBar?

DockerBar is a native macOS menu bar application that provides quick access to Docker container management without opening the Docker Desktop dashboard.

### Does it replace Docker Desktop?

No. DockerBar requires Docker Desktop to be running and communicates with the Docker Engine API.

## Installation & Setup

### Why won't the app start?

DockerBar requires Docker Desktop to be running. Make sure Docker Desktop is launched before using DockerBar.

### How do I enable autostart?

Run the install script: `./dist/install.sh` or manually copy the launchd agent to `~/Library/LaunchAgents/` and load it.

## Usage

### How do I start a container?

Click on the DockerBar icon in the menu bar, find the container you want to start, and click the "Start" button.

### How do I view container logs?

Click on a container row to expand it and view logs. Use the refresh button to update logs.

### Can I execute commands in containers?

Not currently. This feature is planned for a future release.

## Troubleshooting

### "Cannot connect to Docker" error

- Verify Docker Desktop is running
- Check `/var/run/docker.sock` exists and has correct permissions
- Try restarting Docker Desktop

### App crashes on launch

- Check Console.app for crash logs
- Ensure you're running macOS 11.0 or later
- Try building from source with latest Xcode

## Development

### How do I build from source?

Open `DockerBar.xcodeproj` in Xcode and press ⌘R to build and run.

### What's the architecture?

See [ARCHITECTURE.md](ARCHITECTURE.md) for system design details.

---

*Last updated:* 2025-12-25
