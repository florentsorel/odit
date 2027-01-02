public protocol CommandRunner: Sendable {
    /// `onLine` receives the lines of the output while the command runs. The last ones can be missing: the result has
    /// the complete output.
    func run(_ command: Command, onLine: (@Sendable (String) async -> Void)?) async throws -> CommandResult
}

extension CommandRunner {
    public func run(_ command: Command) async throws -> CommandResult {
        try await run(command, onLine: nil)
    }
}
