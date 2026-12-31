import OditCore
import SwiftUI

struct RepositorySidebarRow: View {
    let repository: Repository

    var body: some View {
        Label {
            Text(verbatim: repository.name)
        } icon: {
            Image(systemName: repository.mode.symbolName)
        }
        .help(Text(repository.mode.explanation))
        .accessibilityValue(Text(repository.mode.title))
    }
}
