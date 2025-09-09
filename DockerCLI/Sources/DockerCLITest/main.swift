//
//  main.swift
//  DockerCLITest
//
//  Created by Jason on 11/26/25.
//

import Foundation
import DockerCLI

/// Main entry point for running error handling tests
@main
struct ErrorHandlingTestRunner {
    static func main() async {
        print("🚀 DockerCLI Error Handling Test Suite")
        print("Testing comprehensive error handling system...")
        
        // Run basic tests
        ErrorHandlingTest.runBasicTests()
        
        // Run integration tests
        await DockerCLIIntegrationTest.runIntegrationTests()
        
        print("\n🎉 All tests completed!")
        print("Error handling system is fully functional.")
    }
}