import Foundation
@testable import OditCore
import Testing

struct PullRequestTests {
    private let finding = Fixtures.finding("AUD-0012", title: "No timeout")
    private let draft = PullRequestDraft(title: "fix: add a timeout", body: "Adds a timeout.")
    private let address = URL(string: "https://github.com/acme/payments/pull/7")!

    @Test func theFixIsCommittedPushedAndProposed() async throws {
        let fixture = try await GitFixture()
        let gitHub = gitHub(fixture)
        let fixer = fixer(fixture, gitHub)
        let fixed = fixed(try await fixer.fix(request, token: "t"))
        #expect(try await fixer.createPullRequest(draft, for: fixed) == address)
        #expect(try await fixture.log("fix/aud-0012-no-timeout") == [
            "Octo Cat <42+octocat@users.noreply.github.com> fix: add a timeout", "Test <test@example.com> change",
        ])
        #expect(try await fixture.log("trunk").count == 1)
        let command = try #require(await gitHub.commands.last)
        #expect(command.arguments == [
            "pr", "create", "--repo", "acme/payments", "--head", "fix/aud-0012-no-timeout",
            "--title=fix: add a timeout", "--body-file", "-",
        ])
        #expect(command.input == "Adds a timeout.")
    }

    @Test func whatThePersonEditedIsSentToo() async throws {
        let fixture = try await GitFixture()
        let fixer = fixer(fixture, gitHub(fixture))
        let fixed = fixed(try await fixer.fix(request, token: "t"))
        try Data("by hand\n".utf8).write(to: fixture.folders.worktree(of: finding).appending(path: "hand.txt"))
        _ = try await fixer.createPullRequest(draft, for: fixed)
        #expect(try await fixture.git("show", "fix/aud-0012-no-timeout:hand.txt") == "by hand\n")
    }

    @Test func aFailureCanBeTriedAgain() async throws {
        let fixture = try await GitFixture()
        let gitHub = gitHub(fixture)
        let fixer = fixer(fixture, gitHub)
        let fixed = fixed(try await fixer.fix(request, token: "t"))
        await gitHub.answer(CommandResult(status: 1, errors: "No access\n"), to: "pr")
        await #expect(throws: AuditError.pullRequestFailed(details: "No access")) {
            try await fixer.createPullRequest(draft, for: fixed)
        }
        await gitHub.answer(CommandResult(output: address.absoluteString), to: "pr")
        #expect(try await fixer.createPullRequest(draft, for: fixed) == address)
        #expect(try await fixture.log("fix/aud-0012-no-timeout").count == 2)
    }

    @Test func aPullRequestThatExistsIsFoundAgain() async throws {
        let fixture = try await GitFixture()
        let gitHub = gitHub(fixture)
        let fixer = fixer(fixture, gitHub)
        let fixed = fixed(try await fixer.fix(request, token: "t"))
        let errors = "a pull request for branch \"b\" into branch \"trunk\" already exists:\n\(address.absoluteString)\n"
        await gitHub.answer(CommandResult(status: 1, errors: errors), to: "pr")
        #expect(try await fixer.createPullRequest(draft, for: fixed) == address)
    }

    @Test func nothingIsSentWithoutTheCommandLine() async throws {
        let fixture = try await GitFixture()
        let gitHub = gitHub(fixture)
        let fixed = fixed(try await fixer(fixture, gitHub).fix(request, token: "t"))
        await #expect(throws: GitHubError.commandLineNotFound) {
            try await fixer(fixture, gitHub, hasCommandLine: false).createPullRequest(draft, for: fixed)
        }
        #expect(try await fixture.git("branch", "--list", "fix/*").isEmpty)
    }

    @Test func aRefusedPushSaysWhy() async throws {
        let fixture = try await GitFixture()
        let fixer = fixer(fixture, gitHub(fixture))
        let fixed = fixed(try await fixer.fix(request, token: "t"))
        try await fixture.git("branch", "fix/aud-0012-no-timeout", "trunk")
        try await fixture.git("checkout", "--quiet", "fix/aud-0012-no-timeout")
        do {
            _ = try await fixer.createPullRequest(draft, for: fixed)
            Issue.record("The push was accepted")
        } catch AuditError.pullRequestFailed(let details) {
            #expect(!details.isEmpty)
            #expect(!details.hasPrefix("To "))
        }
    }

    @Test(arguments: [
        ("fatal: not a git repository\n", "fatal: not a git repository"),
        ("remote: \nremote: Permission denied to octocat.\nfatal: 403\n", "Permission denied to octocat."),
        ("To https://github.com/a/b.git\n ! [remote rejected] x -> x (no workflow scope)\n", "! [remote rejected] x -> x (no workflow scope)"),
        ("", ""),
    ])
    func theReasonOfAGitFailureIsFound(errors: String, reason: String) {
        #expect(GitCommandLine.reason(in: errors) == reason)
    }

    @Test func aBranchStillOnGitHubIsNotUsedAgain() async throws {
        let fixture = try await GitFixture()
        let fixer = fixer(fixture, gitHub(fixture))
        try await fixture.git("branch", "fix/aud-0012-no-timeout")
        let fix = try await fixer.fix(request, token: "t")
        #expect(fix.branch == "fix/aud-0012-no-timeout-2")
        await fixer.discard(finding)
        let again = try await fixer.fix(request, token: "t")
        #expect(again.branch == "fix/aud-0012-no-timeout-2")
    }

    @Test func theDraftComesFromTheFix() {
        let fix = LocalFix(
            branch: "b", baseCommit: "c", title: "fix: wait less", summary: "Done.", agentID: "a", model: nil, date: .now
        )
        let older = LocalFix(branch: "b", baseCommit: "c", summary: "Done.", agentID: "a", model: nil, date: .now)
        #expect(PullRequestDraft(finding: finding, fix: fix) == PullRequestDraft(title: "fix: wait less", body: "Done."))
        #expect(PullRequestDraft(finding: finding, fix: older).title == "No timeout")
    }

    @Test(arguments: [("", false), (" \n ", false), ("fix: a", true)])
    func aPullRequestNeedsATitle(title: String, isComplete: Bool) {
        #expect(PullRequestDraft(title: title, body: "").isComplete == isComplete)
    }

    @Test func aTitleStaysOnOneLine() {
        #expect(PullRequestDraft(title: " fix: a\nb ", body: "").commitTitle == "fix: a b")
    }

    @Test func anAccountWithoutANameUsesItsLogin() {
        #expect(CommitAuthor(id: 1, login: "octocat", name: nil).displayName == "octocat")
        #expect(CommitAuthor(id: 1, login: "octocat", name: "").displayName == "octocat")
    }

    private var request: FixRequest {
        FixRequest(finding: finding, agentID: "Claude Code")
    }

    private func fixed(_ fix: LocalFix) -> Finding {
        var finding = finding
        finding.localFix = fix
        return finding
    }

    private func gitHub(_ fixture: GitFixture) -> GitHubCommandLineStub {
        GitHubCommandLineStub(others: WritingAgentRunner(git: fixture.runner, files: ["main.txt": "two\n"]))
    }

    private func fixer(_ fixture: GitFixture, _ runner: GitHubCommandLineStub, hasCommandLine: Bool = true) -> Fixer {
        let commands = hasCommandLine ? ["/bin/claude", GitHubCommandLineStub.path] : ["/bin/claude"]
        var fixer = Fixer(
            finder: ExecutableFinder(folders: ["/bin"]) { commands.contains($0) },
            runner: runner,
            folders: fixture.folders
        )
        let origin = fixture.origin.path()
        fixer.workshop.remote = { _ in origin }
        return fixer
    }
}
