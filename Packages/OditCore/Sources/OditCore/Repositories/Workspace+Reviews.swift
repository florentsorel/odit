extension Workspace {
    /// Saved before the agent writes anything: if the app quits, what the agent left must not pass for the work of the
    /// person.
    public mutating func startReviewFix(of id: Finding.ID) {
        updateFix(of: id) { $0.isAnswerUnfinished = true }
    }

    public mutating func finishReviewFix(of id: Finding.ID, with fix: ReviewFix) {
        updateFix(of: id) { localFix in
            localFix.reviewFix = fix
            localFix.isAnswerUnfinished = nil
        }
    }

    public mutating func discardReviewFix(of id: Finding.ID) {
        updateFix(of: id) { fix in
            fix.reviewFix = nil
            fix.isAnswerUnfinished = nil
        }
    }

    /// For an answer that left no change, such as one the person undid: what they edit next is their own work.
    public mutating func forgetUnfinishedAnswer(of id: Finding.ID) {
        updateFix(of: id) { $0.isAnswerUnfinished = nil }
    }

    /// A remark stays open on GitHub until someone resolves it there, so Odit remembers the ones it answered.
    public mutating func finishReviewPush(of id: Finding.ID) {
        updateFix(of: id) { fix in
            fix.answeredThreadIDs = (fix.answeredThreadIDs ?? []).union(fix.reviewFix?.threadIDs ?? [])
            fix.reviewFix = nil
            fix.isAnswerUnfinished = nil
        }
    }

    /// Whether someone else than the person wrote a remark since the last reading. The first reading of a pull request
    /// made by an older version tells nothing: its remarks can be old.
    public mutating func learn(_ threads: [ReviewThread], of id: Finding.ID, login: String?) -> Bool {
        let known = finding(id: id)?.localFix?.knownThreadIDs
        let newThreads = threads.filter { known?.contains($0.id) != true }
        guard known == nil || !newThreads.isEmpty else { return false }
        updateFix(of: id) { $0.knownThreadIDs = (known ?? []).union(newThreads.map(\.id)) }
        return known != nil && newThreads.contains { !$0.isWritten(by: login) }
    }

    private mutating func updateFix(of id: Finding.ID, _ change: (inout LocalFix) -> Void) {
        guard let index = findings.firstIndex(where: { $0.id == id }), var fix = findings[index].localFix else { return }
        change(&fix)
        findings[index].localFix = fix
    }
}

extension LocalFix {
    public func isAnswered(_ thread: ReviewThread) -> Bool {
        answeredThreadIDs?.contains(thread.id) ?? false
    }
}
