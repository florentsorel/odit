import OditCore
import SwiftUI

struct RepositorySidebarRow: View {
    @Environment(AppModel.self) private var model
    let repository: Repository

    var body: some View {
        Label {
            Text(verbatim: repository.name)
        } icon: {
            RepositoryIcon(isAuditing: isAuditing)
        }
        .help(Text(repository.mode.explanation))
        .accessibilityValue(Text(isAuditing ? AuditStatus.auditing.title : repository.mode.title))
    }

    private var isAuditing: Bool {
        model.isAuditing(.repository(repository.id))
    }
}
