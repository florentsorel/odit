import SwiftUI

struct FindingTextSection: View {
    let title: LocalizedStringResource
    let text: String

    var body: some View {
        VStack(alignment: .leading) {
            Text(title)
                .font(.headline)
            Text(verbatim: text)
                .textSelection(.enabled)
        }
        .padding(.top)
    }
}
