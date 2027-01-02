/// Decides what becomes a notification.
struct NoticeRule: Equatable, Sendable {
    private var unseenFindings: [Repository.ID: [Finding]] = [:]

    /// Nothing when there is no news, or when the person already has it in front of them.
    mutating func notice(for notice: Notice, on screen: Screen?) -> Notice? {
        if let screen { forgetFindings(seenOn: screen) }
        guard screen?.shows(notice) != true else { return nil }
        guard case .newFindings(let findings, let repositoryID) = notice else { return notice }
        return findings.isEmpty ? nil : .newFindings(addUnseen(findings, in: repositoryID), in: repositoryID)
    }

    mutating func forgetUnseenFindings() {
        unseenFindings = [:]
    }

    mutating func forgetFindings(seenOn screen: Screen) {
        unseenFindings = unseenFindings.filter { !screen.showsNewFindings(of: $0.key) }
    }

    /// The notice of a second audit replaces the one of the first, and would hide a worse finding.
    private mutating func addUnseen(_ findings: [Finding], in repositoryID: Repository.ID) -> [Finding] {
        let unseen = (unseenFindings[repositoryID] ?? []) + findings
        unseenFindings[repositoryID] = unseen
        return unseen
    }
}
