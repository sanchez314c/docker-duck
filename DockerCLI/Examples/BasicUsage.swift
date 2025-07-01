import Foundation
import DockerCLI

@main
struct BasicUsage {
    static func main() async throws {
        let docker = DockerCLI()
        
        print("🐳 Docker CLI Wrapper Example")
        print("=============================")
        
        do {
            // Get Docker version
            print("\n📋 Docker Version:")
            let version = try await docker.version()
            print(version)
            
            // List all containers
            print("\n📦 All Containers:")
            let containers = try await docker.listContainers(all: true)
            if containers.isEmpty {
                print("No containers found")
            } else {
                for container in containers {
                    print("  • \(container.name) (\(container.id.prefix(12))) - \(container.status) - \(container.image)")
                }
            }
            
            // List all images
            print("\n🖼️  Available Images:")
            let images = try await docker.listImages()
            if images.isEmpty {
                print("No images found")
            } else {
                for image in images {
                    let sizeInMB = image.size / (1024 * 1024)
                    print("  • \(image.repository):\(image.tag) (\(sizeInMB)MB)")
                }
            }
            
            // Example: Create and manage a container
            print("\n🚀 Container Management Example:")
            
            // Pull alpine image if not exists
            let hasAlpine = images.contains { $0.repository == "alpine" && $0.tag == "latest" }
            if !hasAlpine {
                print("  Pulling alpine:latest...")
                try await docker.pullImage(image: "alpine:latest")
            }
            
            // Create a new container
            let containerName = "example-\(UUID().uuidString.prefix(8))"
            print("  Creating container: \(containerName)")
            let containerId = try await docker.createContainer(
                image: "alpine:latest",
                name: containerName,
                environment: ["EXAMPLE_VAR=hello_world"]
            )
            print("  Created container: \(containerId.prefix(12))")
            
            // Start the container
            print("  Starting container...")
            try await docker.startContainer(idOrName: containerId)
            
            // Wait a moment
            try await Task.sleep(nanoseconds: 1_000_000_000) // 1 second
            
            // Inspect the container
            let container = try await docker.inspectContainer(idOrName: containerId)
            print("  Container status: \(container.state.rawValue)")
            
            // Stop and remove the container
            print("  Stopping container...")
            try await docker.stopContainer(idOrName: containerId)
            
            print("  Removing container...")
            try await docker.removeContainer(idOrName: containerId)
            
            print("  ✅ Container lifecycle completed successfully!")
            
            // Volume management example
            print("\n💾 Volume Management Example:")
            
            let volumeName = "example-volume-\(UUID().uuidString.prefix(8))"
            print("  Creating volume: \(volumeName)")
            let volume = try await docker.createVolume(name: volumeName)
            print("  Created volume: \(volume.name)")
            
            // List volumes
            let volumes = try await docker.listVolumes()
            print("  Total volumes: \(volumes.count)")
            
            // Remove volume
            print("  Removing volume...")
            try await docker.removeVolume(name: volumeName)
            
            // Network management example
            print("\n🌐 Network Management Example:")
            
            let networkName = "example-network-\(UUID().uuidString.prefix(8))"
            print("  Creating network: \(networkName)")
            let network = try await docker.createNetwork(name: networkName)
            print("  Created network: \(network.name) (\(network.id.prefix(12)))")
            
            // List networks
            let networks = try await docker.listNetworks()
            print("  Total networks: \(networks.count)")
            
            // Remove network
            print("  Removing network...")
            try await docker.removeNetwork(name: networkName)
            
            // System cleanup
            print("\n🧹 System Cleanup:")
            let pruneResult = try await docker.systemPrune(all: false, volumes: false)
            print("  Prune result: \(pruneResult)")
            
            print("\n✅ All examples completed successfully!")
            
        } catch DockerError.daemonNotRunning {
            print("❌ Error: Docker daemon is not running. Please start Docker Desktop.")
        } catch DockerError.executionFailed(let code, let message) {
            print("❌ Docker command failed (exit code \(code)): \(message)")
        } catch DockerError.containerNotFound(let id) {
            print("❌ Container not found: \(id)")
        } catch DockerError.imageNotFound(let name) {
            print("❌ Image not found: \(name)")
        } catch {
            print("❌ Unexpected error: \(error.localizedDescription)")
        }
    }
}