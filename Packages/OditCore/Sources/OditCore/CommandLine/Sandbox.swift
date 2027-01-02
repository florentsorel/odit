import Foundation

/// The sandbox of macOS, for an agent whose own options are not enough to keep it in the clone. It applies to the agent
/// and to everything the agent starts, whatever the agent is told or allowed to do.
struct Sandbox: Equatable, Sendable {
    private static let launcher = "/usr/bin/sandbox-exec"

    var readable: [String] = []
    var writable: [String] = []
    var programs: [String] = []
    var protected: [String] = []

    func confine(_ command: Command) -> Command {
        Command(
            path: Self.launcher,
            arguments: ["-p", profile(for: command.path), command.path] + command.arguments,
            environment: command.environment,
            folder: command.folder,
            input: command.input,
            usesGitHubAccount: command.usesGitHubAccount
        )
    }

    /// The last rule that matches wins, so each refusal comes before its exceptions. Opening an app or sending it an
    /// event is refused because the app would work outside of the sandbox. A `.git` is refused in the temporary folder too:
    /// a folder that holds one could be moved to the code, and git starts the programs named in its settings.
    private func profile(for program: String) -> String {
        """
        (version 1)
        (allow default)
        (deny process-exec*)
        (allow process-exec* \(Self.files([program] + programs)))
        (deny file-write*)
        (allow file-write* (literal "/dev/null") \(Self.folders(writable)))
        (deny file-write* \(Self.folders(protected)))
        (deny file-write* (regex #"/\\.[gG][iI][tT](/|$)"))
        (deny file-read-data \(Self.folders(Self.privateFolders)))
        (allow file-read* file-read-data \(Self.folders([program] + readable + writable)))
        (deny appleevent-send)
        (deny lsopen)
        (deny job-creation)
        (deny mach-lookup (global-name "com.apple.pasteboard.1"))
        """
    }

    private static let privateFolders = ["/Users", "/Volumes", "/private/tmp", "/private/var/folders"]

    private static func files(_ paths: [String]) -> String {
        paths.map { "(literal \(quoted($0)))" }.joined(separator: " ")
    }

    private static func folders(_ paths: [String]) -> String {
        paths.isEmpty ? "(literal \"/nonexistent\")" : paths.map { "(subpath \(quoted($0)))" }.joined(separator: " ")
    }

    private static func quoted(_ path: String) -> String {
        let escaped = realPath(path).replacing("\\", with: "\\\\").replacing("\"", with: "\\\"")
        return "\"\(escaped)\""
    }

    /// The sandbox compares real paths, and the temporary folder of macOS is behind a link.
    private static func realPath(_ path: String) -> String {
        let values = try? URL(filePath: path).resourceValues(forKeys: [.canonicalPathKey])
        return values?.canonicalPath ?? path
    }
}
