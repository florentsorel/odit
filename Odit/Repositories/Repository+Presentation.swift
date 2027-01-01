import Foundation
import OditCore

extension Repository {
    func subtitle(queuePosition: Int?) -> String {
        [organizationID, lastAuditText, queuePosition.map(Self.queueText)]
            .compactMap(\.self)
            .joined(separator: " · ")
    }

    private var lastAuditText: String {
        guard let lastAudit else { return String(localized: "never audited") }
        return String(localized: "audited \(lastAudit.formatted(.relative(presentation: .named)))")
    }

    private static func queueText(position: Int) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .ordinal
        let ordinal = formatter.string(from: position as NSNumber) ?? position.formatted()
        return String(localized: "\(ordinal) in the queue")
    }
}
