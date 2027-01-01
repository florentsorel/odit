import OditCore
import SwiftUI

struct GitHubErrorLabel: View {
    let error: GitHubError

    var body: some View {
        Label {
            Text(error.message)
                .fixedSize(horizontal: false, vertical: true)
        } icon: {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundStyle(.orange)
        }
    }
}
