# DockerDuck Development Commands

## Essential Commands

### Build & Test Commands
```bash
# Navigate to project directory
cd "/Users/user/Desktop/DockerDuck"

# Build DockerCLI package
cd DockerCLI && swift build

# Run all tests
cd DockerCLI && swift test

# Run specific test
cd DockerCLI && swift test --filter BasicDockerCLITests

# Build for release
cd DockerCLI && swift build -c release

# Clean build artifacts
cd DockerCLI && swift package clean
```

### Project Management Commands
```bash
# Initialize Git repository (if not done)
git init

# Check Git status
git status

# Create feature branch
git checkout -b feature/new-feature

# Add all changes
git add .

# Commit with conventional message
git commit -m "feat: add new container management feature"

# Push to remote
git push origin feature/new-feature
```

### Docker Commands (for testing)
```bash
# Check Docker daemon status
docker info

# List containers
docker ps -a

# Test container
docker run --name test-container alpine echo "Hello World"

# Remove test container
docker rm test-container
```

### System Commands
```bash
# Check Swift version
swift --version

# List available Swift packages
swift package list-dependencies

# Show package dump
swift package dump-package

# Check system info
system_profiler SPSoftwareDataType

# Monitor resources
top -pid $$

# Find files
find . -name "*.swift" -type f

# Search in files
grep -r "function" Sources/
```

## Development Workflow Commands

### Daily Development
```bash
# 1. Navigate to project
cd "/Users/user/Desktop/DockerDuck"

# 2. Pull latest changes
git pull origin main

# 3. Create/update feature branch
git checkout -b feature/current-work

# 4. Make changes and test
cd DockerCLI && swift build && swift test

# 5. Run manual tests
./.build/release/DockerCLITest

# 6. Commit changes
git add . && git commit -m "feat: implement new feature"

# 7. Push and create PR
git push origin feature/current-work
```

### Testing Commands
```bash
# Run all tests with verbose output
cd DockerCLI && swift test --verbose

# Run specific test class
cd DockerCLI && swift test --filter BasicDockerCLITests

# Run tests with code coverage
cd DockerCLI && swift test --enable-code-coverage

# Generate test report
cd DockerCLI && swift test --output html
```

### Debugging Commands
```bash
# Build with debug symbols
cd DockerCLI && swift build -c debug

# Run with lldb debugger
lldb .build/debug/DockerCLITest

# Check memory usage
leaks --atExit -- .build/debug/DockerCLITest

# Profile with Instruments
xcrun xctrace record --template "Time Profiler" .build/release/DockerCLITest
```

## Project-Specific Commands

### DockerCLI Package
```bash
# Test Docker CLI functionality
cd DockerCLI && swift run DockerCLITest

# Test specific Docker command
cd DockerCLI && swift run DockerCLITest <<< "1"

# Validate package structure
cd DockerCLI && swift package validate

# Generate documentation
cd DockerCLI && swift package generate-documentation
```

### DockerBar Application
```bash
# Build Xcode project
xcodebuild -project DockerBar.xcodeproj -scheme DockerBar build

# Run application
open -a DockerBar.app

# Test with simulator
xcodebuild test -project DockerBar.xcodeproj -scheme DockerBar -destination 'platform=macOS'
```

## Environment Setup Commands

### Swift Environment
```bash
# Check Conda environment
conda info

# Activate base environment (if needed)
conda activate base

# Install Swift tools (if needed)
brew install swift

# Check Swift Package Manager
swift package --version
```

### Docker Environment
```bash
# Start Docker Desktop
open -a Docker

# Check Docker daemon
docker version

# Test Docker access
docker run hello-world
```

## Troubleshooting Commands

### Build Issues
```bash
# Clean build completely
cd DockerCLI && rm -rf .build && swift build

# Check package dependencies
cd DockerCLI && swift package show-dependencies

# Resolve package issues
cd DockerCLI && swift package resolve
```

### Test Failures
```bash
# Run tests with detailed output
cd DockerCLI && swift test --verbose

# Run specific failing test
cd DockerCLI && swift test --filter testFailingTest

# Check test logs
cd DockerCLI && swift test --output-path test-results
```

### Docker Issues
```bash
# Check Docker daemon status
docker info

# Restart Docker Desktop
osascript -e 'tell application "Docker Desktop" to quit'
open -a Docker

# Check Docker permissions
ls -la /var/run/docker.sock
```

## Performance Monitoring
```bash
# Monitor CPU usage
top -pid $(pgrep -f DockerCLI)

# Check memory usage
ps aux | grep DockerCLI

# Profile application
time swift test

# Monitor disk usage
du -sh .build/
```

## Integration Commands
```bash
# Test DockerCLI integration
cd DockerCLI && swift run DockerCLITest <<< "1"

# Validate Docker connectivity
cd DockerCLI && swift -c "import DockerCLI; let docker = DockerCLI(); print(docker.executablePath)"

# Test error handling
cd DockerCLI && swift test --filter testErrorReporter
```