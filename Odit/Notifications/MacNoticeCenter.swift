import OditCore
import os
import UserNotifications

/// Each call can fail, above all with an ad hoc signature: the app then goes on without notifications.
final class MacNoticeCenter: NSObject, NoticeCenter {
    private nonisolated static let placeKey = "place"

    var onOpen: ((NoticePlace) -> Void)?
    private let center: UNUserNotificationCenter
    private var wasRefusedWithoutAsking = false
    private let logger = Logger(subsystem: "local.odit.Odit", category: "notifications")

    /// macOS gives the click that started the app only to a delegate that is there before the end of the launch.
    override init() {
        center = .current()
        super.init()
        center.delegate = self
    }

    func permission() async -> NoticePermission {
        switch await center.notificationSettings().authorizationStatus {
        case .notDetermined: wasRefusedWithoutAsking ? .refused : .notAsked
        case .denied: .refused
        default: .allowed
        }
    }

    func askPermission() async {
        do {
            _ = try await center.requestAuthorization(options: .alert)
            wasRefusedWithoutAsking = false
        } catch {
            wasRefusedWithoutAsking = true
            logger.error("macOS did not ask for the permission: \(String(describing: error))")
        }
    }

    func show(_ notice: Notice) async {
        do {
            try await center.add(UNNotificationRequest(identifier: notice.id, content: content(of: notice), trigger: nil))
        } catch {
            logger.error("A notification was not shown: \(String(describing: error))")
        }
    }

    func withdraw(_ noticeID: String) {
        center.removeDeliveredNotifications(withIdentifiers: [noticeID])
    }

    private func content(of notice: Notice) -> UNNotificationContent {
        let content = UNMutableNotificationContent()
        content.title = String(localized: notice.title)
        content.body = notice.body
        content.threadIdentifier = notice.threadID
        content.userInfo = (try? [Self.placeKey: JSONEncoder().encode(notice.place)]) ?? [:]
        return content
    }

    private func open(_ place: Data) {
        if let place = try? JSONDecoder().decode(NoticePlace.self, from: place) {
            onOpen?(place)
        }
    }
}

extension MacNoticeCenter: UNUserNotificationCenterDelegate {
    /// By default macOS shows nothing while the app is active. What is on screen was left out before.
    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification
    ) async -> UNNotificationPresentationOptions {
        [.banner, .list]
    }

    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse
    ) async {
        guard response.actionIdentifier == UNNotificationDefaultActionIdentifier,
            let place = response.notification.request.content.userInfo[Self.placeKey] as? Data
        else { return }
        await open(place)
    }
}
