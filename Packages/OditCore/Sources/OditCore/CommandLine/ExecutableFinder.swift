import Foundation

public struct ExecutableFinder: Sendable {
    private let folders: [String]
    private let isExecutable: @Sendable (String) -> Bool

    public init(folders: [String], isExecutable: @escaping @Sendable (String) -> Bool) {
        self.folders = folders
        self.isExecutable = isExecutable
    }

    public func path(of command: String) -> String? {
        folders.lazy.map { "\($0)/\(command)" }.first(where: isExecutable)
    }
}
