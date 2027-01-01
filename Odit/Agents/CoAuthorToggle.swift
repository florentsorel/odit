import SwiftUI

struct CoAuthorToggle: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        @Bindable var model = model
        Toggle("Name the agent as co-author in the commits", isOn: $model.namesAgentInCommits)
            .toggleStyle(.checkbox)
    }
}
