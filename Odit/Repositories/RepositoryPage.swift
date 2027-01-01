import OditCore
import SwiftUI

struct RepositoryPage: View {
    @Environment(AppModel.self) private var model
    let repository: Repository

    var body: some View {
        @Bindable var model = model
        content
            .toolbar {
                ToolbarItem(placement: .principal) {
                    RepositoryTabPicker(tab: $model.repositoryTab, findingCount: findings(search: "").count)
                }
                ToolbarItem(placement: .primaryAction) {
                    RepositoryAuditMenu(target: .repository(repository.id))
                }
            }
            .onChange(of: model.repositoryTab, clearSelection)
            .navigationTitle(Text(verbatim: repository.name))
            .navigationSubtitle(Text(verbatim: subtitle))
    }

    @ViewBuilder private var content: some View {
        switch model.repositoryTab {
        case .findings:
            VStack(spacing: 0) {
                UnsupportedAgentNotice()
                RepositoryAuditProgress(repositoryID: repository.id)
                SearchableFindings(showsRepository: false, findings: findings(search:))
            }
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
