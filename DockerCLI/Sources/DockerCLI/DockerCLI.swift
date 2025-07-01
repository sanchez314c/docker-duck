import Foundation
import SwiftUI
import Combine



// MARK: - Data Models

public struct DockerContainer: Codable, Identifiable {
    public let id: String
    public let name: String
    public let image: String
    public let status: String
    public let ports: [String]
    public let created: Date
    public let state: ContainerState
    
    public enum ContainerState: String, Codable {
        case running = "running"
        case exited = "exited"
        case paused = "paused"
        case restarting = "restarting"
        case removing = "removing"
        case dead = "dead"
        case created = "created"
    }
    
    public init(id: String, name: String, image: String, status: String, ports: [String], created: Date, state: ContainerState) {
        self.id = id
        self.name = name
        self.image = image
        self.status = status
        self.ports = ports
        self.created = created
        self.state = state
    }
}

public struct DockerImage: Codable, Identifiable {
    public let id: String
    public let repository: String
    public let tag: String
    public let size: Int64
    public let created: Date
    
    public init(id: String, repository: String, tag: String, size: Int64, created: Date) {
        self.id = id
        self.repository = repository
        self.tag = tag
        self.size = size
        self.created = created
    }
}

public struct DockerVolume: Codable, Identifiable {
    public let id: String
    public let name: String
    public let driver: String
    public let mountpoint: String
    public let created: Date
    public let size: Int64?
    
    public init(id: String = UUID().uuidString, name: String, driver: String, mountpoint: String, created: Date, size: Int64? = nil) {
        self.id = id
        self.name = name
        self.driver = driver
        self.mountpoint = mountpoint
        self.created = created
        self.size = size
    }
}

public struct DockerNetwork: Codable, Identifiable {
    public let id: String
    public let name: String
    public let driver: String
    public let scope: String
    public let isInternal: Bool
    public let containers: [String]
    
    public init(id: String, name: String, driver: String, scope: String, isInternal: Bool, containers: [String]) {
        self.id = id
        self.name = name
        self.driver = driver
        self.scope = scope
        self.isInternal = isInternal
        self.containers = containers
    }
}

// MARK: - Command Execution Result

public struct DockerCommandResult {
    public let exitCode: Int32
    public let stdout: String
    public let stderr: String
    public let success: Bool
    
    public init(exitCode: Int32, stdout: String, stderr: String) {
        self.exitCode = exitCode
        self.stdout = stdout
        self.stderr = stderr
        self.success = exitCode == 0
    }
}

// MARK: - Main Docker CLI Wrapper

public final class DockerCLI: @unchecked Sendable {
    
    // MARK: - Properties
    
    public let executablePath: String
    public let timeout: TimeInterval
    
    private let processQueue = DispatchQueue(label: "com.dockercli.process", qos: .userInitiated)
    
    // MARK: - Initialization

    public init(executablePath: String = DockerCLI.findDockerExecutable(), timeout: TimeInterval = 30.0) {
        self.executablePath = executablePath
        self.timeout = timeout
    }

    private static func findDockerExecutable() -> String {
        let commonPaths = [
            "/usr/local/bin/docker",
            "/opt/homebrew/bin/docker",
            "/usr/bin/docker",
            "/snap/bin/docker"
        ]
        for path in commonPaths {
            if FileManager.default.isExecutableFile(atPath: path) {
                return path
            }
        }
        return "/usr/local/bin/docker"
    }
    
    // MARK: - Private Methods
    
    private func executeCommand(arguments: [String]) async throws -> DockerCommandResult {
        return try await withCheckedThrowingContinuation { continuation in
            processQueue.async {
                let process = Process()
                process.executableURL = URL(fileURLWithPath: self.executablePath)
                process.arguments = arguments
                
                let stdoutPipe = Pipe()
                let stderrPipe = Pipe()
                process.standardOutput = stdoutPipe
                process.standardError = stderrPipe
                
                do {
                    try process.run()
                    
                    let timeoutTask = DispatchWorkItem {
                        if process.isRunning {
                            process.terminate()
                            // Report timeout error
                            ErrorReporter.shared.report(.timeoutError)
                        }
                    }
                    
                    DispatchQueue.global().asyncAfter(deadline: .now() + self.timeout, execute: timeoutTask)
                    
                    process.waitUntilExit()
                    timeoutTask.cancel()
                    
                    let stdoutData = stdoutPipe.fileHandleForReading.readDataToEndOfFile()
                    let stderrData = stderrPipe.fileHandleForReading.readDataToEndOfFile()
                    
                    let stdout = String(data: stdoutData, encoding: .utf8) ?? ""
                    let stderr = String(data: stderrData, encoding: .utf8) ?? ""
                    
                    let result = DockerCommandResult(
                        exitCode: process.terminationStatus,
                        stdout: stdout,
                        stderr: stderr
                    )
                    
                    // Enhanced error handling and reporting
                    if !result.success {
                        let error = self.parseDockerError(
                            commandOutput: stderr.isEmpty ? stdout : stderr,
                            exitCode: result.exitCode,
                            command: "docker \(arguments.joined(separator: " "))"
                        )
                        ErrorReporter.shared.report(error)
                    }
                    
                    continuation.resume(returning: result)
                    
                } catch {
                    let error = DockerError.unknownError("Docker command not found: \(error.localizedDescription)")
                    ErrorReporter.shared.report(error)
                    continuation.resume(throwing: error)
                }
            }
        }
    }
    
    private func parseJSON<T: Codable>(data: String, type: T.Type) throws -> T {
        guard let jsonData = data.data(using: .utf8) else {
            throw DockerError.invalidOutput("Failed to convert output to UTF-8")
        }
        
        do {
            return try JSONDecoder().decode(type, from: jsonData)
        } catch {
            throw DockerError.invalidOutput("JSON parsing failed: \(error.localizedDescription)")
        }
    }
    
    private func parseDate(from dateString: String) -> Date {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withFullDate, .withTime, .withDashSeparatorInDate]
        if let date = formatter.date(from: dateString) {
            return date
        }
        ErrorReporter.shared.reportWarning("Failed to parse date string: '\(dateString)', falling back to current date")
        return Date()
    }
    
    private func parseDockerError(commandOutput: String, exitCode: Int32, command: String) -> DockerError {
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
            return .commandFailed(String(command.prefix(200)), exitCode)
        } else {
            return .unknownError(String(commandOutput.prefix(200)))
        }
    }
    
    private func extractContainerName(from output: String) -> String {
        let pattern = "No such container:?\\s*([\\w\\-_.]+)"
        if let regex = try? NSRegularExpression(pattern: pattern),
           let match = regex.firstMatch(in: output, range: NSRange(output.startIndex..., in: output)) {
            return (output as NSString).substring(with: match.range(at: 1))
        }
        return "unknown"
    }
    
    private func extractImageName(from output: String) -> String {
        let pattern = "No such image:?\\s*([\\w\\-_./:]+)"
        if let regex = try? NSRegularExpression(pattern: pattern),
           let match = regex.firstMatch(in: output, range: NSRange(output.startIndex..., in: output)) {
            return (output as NSString).substring(with: match.range(at: 1))
        }
        return "unknown"
    }
    
    // MARK: - Container Management
    
    /// List all containers
    public func listContainers(all: Bool = false) async throws -> [DockerContainer] {
        var arguments = ["ps", "--format", "{{json .}}"]
        if all {
            arguments.append("--all")
        }
        
        let result = try await executeCommand(arguments: arguments)
        
        guard result.success else {
            throw DockerError.executionFailed(Int(result.exitCode), result.stderr)
        }
        
        let lines = result.stdout.components(separatedBy: .newlines).filter { !$0.isEmpty }
        var containers: [DockerContainer] = []
        
        for line in lines {
            do {
                let containerData = try parseJSON(data: line, type: ContainerJSONResponse.self)
                let container = DockerContainer(
                    id: containerData.ID,
                    name: containerData.Names,
                    image: containerData.Image,
                    status: containerData.Status,
                    ports: containerData.Ports.components(separatedBy: ", ").filter { !$0.isEmpty },
                    created: parseDate(from: containerData.CreatedAt),
                    state: DockerContainer.ContainerState(rawValue: containerData.State) ?? .created
                )
                containers.append(container)
            } catch {
                // Skip invalid entries but continue processing
                continue
            }
        }
        
        return containers
    }
    
    /// Get detailed information about a specific container
    public func inspectContainer(idOrName: String) async throws -> DockerContainer {
        let result = try await executeCommand(arguments: ["inspect", idOrName])
        
        guard result.success else {
            if result.stderr.contains("No such object") {
                throw DockerError.containerNotFound(idOrName)
            }
            throw DockerError.executionFailed(Int(result.exitCode), result.stderr)
        }
        
        let inspectData = try parseJSON(data: result.stdout, type: [ContainerInspectResponse].self)
        guard let containerInfo = inspectData.first else {
            throw DockerError.containerNotFound(idOrName)
        }
        
        let portMappings = containerInfo.NetworkSettings.Ports?.compactMap { (key, value) -> String? in
            guard let hostPort = value.first?.HostPort else { return nil }
            return "\(key):\(hostPort)"
        } ?? []
        
        return DockerContainer(
            id: containerInfo.Id,
            name: containerInfo.Name.replacingOccurrences(of: "/", with: ""),
            image: containerInfo.Config.Image,
            status: containerInfo.State.Status,
            ports: portMappings,
            created: parseDate(from: containerInfo.Created),
            state: DockerContainer.ContainerState(rawValue: containerInfo.State.Status) ?? .created
        )
    }
    
    /// Start a container
    public func startContainer(idOrName: String) async throws {
        let result = try await executeCommand(arguments: ["start", idOrName])
        
        guard result.success else {
            if result.stderr.contains("No such container") {
                throw DockerError.containerNotFound(idOrName)
            }
            throw DockerError.executionFailed(Int(result.exitCode), result.stderr)
        }
    }
    
    /// Stop a container
    public func stopContainer(idOrName: String, timeout: Int32 = 10) async throws {
        let result = try await executeCommand(arguments: ["stop", "-t", "\(timeout)", idOrName])
        
        guard result.success else {
            if result.stderr.contains("No such container") {
                throw DockerError.containerNotFound(idOrName)
            }
            throw DockerError.executionFailed(Int(result.exitCode), result.stderr)
        }
    }
    
    /// Restart a container
    public func restartContainer(idOrName: String, timeout: Int32 = 10) async throws {
        let result = try await executeCommand(arguments: ["restart", "-t", "\(timeout)", idOrName])
        
        guard result.success else {
            if result.stderr.contains("No such container") {
                throw DockerError.containerNotFound(idOrName)
            }
            throw DockerError.executionFailed(Int(result.exitCode), result.stderr)
        }
    }
    
    /// Remove a container
    public func removeContainer(idOrName: String, force: Bool = false, volumes: Bool = false) async throws {
        var arguments = ["rm"]
        if force { arguments.append("-f") }
        if volumes { arguments.append("-v") }
        arguments.append(idOrName)
        
        let result = try await executeCommand(arguments: arguments)
        
        guard result.success else {
            if result.stderr.contains("No such container") {
                throw DockerError.containerNotFound(idOrName)
            }
            throw DockerError.executionFailed(Int(result.exitCode), result.stderr)
        }
    }
    
    /// Create a new container
    public func createContainer(image: String, name: String? = nil, ports: [String: String] = [:], environment: [String] = [], volumes: [String] = []) async throws -> String {
        var arguments = ["create"]
        
        if let name = name {
            arguments.append(contentsOf: ["--name", name])
        }
        
        for (containerPort, hostPort) in ports {
            arguments.append(contentsOf: ["-p", "\(containerPort):\(hostPort)"])
        }
        
        for env in environment {
            arguments.append(contentsOf: ["-e", env])
        }
        
        for volume in volumes {
            arguments.append(contentsOf: ["-v", volume])
        }
        
        arguments.append(image)
        
        let result = try await executeCommand(arguments: arguments)
        
        guard result.success else {
            throw DockerError.executionFailed(Int(result.exitCode), result.stderr)
        }
        
        return result.stdout.trimmingCharacters(in: .whitespacesAndNewlines)
    }
    
    // MARK: - Image Management
    
    /// List all images
    public func listImages() async throws -> [DockerImage] {
        let result = try await executeCommand(arguments: ["images", "--format", "{{json .}}"])
        
        guard result.success else {
            throw DockerError.executionFailed(Int(result.exitCode), result.stderr)
        }
        
        let lines = result.stdout.components(separatedBy: .newlines).filter { !$0.isEmpty }
        var images: [DockerImage] = []
        
        for line in lines {
            do {
                let imageData = try parseJSON(data: line, type: ImageJSONResponse.self)
                let image = DockerImage(
                    id: imageData.ID,
                    repository: imageData.Repository,
                    tag: imageData.Tag,
                    size: Int64(imageData.Size) ?? 0,
                    created: parseDate(from: imageData.CreatedAt)
                )
                images.append(image)
            } catch {
                continue
            }
        }
        
        return images
    }
    
    /// Pull an image
    public func pullImage(image: String) async throws {
        let result = try await executeCommand(arguments: ["pull", image])
        
        guard result.success else {
            throw DockerError.executionFailed(Int(result.exitCode), result.stderr)
        }
    }
    
    /// Remove an image
    public func removeImage(image: String, force: Bool = false) async throws {
        let arguments = force ? ["rmi", "-f", image] : ["rmi", image]
        let result = try await executeCommand(arguments: arguments)
        
        guard result.success else {
            throw DockerError.executionFailed(Int(result.exitCode), result.stderr)
        }
    }
    
    // MARK: - Volume Management
    
    /// List all volumes
    public func listVolumes() async throws -> [DockerVolume] {
        let result = try await executeCommand(arguments: ["volume", "ls", "--format", "{{json .}}"])
        
        guard result.success else {
            throw DockerError.executionFailed(Int(result.exitCode), result.stderr)
        }
        
        let lines = result.stdout.components(separatedBy: .newlines).filter { !$0.isEmpty }
        var volumes: [DockerVolume] = []
        
        for line in lines {
            do {
                let volumeData = try parseJSON(data: line, type: VolumeJSONResponse.self)
                let volume = DockerVolume(
                    name: volumeData.Name,
                    driver: volumeData.Driver,
                    mountpoint: volumeData.Mountpoint,
                    created: parseDate(from: volumeData.CreatedAt)
                )
                volumes.append(volume)
            } catch {
                continue
            }
        }
        
        return volumes
    }
    
    /// Create a volume
    public func createVolume(name: String, driver: String = "local") async throws -> DockerVolume {
        let result = try await executeCommand(arguments: ["volume", "create", "--driver", driver, name])
        
        guard result.success else {
            throw DockerError.executionFailed(Int(result.exitCode), result.stderr)
        }
        
        return DockerVolume(
            name: name,
            driver: driver,
            mountpoint: "",
            created: Date()
        )
    }
    
    /// Remove a volume
    public func removeVolume(name: String, force: Bool = false) async throws {
        let arguments = force ? ["volume", "rm", "-f", name] : ["volume", "rm", name]
        let result = try await executeCommand(arguments: arguments)
        
        guard result.success else {
            throw DockerError.executionFailed(Int(result.exitCode), result.stderr)
        }
    }
    
    // MARK: - Network Management
    
    /// List all networks
    public func listNetworks() async throws -> [DockerNetwork] {
        let result = try await executeCommand(arguments: ["network", "ls", "--format", "{{json .}}"])
        
        guard result.success else {
            throw DockerError.executionFailed(Int(result.exitCode), result.stderr)
        }
        
        let lines = result.stdout.components(separatedBy: .newlines).filter { !$0.isEmpty }
        var networks: [DockerNetwork] = []
        
        for line in lines {
            do {
                let networkData = try parseJSON(data: line, type: NetworkJSONResponse.self)
                let network = DockerNetwork(
                    id: networkData.ID,
                    name: networkData.Name,
                    driver: networkData.Driver,
                    scope: networkData.Scope,
                    isInternal: networkData.Internal == "true",
                    containers: []
                )
                networks.append(network)
            } catch {
                continue
            }
        }
        
        return networks
    }
    
    /// Create a network
    public func createNetwork(name: String, driver: String = "bridge") async throws -> DockerNetwork {
        let result = try await executeCommand(arguments: ["network", "create", "--driver", driver, name])
        
        guard result.success else {
            throw DockerError.executionFailed(Int(result.exitCode), result.stderr)
        }
        
        let networkId = result.stdout.trimmingCharacters(in: .whitespacesAndNewlines)
        
        return DockerNetwork(
            id: networkId,
            name: name,
            driver: driver,
            scope: "local",
            isInternal: false,
            containers: []
        )
    }
    
    /// Remove a network
    public func removeNetwork(name: String) async throws {
        let result = try await executeCommand(arguments: ["network", "rm", name])
        
        guard result.success else {
            throw DockerError.executionFailed(Int(result.exitCode), result.stderr)
        }
    }
    
    // MARK: - System Information
    
    /// Get Docker system information
    public func systemInfo() async throws -> String {
        let result = try await executeCommand(arguments: ["info"])
        
        guard result.success else {
            throw DockerError.executionFailed(Int(result.exitCode), result.stderr)
        }
        
        return result.stdout
    }
    
    /// Get Docker version
    public func version() async throws -> String {
        let result = try await executeCommand(arguments: ["version", "--format", "{{json .}}"])
        
        guard result.success else {
            throw DockerError.executionFailed(Int(result.exitCode), result.stderr)
        }
        
        return result.stdout
    }
    
    /// Clean up unused Docker resources
    public func systemPrune(all: Bool = false, volumes: Bool = false) async throws -> String {
        var arguments = ["system", "prune", "-f"]
        if all { arguments.append("--all") }
        if volumes { arguments.append("--volumes") }
        
        let result = try await executeCommand(arguments: arguments)
        
        guard result.success else {
            throw DockerError.executionFailed(Int(result.exitCode), result.stderr)
        }
        
        return result.stdout
    }
}

// MARK: - JSON Response Models

private struct ContainerJSONResponse: Codable {
    let ID: String
    let Image: String
    let Names: String
    let Status: String
    let Ports: String
    let CreatedAt: String
    let State: String
}

private struct ContainerInspectResponse: Codable {
    let Id: String
    let Name: String
    let Created: String
    let Config: ContainerConfig
    let State: ContainerStateResponse
    let NetworkSettings: NetworkSettings
}

private struct ContainerConfig: Codable {
    let Image: String
}

private struct ContainerStateResponse: Codable {
    let Status: String
}

private struct NetworkSettings: Codable {
    let Ports: [String: [PortMapping]]?
}

private struct PortMapping: Codable {
    let HostPort: String
}

private struct ImageJSONResponse: Codable {
    let ID: String
    let Repository: String
    let Tag: String
    let Size: String
    let CreatedAt: String
}

private struct VolumeJSONResponse: Codable {
    let Name: String
    let Driver: String
    let Mountpoint: String
    let CreatedAt: String
}

private struct NetworkJSONResponse: Codable {
    let ID: String
    let Name: String
    let Driver: String
    let Scope: String
    let Internal: String
}