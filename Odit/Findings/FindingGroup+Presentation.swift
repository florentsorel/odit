import Foundation
import OditCore

extension FindingGroup.Kind {
    var title: LocalizedStringResource {
        switch self {
        case .open: "Open"
        case .closed(.today): "Closed Today"
        case .closed(.thisWeek): "Closed This Week"
        case .closed(.earlier): "Closed Earlier"
        }
    }
}
