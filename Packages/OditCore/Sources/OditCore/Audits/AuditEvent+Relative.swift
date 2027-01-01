import Foundation

extension AuditEvent {
    func relative(to code: URL) -> AuditEvent {
        switch self {
        case .read(let path): .read(path: code.relativePath(of: path) ?? path)
        case .edited(let path): .edited(path: code.relativePath(of: path) ?? path)
        default: self
        }
    }
}
