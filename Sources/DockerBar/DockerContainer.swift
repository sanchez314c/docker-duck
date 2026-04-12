import Foundation
import SwiftUI

enum ContainerStatus: String, CaseIterable, Codable {
    case running = "running"
    case exited = "exited"
    case created = "created"
    case paused = "paused"
    case restarting = "restarting"
    case removing = "removing"
    case dead = "dead"
    
    var displayColor: Color {
        switch self {
        case .running:
            return .green
        case .exited, .dead:
            return .red
        case .paused:
            return .orange
        default:
            return .gray
        }
    }
    
    var displayIcon: String {
        switch self {
        case .running:
            return "play.circle.fill"
        case .exited, .dead:
            return "stop.circle.fill"
        case .paused:
            return "pause.circle.fill"
        default:
            return "circle.fill"
        }
    }
}

enum ContainerAction: String, CaseIterable, Codable {
    case start = "start"
    case stop = "stop"
    case restart = "restart"
    case kill = "kill"
    
    var displayIcon: String {
        switch self {
        case .start:
            return "play.fill"
        case .stop:
            return "stop.fill"
        case .restart:
            return "arrow.clockwise"
        case .kill:
            return "xmark.circle.fill"
        }
    }
    
    var displayColor: Color {
        switch self {
        case .start:
            return .green
        case .stop:
            return .orange
        case .restart:
            return .blue
        case .kill:
            return .red
        }
    }
}

struct DockerContainer: Identifiable, Codable, Hashable {
    let id: String
    let name: String
    let image: String
    let status: ContainerStatus
    let created: Date
    let ports: [String]
    
    var displayName: String {
        name.hasPrefix("/") ? String(name.dropFirst()) : name
    }
    
    var statusDisplay: String {
        status.rawValue.capitalized
    }
    
    var isRunning: Bool {
        status == .running
    }
    
    var availableActions: [ContainerAction] {
        switch status {
        case .running:
            return [.stop, .restart, .kill]
        case .exited, .created, .dead:
            return [.start]
        case .paused:
            return [.start, .stop, .restart, .kill]
        default:
            return []
        }
    }
}

extension Color {
    static let controlBackgroundColor = Color(NSColor.controlBackgroundColor)
    static let controlTextColor = Color(NSColor.controlTextColor)
    static let selectedControlColor = Color(NSColor.selectedControlColor)
    static let gridColor = Color(NSColor.gridColor)
}