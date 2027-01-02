/// The window the person is looking at. There is none while another app is active.
public enum Screen: Equatable, Sendable {
    case main(page: SidebarItem?, selection: Set<Finding.ID>)
    case fix(Finding.ID)
    case reviews(Finding.ID)

    func shows(_ notice: Notice) -> Bool {
        switch self {
        case .main(let page, let selection): Self.mainWindow(on: page, selecting: selection, shows: notice)
        case .fix(let id): notice.place == .fix(id)
        case .reviews(let id): notice.place == .reviews(id)
        }
    }

    /// Its sidebar has the state of the audits and the error of a fix, whatever the page is. The error of an answer is
    /// only in the window of the reviews.
    private static func mainWindow(on page: SidebarItem?, selecting selection: Set<Finding.ID>, shows notice: Notice) -> Bool {
        switch notice {
        case .newFindings(_, let repositoryID): page == .repository(repositoryID) || page == .findings(.toTriage)
        case .auditsStopped, .news(.fixFailed, _): true
        case .news(.answerFailed, _): false
        case .news(_, let finding): selection == [finding.id]
        }
    }
}
