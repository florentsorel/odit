import Foundation
import OditCore

enum InheritedTuning {
    case agentDefault
    case settings(AgentTuning)
    case repository(AgentTuning)

    var tuning: AgentTuning {
        switch self {
        case .agentDefault: AgentTuning()
        case .settings(let tuning), .repository(let tuning): tuning
        }
    }

    func title(value: String?) -> LocalizedStringResource {
        switch (self, value) {
        case (.agentDefault, _): "Agent Default"
        case (.settings, let value?): "Same as Settings (\(value))"
        case (.settings, nil): "Same as Settings"
        case (.repository, let value?): "Same as Repository (\(value))"
        case (.repository, nil): "Same as Repository"
        }
    }
}
