import Foundation
import OditCore

extension FindingScope {
    var title: LocalizedStringResource {
        switch self {
        case .open: "Open Findings"
        case .closed: "Fixed and Rejected"
        case .fixed: "Fixed Findings"
        case .rejected: "Rejected Findings"
        case .all: "All Findings"
        }
    }
}
