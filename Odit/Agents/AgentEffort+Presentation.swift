import Foundation
import OditCore

extension AgentEffort {
    var title: String {
        switch self {
        case .none: String(localized: "effort.none", defaultValue: "None")
        case .minimal: String(localized: "effort.minimal", defaultValue: "Minimal")
        case .low: String(localized: "effort.low", defaultValue: "Low")
        case .medium: String(localized: "effort.medium", defaultValue: "Medium")
        case .high: String(localized: "effort.high", defaultValue: "High")
        case .veryHigh: String(localized: "effort.veryHigh", defaultValue: "Very High")
        case .maximum: String(localized: "effort.maximum", defaultValue: "Maximum")
        default: rawValue.capitalized
        }
    }
}
