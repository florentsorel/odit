import Foundation
import OditCore

extension AuditStatus {
    var title: LocalizedStringResource {
        switch self {
        case .disconnected: "GitHub is disconnected. Audits are on hold."
        case .auditing: "Auditing…"
        case .paused: "Audits paused"
        case .onlyOnRequest: "Audits only when you ask"
        case .scheduled: "Automatic audits are not available yet"
        }
    }

    var symbolName: String {
        switch self {
        case .disconnected: "exclamationmark.triangle.fill"
        case .auditing: "arrow.triangle.2.circlepath"
        case .paused: "pause.circle"
        case .onlyOnRequest: "hand.raised"
        case .scheduled: "hourglass"
        }
    }
}
