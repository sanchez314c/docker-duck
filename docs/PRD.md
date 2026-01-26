# Product Requirements Document

## Overview

**Product:** DockerBar
**Repository:** docker-duck
**Author:** J. Michaels (sanchez314c)

## What This Is

A lightweight macOS menu bar app that lets you see and control Docker containers without opening a terminal or Docker Desktop. Click the whale, see your containers, start/stop them. That's it.

## Why It Exists

Docker Desktop is heavy. Opening a terminal to type `docker ps` and `docker stop` gets old. DockerBar gives you a quick glance at what's running and one-click control, always accessible from the menu bar.

## Target Users

- Developers who run Docker containers daily
- Anyone who wants quick container management without Docker Desktop's overhead
- macOS users (Intel and Apple Silicon)

## Core Features (Shipped)

| Feature | Priority | Status |
|---------|----------|--------|
| Menu bar icon with popover UI | P0 | Done |
| List all containers (running + stopped) | P0 | Done |
| Color-coded status indicators | P0 | Done |
| Start/stop/restart/kill actions | P0 | Done |
| Auto-refresh (10 second interval) | P1 | Done |
| Universal binary (Intel + ARM) | P1 | Done |
| No dock icon (pure menu bar utility) | P1 | Done |
| Error handling (daemon down, CLI missing) | P1 | Done |
| Auto-start via launchd | P2 | Done |
| DockerCLI reusable Swift library | P2 | Done |
| DMG/ZIP distribution packaging | P2 | Done |
| GitHub Actions CI/CD | P2 | Done |

## Planned Features

| Feature | Priority | Status |
|---------|----------|--------|
| Container search and filtering | P1 | Planned |
| Resource monitoring (CPU, memory) | P1 | Planned |
| Docker image management UI | P2 | Planned |
| Batch operations (select multiple) | P2 | Planned |
| Container status change notifications | P2 | Planned |
| Docker Compose integration | P2 | Planned |
| User preferences panel | P3 | Planned |
| Light/dark theme support | P3 | Planned |
| VoiceOver accessibility | P3 | Planned |
| Multi-language localization | P3 | Planned |

## Non-Goals

- **Not a Docker Desktop replacement.** No image building, no Kubernetes, no volume browser.
- **Not cross-platform.** macOS only. Uses native AppKit/SwiftUI.
- **Not a Docker Compose manager.** Single container operations only (Compose support is a future feature).
- **Not a monitoring dashboard.** Shows status, not resource graphs or logs.

## Success Criteria

- App launches and shows containers within 2 seconds
- Container actions execute within 1 second
- Zero external dependencies (Apple frameworks only)
- Runs on macOS 12.0+ on both Intel and Apple Silicon
- Binary size under 10MB

## Technical Constraints

- Must use Docker CLI (`/usr/local/bin/docker`), not Docker socket
- Must run as menu bar utility (LSUIElement)
- Must support Universal Binary
- No third-party Swift packages

---
*Updated: 2026-03-13*
