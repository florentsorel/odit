/// The window the person is looking at. There is none while another app is active.
public enum Screen: Equatable, Sendable {
    case main(page: SidebarItem?, tab: RepositoryTab, selection: Set<Finding.ID>)
    case fix(Finding.ID)
    case reviews(Finding.ID)

    func shows(_ notice: Notice) -> Bool {
        switch self {
        case .main(_, _, let selection): mainWindowShows(notice, selecting: selection)
        case .fix(let id): notice.place == .fix(id)
        case .reviews(let id): notice.place == .reviews(id)
        }
    }

    func showsNewFindings(of repositoryID: Repository.ID) -> Bool {
        guard case .main(let page, let tab, _) = self else { return false }
        return page == .findings(.toTriage) || (page == .repository(repositoryID) && tab == .findings)
    }

    /// Its sidebar has the state of the audits and the error of a fix, whatever the page is. The error of an answer is
    /// only in the window of the reviews.
    private func mainWindowShows(_ notice: Notice, selecting selection: Set<Finding.ID>) -> Bool {
        switch notice {
        case .newFindings(_, let repositoryID): showsNewFindings(of: repositoryID)
        case .auditsStopped, .news(.fixFailed, _): true
        case .news(.answerFailed, _): false
        case .news(_, let finding): selection == [finding.id]
        }
    }
}
