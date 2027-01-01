public protocol CommandRunner: Sendable {
    func run(_ command: Command) async throws -> CommandResult
}

extension CommandRunner {
    public func output(of path: String, arguments: [String]) async throws -> String? {
        let result = try await run(Command(path: path, arguments: arguments))
        return result.hasSucceeded ? result.output : nil
    }
}
