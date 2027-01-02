import Foundation

extension Fixer {
    @concurrent
    public func fix(
        _ request: ReviewRequest,
        token: @escaping @Sendable () async throws -> String,
        onEvent: @escaping @Sendable (AuditEvent) async -> Void = { _ in }
    ) async throws -> ReviewFix {
        let finding = request.fix.finding
        guard try await !hasUnsentChanges(finding) else { throw AuditError.unexpected }
        do {
            return try await TimeLimit.fix.applied(sleep: sleep) {
                try await write(request, token: token(), onEvent: onEvent)
            }
        } catch {
            try? await discardUnsentChanges(of: finding)
            throw error
        }
    }

    /// The changes of an agent for a review, and what the person edited since the last push.
    @concurrent
    public func unsentChanges(of finding: Finding) async throws -> [FileDiff] {
        try await workshop.changes(of: finding, since: "HEAD")
    }

    /// In a task of its own: in a stopped one, every command would stop at once.
    public func discardUnsentChanges(of finding: Finding) async throws {
        try await Task { try await workshop.restore(finding) }.value
    }

    public func pushChanges(of finding: Finding, title: String, coAuthor: CoAuthor?) async throws {
        guard let fix = finding.localFix else { throw AuditError.unexpected }
        let token = try await pullRequests.token()
        let author = try await pullRequests.author(in: finding.repositoryID)
        do {
            try await workshop.commit(finding, title: title, author: author, coAuthor: coAuthor)
            try await workshop.push(finding, to: fix.branch, token: token)
        } catch AuditError.gitFailed(let details) {
            throw AuditError.pushFailed(details: details)
        }
    }

    private func hasUnsentChanges(_ finding: Finding) async throws -> Bool {
        try await !unsentChanges(of: finding).isEmpty
    }

    private func write(
        _ request: ReviewRequest,
        token: String,
        onEvent: @escaping @Sendable (AuditEvent) async -> Void
    ) async throws -> ReviewFix {
        let start = try await workshop.resume(request.fix.finding, token: token)
        let answer = try await run(
            request.fix,
            startingWith: start,
            instructions: { request.instructions(recentTitles: start.recentTitles, tools: $0) },
            onEvent: onEvent
        )
        guard try await hasUnsentChanges(request.fix.finding) else {
            throw AuditError.nothingChanged(details: answer.report.summary)
        }
        return ReviewFix(
            threadIDs: request.threads.map(\.id),
            title: answer.report.title?.firstLine,
            summary: answer.report.summary,
            agentID: request.fix.agentID,
            model: answer.model
        )
    }
}
