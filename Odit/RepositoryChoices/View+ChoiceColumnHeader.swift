import SwiftUI

extension View {
    func choiceColumnHeader() -> some View {
        padding(.horizontal, Spacing.group)
            .frame(height: Layout.choiceColumnHeaderHeight)
    }
}
