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
                    RepositoryTabPicker(tab: $model.repositoryTab, findingCount: openFindingCount)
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
                SearchableFindings(showsRepository: false, scopes: [.open, .fixed, .rejected, .all]) { search, scope in
                    model.workspace.findings(in: repository.id, scope: scope, search: search)
                }
            }
        case .audits: RepositoryAudits(repository: repository)
        }
    }

    private var subtitle: String {
        repository.subtitle(queuePosition: model.workspace.queuePosition(of: repository.id))
    }

    private var openFindingCount: Int {
        model.workspace.findings(in: repository.id, scope: .open).count
    }

    private func clearSelection() {
        model.selectedFindingIDs = []
    }
}
