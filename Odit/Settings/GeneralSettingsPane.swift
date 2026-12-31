import SwiftUI

struct GeneralSettingsPane: View {
    @Environment(AppModel.self) private var model
    @Environment(\.openWindow) private var openWindow

    var body: some View {
        @Bindable var model = model
        Form {
            ScheduleSections(schedule: $model.schedule)
            Section {
                Button("Run Setup Again…", action: runSetupAgain)
            }
        }
        .formStyle(.grouped)
        .fixedSize(horizontal: false, vertical: true)
    }

    private func runSetupAgain() {
        openWindow(id: WindowID.onboarding)
    }
}
