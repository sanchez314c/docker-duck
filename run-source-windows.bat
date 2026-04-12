@echo off
REM DockerBar - Windows Source Runner
REM NOTE: DockerBar is a macOS-only application (SwiftUI + AppKit)
REM This script exists for completeness but cannot build/run on Windows.

echo.
echo DockerBar is a macOS-only application.
echo.
echo It uses SwiftUI, AppKit, and NSStatusItem which are Apple-only frameworks.
echo This app cannot be built or run on Windows.
echo.
echo To build on macOS:
echo   ./Scripts/run-source-macos.sh
echo.
echo Or with Swift Package Manager:
echo   swift build
echo   swift run DockerBar
echo.
pause
exit /b 1
