import SwiftUI

struct ContainerRowView: View {
    let container: DockerContainer
    let onAction: (ContainerAction) -> Void
    
    var body: some View {
        VStack(spacing: 8) {
            HStack {
                StatusIndicator(status: container.status)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(container.displayName)
                        .font(.headline)
                        .fontWeight(.medium)
                        .lineLimit(1)
                    
                    Text(container.image)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 2) {
                    Text(container.statusDisplay)
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundColor(container.status.displayColor)
                    
                    if !container.ports.isEmpty {
                        let displayedPorts = container.ports.prefix(2).joined(separator: ", ")
                        let remaining = container.ports.count - 2
                        let portsText = remaining > 0
                            ? "Ports: \(displayedPorts) +\(remaining) more"
                            : "Ports: \(displayedPorts)"
                        Text(portsText)
                            .font(.caption2)
                            .foregroundColor(.secondary)
                            .lineLimit(1)
                            .help(container.ports.joined(separator: "\n"))
                    }
                }
            }
            
            ActionButtonsView(
                container: container,
                onAction: onAction
            )
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(Color(NSColor.controlBackgroundColor))
        .cornerRadius(8)
    }
}

struct StatusIndicator: View {
    let status: ContainerStatus
    
    var body: some View {
        Image(systemName: status.displayIcon)
            .font(.title3)
            .foregroundColor(status.displayColor)
            .frame(width: 20, height: 20)
    }
}

struct ActionButtonsView: View {
    let container: DockerContainer
    let onAction: (ContainerAction) -> Void
    
    var body: some View {
        HStack(spacing: 8) {
            ForEach(container.availableActions, id: \.self) { action in
                ActionButton(action: action) {
                    onAction(action)
                }
            }
        }
    }
}

struct ActionButton: View {
    let action: ContainerAction
    let onTap: () -> Void
    
    @State private var isHovered = false
    @State private var isPressed = false
    
    var body: some View {
        Button(action: {
            withAnimation(.easeInOut(duration: 0.1)) {
                isPressed = true
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                withAnimation(.easeInOut(duration: 0.1)) {
                    isPressed = false
                }
                onTap()
            }
        }) {
            Image(systemName: action.displayIcon)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(isHovered ? .white : action.displayColor)
                .frame(width: 24, height: 24)
                .background(
                    RoundedRectangle(cornerRadius: 6)
                        .fill(isHovered ? action.displayColor : Color.clear)
                )
                .scaleEffect(isPressed ? 0.9 : 1.0)
        }
        .buttonStyle(PlainButtonStyle())
        .help(action.rawValue.capitalized)
        .onHover { hovering in
            withAnimation(.easeInOut(duration: 0.2)) {
                isHovered = hovering
            }
        }
    }
}

#Preview {
    VStack(spacing: 8) {
        ContainerRowView(
            container: DockerContainer(
                id: "abc123",
                name: "my-web-app",
                image: "nginx:latest",
                status: .running,
                created: Date(),
                ports: ["80:8080", "443:8443"]
            ),
            onAction: { _ in }
        )
        
        ContainerRowView(
            container: DockerContainer(
                id: "def456",
                name: "my-postgres-db",
                image: "postgres:14",
                status: .exited,
                created: Date().addingTimeInterval(-3600),
                ports: ["5432:5432"]
            ),
            onAction: { _ in }
        )
        
        ContainerRowView(
            container: DockerContainer(
                id: "ghi789",
                name: "my-redis-cache",
                image: "redis:alpine",
                status: .paused,
                created: Date().addingTimeInterval(-7200),
                ports: ["6379:6379"]
            ),
            onAction: { _ in }
        )
    }
    .padding()
}