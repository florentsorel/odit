import Foundation
import OditCore

extension FindingCategory {
    var title: LocalizedStringResource {
        switch self {
        case .performance: "Performance"
        case .cost: "Cost"
        case .reliability: "Reliability"
        case .errors: "Errors"
        case .security: "Security"
        }
    }
}
