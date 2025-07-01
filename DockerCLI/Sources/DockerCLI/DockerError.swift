import Foundation
import SwiftUI

// MARK: - Docker Error Types
public enum DockerError: LocalizedError, Equatable {
    case daemonNotRunning
    case commandFailed(String, Int32)
    case invalidResponse(String)
    case networkError(String)
    case permissionDenied
    case containerNotFound(String)
    case imageNotFound(String)
    case timeoutError
    case parseError(String)
    case invalidOutput(String)
    case executionFailed(Int, String)
    case unknownError(String)
    
    public var errorDescription: String? {
        switch self {
        case .daemonNotRunning:
            return "Docker daemon is not running. Please start Docker Desktop."
        case .commandFailed(let command, let exitCode):
            return "Docker command '\(command)' failed with exit code \(exitCode)."
        case .invalidResponse(let response):
            return "Invalid response from Docker: \(response)"
        case .networkError(let message):
            return "Network error: \(message)"
        case .permissionDenied:
            return "Permission denied. Please check Docker permissions."
        case .containerNotFound(let container):
            return "Container '\(container)' not found."
        case .imageNotFound(let image):
            return "Docker image '\(image)' not found."
        case .timeoutError:
            return "Docker operation timed out."
        case .parseError(let message):
            return "Failed to parse Docker response: \(message)"
        case .invalidOutput(let message):
            return "Invalid Docker output: \(message)"
        case .executionFailed(let code, let message):
            return "Docker command failed with exit code \(code): \(message)"
        case .unknownError(let message):
            return "Unknown Docker error: \(message)"
        }
    }
    
    public var severity: ErrorSeverity {
        switch self {
        case .daemonNotRunning:
            return .critical
        case .permissionDenied:
            return .high
        case .commandFailed, .networkError, .timeoutError:
            return .medium
        case .invalidResponse, .containerNotFound, .imageNotFound, .parseError, .invalidOutput, .executionFailed, .unknownError:
            return .low
        }
    }
}

// MARK: - Error Severity
public enum ErrorSeverity: String, CaseIterable {
    case low = "low"
    case medium = "medium"
    case high = "high"
    case critical = "critical"
    
    var color: String {
        switch self {
        case .low: return "blue"
        case .medium: return "yellow"
        case .high: return "orange"
        case .critical: return "red"
        }
    }
    
    var icon: String {
        switch self {
        case .low: return "ℹ️"
        case .medium: return "⚠️"
        case .high: return "🔴"
        case .critical: return "🚨"
        }
    }
}

// MARK: - Alert Types
public enum AlertType {
    case error(DockerError)
    case warning(String)
    case success(String)
    case info(String)
    
    var title: String {
        switch self {
        case .error(_):
            return "Docker Error"
        case .warning:
            return "Warning"
        case .success:
            return "Success"
        case .info:
            return "Information"
        }
    }
    
    var message: String {
        switch self {
        case .error(let error):
            return error.errorDescription ?? "Unknown error occurred"
        case .warning(let message):
            return message
        case .success(let message):
            return message
        case .info(let message):
            return message
        }
    }
    
    var severity: ErrorSeverity {
        switch self {
        case .error(let error):
            return error.severity
        case .warning:
            return .medium
        case .success:
            return .low
        case .info:
            return .low
        }
    }
}

// MARK: - Error Reporter
public class ErrorReporter: ObservableObject {
    public static let shared = ErrorReporter()
    @Published public var errors: [DockerError] = []
    private let maxErrors = 100
    
    private init() {}
    
    public func report(_ error: DockerError) {
        DispatchQueue.main.async {
            self.errors.append(error)
            
            // Keep only recent errors
            if self.errors.count > self.maxErrors {
                self.errors.removeFirst(self.errors.count - self.maxErrors)
            }
            
            // Log to console for debugging
            print("🐳 Docker Error [\(error.severity.rawValue.uppercased())]: \(error.errorDescription ?? "Unknown")")
            
            // Send to notification system
            NotificationCenter.default.post(
                name: .dockerErrorOccurred,
                object: AlertType.error(error)
            )
        }
    }
    
    public func reportWarning(_ message: String) {
        DispatchQueue.main.async {
            print("⚠️ Docker Warning: \(message)")
            NotificationCenter.default.post(
                name: .dockerErrorOccurred,
                object: AlertType.warning(message)
            )
        }
    }
    
    public func reportSuccess(_ message: String) {
        DispatchQueue.main.async {
            print("✅ Docker Success: \(message)")
            NotificationCenter.default.post(
                name: .dockerErrorOccurred,
                object: AlertType.success(message)
            )
        }
    }
    
    public func reportInfo(_ message: String) {
        DispatchQueue.main.async {
            print("ℹ️ Docker Info: \(message)")
            NotificationCenter.default.post(
                name: .dockerErrorOccurred,
                object: AlertType.info(message)
            )
        }
    }
    
    public func getRecentErrors(limit: Int = 10) -> [DockerError] {
        return Array(errors.suffix(limit))
    }
    
    public func clearErrors() {
        DispatchQueue.main.async {
            self.errors.removeAll()
        }
    }
    
    public func getErrorCount(for severity: ErrorSeverity) -> Int {
        return errors.filter { $0.severity == severity }.count
    }
}

// MARK: - Notification Extensions
public extension Notification.Name {
    static let dockerErrorOccurred = Notification.Name("DockerErrorOccurred")
    static let dockerDaemonStatusChanged = Notification.Name("DockerDaemonStatusChanged")
}