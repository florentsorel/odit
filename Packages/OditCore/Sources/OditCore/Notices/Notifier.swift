@MainActor
public final class Notifier {
    public var isEnabled: Bool
    private let center: (any NoticeCenter)?
    private var rule = NoticeRule()

    public init(center: (any NoticeCenter)?, isEnabled: Bool) {
        self.center = center
        self.isEnabled = isEnabled
    }

    /// Never asks for the permission: nobody may be there to answer.
    public func tell(_ notice: Notice, on screen: Screen?) async {
        guard isEnabled, let notice = rule.notice(for: notice, on: screen) else { return }
        await center?.show(notice)
    }

    /// Only after something the person did. macOS asks them once, and ignores the next calls.
    public func askPermission() async {
        if isEnabled {
            await center?.askPermission()
        }
    }

    public func auditStarts(isAutomatic: Bool) async {
        if !isAutomatic {
            await askPermission()
        }
    }

    public func permission() async -> NoticePermission? {
        await center?.permission()
    }

    public func withdraw(_ noticeID: String) {
        center?.withdraw(noticeID)
    }

    public func personCameBack() {
        rule.forgetUnseenFindings()
    }

    public func personSees(_ screen: Screen) {
        rule.forgetFindings(seenOn: screen)
    }
}
