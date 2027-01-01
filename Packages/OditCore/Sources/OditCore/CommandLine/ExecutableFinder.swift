import Foundation

public struct ExecutableFinder: Sendable {
    private let folders: [String]
    private let isExecutable: @Sendable (String) -> Bool

    public init(folders: [String], isExecutable: @escaping @Sendable (String) -> Bool) {
        self.folders = folders
        self.isExecutable = isExecutable
    }

    /// Some agents are scripts that look for `node` in the PATH, which an app opened from the Finder does not have.
    var searchPath: String {
        (folders + ["/usr/bin", "/bin", "/usr/sbin", "/sbin"]).joined(separator: ":")
    }

    public func path(of command: String) -> String? {
        folders.lazy.map { "\($0)/\(command)" }.first(where: isExecutable)
    }
}
