# Security Policy

## Supported Versions

| Version | Supported |
|---------|-----------|
| 1.0.x   | Yes       |
| < 1.0   | No        |

## Security Considerations

DockerBar interacts directly with the Docker daemon via the Docker CLI at `/usr/local/bin/docker`. Understanding the security model:

- **No root access**: DockerBar runs as the current user and requires only user-level Docker CLI access.
- **No network exposure**: All Docker communication is via subprocess execution of the local Docker CLI, not network sockets.
- **No credential storage**: DockerBar stores no credentials, tokens, or sensitive data.
- **No daemon socket access**: The app does not connect directly to `/var/run/docker.sock`. All commands go through `docker` CLI binary.
- **Process isolation**: Each Docker command runs as a subprocess (`Process`) with explicit arguments — no shell interpolation or command injection.

## Docker Permission Requirements

DockerBar needs your user account to have permission to run Docker CLI commands. If you installed Docker Desktop for Mac, this is configured automatically.

To verify:
```bash
docker ps
```

If this fails, check Docker Desktop permissions in System Settings.

## Reporting Vulnerabilities

If you discover a security vulnerability, please report it through GitHub's private vulnerability reporting:

1. Go to https://github.com/sanchez314c/docker-duck/security/advisories/new
2. Describe the vulnerability, affected version, and reproduction steps
3. We will respond within 5 business days

Please do not open public GitHub Issues for security vulnerabilities until a fix is available.

## Scope

This policy applies to the DockerBar application (`Sources/DockerBar/`) and the DockerCLI library (`DockerCLI/`).

---

*Maintained by J. Michaels — https://github.com/sanchez314c*
