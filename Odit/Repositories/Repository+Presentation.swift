import Foundation
import OditCore

extension Repository {
    func subtitle(queuePosition: Int?) -> String {
        [queuePosition.map(Self.queueText), organizationID]
            .compactMap(\.self)
            .joined(separator: " · ")
    }

    private static func queueText(position: Int) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .ordinal
        let ordinal = formatter.string(from: position as NSNumber) ?? position.formatted()
        return String(localized: "\(ordinal) in queue")
    }
}
