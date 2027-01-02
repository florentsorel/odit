extension ReportedFinding {
    /// The same problem in two places is two findings: each one has its own proof and its own fix.
    func repeats(_ other: ReportedFinding) -> Bool {
        hasTitle(other.title) && (locations.isEmpty || Set(locations) == Set(other.locations))
    }

    /// Lines move from one commit to the next, so only the files are compared with an earlier audit. A rejected finding
    /// never comes back, wherever it is, and a fixed one can: the fix may not have worked.
    func repeats(_ known: Finding) -> Bool {
        guard hasTitle(known.title) else { return false }
        return switch known.status {
        case .fixed: false
        case .rejected: true
        default: locations.isEmpty || known.locations.isEmpty || !files.isDisjoint(with: known.locations.map(\.path))
        }
    }

    private var files: Set<String> {
        Set(locations.map(\.path))
    }

    private func hasTitle(_ title: String) -> Bool {
        self.title.lowercased() == title.lowercased()
    }
}
