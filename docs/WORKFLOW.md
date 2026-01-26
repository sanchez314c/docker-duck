# Development Workflow

## Environment Setup

```bash
git clone https://github.com/sanchez314c/docker-duck.git
cd docker-duck
./Scripts/run-source-macos.sh
```

## Branching Strategy

| Branch | Purpose |
|--------|---------|
| `main` | Production-ready code |
| `develop` | Integration branch for features |
| `feature/*` | New features |
| `fix/*` | Bug fixes |
| `docs/*` | Documentation updates |
| `refactor/*` | Code refactoring |

## Feature Development

```bash
# Start from develop
git checkout develop
git pull origin develop
git checkout -b feature/my-feature

# Build and test
swift build
swift test
./Scripts/run-source-macos.sh

# Commit
git add .
git commit -m "feat: add my feature"

# Push and PR
git push origin feature/my-feature
```

## Commit Conventions

Format: `<type>(<scope>): <description>`

| Type | Purpose |
|------|---------|
| `feat` | New feature |
| `fix` | Bug fix |
| `docs` | Documentation |
| `refactor` | Code refactoring |
| `test` | Tests |
| `chore` | Build, tooling |

Examples:
```
feat(menu): add refresh button to container list
fix(docker): handle connection timeout gracefully
docs(readme): update installation instructions
refactor(cli): extract DockerCLI to separate module
```

## Testing

### Unit Tests
```bash
swift test
```

### Manual Testing
```bash
./Scripts/run-source-macos.sh
```

### Debug Mode
```bash
DOCKERBAR_DEBUG=1 ./Scripts/run-source-macos.sh
```

### Test Checklist

- [ ] `swift build` succeeds
- [ ] `swift test` passes
- [ ] App launches in menu bar
- [ ] Containers list populates
- [ ] Start/stop/restart/kill actions work
- [ ] Error handling works (try with Docker stopped)
- [ ] Auto-refresh updates status

## CI/CD Pipeline

GitHub Actions runs on every push and PR to `main`/`develop`:

1. **Build** -- `swift build -c release` on macOS runner
2. **Test** -- `swift test` with code coverage via llvm-cov
3. **Lint** -- SwiftLint with `--strict` flag
4. **Security** -- Grep for hardcoded secrets, check unsafe imports, `swift package audit`
5. **Artifacts** -- Upload DockerBar.app bundle (30-day retention)

## Release Process

```bash
# 1. Update version
# Edit Package.swift, Resources/Info.plist

# 2. Update CHANGELOG.md

# 3. Commit and tag
git commit -m "chore: bump version to X.Y.Z"
git tag vX.Y.Z

# 4. Build distribution
./Scripts/deploy.sh X.Y.Z

# 5. Push (triggers release workflow)
git push origin main --tags
```

Output: DMG installer, ZIP archive, GitHub Release.

## Code Review

- All PRs require review before merge
- Squash merge to keep history clean
- Delete feature branch after merge
- Check that CI passes before approving

## Code Style

- Follow [Swift API Design Guidelines](https://swift.org/documentation/api-design-guidelines/)
- Use SwiftUI for all UI components
- Prefer `async/await` over callbacks
- Use typed errors (DockerError) over generic Error
- Keep views small and composable

---
*Updated: 2026-03-13*
