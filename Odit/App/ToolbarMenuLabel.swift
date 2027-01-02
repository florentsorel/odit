import SwiftUI

/// Like `ToolbarTextButton`, for a menu whose own arrow is hidden. macOS draws that arrow outside of the label: a padding
/// after it is not part of the button, and the highlight under the pointer then shows a button inside another one.
struct ToolbarMenuLabel: View {
    let title: Text

    var body: some View {
        HStack(spacing: Spacing.tight) {
            title
            Image(systemName: "chevron.down")
                .imageScale(.small)
                .fontWeight(.semibold)
                .accessibilityHidden(true)
        }
        .padding(.horizontal, Spacing.related)
    }
}
