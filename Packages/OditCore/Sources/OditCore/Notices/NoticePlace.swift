/// What a click on a notice opens. Kept by macOS with the notice, so it holds identifiers only.
public enum NoticePlace: Codable, Equatable, Sendable {
    case finding(Finding.ID)
    case fix(Finding.ID)
    case reviews(Finding.ID)
    case repository(Repository.ID)
    case audits(Repository.ID)
    case gitHubSettings

    /// The click can come days later: the fix can be discarded or sent since then, and its finding deleted.
    public func current(in workspace: Workspace) -> NoticePlace? {
        switch self {
        case .finding(let id): workspace.finding(id: id) == nil ? nil : self
        case .fix(let id): place(of: id, whileIts: .fixReady, in: workspace)
        case .reviews(let id): place(of: id, whileIts: .pullRequestCreated, in: workspace)
        case .repository, .audits, .gitHubSettings: self
        }
    }

    private func place(of id: Finding.ID, whileIts status: FindingStatus, in workspace: Workspace) -> NoticePlace? {
        guard let finding = workspace.finding(id: id) else { return nil }
        return finding.status == status ? self : .finding(id)
    }
}
