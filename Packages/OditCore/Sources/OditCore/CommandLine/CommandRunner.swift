public protocol CommandRunner: Sendable {
    func output(of path: String, arguments: [String]) async throws -> String?
}
