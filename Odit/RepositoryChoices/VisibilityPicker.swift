import OditCore
import SwiftUI

struct VisibilityPicker: View {
    @Binding var visibility: VisibilityFilter

    var body: some View {
        Picker("Visibility", selection: $visibility) {
            ForEach(VisibilityFilter.allCases) { visibility in
                Text(visibility.title).tag(visibility)
            }
        }
        .pickerStyle(.menu)
        .fixedSize()
    }
}
