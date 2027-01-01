import OditCore
import SwiftUI

struct RepositoryPage: View {
    @Environment(AppModel.self) private var model
    let repository: Repository
    @State private var tab = RepositoryTab.findings

    var body: some View {
        VStack(spacing: 0) {
            RepositoryBar(repository: repository, tab: $tab)
            Divider()
            switch tab {
            case .findings: RepositoryFindings(repositoryID: repository.id)
            case .audits: RepositoryAudits(repository: repository)
            }
        }
        .onChange(of: tab, clearSelection)
        .findingInspector()
        .navigationTitle(Text(verbatim: repository.name))
        .navigationSubtitle(Text(verbatim: subtitle))
    }

    private var subtitle: String {
        repository.subtitle(queuePosition: model.workspace.queuePosition(of: repository.id))
    }

    private func clearSelection() {
        model.selectedFindingID = nil
    }
}
