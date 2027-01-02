/// The notifications of macOS, which the tests never reach.
@MainActor
public protocol NoticeCenter {
    func permission() async -> NoticePermission
    func askPermission() async
    func show(_ notice: Notice) async
    func withdraw(_ noticeID: String)
}

public enum NoticePermission: Equatable, Sendable {
    case notAsked
    case allowed
    case refused
}
