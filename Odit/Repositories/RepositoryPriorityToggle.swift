import SwiftUI

struct RepositoryPriorityToggle: View {
    @Binding var isPriority: Bool

    var body: some View {
        Toggle("Audit before the other repositories", systemImage: isPriority ? "flag.fill" : "flag", isOn: $isPriority)
            .labelStyle(.iconOnly)
            .toggleStyle(.button)
            .help("Audit before the other repositories")
    }
}
