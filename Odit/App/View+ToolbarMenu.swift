import SwiftUI

extension View {
    /// Like `ToolbarTextButton`, for a menu: the padding is around it, because its arrow is not part of its label.
    func toolbarMenuPadding() -> some View {
        padding(.horizontal, Spacing.related)
    }
}
