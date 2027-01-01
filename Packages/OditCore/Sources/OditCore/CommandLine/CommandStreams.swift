import Foundation

/// Files instead of pipes: an audit lasts minutes, and reading a pipe would block a thread for as long. A pipe that
/// nobody reads also stops the command once it is full. The files are deleted as soon as they are open: they stay usable
/// until they are closed, and nothing is left behind even if the app quits.
struct CommandStreams {
    let input: FileHandle
    let output: FileHandle
    let errors: FileHandle
    /// The command writes at the position of `output`, so the output is followed with a handle of its own.
    let liveOutput: FileHandle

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
        liveOutput = try FileHandle(forReadingFrom: folder.appending(path: "output"))
    }

    func text(of handle: FileHandle) throws -> String {
        try handle.seek(toOffset: 0)
        return String(decoding: try handle.readToEnd() ?? Data(), as: UTF8.self)
    }

    func followOutput(_ onLine: (@Sendable (String) async -> Void)?) async throws {
        guard let onLine else { return }
        var lines = LineBuffer()
        while !Task.isCancelled {
            for line in lines.add(try liveOutput.readToEnd() ?? Data()) {
                await onLine(line)
            }
            try await Task.sleep(for: .milliseconds(200))
        }
    }

    private static func newFile(named name: String, in folder: URL) throws -> FileHandle {
        let file = folder.appending(path: name)
        try Data().write(to: file)
        return try FileHandle(forUpdating: file)
    }
}
