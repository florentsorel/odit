import Foundation

extension AuditEvent {
    func relative(to clone: URL) -> AuditEvent {
        if case .read(let path) = self, let relativePath = clone.relativePath(of: path) {
            .read(path: relativePath)
        } else {
            self
        }
    }
}
