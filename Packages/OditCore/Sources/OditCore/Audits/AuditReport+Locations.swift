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
        let root = clone.resolvingSymlinksInPath().path(percentEncoded: false)
        let url = path.hasPrefix("/") ? URL(filePath: path) : clone.appending(path: path)
        let file = url.resolvingSymlinksInPath().path(percentEncoded: false)
        let prefix = root.hasSuffix("/") ? root : root + "/"
        guard file.hasPrefix(prefix), FileManager.default.fileExists(atPath: file) else { return nil }
        return SourceLocation(path: String(file.dropFirst(prefix.count)), line: max(line, 1))
    }
}
