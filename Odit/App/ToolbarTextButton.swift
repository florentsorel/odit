import SwiftUI

/// A toolbar leaves almost no room around the title of a button that has no icon.
struct ToolbarTextButton: View {
    let title: LocalizedStringResource
    var role: ButtonRole?
    let action: () -> Void

    var body: some View {
        Button(role: role, action: action) {
            Text(title)
                .padding(.horizontal, Spacing.related)
        }
    }
}
