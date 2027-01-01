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
        case .automatic: "Odit can pick this repository when the queue is empty."
        case .manual: "Odit audits this repository only when you ask for it or add it to the queue."
        }
    }

    var symbolName: String {
        switch self {
        case .automatic: "arrow.triangle.2.circlepath"
        case .manual: "hand.raised"
        }
    }
}
