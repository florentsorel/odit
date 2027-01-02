import Foundation

extension Workspace {
    public mutating func finishFix(of id: Finding.ID, with fix: LocalFix) {
        updateFindingBeingFixed(id) { finding in
            finding.localFix = fix
            finding.status = .fixReady
        }
    }

    public mutating func finishPullRequest(of id: Finding.ID, at url: URL) {
        guard let index = findings.firstIndex(where: { $0.id == id && $0.localFix != nil }) else { return }
        findings[index].localFix?.pullRequest = url
        findings[index].localFix?.pullRequestState = .open
        findings[index].localFix?.knownThreadIDs = []
        findings[index].status = .pullRequestCreated
    }

    public mutating func cancelFix(of id: Finding.ID) {
        updateFindingBeingFixed(id) { $0.status = .toTriage }
    }

    /// Nothing is being fixed when the app starts, so a finding in that state was left by an app that quit.
    public mutating func cancelInterruptedFixes() {
        for id in findings.map(\.id) {
            cancelFix(of: id)
        }
    }

    private mutating func updateFindingBeingFixed(_ id: Finding.ID, _ change: (inout Finding) -> Void) {
        guard let index = findings.firstIndex(where: { $0.id == id && $0.status == .fixingLocally }) else { return }
        change(&findings[index])
    }
}
