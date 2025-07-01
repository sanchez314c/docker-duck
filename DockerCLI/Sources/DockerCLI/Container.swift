import Foundation

public enum ContainerState: String, CaseIterable, Codable {
    case running = "running"
    case exited = "exited"
    case paused = "paused"
    case restarting = "restarting"
    case removing = "removing"
    case dead = "dead"
    case created = "created"
    
    public var isActive: Bool {
        switch self {
        case .running, .restarting, .paused:
            return true
        default:
            return false
        }
    }
    
    public var canStart: Bool {
        switch self {
        case .exited, .created, .dead:
            return true
        default:
            return false
        }
    }
    
    public var canStop: Bool {
        switch self {
        case .running, .restarting, .paused:
            return true
        default:
            return false
        }
    }
    
    public var canRestart: Bool {
        return canStop
    }
    
    public var canKill: Bool {
        return canStop
    }
}

public struct Container: Identifiable, Codable, Equatable {
    public let id: String
    public let name: String
    public let image: String
    public let status: String
    public let state: ContainerState
    public let ports: [String]
    public let created: Date
    public let started: Date?
    
    public init(
        id: String,
        name: String,
        image: String,
        status: String,
        state: ContainerState,
        ports: [String] = [],
        created: Date = Date(),
        started: Date? = nil
    ) {
        self.id = id
        self.name = name
        self.image = image
        self.status = status
        self.state = state
        self.ports = ports
        self.created = created
        self.started = started
    }
    
    public static func == (lhs: Container, rhs: Container) -> Bool {
        return lhs.id == rhs.id
    }
}

public enum ContainerAction: String, CaseIterable {
    case start = "start"
    case stop = "stop"
    case restart = "restart"
    case kill = "kill"
    
    public var displayName: String {
        switch self {
        case .start:
            return "Start"
        case .stop:
            return "Stop"
        case .restart:
            return "Restart"
        case .kill:
            return "Kill"
        }
    }
    
    public var isDestructive: Bool {
        return self == .kill
    }
}