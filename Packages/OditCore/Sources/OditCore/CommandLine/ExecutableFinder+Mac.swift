import Foundation

extension ExecutableFinder {
    /// An app opened from the Finder does not get the PATH of the shell, so the usual install folders are listed.
    private static let systemFolders = ["/opt/homebrew/bin", "/usr/local/bin", "/opt/local/bin"]
    private static let homeFolders = [
        ".local/bin", ".claude/local", ".bun/bin", ".volta/bin", ".npm-global/bin", ".cargo/bin",
        ".asdf/shims", ".local/share/mise/shims",
    ]

    public static var mac: ExecutableFinder {
        let home = NSHomeDirectory()
        let folders = homeFolders.map { "\(home)/\($0)" } + systemFolders + nodeVersionFolders(in: home)
        return ExecutableFinder(folders: folders) { FileManager.default.isExecutableFile(atPath: $0) }
    }

    private static func nodeVersionFolders(in home: String) -> [String] {
        let root = "\(home)/.nvm/versions/node"
        let versions = (try? FileManager.default.contentsOfDirectory(atPath: root)) ?? []
        return versions.map { "\(root)/\($0)/bin" }
    }
}
