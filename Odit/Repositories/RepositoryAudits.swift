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
                Text("Used each time \(model.selectedAgentID) audits this repository. Each finding can have another model for its fix.")
            }
            Section("Past Audits") {
                LabeledContent("Last audit", value: repository.lastAuditText)
            }
        }
        .formStyle(.grouped)
        .modelNameAlert(isPresented: $isNamingModel, tuning: tuning, inherited: .settings(model.tuning))
    }

    private var tuning: Binding<AgentTuning> {
        @Bindable var model = model
        return $model[tuningOf: .repository(repository.id)]
    }
}
