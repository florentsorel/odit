import Foundation
@testable import OditCore
import Testing

struct GitHubAccessTests {
    private static let access = [
        "GH_TOKEN": "a",
        "GITHUB_TOKEN": "a",
        "GH_ENTERPRISE_TOKEN": "a",
        "HOMEBREW_GITHUB_API_TOKEN": "a",
        "GIT_CONFIG_VALUE_0": "Authorization: Basic a",
        "GIT_ASKPASS": "/bin/askpass",
        "SSH_AUTH_SOCK": "/tmp/agent",
        "NPM_TOKEN": "ghp_abc",
    ]
    private static let others = ["HOME": "/Users/me", "ANTHROPIC_API_KEY": "key", "HTTPS_PROXY": "http://proxy"]

    @Test func onlyTheAccessToGitHubIsLeftOut() {
        #expect(Self.access.merging(Self.others) { $1 }.withoutGitHubAccess == Self.others)
    }

    @Test(arguments: [(false, ""), (true, "a")])
    func aCommandGetsTheAccessOnlyIfItNeedsIt(usesGitHubAccount: Bool, expected: String) async throws {
        let runner = MacCommandRunner(
            finder: ExecutableFinder(folders: []) { _ in false },
            environment: Self.access,
            commands: RunningCommands()
        )
        let result = try await runner.run(Command(
            path: "/bin/sh",
            arguments: ["-c", "printf %s \"$GH_TOKEN\""],
            usesGitHubAccount: usesGitHubAccount
        ))
        #expect(result.output == expected)
    }

    @Test func theCommandLineOfGitHubKeepsItsAccess() async throws {
        let runner = CommandRecorder(result: CommandResult(output: "token\n"))
        let finder = ExecutableFinder(folders: ["/bin"]) { _ in true }
        #expect(try await InstalledGitHubCommandLine(finder: finder, runner: runner).token() == "token")
        _ = try? await PullRequestCommandLine(finder: finder, runner: runner).author(in: "acme/payments")
        #expect(await runner.commands.map(\.usesGitHubAccount) == [true, true])
    }

    @Test func theSandboxDoesNotGiveTheAccess() {
        let command = Command(path: "/bin/agent", arguments: [])
        #expect(!Sandbox().confine(command).usesGitHubAccount)
    }
}
