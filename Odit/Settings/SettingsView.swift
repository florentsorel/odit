import OditCore
import SwiftUI

struct SettingsView: View {
    var body: some View {
        TabView {
            Tab("General", systemImage: "gearshape") {
                GeneralSettingsPane()
            }
            Tab("GitHub", systemImage: "person.crop.circle.badge.checkmark") {
                GitHubSettingsPane()
            }
            Tab("Agent", systemImage: "terminal") {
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
