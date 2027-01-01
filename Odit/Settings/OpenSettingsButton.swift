import SwiftUI

struct OpenSettingsButton: View {
    @Environment(AppModel.self) private var model
    @Environment(\.openSettings) private var openSettings
    let title: LocalizedStringResource
    let tab: SettingsTab

    var body: some View {
        Button(action: open) {
            Text(title)
        }
    }

    private func open() {
        model.settingsTab = tab
        openSettings()
    }
}
