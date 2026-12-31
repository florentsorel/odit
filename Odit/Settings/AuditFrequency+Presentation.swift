import Foundation
import OditCore

extension AuditFrequency {
    var title: LocalizedStringResource {
        switch self {
        case .every20Minutes: "Every 20 minutes"
        case .hourly: "Every hour"
        case .every3Hours: "Every 3 hours"
        case .onlyOnRequest: "Only when I ask"
        }
    }
}
