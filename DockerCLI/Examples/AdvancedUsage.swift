import Foundation
import DockerCLI

@main
struct AdvancedUsage {
    static func main() async throws {
        let docker = DockerCLI(timeout: 60.0) // Extended timeout for complex operations
        
        print("🐳 Docker CLI Wrapper - Advanced Usage")
        print("=====================================")
        
        do {
            // Multi-container application setup
            print("\n🏗️  Setting up Multi-Container Application:")
            
            // Create a custom network
            let networkName = "app-network"
            print("  Creating network: \(networkName)")
            let network = try await docker.createNetwork(name: networkName, driver: "bridge")
            print("  ✅ Network created: \(network.id.prefix(12))")
            
            // Create volumes for data persistence
            let dbVolumeName = "app-db-data"
            let logsVolumeName = "app-logs"
            
            print("  Creating volumes...")
            let dbVolume = try await docker.createVolume(name: dbVolumeName)
            let logsVolume = try await docker.createVolume(name: logsVolumeName)
            print("  ✅ Volumes created: \(dbVolume.name), \(logsVolume.name)")
            
            // Pull required images
            let requiredImages = [
                "redis:alpine",
                "postgres:13-alpine",
                "nginx:alpine"
            ]
            
            print("  Pulling required images...")
            for image in requiredImages {
                print("    Pulling \(image)...")
                try await docker.pullImage(image: image)
            }
            print("  ✅ All images pulled successfully")
            
            // Create database container
            let dbContainerName = "app-db"
            print("  Creating database container...")
            let dbContainerId = try await docker.createContainer(
                image: "postgres:13-alpine",
                name: dbContainerName,
                environment: [
                    "POSTGRES_DB=appdb",
                    "POSTGRES_USER=admin",
                    "POSTGRES_PASSWORD=<your-password-here>"
                ],
                volumes: ["\(dbVolumeName):/var/lib/postgresql/data"]
            )
            print("  ✅ Database container created: \(dbContainerId.prefix(12))")
            
            // Create Redis container
            let redisContainerName = "app-redis"
            print("  Creating Redis container...")
            let redisContainerId = try await docker.createContainer(
                image: "redis:alpine",
                name: redisContainerName
            )
            print("  ✅ Redis container created: \(redisContainerId.prefix(12))")
            
            // Create web server container
            let webContainerName = "app-web"
            print("  Creating web server container...")
            let webContainerId = try await docker.createContainer(
                image: "nginx:alpine",
                name: webContainerName,
                ports: ["80": "8080"],
                volumes: ["\(logsVolumeName):/var/log/nginx"]
            )
            print("  ✅ Web server container created: \(webContainerId.prefix(12))")
            
            // Start all containers
            print("  Starting all containers...")
            try await docker.startContainer(idOrName: dbContainerId)
            try await docker.startContainer(idOrName: redisContainerId)
            try await docker.startContainer(idOrName: webContainerId)
            print("  ✅ All containers started")
            
            // Wait for containers to be ready
            print("  Waiting for containers to be ready...")
            try await Task.sleep(nanoseconds: 3_000_000_000) // 3 seconds
            
            // Monitor container status
            print("\n📊 Container Status:")
            let runningContainers = try await docker.listContainers(all: false)
            for container in runningContainers {
                let status = container.state.rawValue
                let uptime = Date().timeIntervalSince(container.created)
                let uptimeString = String(format: "%.0f", uptime)
                print("  • \(container.name): \(status) (up \(uptimeString)s)")
            }
            
            // Detailed inspection
            print("\n🔍 Detailed Container Information:")
            for containerName in [dbContainerName, redisContainerName, webContainerName] {
                let container = try await docker.inspectContainer(idOrName: containerName)
                print("  📦 \(container.name):")
                print("    ID: \(container.id)")
                print("    Image: \(container.image)")
                print("    Status: \(container.status)")
                print("    State: \(container.state.rawValue)")
                print("    Ports: \(container.ports.isEmpty ? "None" : container.ports.joined(separator: ", "))")
                print("    Created: \(container.created)")
                print("")
            }
            
            // Resource monitoring simulation
            print("📈 Resource Monitoring (simulated):")
            let systemInfo = try await docker.systemInfo()
            print("  System info retrieved successfully")
            
            // Cleanup demonstration
            print("\n🧹 Cleanup Demonstration:")
            print("  Stopping containers...")
            try await docker.stopContainer(idOrName: webContainerId)
            try await docker.stopContainer(idOrName: redisContainerId)
            try await docker.stopContainer(idOrName: dbContainerId)
            
            print("  Removing containers...")
            try await docker.removeContainer(idOrName: webContainerId, volumes: true)
            try await docker.removeContainer(idOrName: redisContainerId)
            try await docker.removeContainer(idOrName: dbContainerId, volumes: true)
            
            print("  Removing network...")
            try await docker.removeNetwork(name: networkName)
            
            print("  Removing volumes...")
            try await docker.removeVolume(name: dbVolumeName)
            try await docker.removeVolume(name: logsVolumeName)
            
            print("  ✅ Cleanup completed successfully")
            
            // Performance demonstration
            print("\n⚡ Performance Demonstration:")
            let startTime = CFAbsoluteTimeGetCurrent()
            
            // Perform multiple operations concurrently
            async let listContainers = docker.listContainers()
            async let listImages = docker.listImages()
            async let listVolumes = docker.listVolumes()
            async let listNetworks = docker.listNetworks()
            
            let (containers, images, volumes, networks) = try await (
                listContainers, listImages, listVolumes, listNetworks
            )
            
            let timeElapsed = CFAbsoluteTimeGetCurrent() - startTime
            print("  Concurrent operations completed in \(String(format: "%.3f", timeElapsed)) seconds")
            print("  • Containers: \(containers.count)")
            print("  • Images: \(images.count)")
            print("  • Volumes: \(volumes.count)")
            print("  • Networks: \(networks.count)")
            
            // Error handling demonstration
            print("\n⚠️  Error Handling Demonstration:")
            
            do {
                _ = try await docker.inspectContainer(idOrName: "non-existent-container")
            } catch DockerError.containerNotFound(let id) {
                print("  ✅ Correctly caught container not found error: \(id)")
            }
            
            do {
                try await docker.removeContainer(idOrName: "non-existent-container")
            } catch DockerError.containerNotFound(let id) {
                print("  ✅ Correctly caught container not found error: \(id)")
            }
            
            print("\n🎉 Advanced usage demonstration completed successfully!")
            
        } catch DockerError.daemonNotRunning {
            print("❌ Error: Docker daemon is not running. Please start Docker Desktop.")
        } catch DockerError.executionFailed(let code, let message) {
            print("❌ Docker command failed (exit code \(code)): \(message)")
        } catch DockerError.timeoutError {
            print("❌ Error: Docker command timed out")
        } catch {
            print("❌ Unexpected error: \(error.localizedDescription)")
        }
    }
}