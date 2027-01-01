import AppKit
import ServiceManagement
import SwiftUI

struct LoginItemToggle: View {
    @State private var status = SMAppService.mainApp.status
    @State private var hasFailed = false

    var body: some View {
        Toggle("Open Odit at login", isOn: isOn)
            .task(refreshOnReturn)
        if status == .requiresApproval {
            LabeledContent("macOS asks for your approval first.") {
                Button("Open System Settings…", action: SMAppService.openSystemSettingsLoginItems)
            }
        }
        if hasFailed {
            Text("macOS refused the change.")
                .foregroundStyle(.secondary)
        }
    }

    private var isOn: Binding<Bool> {
        Binding {
            status == .enabled || status == .requiresApproval
        } set: { isEnabled in
            setLoginItem(isEnabled)
        }
    }

    private func setLoginItem(_ isEnabled: Bool) {
        do {
            if isEnabled {
                try SMAppService.mainApp.register()
            } else {
                try SMAppService.mainApp.unregister()
            }
            hasFailed = false
        } catch {
            hasFailed = SMAppService.mainApp.status != .requiresApproval
        }
        status = SMAppService.mainApp.status
    }

    private func refreshOnReturn() async {
        let returns = NotificationCenter.default.notifications(named: NSApplication.didBecomeActiveNotification)
        for await _ in returns.map({ _ in }) {
            status = SMAppService.mainApp.status
        }
    }
}
