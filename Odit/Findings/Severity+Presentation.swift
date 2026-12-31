import OditCore
import SwiftUI

extension Severity {
    var title: LocalizedStringResource {
        switch self {
        case .low: "Low"
        case .medium: "Medium"
        case .high: "High"
        case .critical: "Critical"
        }
    }

    var symbolName: String {
        switch self {
        case .low: "minus.circle"
        case .medium: "circle.lefthalf.filled"
        case .high: "exclamationmark.triangle.fill"
        case .critical: "exclamationmark.octagon.fill"
        }
    }

    var color: Color {
        switch self {
        case .low: .secondary
        case .medium: .yellow
        case .high: .orange
        case .critical: .red
        }
    }
}
