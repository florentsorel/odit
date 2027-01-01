public enum VisibilityFilter: CaseIterable, Identifiable, Sendable {
    case all
    case `public`
    case `private`

    public var id: Self { self }

    func contains(_ repository: Repository) -> Bool {
        switch self {
        case .all: true
        case .public: !repository.isPrivate
        case .private: repository.isPrivate
        }
    }
}
