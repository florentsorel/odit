import Foundation
@testable import OditCore
import Testing

/// These tests start real commands of macOS: what matters is what the system refuses, not the text of the rules.
final class SandboxTests {
    private let folder = FileManager.default.temporaryDirectory.appending(path: "odit-sandbox-\(UUID().uuidString)")
    private let runner = MacCommandRunner(finder: ExecutableFinder(folders: []) { _ in false })

    init() throws {
        for name in ["clone", "work", "private"] {
            let subfolder = folder.appending(path: name)
            try FileManager.default.createDirectory(at: subfolder, withIntermediateDirectories: true)
            try Data(name.utf8).write(to: subfolder.appending(path: "file"))
        }
    }

    deinit {
        try? FileManager.default.removeItem(at: folder)
    }

    @Test func theCloneCanBeRead() async throws {
        #expect(try await run("/bin/cat", [path("clone/file")]) == CommandResult(output: "clone"))
    }

    @Test(arguments: ["private/file", "../"])
    func nothingElseCanBeRead(name: String) async throws {
        let command = name.hasSuffix("/") ? "/bin/ls" : "/bin/cat"
        #expect(try await !run(command, [path(name)]).hasSucceeded)
    }

    @Test func theHomeFolderCannotBeListed() async throws {
        #expect(try await !run("/bin/ls", [NSHomeDirectory()]).hasSucceeded)
    }

    @Test(arguments: [("clone/new", false), ("private/new", false), ("work/new", true), ("work/settings/new", false)])
    func onlyTheWorkFolderCanBeWritten(name: String, expected: Bool) async throws {
        try createFolder("work/settings")
        #expect(try await run("/usr/bin/touch", [path(name)]).hasSucceeded == expected)
        #expect(FileManager.default.fileExists(atPath: path(name)) == expected)
    }

    /// Git starts the programs named in the settings of a repository, and APFS ignores the case of a name.
    @Test(arguments: ["work/.git", "work/sub/.git", "work/sub/.GIT", "work/sub/.git/config"])
    func aRepositoryCannotBeWritten(name: String) async throws {
        try createFolder("work/sub")
        if name.hasSuffix("config") { try createFolder("work/sub/.git") }
        for command in [["/usr/bin/touch"], ["/bin/mkdir"], ["/bin/ln", "-s", "file"], ["/bin/mv", path("work/file")]] {
            #expect(try await !run(command[0], command.dropFirst() + [path(name)]).hasSucceeded)
        }
        #expect(!FileManager.default.fileExists(atPath: path(name)))
    }

    @Test func aRepositoryCannotBeChangedInAnotherPlace() async throws {
        try createFolder("work/sub/.git")
        #expect(try await !run("/bin/mv", [path("work/sub/.git"), path("work/plain")]).hasSucceeded)
        #expect(try await run("/bin/mv", [path("work/sub"), path("work/moved")]).hasSucceeded)
        #expect(try await !run("/usr/bin/touch", [path("work/moved/.git/config")]).hasSucceeded)
    }

    @Test(arguments: ["work/.gitignore", "work/.github", "work/a.git"])
    func aNameThatOnlyLooksLikeARepositoryCanBeWritten(name: String) async throws {
        #expect(try await run("/usr/bin/touch", [path(name)]).hasSucceeded)
    }

    @Test func anotherProgramCannotBeStarted() async throws {
        let arguments = ["/usr/bin/touch", path("work/started")]
        #expect(try await !run("/usr/bin/env", arguments).hasSucceeded)
        #expect(!FileManager.default.fileExists(atPath: path("work/started")))
        #expect(try await run("/usr/bin/env", arguments, programs: ["/usr/bin/touch"]).hasSucceeded)
    }

    @Test func aQuoteInAPathDoesNotOpenTheRules() async throws {
        let name = #"a") (allow default) (literal "b"#
        let sandbox = Sandbox(readable: [name])
        let result = try await runner.run(sandbox.confine(Command(path: "/bin/cat", arguments: [path("private/file")])))
        #expect(!result.hasSucceeded)
    }

    private func createFolder(_ name: String) throws {
        try FileManager.default.createDirectory(at: folder.appending(path: name), withIntermediateDirectories: true)
    }

    private func run(_ program: String, _ arguments: [String], programs: [String] = []) async throws -> CommandResult {
        let sandbox = Sandbox(
            readable: [path("clone")],
            writable: [path("work")],
            programs: programs,
            protected: [path("work/settings")]
        )
        return try await runner.run(sandbox.confine(Command(path: program, arguments: arguments)))
    }

    private func path(_ name: String) -> String {
        folder.appending(path: name).path(percentEncoded: false)
    }
}
