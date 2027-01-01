import Foundation

extension AuditReport {
    /// An agent can name a file that does not exist. The link to it would lead nowhere.
    func keepingLocations(in clone: URL) -> AuditReport {
        AuditReport(summary: summary, findings: findings.map { finding in
            var finding = finding
            finding.locations = finding.locations.compactMap { $0.checked(in: clone) }
            return finding
        })
    }
}

extension SourceLocation {
    fileprivate func checked(in clone: URL) -> SourceLocation? {
        guard let relativePath = clone.relativePath(of: path),
              FileManager.default.fileExists(atPath: clone.appending(path: relativePath).path(percentEncoded: false))
        else { return nil }
        return SourceLocation(path: relativePath, line: max(line, 1))
    }
}
