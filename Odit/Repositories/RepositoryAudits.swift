import OditCore
import SwiftUI

struct RepositoryAudits: View {
    @Environment(AppModel.self) private var model
    let repository: Repository
    @State private var isNamingModel = false

    var body: some View {
        @Bindable var model = model
        Form {
            RepositoryAuditChoice(repository: repository)
            Section {
                AgentTuningFields(tuning: tuning, inherited: .settings(model.tuning), isNamingModel: $isNamingModel)
            } footer: {
                Text(agentExplanation)
            }
            PastAudits(audits: model.workspace.pastAudits(of: repository.id))
        }
        .formStyle(.grouped)
        .modelNameAlert(isPresented: $isNamingModel, tuning: tuning, inherited: .settings(model.tuning))
    }

    private var agentExplanation: LocalizedStringResource {
        if model.canAgentAudit {
            "Used each time \(model.selectedAgentID) audits this repository. Each finding can have another model for its fix."
        } else {
            "\(model.selectedAgentID) cannot audit yet. Choose another agent in Settings to audit this repository."
        }
    }

    private var tuning: Binding<AgentTuning> {
        @Bindable var model = model
        return $model[tuningOf: .repository(repository.id)]
    }
}
