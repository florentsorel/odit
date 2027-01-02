import AppKit
import OditCore

extension AppModel {
    func followNotices(in center: MacNoticeCenter) {
        center.onOpen = { [weak self] place in self?.open(place) }
        onEach(NSApplication.didBecomeActiveNotification) { $0.notifier.personCameBack() }
    }

    func tell(_ notice: Notice) {
        let screen = screen
        Task { await notifier.tell(notice, on: screen) }
    }

    func tell(_ news: FindingNews, of id: Finding.ID) {
        if let finding = workspace.finding(id: id) {
            tell(.news(news, of: finding))
        }
    }

    /// Nobody expects audits before the end of the setup.
    func tellDisconnection() {
        if isSetUp {
            tell(.auditsStopped(.disconnected))
        }
    }

    /// The person just started something that goes on without them: they know why the question comes.
    func askNotificationPermission() {
        Task { await notifier.askPermission() }
    }

    func windowDidChange(_ window: AppWindow, isInFront: Bool) {
        if isInFront {
            frontWindow = window
            forgetSeenFindings()
        } else if frontWindow == window {
            frontWindow = nil
        }
    }

    func forgetSeenFindings() {
        if let screen {
            notifier.personSees(screen)
        }
    }

    func show(_ finding: Finding) {
        sidebarSelection = finding.status.isClosed
            ? .findings(.closed)
            : workspace.reachable(.repository(finding.repositoryID))
        repositoryTab = .findings
        selectedFindingIDs = [finding.id]
    }

    private func open(_ place: NoticePlace) {
        notifier.personCameBack()
        switch place.current(in: workspace) {
        case .finding(let id):
            workspace.finding(id: id).map(show)
            windowRequest = .main
        case .fix(let id): windowRequest = .fix(id)
        case .reviews(let id): windowRequest = .reviews(id)
        case .repository(let id): openRepository(id, tab: .findings)
        case .audits(let id): openRepository(id, tab: .audits)
        case .gitHubSettings: windowRequest = .gitHubSettings
        case nil: windowRequest = .main
        }
    }

    private func openRepository(_ id: Repository.ID, tab: RepositoryTab) {
        sidebarSelection = workspace.reachable(.repository(id))
        repositoryTab = tab
        windowRequest = .main
    }

    private var screen: Screen? {
        switch frontWindow {
        case .main: .main(page: sidebarSelection, tab: repositoryTab, selection: selectedFindingIDs)
        case .fix(let id): .fix(id)
        case .reviews(let id): .reviews(id)
        case .gitHubSettings, nil: nil
        }
    }
}
