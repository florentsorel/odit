import SwiftUI

extension View {
    /// By default the separator of a row starts at its last text, which leaves a short line under the severity.
    func fullWidthSeparator() -> some View {
        alignmentGuide(.listRowSeparatorLeading) { $0[.leading] }
            .alignmentGuide(.listRowSeparatorTrailing) { $0[.trailing] }
    }
}
