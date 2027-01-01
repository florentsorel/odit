import OditCore
import SwiftUI

struct AuditWithModelMenu: View {
    @Environment(AppModel.self) private var model
    let target: RepositoryTarget

    var body: some View {
        Menu("Audit Once With") {
            AgentModelSections(models: model.selectedAgentModels) { agentModel, title in
                Button {
                    model.auditNow(target, model: agentModel.id)
                } label: {
                    title
                }
            }
        }
        .disabled(!model.canAudit(target))
    }
}
