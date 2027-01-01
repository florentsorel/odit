import OditCore

struct StubCommandLine: GitHubCommandLine {
    var result: Result<String, GitHubError> = .success("cli-token")

    func token() async throws -> String {
        try result.get()
    }
}
