import Foundation

public actor DockerService {
    public static let shared = DockerService()

    private let processExecutor: ProcessExecutor
    private let timeout: TimeInterval = 30.0
    private let dockerPath = "/usr/local/bin/docker"

    private init(processExecutor: ProcessExecutor = DefaultProcessExecutor()) {
        self.processExecutor = processExecutor
    }

    // MARK: - Input Validation

    /// Validates that a container ID/name contains only safe characters.
    /// Docker container IDs are hex strings; names match [a-zA-Z0-9][a-zA-Z0-9_.-]*
    /// Retained as defense-in-depth even though argument arrays prevent injection.
    private func sanitizedId(_ id: String) throws -> String {
        let allowed = CharacterSet.alphanumerics.union(CharacterSet(charactersIn: "_.-/"))
        guard !id.isEmpty,
              id.unicodeScalars.allSatisfy({ allowed.contains($0) }) else {
            throw DockerError.invalidOutput("Invalid container identifier: \(id)")
        }
        return id
    }

    // MARK: - Container Actions

    public func startContainer(id: String) async throws {
        guard try await isDockerRunning() else {
            throw DockerError.daemonNotRunning
        }

        let safeId = try sanitizedId(id)
        let arguments = ["start", safeId]
        let result = try await executeCommand(arguments)

        if result.exitCode == 0 {
            ErrorReporter.shared.reportSuccess("Container '\(id)' started successfully")
        } else {
            throw DockerError.from(commandOutput: result.output, exitCode: result.exitCode, command: commandString(arguments))
        }
    }

    public func stopContainer(id: String) async throws {
        guard try await isDockerRunning() else {
            throw DockerError.daemonNotRunning
        }

        let safeId = try sanitizedId(id)
        let arguments = ["stop", safeId]
        let result = try await executeCommand(arguments)

        if result.exitCode == 0 {
            ErrorReporter.shared.reportSuccess("Container '\(id)' stopped successfully")
        } else {
            throw DockerError.from(commandOutput: result.output, exitCode: result.exitCode, command: commandString(arguments))
        }
    }

    public func restartContainer(id: String) async throws {
        guard try await isDockerRunning() else {
            throw DockerError.daemonNotRunning
        }

        let safeId = try sanitizedId(id)
        let arguments = ["restart", safeId]
        let result = try await executeCommand(arguments)

        if result.exitCode == 0 {
            ErrorReporter.shared.reportSuccess("Container '\(id)' restarted successfully")
        } else {
            throw DockerError.from(commandOutput: result.output, exitCode: result.exitCode, command: commandString(arguments))
        }
    }

    public func killContainer(id: String) async throws {
        guard try await isDockerRunning() else {
            throw DockerError.daemonNotRunning
        }

        let safeId = try sanitizedId(id)
        let arguments = ["kill", safeId]
        let result = try await executeCommand(arguments)

        if result.exitCode == 0 {
            ErrorReporter.shared.reportSuccess("Container '\(id)' killed successfully")
        } else {
            throw DockerError.from(commandOutput: result.output, exitCode: result.exitCode, command: commandString(arguments))
        }
    }

    // MARK: - Container Information

    public func getContainers() async throws -> [Container] {
        guard try await isDockerRunning() else {
            throw DockerError.daemonNotRunning
        }

        let arguments = ["ps", "-a", "--format", "{{json .}}"]
        let result = try await executeCommand(arguments)

        guard result.exitCode == 0 else {
            throw DockerError.from(commandOutput: result.output, exitCode: result.exitCode, command: commandString(arguments))
        }

        return parseContainersJSON(from: result.output)
    }

    public func getContainer(id: String) async throws -> Container? {
        let containers = try await getContainers()
        return containers.first { $0.id.hasPrefix(id) || $0.name == id }
    }

    // MARK: - Docker Status

    public func isDockerRunning() async throws -> Bool {
        let result = try await executeCommand(["info"])
        return result.exitCode == 0
    }

    public func getDockerVersion() async throws -> String {
        let arguments = ["--version"]
        let result = try await executeCommand(arguments)

        guard result.exitCode == 0 else {
            throw DockerError.from(commandOutput: result.output, exitCode: result.exitCode, command: commandString(arguments))
        }

        return result.output.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    // MARK: - Private Methods

    private func executeCommand(_ arguments: [String]) async throws -> ProcessResult {
        return try await processExecutor.execute(executablePath: dockerPath, arguments: arguments, timeout: timeout)
    }

    /// Constructs a display string from arguments for error messages only.
    private func commandString(_ arguments: [String]) -> String {
        return "docker " + arguments.joined(separator: " ")
    }

    private func parseContainersJSON(from output: String) -> [Container] {
        guard !output.isEmpty else { return [] }

        let lines = output.components(separatedBy: .newlines)
            .filter { !$0.isEmpty }

        return lines.compactMap { line in
            guard let data = line.data(using: .utf8),
                  let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
                return nil
            }

            let id = json["ID"] as? String ?? ""
            let name = json["Names"] as? String ?? ""
            let image = json["Image"] as? String ?? ""
            let statusStr = json["Status"] as? String ?? ""
            let portsStr = json["Ports"] as? String ?? ""

            let state = parseState(from: statusStr)
            let portList = parsePorts(from: portsStr)

            return Container(
                id: id,
                name: name,
                image: image,
                status: statusStr,
                state: state,
                ports: portList
            )
        }
    }

    private func parseState(from status: String) -> ContainerState {
        let lowercaseStatus = status.lowercased()

        if lowercaseStatus.contains("up") {
            return .running
        } else if lowercaseStatus.contains("exited") {
            return .exited
        } else if lowercaseStatus.contains("paused") {
            return .paused
        } else if lowercaseStatus.contains("restarting") {
            return .restarting
        } else if lowercaseStatus.contains("removing") {
            return .removing
        } else if lowercaseStatus.contains("dead") {
            return .dead
        } else if lowercaseStatus.contains("created") {
            return .created
        }

        return .exited // Default fallback
    }

    private func parsePorts(from ports: String) -> [String] {
        guard !ports.isEmpty && ports != "<nil>" else { return [] }

        return ports.components(separatedBy: ",")
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
    }
}

// MARK: - Process Execution Protocol

public protocol ProcessExecutor {
    func execute(executablePath: String, arguments: [String], timeout: TimeInterval) async throws -> ProcessResult
}

public struct ProcessResult {
    public let output: String
    public let error: String
    public let exitCode: Int32

    public init(output: String, error: String, exitCode: Int32) {
        self.output = output
        self.error = error
        self.exitCode = exitCode
    }
}

public class DefaultProcessExecutor: ProcessExecutor {
    public init() {}

    public func execute(executablePath: String, arguments: [String], timeout: TimeInterval) async throws -> ProcessResult {
        return try await withCheckedThrowingContinuation { continuation in
            let task = Process()
            let pipe = Pipe()
            let errorPipe = Pipe()

            task.executableURL = URL(fileURLWithPath: executablePath)
            task.arguments = arguments
            task.standardOutput = pipe
            task.standardError = errorPipe

            let outputData = NSMutableData()
            let errorData = NSMutableData()

            // Lock and flag to prevent double-resume of the continuation
            var hasResumed = false
            let lock = NSLock()

            pipe.fileHandleForReading.readabilityHandler = { handle in
                let data = handle.availableData
                if data.isEmpty {
                    pipe.fileHandleForReading.readabilityHandler = nil
                } else {
                    outputData.append(data)
                }
            }

            errorPipe.fileHandleForReading.readabilityHandler = { handle in
                let data = handle.availableData
                if data.isEmpty {
                    errorPipe.fileHandleForReading.readabilityHandler = nil
                } else {
                    errorData.append(data)
                }
            }

            // Set up timeout work item so it can be cancelled from terminationHandler
            let timeoutWorkItem = DispatchWorkItem {
                lock.lock()
                guard !hasResumed else { lock.unlock(); return }
                hasResumed = true
                lock.unlock()

                if task.isRunning {
                    task.terminate()
                }
                continuation.resume(throwing: DockerError.timeoutError)
            }

            task.terminationHandler = { process in
                // Cancel the timeout since the process finished naturally
                timeoutWorkItem.cancel()

                lock.lock()
                guard !hasResumed else { lock.unlock(); return }
                hasResumed = true
                lock.unlock()

                let output = String(data: outputData as Data, encoding: .utf8) ?? ""
                let error = String(data: errorData as Data, encoding: .utf8) ?? ""
                let result = ProcessResult(output: output, error: error, exitCode: process.terminationStatus)
                continuation.resume(returning: result)
            }

            do {
                try task.run()
                DispatchQueue.global().asyncAfter(deadline: .now() + timeout, execute: timeoutWorkItem)
            } catch {
                // Process failed to launch - guard against terminationHandler having fired
                lock.lock()
                guard !hasResumed else { lock.unlock(); return }
                hasResumed = true
                lock.unlock()

                timeoutWorkItem.cancel()
                continuation.resume(throwing: DockerError.unknownError(error.localizedDescription))
            }
        }
    }
}

// MARK: - Docker Error Extension

extension DockerError {
    static func from(commandOutput: String, exitCode: Int32, command: String) -> DockerError {
        if commandOutput.contains("Cannot connect to the Docker daemon") {
            return .daemonNotRunning
        } else if commandOutput.contains("permission denied") {
            return .permissionDenied
        } else if commandOutput.contains("No such container") {
            return .containerNotFound(extractContainerName(from: commandOutput))
        } else if commandOutput.contains("No such image") {
            return .imageNotFound(extractImageName(from: commandOutput))
        } else if commandOutput.contains("timeout") {
            return .timeoutError
        } else if exitCode != 0 {
            return .commandFailed(command, exitCode)
        } else {
            return .unknownError(commandOutput)
        }
    }

    private static func extractContainerName(from output: String) -> String {
        let pattern = "No such container:?\\s*([\\w\\-_.]+)"
        if let regex = try? NSRegularExpression(pattern: pattern),
           let match = regex.firstMatch(in: output, range: NSRange(output.startIndex..., in: output)) {
            return (output as NSString).substring(with: match.range(at: 1))
        }
        return "unknown"
    }

    private static func extractImageName(from output: String) -> String {
        let pattern = "No such image:?\\s*([\\w\\-_./:]+)"
        if let regex = try? NSRegularExpression(pattern: pattern),
           let match = regex.firstMatch(in: output, range: NSRange(output.startIndex..., in: output)) {
            return (output as NSString).substring(with: match.range(at: 1))
        }
        return "unknown"
    }
}
