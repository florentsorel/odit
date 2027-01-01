import OditCore
import SwiftUI

struct RepositoryBar: View {
    @Environment(AppModel.self) private var model
    let repository: Repository
    @Binding var tab: RepositoryTab

    var body: some View {
        HStack(spacing: Spacing.related) {
            Picker("Section", selection: $tab) {
                Text("Findings (\(findingCount))").tag(RepositoryTab.findings)
                Text("Audits").tag(RepositoryTab.audits)
            }
            .pickerStyle(.segmented)
            .labelsHidden()
            .fixedSize()
            Spacer()
            RepositoryQueueControl(target: .repository(repository.id))
        }
        .padding(.horizontal, Spacing.group)
        .padding(.vertical, Spacing.related)
    }

    private var findingCount: Int {
        model.workspace.findings(in: repository.id).count
    }
}
