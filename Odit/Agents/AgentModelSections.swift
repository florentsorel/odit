import OditCore
import SwiftUI

/// The names that move to each new version, then the versions that never change.
struct AgentModelSections<Row: View>: View {
    let models: [AgentModel]
    @ViewBuilder let row: (_ model: AgentModel, _ title: Text) -> Row

    var body: some View {
        if movingNames.isEmpty {
            rows(models)
        } else {
            Section("Follows New Versions") { rows(movingNames) }
            Section("Stays on One Version") { rows(models.filter { $0.currentVersion == nil }) }
        }
    }

    private var movingNames: [AgentModel] {
        models.filter { $0.currentVersion != nil }
    }

    private func rows(_ models: [AgentModel]) -> some View {
        ForEach(models) { model in
            row(model, title(of: model))
        }
    }

    /// `Opus (5.5)` moves and `Opus 5.5` does not: the chosen one is also read without its section.
    private func title(of model: AgentModel) -> Text {
        Text(verbatim: model.currentVersion.map { "\(model.name) (\($0))" } ?? model.name)
    }
}
