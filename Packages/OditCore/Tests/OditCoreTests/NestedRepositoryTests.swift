import Foundation
@testable import OditCore
import Testing

/// Git starts the programs named in the settings of a repository. The planted ones leave a mark when they start.
struct NestedRepositoryTests {
    private let finding = Fixtures.finding("AUD-0012", title: "No timeout")

    @Test(arguments: ["core.fsmonitor", "filter.trap.clean"], ["new", "library"])
    func aRepositoryPlantedInAFixStartsNothing(setting: String, folder: String) async throws {
        let fixture = try await GitFixture()
        try await addSubmodule("library", to: fixture)
        let fixer = fixer(fixture)
        let fixed = try await fixed(by: fixer)
        let planted = fixture.folders.worktree(of: finding).appending(path: folder)
        try await plant(in: planted, setting: setting, fixture)
        let refusal = AuditError.gitFailed(details: "refusing to open the git repository '\(folder)/.git'")
        for _ in 1...2 {
            await #expect(throws: refusal) { try await fixer.changes(of: fixed) }
            await #expect(throws: refusal) { try await fixer.workshop.commit(finding, title: "a", author: author) }
            await #expect(throws: refusal) { try await fixer.workshop.push(finding, to: "a", token: "t") }
            await fixer.discardUnsentChanges(of: fixed)
        }
        #expect(await fixer.workshop.holdsUnsentWork(finding, missingFrom: merged, token: "t"))
        #expect(!hasStarted(fixture))
        #expect(exists(planted.appending(path: "file")))
        await fixer.discard(fixed)
        #expect(!hasStarted(fixture))
        #expect(!exists(planted))
    }

    @Test func aRepositoryPlantedByTheAgentEndsTheFix() async throws {
        let fixture = try await GitFixture()
        let fixer = fixer(fixture, agent: PlantingRunner { try await plant(in: $0, setting: "core.fsmonitor", fixture) })
        await #expect(throws: AuditError.gitFailed(details: "refusing to open the git repository 'new/.git'")) {
            try await fixer.fix(request, token: { "t" })
        }
        #expect(!hasStarted(fixture))
        #expect(!exists(fixture.folders.worktree(of: finding)))
    }

    @Test func aSubmoduleThePersonDownloadedStillWorks() async throws {
        let fixture = try await GitFixture()
        try await addSubmodule("library", to: fixture)
        let fixer = fixer(fixture)
        let fixed = try await fixed(by: fixer)
        let worktree = fixture.folders.worktree(of: finding)
        let submodule = worktree.appending(path: "library")
        let download = ["-c", "protocol.file.allow=always", "submodule", "--quiet", "update", "--init"]
        try await git(fixture, worktree, download)
        #expect(exists(submodule.appending(path: "file")))
        #expect(try await fixer.changes(of: fixed).map(\.path) == ["main.txt"])
        try await commit("two", in: submodule, fixture)
        #expect(try await fixer.changes(of: fixed).map(\.path) == ["library", "main.txt"])
        try await plant(in: submodule.appending(path: "new"), setting: "core.fsmonitor", fixture)
        await #expect(throws: AuditError.gitFailed(details: "refusing to open the git repository 'library/new/.git'")) {
            try await fixer.changes(of: fixed)
        }
        #expect(!hasStarted(fixture))
    }

    /// Package managers keep the repositories of the dependencies there, and git does not go into them.
    @Test func anIgnoredRepositoryIsLeftAlone() async throws {
        let fixture = try await GitFixture()
        try await fixture.commit(".build/\n", to: ".gitignore")
        let fixer = fixer(fixture)
        let fixed = try await fixed(by: fixer)
        let dependency = fixture.folders.worktree(of: finding).appending(path: ".build/dependency")
        try await plant(in: dependency, setting: "core.fsmonitor", fixture)
        #expect(try await fixer.changes(of: fixed).map(\.path) == ["main.txt"])
        #expect(try await fixer.changes(of: fixed).map(\.path) == ["main.txt"])
        #expect(!hasStarted(fixture))
    }

    /// A reader less strict than git would take them for a submodule, and git would go somewhere else.
    @Test(arguments: ["gitdir: modules/library\n", "gitdir: \n/modules/library\n", "gitdir: LIBRARY/../../trap\n"])
    func aLinkThatLooksLikeASubmoduleIsForeign(text: String) throws {
        let folder = FileManager.default.temporaryDirectory.appending(path: "odit-link-\(UUID().uuidString)")
        defer { try? FileManager.default.removeItem(at: folder) }
        for name in ["files/new/modules/library", "repository/modules/library", "repository/trap"] {
            try FileManager.default.createDirectory(at: folder.appending(path: name), withIntermediateDirectories: true)
        }
        let library = folder.appending(path: "repository/modules/library").path()
        let worktree = GitWorktree(
            files: folder.appending(path: "files").path(),
            repository: folder.appending(path: "repository").path()
        )
        let link = folder.appending(path: "files/new/.git")
        try Data("gitdir: \(library)\n".utf8).write(to: link)
        guard case .submodule = worktree.nestedRepository(at: "new") else { throw AuditError.unexpected }
        try Data(text.replacing("LIBRARY", with: library).utf8).write(to: link)
        guard case .foreign = worktree.nestedRepository(at: "new") else { throw AuditError.unexpected }
    }

    private let author = CommitAuthor(account: CommitAccount(id: 42, login: "octocat", name: nil), knownEmail: nil)
    private let merged = PullRequest(number: 7, state: .merged, headCommit: "c", mergeDate: nil)

    private var request: FixRequest {
        FixRequest(finding: finding, agentID: "Claude Code")
    }

    private func fixed(by fixer: Fixer) async throws -> Finding {
        var finding = finding
        finding.localFix = try await fixer.fix(request, token: { "t" })
        return finding
    }

    private func fixer(_ fixture: GitFixture, agent: (any CommandRunner)? = nil) -> Fixer {
        let finder = ExecutableFinder(folders: ["/bin"]) { $0 == "/bin/claude" }
        let runner = WritingAgentRunner(git: fixture.runner, agent: agent, files: ["main.txt": "two\n"])
        var fixer = Fixer(finder: finder, runner: runner, folders: fixture.folders)
        let origin = fixture.origin.path()
        fixer.workshop.remote = { _ in origin }
        return fixer
    }

    private func plant(in folder: URL, setting: String, _ fixture: GitFixture) async throws {
        let program = fixture.folder.appending(path: "program")
        try Data("#!/bin/sh\ntouch '\(mark(fixture).path())'\ncat\n".utf8).write(to: program)
        try FileManager.default.setAttributes([.posixPermissions: 0o700], ofItemAtPath: program.path())
        try await createRepository(in: folder, fixture)
        try await git(fixture, folder, ["config", setting, program.path()])
        try Data("* filter=trap\n".utf8).write(to: folder.appending(path: ".gitattributes"))
        try FileManager.default.setAttributes(
            [.modificationDate: Date.distantPast], ofItemAtPath: folder.appending(path: "file").path()
        )
    }

    private func addSubmodule(_ name: String, to fixture: GitFixture) async throws {
        let source = fixture.folder.appending(path: "source")
        try await createRepository(in: source, fixture)
        try await fixture.git("-c", "protocol.file.allow=always", "submodule", "--quiet", "add", source.path(), name)
        try await fixture.commit("with a submodule\n", to: "about.txt")
    }

    private func createRepository(in folder: URL, _ fixture: GitFixture) async throws {
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        try await git(fixture, folder, ["init", "--quiet"])
        try await commit("one", in: folder, fixture)
    }

    private func commit(_ text: String, in folder: URL, _ fixture: GitFixture) async throws {
        try Data(text.utf8).write(to: folder.appending(path: "file"))
        try await git(fixture, folder, ["add", "--all"])
        try await git(fixture, folder, ["-c", "user.name=T", "-c", "user.email=t@example.com", "commit", "-qm", text])
    }

    private func git(_ fixture: GitFixture, _ folder: URL, _ arguments: [String]) async throws {
        let command = Command(path: "/usr/bin/git", arguments: ["-C", folder.path()] + arguments)
        let result = try await fixture.runner.run(command)
        guard result.hasSucceeded else { throw AuditError.gitFailed(details: result.errors) }
    }

    private func mark(_ fixture: GitFixture) -> URL {
        fixture.folder.appending(path: "mark")
    }

    private func hasStarted(_ fixture: GitFixture) -> Bool {
        exists(mark(fixture))
    }

    private func exists(_ url: URL) -> Bool {
        FileManager.default.fileExists(atPath: url.path())
    }
}

private struct PlantingRunner: CommandRunner {
    let plant: @Sendable (URL) async throws -> Void

    func run(_ command: Command, onLine: (@Sendable (String) async -> Void)?) async throws -> CommandResult {
        try await plant(command.folder!.appending(path: "new"))
        return WritingAgentRunner(git: self).answer
    }
}
