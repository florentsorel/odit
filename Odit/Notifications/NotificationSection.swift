import AppKit
import OditCore
import SwiftUI

struct NotificationSection: View {
    @Environment(AppModel.self) private var model
    @State private var permission: NoticePermission?

    var body: some View {
        @Bindable var model = model
        Section {
            Toggle("Send notifications", isOn: $model.sendsNotifications)
                .onChange(of: model.sendsNotifications, ask)
                .task(refreshOnReturn)
            if model.sendsNotifications {
                permissionRow
            }
        } footer: {
            Text("For new findings, fixes that are ready or failed, review comments, merged pull requests and audits that stop. Without a sound, and never for what you already have in front of you.")
        }
    }

    /// During the setup, the question comes by itself at the end.
    @ViewBuilder private var permissionRow: some View {
        if permission == .refused {
            LabeledContent("macOS does not let Odit send notifications.") {
                Button("Open System Settings…", action: openSystemSettings)
            }
        } else if permission == .notAsked, model.isSetUp {
            LabeledContent("macOS asks for your approval first.") {
                Button("Allow Notifications…", action: ask)
            }
        }
    }

    private func ask() {
        Task {
            await model.notifier.askPermission()
            await refresh()
        }
    }

    private func refresh() async {
        permission = await model.notifier.permission()
    }

    private func refreshOnReturn() async {
        await refresh()
        let returns = NotificationCenter.default.notifications(named: NSApplication.didBecomeActiveNotification)
        for await _ in returns.map({ _ in }) {
            await refresh()
        }
    }

    private func openSystemSettings() {
        let pane = "x-apple.systempreferences:com.apple.Notifications-Settings.extension"
        let app = Bundle.main.bundleIdentifier ?? ""
        if let url = URL(string: "\(pane)?id=\(app)") {
            NSWorkspace.shared.open(url)
        }
    }
}
