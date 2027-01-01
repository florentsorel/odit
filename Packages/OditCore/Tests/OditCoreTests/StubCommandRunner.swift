import OditCore

struct StubCommandRunner: CommandRunner {
    var outputs: [String: String] = [:]

    func output(of path: String, arguments: [String]) async throws -> String? {
        outputs[([path] + arguments).joined(separator: " ")]
    }
}
