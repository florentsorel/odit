import Foundation
import OditCore

extension FindingFilter {
    var title: LocalizedStringResource {
        switch self {
        case .toTriage: "To Triage"
        case .inProgress: "In Progress"
        case .closed: "Closed"
        }
    }

    var symbolName: String {
        switch self {
        case .toTriage: "tray"
        case .inProgress: "hammer"
        case .closed: "checkmark.circle"
        }
    }
}
