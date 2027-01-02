import Foundation

public enum AuditFrequency: String, CaseIterable, Codable, Identifiable, Sendable {
    case every20Minutes
    case hourly
    case every3Hours
    case onlyOnRequest

    public var id: Self { self }

    var interval: TimeInterval? {
        switch self {
        case .every20Minutes: 20 * 60
        case .hourly: 3600
        case .every3Hours: 3 * 3600
        case .onlyOnRequest: nil
        }
    }
}
