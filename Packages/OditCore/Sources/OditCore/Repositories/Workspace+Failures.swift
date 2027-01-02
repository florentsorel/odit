import Foundation

extension Workspace {
    private static let toleratedFailures = 1
    private static let skippedPeriod: TimeInterval = 86400

    /// When the draw takes this repository again, if it leaves it out for now. Nothing is left out once every automatic
    /// repository fails: the pace of the audits slows down instead.
    public func skippedUntil(_ repositoryID: Repository.ID, at date: Date) -> Date? {
        let isDrawn = drawnRepositories(at: date).contains { $0.id == repositoryID }
        return isDrawn || isQueued(repositoryID) || !isAutomatic(repositoryID) ? nil : retryDate(of: repositoryID, at: date)
    }

    func drawnRepositories(at date: Date) -> [Repository] {
        let healthy = automaticRepositories.filter { retryDate(of: $0.id, at: date) == nil }
        return healthy.isEmpty ? automaticRepositories : healthy
    }

    func keepsFailing(_ repositoryID: Repository.ID, at date: Date) -> Bool {
        failuresInARow(of: repositoryID, at: date).count > Self.toleratedFailures
    }

    private func retryDate(of repositoryID: Repository.ID, at date: Date) -> Date? {
        let last = failuresInARow(of: repositoryID, at: date).max()
        guard let last, keepsFailing(repositoryID, at: date) else { return nil }
        let retry = last.addingTimeInterval(Self.skippedPeriod)
        return retry > date ? retry : nil
    }

    /// A date in the future comes from a clock that was wrong.
    private func failuresInARow(of repositoryID: Repository.ID, at date: Date) -> [Date] {
        let successes = audits.filter { $0.repositoryID == repositoryID && $0.date <= date }.map(\.date)
        let lastSuccess = successes.max() ?? .distantPast
        return failedAudits
            .filter { $0.repositoryID == repositoryID && !$0.error.isFromOutside }
            .map(\.date)
            .filter { $0 > lastSuccess && $0 <= date }
    }

    private func isAutomatic(_ repositoryID: Repository.ID) -> Bool {
        automaticRepositories.contains { $0.id == repositoryID }
    }
}
