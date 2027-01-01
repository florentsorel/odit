extension Workspace {
    public mutating func finishReviewFix(of id: Finding.ID, with fix: ReviewFix) {
        updateFix(of: id) { $0.reviewFix = fix }
    }

    public mutating func discardReviewFix(of id: Finding.ID) {
        updateFix(of: id) { $0.reviewFix = nil }
    }

    /// A remark stays open on GitHub until someone resolves it there, so Odit remembers the ones it answered.
    public mutating func finishReviewPush(of id: Finding.ID) {
        updateFix(of: id) { fix in
            fix.answeredThreadIDs = (fix.answeredThreadIDs ?? []).union(fix.reviewFix?.threadIDs ?? [])
            fix.reviewFix = nil
        }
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
