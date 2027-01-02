extension ReportedFinding {
    /// Lines move from one commit to the next, so only the files are compared with an earlier audit. A rejected finding
    /// never comes back, wherever it is, and a fixed one can: the fix may not have worked. When the same problem was
    /// fixed here and rejected elsewhere, it is the one that was fixed here.
    func repeats(anyOf findings: [Finding]) -> Bool {
        let known = findings.filter { hasTitle($0.title) }
        let wasFixedHere = known.contains { $0.status == .fixed && sharesFile(with: $0) }
        return known.contains { finding in
            switch finding.status {
            case .fixed: false
            case .rejected: !wasFixedHere || finding.locations.isEmpty || sharesFile(with: finding)
            default: locations.isEmpty || finding.locations.isEmpty || sharesFile(with: finding)
            }
        }
    }

    fileprivate func hasTitle(_ title: String) -> Bool {
        self.title.lowercased() == title.lowercased()
    }

    private func sharesFile(with finding: Finding) -> Bool {
        !Set(locations.map(\.path)).isDisjoint(with: finding.locations.map(\.path))
    }
}

extension [ReportedFinding] {
    /// The same problem in two places is two findings: each one has its own proof and its own fix. One that does not say
    /// where it is repeats any other with its title.
    func withoutRepeats() -> [ReportedFinding] {
        reduce(into: []) { kept, reported in
            let others = filter { $0.hasTitle(reported.title) }
            let isVague = reported.locations.isEmpty && others.contains { !$0.locations.isEmpty }
            let isKept = kept.contains { $0.hasTitle(reported.title) && Set($0.locations) == Set(reported.locations) }
            if !isVague && !isKept { kept.append(reported) }
        }
    }
}
