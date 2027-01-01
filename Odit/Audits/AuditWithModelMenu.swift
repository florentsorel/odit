import OditCore
import SwiftUI

struct AuditWithModelMenu: View {
    @Environment(AppModel.self) private var model
    let target: RepositoryTarget

    var body: some View {
        Menu("Audit Once With") {
            ForEach(model.selectedAgentModels) { agentModel in
                Button {
                    model.auditNow(target, model: agentModel.id)
                } label: {
                    Text(verbatim: agentModel.name)
                }
            }
        }
        .disabled(!model.canAudit(target))
    }
}
