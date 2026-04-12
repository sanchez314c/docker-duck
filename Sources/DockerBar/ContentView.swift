import SwiftUI

struct ContentView: View {
    @StateObject private var dockerManager = DockerManager()
    @State private var isLoading = false
    
    var body: some View {
        VStack(spacing: 0) {
            HeaderView(dockerManager: dockerManager, isLoading: $isLoading)
            
            Divider()
            
            if dockerManager.containers.isEmpty && !isLoading {
                EmptyStateView()
            } else {
                List {
                    ForEach(dockerManager.containers) { container in
                        ContainerRowView(
                            container: container,
                            onAction: { action in
                                Task {
                                    await performContainerAction(action, for: container)
                                }
                            }
                        )
                    }
                }
                .listStyle(PlainListStyle())
            }
            
            Divider()
            
            FooterView(dockerManager: dockerManager)
        }
        .frame(width: 400, height: 500)
        .onAppear {
            Task {
                await loadContainers()
            }
        }
    }
    
    private func loadContainers() async {
        isLoading = true
        await dockerManager.refreshContainers()
        isLoading = false
    }
    
    private func performContainerAction(_ action: ContainerAction, for container: DockerContainer) async {
        await dockerManager.performAction(action, on: container)
        await loadContainers()
    }
}

struct HeaderView: View {
    let dockerManager: DockerManager
    @Binding var isLoading: Bool
    
    var body: some View {
        HStack {
            Text("🐳")
                .font(.system(size: 20))
            
            Text("DockerBar")
                .font(.headline)
                .fontWeight(.semibold)
            
            Spacer()
            
            Button(action: {
                Task {
                    isLoading = true
                    await dockerManager.refreshContainers()
                    isLoading = false
                }
            }) {
                Image(systemName: isLoading ? "arrow.clockwise" : "arrow.clockwise")
                    .rotationEffect(.degrees(isLoading ? 360 : 0))
                    .animation(isLoading ? Animation.linear(duration: 1).repeatForever(autoreverses: false) : .default, value: isLoading)
            }
            .buttonStyle(PlainButtonStyle())
            .help("Refresh")
        }
        .padding()
        .background(Color(NSColor.controlBackgroundColor))
    }
}

struct EmptyStateView: View {
    var body: some View {
        VStack(spacing: 16) {
            Text("🐳")
                .font(.system(size: 48))
                .foregroundColor(.gray)
            
            Text("No Docker Containers")
                .font(.headline)
                .foregroundColor(.gray)
            
            Text("Make sure Docker is running and containers are available")
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

struct FooterView: View {
    let dockerManager: DockerManager
    
    var body: some View {
        HStack {
            Text("\(dockerManager.containers.count) containers")
                .font(.caption)
                .foregroundColor(.secondary)
            
            Spacer()
            
            Button("Quit") {
                NSApplication.shared.terminate(nil)
            }
            .buttonStyle(PlainButtonStyle())
            .foregroundColor(.red)
            .font(.caption)
        }
        .padding(.horizontal)
        .padding(.vertical, 8)
        .background(Color(NSColor.controlBackgroundColor))
    }
}

#Preview {
    ContentView()
}