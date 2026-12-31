import Foundation
import OditCore

extension AuditMode {
    var title: LocalizedStringResource {
        switch self {
        case .automatic: "Automatic"
        case .manual: "Manual"
        }
    }

    var explanation: LocalizedStringResource {
        switch self {
        case .automatic: "Odit audits this repository when its turn comes."
        case .manual: "Odit audits this repository only when you ask."
        }
    }

    var symbolName: String {
        switch self {
        case .automatic: "arrow.triangle.2.circlepath"
        case .manual: "hand.raised"
        }
    }
}
