import XCTest
@testable import DockerCLI

final class BasicDockerCLITests: XCTestCase {
    
    func testDockerErrorCreation() throws {
        // Test that DockerError can be created and has proper descriptions
        let daemonError = DockerError.daemonNotRunning
        XCTAssertEqual(daemonError.errorDescription, "Docker daemon is not running. Please start Docker Desktop.")
        XCTAssertEqual(daemonError.severity, .critical)
        
        let containerNotFoundError = DockerError.containerNotFound("test-container")
        XCTAssertTrue(containerNotFoundError.errorDescription?.contains("test-container") == true)
        XCTAssertEqual(containerNotFoundError.severity, .low)
        
        let executionFailedError = DockerError.executionFailed(1, "Test error")
        XCTAssertTrue(executionFailedError.errorDescription?.contains("1") == true)
        XCTAssertTrue(executionFailedError.errorDescription?.contains("Test error") == true)
    }
    
    func testErrorReporter() async throws {
        // Test that ErrorReporter works correctly
        let reporter = ErrorReporter.shared
        reporter.clearErrors()
        
        XCTAssertEqual(reporter.getRecentErrors().count, 0)
        
        reporter.report(.daemonNotRunning)
        
        // Wait for async dispatch to complete
        try await Task.sleep(nanoseconds: 100_000_000) // 0.1 second
        
        XCTAssertEqual(reporter.getRecentErrors().count, 1)
        XCTAssertEqual(reporter.getErrorCount(for: .critical), 1)
        
        reporter.reportWarning("Test warning")
        reporter.reportSuccess("Test success")
        reporter.reportInfo("Test info")
        
        // Wait for async operations to complete
        try await Task.sleep(nanoseconds: 100_000_000) // 0.1 second
        
        // Should still only have 1 error (warnings/success/info aren't errors)
        XCTAssertEqual(reporter.getRecentErrors().count, 1)
    }
    
    func testAlertType() throws {
        // Test AlertType functionality
        let errorAlert = AlertType.error(.daemonNotRunning)
        XCTAssertEqual(errorAlert.title, "Docker Error")
        XCTAssertTrue(errorAlert.message.contains("Docker daemon is not running"))
        XCTAssertEqual(errorAlert.severity, .critical)
        
        let warningAlert = AlertType.warning("Test warning")
        XCTAssertEqual(warningAlert.title, "Warning")
        XCTAssertEqual(warningAlert.message, "Test warning")
        XCTAssertEqual(warningAlert.severity, .medium)
        
        let successAlert = AlertType.success("Test success")
        XCTAssertEqual(successAlert.title, "Success")
        XCTAssertEqual(successAlert.message, "Test success")
        XCTAssertEqual(successAlert.severity, .low)
        
        let infoAlert = AlertType.info("Test info")
        XCTAssertEqual(infoAlert.title, "Information")
        XCTAssertEqual(infoAlert.message, "Test info")
        XCTAssertEqual(infoAlert.severity, .low)
    }
    
    func testErrorSeverity() throws {
        // Test ErrorSeverity enum
        XCTAssertEqual(ErrorSeverity.low.color, "blue")
        XCTAssertEqual(ErrorSeverity.low.icon, "ℹ️")
        
        XCTAssertEqual(ErrorSeverity.medium.color, "yellow")
        XCTAssertEqual(ErrorSeverity.medium.icon, "⚠️")
        
        XCTAssertEqual(ErrorSeverity.high.color, "orange")
        XCTAssertEqual(ErrorSeverity.high.icon, "🔴")
        
        XCTAssertEqual(ErrorSeverity.critical.color, "red")
        XCTAssertEqual(ErrorSeverity.critical.icon, "🚨")
    }
    
    func testDockerCLIInitialization() throws {
        // Test that DockerCLI can be initialized
        let dockerCLI = DockerCLI()
        XCTAssertNotNil(dockerCLI)
    }
    
    func testNotificationNames() throws {
        // Test that notification names are properly defined
        XCTAssertEqual(Notification.Name.dockerErrorOccurred.rawValue, "DockerErrorOccurred")
        XCTAssertEqual(Notification.Name.dockerDaemonStatusChanged.rawValue, "DockerDaemonStatusChanged")
    }
}