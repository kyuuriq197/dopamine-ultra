import SwiftUI

enum DemoMode: String, CaseIterable, Codable, Equatable, Identifiable {
    case full
    case quick
    case failure

    var id: String { rawValue }

    var titleKey: String { "mode.\(rawValue).title" }
    var subtitleKey: String { "mode.\(rawValue).subtitle" }
}

enum AppearanceMode: String, CaseIterable, Codable, Equatable, Identifiable {
    case system
    case dark
    case light

    var id: String { rawValue }

    var titleKey: String { "settings.appearance.\(rawValue)" }

    var preferredColorScheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .dark: return .dark
        case .light: return .light
        }
    }
}

enum SystemComponent: String, CaseIterable, Hashable {
    case root
    case bootstrap
    case environment

    var titleKey: String { "status.\(rawValue)" }
}

enum ComponentState: String, Codable, Equatable {
    case idle
    case working
    case ready
    case failed

    func labelKey(for component: SystemComponent) -> String {
        "status.\(component.rawValue).\(rawValue)"
    }
}

enum LogState: String, Equatable {
    case running
    case completed
    case failed
    case success
}

struct LogEntry: Identifiable, Equatable {
    let id: UUID
    var text: String
    var state: LogState

    init(text: String, state: LogState) {
        self.id = UUID()
        self.text = text
        self.state = state
    }
}

enum RunOutcome: String, Codable, Equatable {
    case success
    case failure
    case stopped
}

struct RunRecord: Identifiable, Codable {
    let id: UUID
    let date: Date
    let mode: DemoMode
    let outcome: RunOutcome
    let percent: Int
    let duration: TimeInterval

    init(date: Date = Date(), mode: DemoMode, outcome: RunOutcome, percent: Int, duration: TimeInterval) {
        self.id = UUID()
        self.date = date
        self.mode = mode
        self.outcome = outcome
        self.percent = percent
        self.duration = duration
    }
}

struct PackageManagerOption: Identifiable, Equatable {
    let id: String
    let name: String
    let assetName: String

    static let all: [PackageManagerOption] = [
        PackageManagerOption(id: "org.coolstar.SileoStore", name: "Sileo", assetName: "Sileo"),
        PackageManagerOption(id: "xyz.willy.Zebra", name: "Zebra", assetName: "Zebra")
    ]
}

struct SimulationStep {
    let percent: Int
    let key: String
    let delay: TimeInterval
    var root: ComponentState? = nil
    var bootstrap: ComponentState? = nil
    var environment: ComponentState? = nil
    var failurePoint: Bool = false
    var verboseOnly: Bool = false
    var done: Bool = false
}

enum SimulationState: String, Equatable {
    case idle
    case running
    case failed
    case succeeded
}

enum AppSheet: String, Identifiable {
    case settings
    case credits
    case license
    case environment

    var id: String { rawValue }
}

enum AppAlert: String, Identifiable {
    case cancelSimulation
    case respring
    case rebootUserspace
    case resetSimulation
    case resetSettings

    var id: String { rawValue }
}

enum TransientAction {
    case respring
    case rebootUserspace

    var titleKey: String {
        switch self {
        case .respring: return "transient.respring"
        case .rebootUserspace: return "transient.reboot"
        }
    }

    var doneKey: String {
        switch self {
        case .respring: return "transient.respringDone"
        case .rebootUserspace: return "transient.rebootDone"
        }
    }
}

struct ToastItem: Identifiable, Equatable {
    let id = UUID()
    let message: String
}
