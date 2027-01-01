import OditCore
import SwiftUI

struct FindingScopePicker: View {
    let scopes: [FindingScope]
    @Binding var selection: FindingScope

    var body: some View {
        Picker("Findings to Show", selection: $selection) {
            ForEach(scopes) { scope in
                Text(scope.title)
            }
        }
        .labelsHidden()
        .fixedSize()
    }
}
