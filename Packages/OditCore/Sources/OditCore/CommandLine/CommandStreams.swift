import Foundation

/// Files instead of pipes: an audit lasts minutes, and reading a pipe would block a thread for as long. A pipe that
/// nobody reads also stops the command once it is full. The files are deleted as soon as they are open: they stay usable
/// until they are closed, and nothing is left behind even if the app quits.
struct CommandStreams {
    let input: FileHandle
    let output: FileHandle
    let errors: FileHandle

    init(input text: String) throws {
        let folder = FileManager.default.temporaryDirectory.appending(path: "command-\(UUID().uuidString)")
        try FileManager.default.createDirectory(
            at: folder,
            withIntermediateDirectories: true,
            attributes: [.posixPermissions: 0o700]
        )
        defer { try? FileManager.default.removeItem(at: folder) }
        try Data(text.utf8).write(to: folder.appending(path: "input"))
        input = try FileHandle(forReadingFrom: folder.appending(path: "input"))
        output = try Self.newFile(named: "output", in: folder)
        errors = try Self.newFile(named: "errors", in: folder)
    }

    func text(of handle: FileHandle) throws -> String {
        try handle.seek(toOffset: 0)
        return String(decoding: try handle.readToEnd() ?? Data(), as: UTF8.self)
    }

    private static func newFile(named name: String, in folder: URL) throws -> FileHandle {
        let file = folder.appending(path: name)
        try Data().write(to: file)
        return try FileHandle(forUpdating: file)
    }
}
