import SwiftUI

struct ChoiceListModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .listStyle(.inset)
            .scrollContentBackground(.hidden)
            .background(.quinary, in: shape)
            .clipShape(shape)
    }

    private var shape: some Shape {
        RoundedRectangle(cornerRadius: Layout.cardCornerRadius)
    }
}
