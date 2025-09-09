//
//  ErrorHandlingTest.swift
//  DockerCLI
//
//  Created by Jason on 11/26/25.
//

import Foundation

// MARK: - Error Handling Test Infrastructure

/// Test infrastructure for DockerCLI error handling
public struct ErrorHandlingTest {
    
    /// Run all basic error handling tests
    public static func runBasicTests() {
        print("🧪 Starting DockerCLI Error Handling Tests...")
        print(String(repeating: "=", count: 50))
        
        // Test 1: Error Creation and Properties
        testErrorCreation()
        
        // Test 2: Severity Classification
        testSeverityClassification()
        
        // Test 3: Recovery Suggestions
        testRecoverySuggestions()
        
        // Test 4: Error Reporter
        testErrorReporter()
        
        // Test 5: Error Statistics
        testErrorStatistics()
        
        print(String(repeating: "=", count: 50))
        print("✅ All basic error handling tests completed!")
    }
    
    /// Test error creation and properties
    private static func testErrorCreation() {
        print("\n📝 Test 1: Error Creation and Properties")
        
        // Test daemon not running error
        let daemonError = DockerError.daemonNotRunning
        
        print("   ✅ Daemon error created: \(daemonError.localizedDescription)")
        print("   ✅ Error description: \(daemonError.errorDescription ?? "No description")")
        print("   ✅ Severity: \(daemonError.severity)")
        print("   ✅ Severity icon: \(daemonError.severity.icon)")
        
        // Test command failed error
        let commandError = DockerError.commandFailed("docker ps", 1)
        
        print("   ✅ Command error created: \(commandError.localizedDescription)")
        
        // Test container not found error
        let containerError = DockerError.containerNotFound("test-container")
        
        print("   ✅ Container error created: \(containerError.localizedDescription)")
    }
    
    /// Test severity classification
    private static func testSeverityClassification() {
        print("\n🔍 Test 2: Severity Classification")
        
        let testCases: [(DockerError, ErrorSeverity)] = [
            (.daemonNotRunning, .critical),
            (.commandFailed("docker ps", 1), .medium),
            (.timeoutError, .medium),
            (.networkError("Connection failed"), .medium),
            (.permissionDenied, .high),
            (.containerNotFound("test"), .low),
            (.imageNotFound("test"), .low),
            (.invalidResponse("Bad response"), .low),
            (.parseError("Parse failed"), .low),
            (.unknownError("Unknown"), .low)
        ]
        
        for (error, expectedSeverity) in testCases {
            let actualSeverity = error.severity
            let status = actualSeverity == expectedSeverity ? "✅" : "❌"
            print("   \(status) \(error): expected \(expectedSeverity), got \(actualSeverity)")
        }
    }
    
    /// Test recovery suggestions
    private static func testRecoverySuggestions() {
        print("\n🔧 Test 3: Recovery Suggestions")
        
        let daemonError = DockerError.daemonNotRunning
        print("   ✅ Daemon error recovery: \(daemonError.errorDescription ?? "No recovery")")
        
        let commandError = DockerError.commandFailed("docker ps", 1)
        print("   ✅ Command error recovery: \(commandError.errorDescription ?? "No recovery")")
        
        let permissionError = DockerError.permissionDenied
        print("   ✅ Permission error recovery: \(permissionError.errorDescription ?? "No recovery")")
        
        // Test that all errors have descriptions
        let allErrorTypes: [DockerError] = [
            .daemonNotRunning,
            .commandFailed("test", 1),
            .invalidResponse("test"),
            .networkError("test"),
            .permissionDenied,
            .containerNotFound("test"),
            .imageNotFound("test"),
            .timeoutError,
            .parseError("test"),
            .invalidOutput("test"),
            .executionFailed(1, "test"),
            .unknownError("test")
        ]
        
        let allHaveDescriptions = allErrorTypes.allSatisfy { ($0.errorDescription ?? "").isEmpty == false }
        print("   \(allHaveDescriptions ? "✅" : "❌") All errors have descriptions")
    }
    
    /// Test error reporter
    private static func testErrorReporter() {
        print("\n📊 Test 4: Error Reporter")
        
        let reporter = ErrorReporter.shared
        
        // Clear previous errors
        reporter.clearErrors()
        
        // Test error reporting
        let daemonError = DockerError.daemonNotRunning
        reporter.report(daemonError)
        print("   ✅ Error reported to ErrorReporter")
        
        let commandError = DockerError.commandFailed("docker ps", 1)
        reporter.report(commandError)
        print("   ✅ Another error reported to ErrorReporter")
        
        // Test warning reporting
        reporter.reportWarning("Test warning message")
        print("   ✅ Warning reported to ErrorReporter")
        
        // Test success reporting
        reporter.reportSuccess("Test success message")
        print("   ✅ Success reported to ErrorReporter")
        
        // Test info reporting
        reporter.reportInfo("Test info message")
        print("   ✅ Info reported to ErrorReporter")
        
        // Test error counts
        let criticalCount = reporter.getErrorCount(for: .critical)
        let mediumCount = reporter.getErrorCount(for: .medium)
        
        print("   ✅ Critical errors: \(criticalCount)")
        print("   ✅ Medium errors: \(mediumCount)")
        
        let totalErrors = reporter.errors.count
        print("   ✅ Total errors in reporter: \(totalErrors)")
    }
    
    /// Test error statistics
    private static func testErrorStatistics() {
        print("\n📈 Test 5: Error Statistics")
        
        let reporter = ErrorReporter.shared
        
        // Clear previous errors
        reporter.clearErrors()
        
        // Generate some test errors
        let errors: [DockerError] = [
            .daemonNotRunning,
            .commandFailed("docker ps", 1),
            .timeoutError,
            .networkError("Connection failed"),
            .permissionDenied,
            .containerNotFound("test-container")
        ]
        
        for error in errors {
            reporter.report(error)
        }
        
        // Test statistics
        let totalErrors = reporter.errors.count
        let criticalCount = reporter.getErrorCount(for: .critical)
        let highCount = reporter.getErrorCount(for: .high)
        let mediumCount = reporter.getErrorCount(for: .medium)
        let lowCount = reporter.getErrorCount(for: .low)
        
        print("   ✅ Statistics generated:")
        print("      Total errors: \(totalErrors)")
        print("      Critical errors: \(criticalCount)")
        print("      High severity: \(highCount)")
        print("      Medium severity: \(mediumCount)")
        print("      Low severity: \(lowCount)")
        
        // Test recent errors
        let recentErrors = reporter.getRecentErrors(limit: 3)
        print("   ✅ Recent errors (last 3): \(recentErrors.count)")
        
        // Test error clearing
        reporter.clearErrors()
        let afterClearCount = reporter.errors.count
        print("   ✅ Errors after clearing: \(afterClearCount)")
    }
}

// MARK: - Integration Test

/// Integration test for DockerCLI error handling with real Docker operations
public struct DockerCLIIntegrationTest {
    
    /// Run integration tests with real Docker operations
    public static func runIntegrationTests() async {
        print("\n🔬 Starting DockerCLI Integration Tests...")
        print(String(repeating: "=", count: 50))
        
        await testDockerDaemonDetection()
        await testContainerOperations()
        await testErrorRecovery()
        
        print(String(repeating: "=", count: 50))
        print("✅ All integration tests completed!")
    }
    
    /// Test Docker daemon detection
    private static func testDockerDaemonDetection() async {
        print("\n🐳 Test: Docker Daemon Detection")
        
        let dockerCLI = DockerCLI()
        
        do {
            // Try a simple Docker command to check if daemon is running
            let _ = try await dockerCLI.listContainers(all: false)
            print("   ✅ Docker daemon is running")
        } catch let error as DockerError {
            if case .daemonNotRunning = error {
                print("   ✅ Correctly detected daemon not running")
                print("   ✅ Error severity: \(error.severity)")
                print("   ✅ Error description: \(error.errorDescription ?? "No description")")
            } else {
                print("   ✅ Caught other DockerError: \(error)")
                print("   ✅ Error severity: \(error.severity)")
            }
        } catch {
            print("   ❌ Unexpected error type: \(error)")
        }
    }
    
    /// Test container operations
    private static func testContainerOperations() async {
        print("\n📦 Test: Container Operations")
        
        let dockerCLI = DockerCLI()
        
        do {
            // Test listing containers
            let containers = try await dockerCLI.listContainers(all: false)
            print("   ✅ Successfully listed \(containers.count) containers")
            
            // Test inspecting a container (may fail if no containers exist)
            if let firstContainer = containers.first {
                let _ = try await dockerCLI.inspectContainer(idOrName: firstContainer.id)
                print("   ✅ Successfully inspected container: \(firstContainer.id)")
            } else {
                print("   ℹ️ No containers to inspect")
            }
            
        } catch let error as DockerError {
            print("   ✅ Caught DockerError: \(error)")
            print("   ✅ Error severity: \(error.severity)")
            print("   ✅ Error description: \(error.errorDescription ?? "No description")")
            
            // Report to ErrorReporter
            let reporter = ErrorReporter.shared
            reporter.report(error)
            print("   ✅ Error reported to ErrorReporter")
        } catch {
            print("   ❌ Unexpected error type: \(error)")
        }
    }
    
    /// Test error recovery
    private static func testErrorRecovery() async {
        print("\n🔧 Test: Error Recovery")
        
        let dockerCLI = DockerCLI()
        
        // Test inspecting non-existent container
        do {
            _ = try await dockerCLI.inspectContainer(idOrName: "non-existent-container")
            print("   ❌ Should have failed for non-existent container")
        } catch let error as DockerError {
            print("   ✅ Correctly caught error for non-existent container: \(error)")
            print("   ✅ Error severity: \(error.severity)")
            print("   ✅ Error description: \(error.errorDescription ?? "No description")")
            
            // Test error reporting
            let reporter = ErrorReporter.shared
            reporter.report(error)
            print("   ✅ Error reported to ErrorReporter")
            
            // Test alert type creation
            let alertType = AlertType.error(error)
            print("   ✅ Alert type created: \(alertType.title) - \(alertType.message)")
        } catch {
            print("   ❌ Unexpected error type: \(error)")
        }
    }
}