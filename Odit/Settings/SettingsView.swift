import OditCore
import SwiftUI

struct SettingsView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        @Bindable var model = model
        TabView(selection: $model.settingsTab) {
            Tab("General", systemImage: "gearshape", value: SettingsTab.general) {
                GeneralSettingsPane()
            }
            Tab("GitHub", systemImage: "person.crop.circle.badge.checkmark", value: SettingsTab.gitHub) {
                GitHubSettingsPane()
            }
            Tab("Agent", systemImage: "terminal", value: SettingsTab.agent) {
                AgentSettingsPane()
            }
        }
        .frame(width: Layout.settingsWidth)
    }
}

#Preview {
    SettingsView()
        .environment(AppModel.sample())
}
