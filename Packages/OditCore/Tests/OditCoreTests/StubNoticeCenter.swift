import OditCore

@MainActor
final class StubNoticeCenter: NoticeCenter {
    private(set) var shown: [Notice] = []
    private(set) var withdrawn: [String] = []
    private(set) var askCount = 0

    func permission() -> NoticePermission { askCount == 0 ? .notAsked : .allowed }
    func askPermission() { askCount += 1 }
    func show(_ notice: Notice) { shown.append(notice) }
    func withdraw(_ noticeID: String) { withdrawn.append(noticeID) }
}
