import SwiftUI

struct RepositoryIcon: View {
    @Environment(\.accessibilityReduceMotion) private var reducesMotion
    let isAuditing: Bool

    var body: some View {
        if isAuditing {
            Image(systemName: "arrow.triangle.2.circlepath")
                .symbolEffect(.rotate, options: .repeat(.continuous), isActive: !reducesMotion)
        } else {
            Image(systemName: "book.closed")
        }
    }
}
