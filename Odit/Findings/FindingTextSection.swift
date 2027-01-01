import SwiftUI

struct FindingTextSection: View {
    let title: LocalizedStringResource
    let text: String

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.related) {
            Text(title)
                .font(.headline)
            Text(verbatim: text)
                .textSelection(.enabled)
        }
    }
}
