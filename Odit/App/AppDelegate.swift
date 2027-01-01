import AppKit
import OditCore

final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        let schedule = UserDefaults.standard.value(Schedule.self, forKey: DefaultsKey.schedule) ?? Schedule()
        return !schedule.keepsRunningInMenuBar
    }
}
