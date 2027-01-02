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

    /// Two broken repositories in the queue would otherwise wait for a success that never comes.
    func keepsFailing(_ repositoryID: Repository.ID, at date: Date) -> Bool {
        let ownFailures = failuresInARow(of: repositoryID, at: date).filter { !$0.error.isLostConnection }
        return failsWhileOthersWork(repositoryID, at: date) || ownFailures.count > Self.toleratedFailures
    }

    /// The repositories that failed since the last success of any of them. The others are tried first.
    func failedSinceLastSuccess(at date: Date) -> Set<Repository.ID> {
        let lastSuccess = audits.map(\.date).filter { $0 <= date }.max() ?? .distantPast
        let failures = failedAudits.filter { $0.error.canComeFromRepository && $0.date > lastSuccess && $0.date <= date }
        return Set(failures.map(\.repositoryID))
    }

    private func retryDate(of repositoryID: Repository.ID, at date: Date) -> Date? {
        let last = failuresInARow(of: repositoryID, at: date).map(\.date).max()
        guard let last, failsWhileOthersWork(repositoryID, at: date) else { return nil }
        let retry = last.addingTimeInterval(Self.skippedPeriod)
        return retry > date ? retry : nil
    }

    /// Failures without a success of another repository between them count once: a lost connection or a broken agent
    /// makes them all fail.
    private func failsWhileOthersWork(_ repositoryID: Repository.ID, at date: Date) -> Bool {
        let successesBefore = failuresInARow(of: repositoryID, at: date).map { failure in
            audits.count { $0.date < failure.date }
        }
        return Set(successesBefore).count > Self.toleratedFailures
    }

    /// A date in the future comes from a clock that was wrong.
    private func failuresInARow(of repositoryID: Repository.ID, at date: Date) -> [FailedAudit] {
        let successes = audits.filter { $0.repositoryID == repositoryID && $0.date <= date }.map(\.date)
        let lastSuccess = successes.max() ?? .distantPast
        return failedAudits.filter {
            $0.repositoryID == repositoryID && $0.error.canComeFromRepository && $0.date > lastSuccess && $0.date <= date
        }
    }

    private func isAutomatic(_ repositoryID: Repository.ID) -> Bool {
        automaticRepositories.contains { $0.id == repositoryID }
    }
}
