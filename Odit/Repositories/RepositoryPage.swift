import OditCore
import SwiftUI

struct RepositoryPage: View {
    @Environment(AppModel.self) private var model
    let repository: Repository
    @State private var tab = RepositoryTab.findings

    var body: some View {
        content
            .toolbar {
                ToolbarItem(placement: .principal) {
                    RepositoryTabPicker(tab: $tab, findingCount: findings(search: "").count)
                }
                ToolbarItem(placement: .primaryAction) {
                    RepositoryQueueControl(target: .repository(repository.id))
                }
                ToolbarItem(placement: .primaryAction) {
                    RepositoryAuditControl(target: .repository(repository.id))
                }
            }
            .onChange(of: tab, clearSelection)
            .navigationTitle(Text(verbatim: repository.name))
            .navigationSubtitle(Text(verbatim: subtitle))
    }

    @ViewBuilder private var content: some View {
        switch tab {
        case .findings: SearchableFindings(showsRepository: false, findings: findings(search:))
        case .audits: RepositoryAudits(repository: repository)
        }
    }

    private var subtitle: String {
        repository.subtitle(queuePosition: model.workspace.queuePosition(of: repository.id))
    }

    private func findings(search: String) -> [Finding] {
        model.workspace.findings(in: repository.id, search: search)
    }

    private func clearSelection() {
        model.selectedFindingID = nil
    }
}
