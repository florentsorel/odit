public struct AuditProgress: Equatable, Sendable {
    public enum Step: Int, CaseIterable, Comparable, Sendable {
        case download
        case reading
        case report

        public static func < (lhs: Step, rhs: Step) -> Bool {
            lhs.rawValue < rhs.rawValue
        }
    }

    public struct Entry: Identifiable, Equatable, Sendable {
        public enum Content: Equatable, Sendable {
            case downloaded(commit: String)
            case said(String)
            case read(paths: [String])
            case searched(patterns: [String])
            case edited(paths: [String])
            case ran(commands: [String])
        }

        public let id: Int
        public fileprivate(set) var content: Content
    }

    public private(set) var step = Step.download
    public private(set) var entries: [Entry] = []
    private var readPaths: Set<String> = []

    public init() {}

    public var readFileCount: Int {
        readPaths.count
    }

    public mutating func add(_ event: AuditEvent) {
        switch event {
        case .downloaded(let commit):
            step = .reading
            append(.downloaded(commit: commit))
        case .said(let text):
            append(.said(text))
        case .continued(let text):
            appendText(text)
        case .read(let path):
            readPaths.insert(path)
            appendRead(path)
        case .searched(let pattern):
            appendSearch(pattern)
        case .edited(let path):
            appendEdit(path)
        case .ran(let command):
            appendCommand(command)
        case .startedReport:
            step = .report
        }
    }

    private mutating func appendText(_ text: String) {
        guard step != .report else { return }
        if case .said(let start) = entries.last?.content {
            replaceLast(with: .said(start + text))
        } else if !text.allSatisfy(\.isWhitespace) {
            append(.said(text))
        }
    }

    private mutating func appendRead(_ path: String) {
        if case .read(let paths) = entries.last?.content {
            replaceLast(with: .read(paths: paths.contains(path) ? paths : paths + [path]))
        } else {
            append(.read(paths: [path]))
        }
    }

    private mutating func appendEdit(_ path: String) {
        if case .edited(let paths) = entries.last?.content {
            replaceLast(with: .edited(paths: paths.contains(path) ? paths : paths + [path]))
        } else {
            append(.edited(paths: [path]))
        }
    }

    private mutating func appendSearch(_ pattern: String) {
        if case .searched(let patterns) = entries.last?.content {
            replaceLast(with: .searched(patterns: patterns + [pattern]))
        } else {
            append(.searched(patterns: [pattern]))
        }
    }

    private mutating func appendCommand(_ command: String) {
        if case .ran(let commands) = entries.last?.content {
            replaceLast(with: .ran(commands: commands + [command]))
        } else {
            append(.ran(commands: [command]))
        }
    }

    private mutating func append(_ content: Entry.Content) {
        entries.append(Entry(id: entries.count, content: content))
    }

    private mutating func replaceLast(with content: Entry.Content) {
        entries[entries.count - 1].content = content
    }
}
