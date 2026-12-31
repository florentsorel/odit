public enum SidebarItem: Hashable, Sendable, RawRepresentable {
    case findings(FindingFilter)
    case repository(Repository.ID)

    private static let findingsPrefix = "findings:"
    private static let repositoryPrefix = "repository:"

    public init?(rawValue: String) {
        if rawValue.hasPrefix(Self.findingsPrefix),
           let filter = FindingFilter(rawValue: String(rawValue.dropFirst(Self.findingsPrefix.count))) {
            self = .findings(filter)
        } else if rawValue.hasPrefix(Self.repositoryPrefix), rawValue.count > Self.repositoryPrefix.count {
            self = .repository(String(rawValue.dropFirst(Self.repositoryPrefix.count)))
        } else {
            return nil
        }
    }

    public var rawValue: String {
        switch self {
        case .findings(let filter): Self.findingsPrefix + filter.rawValue
        case .repository(let id): Self.repositoryPrefix + id
        }
    }
}
