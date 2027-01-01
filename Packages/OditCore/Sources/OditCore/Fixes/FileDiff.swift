public struct FileDiff: Identifiable, Equatable, Sendable {
    public enum Change: Equatable, Sendable {
        case added
        case deleted
        case modified
        case renamed(from: String)
    }

    public struct Line: Equatable, Sendable {
        public enum Kind: Sendable {
            case context
            case added
            case removed
        }

        public let kind: Kind
        public let text: String
        public let oldNumber: Int?
        public let newNumber: Int?
    }

    public struct Hunk: Equatable, Sendable {
        public let context: String
        public internal(set) var lines: [Line] = []
    }

    public internal(set) var path: String
    public internal(set) var change = Change.modified
    public internal(set) var isBinary = false
    public internal(set) var hunks: [Hunk] = []

    public var id: String {
        path
    }

    public var addedLineCount: Int {
        count(.added)
    }

    public var removedLineCount: Int {
        count(.removed)
    }

    private func count(_ kind: Line.Kind) -> Int {
        hunks.reduce(0) { $0 + $1.lines.count { $0.kind == kind } }
    }
}
