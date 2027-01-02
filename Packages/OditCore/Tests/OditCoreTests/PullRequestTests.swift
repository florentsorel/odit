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
        let fixed = fixed(try await fixer.fix(request, token: { "t" }))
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

    @Test func theAddressIsTheOneAlreadyUsedInTheRepository() async throws {
        let fixture = try await GitFixture()
        let gitHub = gitHub(fixture)
        let past = #"[{"sha":"a","commit":{"author":{"name":"Octo","email":"octo@example.com"}}}]"#
        await gitHub.answer(
            CommandResult(output: past),
            to: "api repos/acme/payments/commits?author=octocat&per_page=1"
        )
        let fixer = fixer(fixture, gitHub)
        let fixed = fixed(try await fixer.fix(request, token: { "t" }))
        _ = try await fixer.createPullRequest(draft, for: fixed)
        #expect(try await fixture.log(branch).first == "Octo Cat <octo@example.com> fix: add a timeout")
    }

    @Test(arguments: [CommandResult(output: "[]"), CommandResult(status: 1, output: #"{"message":"Not Found"}"#)])
    func someoneNewInTheRepositoryKeepsTheirAddressPrivate(answer: CommandResult) async throws {
        let fixture = try await GitFixture()
        let gitHub = gitHub(fixture)
        await gitHub.answer(answer, to: "api repos/acme/payments/commits?author=octocat&per_page=1")
        let fixer = fixer(fixture, gitHub)
        let fixed = fixed(try await fixer.fix(request, token: { "t" }))
        _ = try await fixer.createPullRequest(draft, for: fixed)
        #expect(try await fixture.log(branch).first == "Octo Cat <42+octocat@users.noreply.github.com> fix: add a timeout")
    }

    @Test func theAgentIsNamedInTheCommitWhenAsked() async throws {
        let fixture = try await GitFixture()
        let fixer = fixer(fixture, gitHub(fixture))
        let fixed = fixed(try await fixer.fix(request, token: { "t" }))
        let coAuthor = CoAuthor(agentID: "Claude Code", model: "claude-opus-5-6")
        _ = try await fixer.createPullRequest(draft, for: fixed, coAuthor: coAuthor)
        let trailers = try await fixture.git("log", "-1", "--format=%(trailers:key=Co-Authored-By,valueonly)", branch)
        #expect(trailers.trimmingCharacters(in: .newlines) == "Claude Opus 5.6 <noreply@anthropic.com>")
        #expect(try await fixture.git("log", "-1", "--format=%s", branch) == "fix: add a timeout\n")
    }

    @Test func whatThePersonEditedIsSentToo() async throws {
        let fixture = try await GitFixture()
        let fixer = fixer(fixture, gitHub(fixture))
        let fixed = fixed(try await fixer.fix(request, token: { "t" }))
        try Data("by hand\n".utf8).write(to: fixture.folders.worktree(of: finding).appending(path: "hand.txt"))
        _ = try await fixer.createPullRequest(draft, for: fixed)
        #expect(try await fixture.git("show", "fix/aud-0012-no-timeout:hand.txt") == "by hand\n")
    }

    @Test func aFailureCanBeTriedAgain() async throws {
        let fixture = try await GitFixture()
        let gitHub = gitHub(fixture)
        let fixer = fixer(fixture, gitHub)
        let fixed = fixed(try await fixer.fix(request, token: { "t" }))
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
        let fixed = fixed(try await fixer.fix(request, token: { "t" }))
        let errors = "a pull request for branch \"b\" into branch \"trunk\" already exists:\n\(address.absoluteString)\n"
        await gitHub.answer(CommandResult(status: 1, errors: errors), to: "pr")
        #expect(try await fixer.createPullRequest(draft, for: fixed) == address)
    }

    @Test func nothingIsSentWithoutTheCommandLine() async throws {
        let fixture = try await GitFixture()
        let gitHub = gitHub(fixture)
        let fixed = fixed(try await fixer(fixture, gitHub).fix(request, token: { "t" }))
        await #expect(throws: GitHubError.commandLineNotFound) {
            try await fixer(fixture, gitHub, hasCommandLine: false).createPullRequest(draft, for: fixed)
        }
        #expect(try await fixture.git("branch", "--list", "fix/*").isEmpty)
    }

    @Test func aRefusedPushSaysWhy() async throws {
        let fixture = try await GitFixture()
        let fixer = fixer(fixture, gitHub(fixture))
        let fixed = fixed(try await fixer.fix(request, token: { "t" }))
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
        let fix = try await fixer.fix(request, token: { "t" })
        #expect(fix.branch == "fix/aud-0012-no-timeout-2")
        await fixer.discard(finding)
        let again = try await fixer.fix(request, token: { "t" })
        #expect(again.branch == "fix/aud-0012-no-timeout-2")
    }

    @Test func aMergedFixIsDeleted() async throws {
        let fixture = try await GitFixture()
        let (fixer, fixed) = try await proposed(fixture)
        let merged = PullRequest(number: 7, state: .merged, headCommit: try await fixture.head(of: branch), mergeDate: nil)
        #expect(await fixer.cleanUp(fixed, mergedIn: merged, token: "t") == false)
        #expect(!hasWorktree(fixture))
    }

    @Test func aFixEditedAfterItsPullRequestIsKept() async throws {
        let fixture = try await GitFixture()
        let (fixer, fixed) = try await proposed(fixture)
        try Data("later\n".utf8).write(to: fixture.folders.worktree(of: finding).appending(path: "later.txt"))
        let merged = PullRequest(number: 7, state: .merged, headCommit: try await fixture.head(of: branch), mergeDate: nil)
        #expect(await fixer.cleanUp(fixed, mergedIn: merged, token: "t"))
        #expect(hasWorktree(fixture))
    }

    @Test func aCommitThatWasNotPushedIsKept() async throws {
        let fixture = try await GitFixture()
        let (fixer, fixed) = try await proposed(fixture)
        let merged = PullRequest(number: 7, state: .merged, headCommit: try await fixture.head(of: branch), mergeDate: nil)
        try Data("later\n".utf8).write(to: fixture.folders.worktree(of: finding).appending(path: "later.txt"))
        try await fixer.workshop.commit(fixed, title: "later", author: author("a", name: nil))
        try await fixture.git("update-ref", "refs/pull/7/head", branch)
        #expect(await fixer.cleanUp(fixed, mergedIn: merged, token: "t"))
        #expect(hasWorktree(fixture))
    }

    @Test func aCommitAddedOnGitHubDoesNotKeepTheFix() async throws {
        let fixture = try await GitFixture()
        let (fixer, fixed) = try await proposed(fixture)
        try await fixture.git("checkout", "--quiet", branch)
        try await fixture.commit("suggestion\n", to: "main.txt")
        try await fixture.git("update-ref", "refs/pull/7/head", "HEAD")
        let merged = PullRequest(number: 7, state: .merged, headCommit: try await fixture.head(of: branch), mergeDate: nil)
        try await fixture.git("checkout", "--quiet", "trunk")
        try await fixture.git("branch", "--quiet", "-D", branch)
        #expect(await fixer.cleanUp(fixed, mergedIn: merged, token: "t") == false)
        #expect(!hasWorktree(fixture))
    }

    @Test func aFixThatIsGoneIsNotKept() async throws {
        let fixture = try await GitFixture()
        let (fixer, fixed) = try await proposed(fixture)
        try FileManager.default.removeItem(at: fixture.folders.worktree(of: finding))
        #expect(await fixer.cleanUp(fixed, mergedIn: PullRequest(number: 7, state: .merged, headCommit: "x", mergeDate: nil), token: "t") == false)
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
        #expect(author("octocat", name: nil).displayName == "octocat")
        #expect(author("octocat", name: "").displayName == "octocat")
    }

    private func author(_ login: String, name: String?) -> CommitAuthor {
        CommitAuthor(account: CommitAccount(id: 1, login: login, name: name), knownEmail: nil)
    }

    private let branch = "fix/aud-0012-no-timeout"

    private func proposed(_ fixture: GitFixture) async throws -> (Fixer, Finding) {
        let fixer = fixer(fixture, gitHub(fixture))
        let fixed = fixed(try await fixer.fix(request, token: { "t" }))
        _ = try await fixer.createPullRequest(draft, for: fixed)
        return (fixer, fixed)
    }

    private func hasWorktree(_ fixture: GitFixture) -> Bool {
        FileManager.default.fileExists(atPath: fixture.folders.worktree(of: finding).path())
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
