import Foundation

public struct OAuthTokens: Codable, Equatable, Sendable {
    static let refreshMargin: TimeInterval = 300

    let accessToken: String
    let refreshToken: String?
    let expiresAt: Date?

    public init(accessToken: String, refreshToken: String?, expiresAt: Date?) {
        self.accessToken = accessToken
        self.refreshToken = refreshToken
        self.expiresAt = expiresAt
    }

    func needsRefresh(at date: Date) -> Bool {
        guard let expiresAt else { return false }
        return expiresAt.timeIntervalSince(date) < Self.refreshMargin
    }
}
