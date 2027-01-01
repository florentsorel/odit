import AppKit

extension AppModel {
    func keepAgentsUpToDate() {
        detectAgents()
        Task {
            let returns = NotificationCenter.default.notifications(named: NSApplication.didBecomeActiveNotification)
            for await _ in returns.map({ _ in }) {
                detectAgents()
            }
        }
    }
}
