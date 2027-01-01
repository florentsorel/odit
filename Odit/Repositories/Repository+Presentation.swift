import Foundation
import OditCore

extension Repository {
    var lastAuditText: String {
        lastAudit?.formatted(.relative(presentation: .named)) ?? String(localized: "Never")
    }

    func subtitle(queuePosition: Int?) -> String {
        [organizationID, queuePosition.map(Self.queueText)]
            .compactMap(\.self)
            .joined(separator: " · ")
    }

    private static func queueText(position: Int) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .ordinal
        let ordinal = formatter.string(from: position as NSNumber) ?? position.formatted()
        return String(localized: "\(ordinal) in the queue")
    }
}
