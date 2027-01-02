import OditCore
import SwiftUI

struct MenuBarContent: View {
    @Environment(AppModel.self) private var model
    @Environment(\.openWindow) private var openWindow
    @AppStorage(DefaultsKey.hasCompletedOnboarding) private var hasCompletedOnboarding = false

    var body: some View {
        @Bindable var model = model
        Text(model.statusTitle)
        if let note = model.statusNote {
            Text(note)
        }
        Text("\(model.workspace.findings(matching: .toTriage).count) findings to triage")
        Divider()
        if model.currentAudit == nil {
            AuditNextButton()
        } else {
            StopAuditButton()
        }
        Toggle("Pause Audits", isOn: $model.isPaused)
        Divider()
        Button("Open Odit", action: openOdit)
        SettingsLink {
            Text("Settings…")
        }
        Divider()
        Button("Quit Odit", action: quit)
            .keyboardShortcut(Shortcuts.quit)
    }

    private func openOdit() {
        openWindow(id: hasCompletedOnboarding ? WindowID.main : WindowID.onboarding)
        NSApp.activate()
    }

    private func quit() {
        NSApp.terminate(nil)
    }
}
