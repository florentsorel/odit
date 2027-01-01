import SwiftUI

extension View {
    func choiceListStyle() -> some View {
        modifier(ChoiceListModifier())
    }

    func choiceRowInsets() -> some View {
        listRowInsets(EdgeInsets(top: Spacing.related, leading: 0, bottom: Spacing.related, trailing: 0))
    }
}
