import AppKit

extension AppModel {
    func onEach(_ name: Notification.Name, _ action: @escaping (AppModel) -> Void) {
        Task {
            for await _ in NotificationCenter.default.notifications(named: name).map({ _ in }) {
                action(self)
            }
        }
    }

    /// Called before the Mac goes on with what it announces, and always in order. macOS posts these notifications on
    /// the main thread.
    func onSystemEvent(
        _ name: Notification.Name,
        from center: NotificationCenter = NSWorkspace.shared.notificationCenter,
        _ action: @escaping @MainActor @Sendable (AppModel) -> Void
    ) {
        center.addObserver(forName: name, object: nil, queue: nil) { _ in
            MainActor.assumeIsolated { action(self) }
        }
    }
}
