import Foundation

/// The files of a worktree and the repository they belong to. Odit names both, because an agent can write in the files,
/// where git keeps its own link to the repository.
struct GitWorktree: Sendable {
    let files: String
    let repository: String

    var options: [String] {
        ["-C", files, "--git-dir", repository, "--work-tree", files]
    }

    /// The `.git` of the worktree itself, when it does not lead to the repository.
    var replacedLink: String? {
        let link = Self.link(in: files)
        guard Self.mayExist(link) else { return nil }
        return Self.target(ofLinkIn: files) == Self.realPath(repository) ? nil : link
    }

    /// `git submodule` keeps the repository of a submodule in `modules`, away from the files. Any other one is foreign.
    func nestedRepository(at path: String) -> Nested? {
        let folder = "\(files)/\(path)"
        let link = Self.link(in: folder)
        guard Self.mayExist(link) else { return nil }
        guard let target = Self.target(ofLinkIn: folder), let repository = Self.realPath(repository),
            target.hasPrefix("\(repository)/modules/")
        else { return .foreign(link: link) }
        return .submodule(GitWorktree(files: folder, repository: target))
    }

    enum Nested {
        case submodule(GitWorktree)
        case foreign(link: String)
    }

    /// Git uses shorter paths than Odit, so it can open a file that is out of reach here: only a file that is known to
    /// be missing is taken for missing.
    private static func mayExist(_ path: String) -> Bool {
        var info = stat()
        return lstat(path, &info) == 0 || (errno != ENOENT && errno != ENOTDIR)
    }

    private static func link(in folder: String) -> String {
        "\(folder)/.git"
    }

    /// Only the exact text that git writes is read: with another one, git could follow a path that is not the one
    /// checked here.
    private static func target(ofLinkIn folder: String) -> String? {
        guard let text = try? String(contentsOfFile: link(in: folder), encoding: .utf8),
            let path = text.wholeMatch(of: /gitdir: (.+)\n/)?.1
        else { return nil }
        return realPath(path.utf8.first == UInt8(ascii: "/") ? String(path) : "\(folder)/\(path)")
    }

    static func isSameFolder(_ one: String, _ other: String) -> Bool {
        var first = stat()
        var second = stat()
        return stat(one, &first) == 0 && stat(other, &second) == 0
            && first.st_dev == second.st_dev && first.st_ino == second.st_ino
    }

    private static func realPath(_ path: String) -> String? {
        guard let real = realpath(path, nil) else { return nil }
        defer { free(real) }
        return String(cString: real)
    }
}
