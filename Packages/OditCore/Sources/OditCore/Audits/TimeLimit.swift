/// Nobody may be there to notice that an agent never ends. A deep audit with a slow model takes several minutes, far
/// below these limits.
public enum TimeLimit: Codable, Equatable, Sendable {
    case audit
    case fix

    public var minutes: Int {
        switch self {
        case .audit: 45
        case .fix: 30
        }
    }

    public var duration: Duration {
        .seconds(minutes * 60)
    }

    /// The time the Mac spends asleep does not count: otherwise an audit would be stopped when the Mac wakes up.
    public static let sleep: @Sendable (Duration) async throws -> Void = { duration in
        try await Task.sleep(for: duration, clock: .suspending)
    }

    /// Throws only once the work has really stopped.
    func applied<Result: Sendable>(
        sleep: @escaping @Sendable (Duration) async throws -> Void,
        to work: @escaping @Sendable () async throws -> Result
    ) async throws -> Result {
        try await withThrowingTaskGroup(of: Result.self) { group in
            defer { group.cancelAll() }
            group.addTask { try await work() }
            group.addTask {
                try await sleep(duration)
                throw AuditError.timeLimitReached(self)
            }
            guard let result = try await group.next() else { throw CancellationError() }
            return result
        }
    }
}
