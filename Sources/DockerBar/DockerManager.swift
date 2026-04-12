import Foundation
import Combine
import SwiftUI

/// Refresh interval in seconds for auto-polling container status
private let kRefreshIntervalSeconds: TimeInterval = 10.0

class DockerManager: ObservableObject {
    @Published var containers: [DockerContainer] = []
    @Published var isLoading = false
    @Published var error: DockerError?

    private var refreshTimer: Timer?
    private let dockerCLI = DockerCLI()

    init() {}

    deinit {
        refreshTimer?.invalidate()
    }

    /// Start the auto-refresh timer. Call when the popover becomes visible.
    func startRefreshing() {
        guard refreshTimer == nil else { return }
        refreshTimer = Timer.scheduledTimer(withTimeInterval: kRefreshIntervalSeconds, repeats: true) { _ in
            Task {
                await self.refreshContainers()
            }
        }
        // Also fire an immediate refresh
        Task { await refreshContainers() }
    }

    /// Stop the auto-refresh timer. Call when the popover is closed.
    func stopRefreshing() {
        refreshTimer?.invalidate()
        refreshTimer = nil
    }

    func refreshContainers() async {
        await MainActor.run {
            isLoading = true
            error = nil
        }

        do {
            let containers = try await dockerCLI.listContainers()
            await MainActor.run {
                self.containers = containers.sorted { $0.name < $1.name }
                isLoading = false
            }
        } catch {
            await MainActor.run {
                self.error = DockerError.from(error)
                isLoading = false
                self.containers = []
            }
        }
    }

    func performAction(_ action: ContainerAction, on container: DockerContainer) async {
        do {
            try await dockerCLI.performAction(action, on: container.id)
        } catch {
            await MainActor.run {
                self.error = DockerError.from(error)
            }
        }
    }
}

enum DockerError: LocalizedError {
    case dockerNotRunning
    case commandFailed(String)
    case parsingError
    case unknown(Error)
    
    var errorDescription: String? {
        switch self {
        case .dockerNotRunning:
            return "Docker daemon is not running. Please start Docker Desktop."
        case .commandFailed(let command):
            return "Docker command failed: \(command)"
        case .parsingError:
            return "Failed to parse Docker output"
        case .unknown(let error):
            return "Unknown error: \(error.localizedDescription)"
        }
    }
    
    static func from(_ error: Error) -> DockerError {
        if let dockerError = error as? DockerError {
            return dockerError
        }
        
        let errorDescription = error.localizedDescription.lowercased()
        if errorDescription.contains("cannot connect to the docker daemon") || 
           errorDescription.contains("docker daemon is not running") {
            return .dockerNotRunning
        }
        
        return .unknown(error)
    }
}

class DockerCLI {
    static let dockerExecutablePath: String = {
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
    }()

    func listContainers() async throws -> [DockerContainer] {
        let output = try await executeDockerCommand(["ps", "-a", "--format", "{{json .}}"])
        
        let lines = output.components(separatedBy: .newlines)
            .filter { !$0.isEmpty }
        
        var containers: [DockerContainer] = []
        
        for line in lines {
            guard let data = line.data(using: .utf8),
                  let containerInfo = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
                continue
            }
            
            if let container = parseContainer(from: containerInfo) {
                containers.append(container)
            }
        }
        
        return containers
    }
    
    func performAction(_ action: ContainerAction, on containerId: String) async throws {
        let command: [String]
        switch action {
        case .start:
            command = ["start", containerId]
        case .stop:
            command = ["stop", containerId]
        case .restart:
            command = ["restart", containerId]
        case .kill:
            command = ["kill", containerId]
        }
        
        _ = try await executeDockerCommand(command)
    }
    
    private func executeDockerCommand(_ arguments: [String]) async throws -> String {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: DockerCLI.dockerExecutablePath)
        process.arguments = arguments
        
        let pipe = Pipe()
        process.standardOutput = pipe
        process.standardError = pipe
        
        do {
            try process.run()
            let data = try pipe.fileHandleForReading.readToEnd()
            process.waitUntilExit()
            
            if process.terminationStatus != 0 {
                let output = data.flatMap { String(data: $0, encoding: .utf8) } ?? ""
                throw DockerError.commandFailed(output)
            }
            
            return data.flatMap { String(data: $0, encoding: .utf8) } ?? ""
        } catch {
            if error is DockerError {
                throw error
            }
            throw DockerError.unknown(error)
        }
    }
    
    private func parseContainer(from info: [String: Any]) -> DockerContainer? {
        guard let id = info["ID"] as? String,
              let names = info["Names"] as? String,
              let image = info["Image"] as? String,
              let status = info["Status"] as? String,
              let createdString = info["CreatedAt"] as? String else {
            return nil
        }
        
        let containerStatus = parseStatus(from: status)
        let dateFormatter = ISO8601DateFormatter()
        let created = dateFormatter.date(from: createdString) ?? Date()
        
        let ports = (info["Ports"] as? String)?.components(separatedBy: ", ") ?? []
        
        return DockerContainer(
            id: id,
            name: names,
            image: image,
            status: containerStatus,
            created: created,
            ports: ports
        )
    }
    
    private func parseStatus(from status: String) -> ContainerStatus {
        let lowercasedStatus = status.lowercased()
        
        if lowercasedStatus.contains("up") {
            return .running
        } else if lowercasedStatus.contains("exited") {
            return .exited
        } else if lowercasedStatus.contains("created") {
            return .created
        } else if lowercasedStatus.contains("paused") {
            return .paused
        } else if lowercasedStatus.contains("restarting") {
            return .restarting
        } else if lowercasedStatus.contains("removing") {
            return .removing
        } else if lowercasedStatus.contains("dead") {
            return .dead
        }
        
        return .created
    }
}