import Foundation

struct TokenResponse: Decodable {
    let accessToken: String?
    let refreshToken: String?
    let expiresIn: Int?
    let error: String?
    let interval: Int?

    func tokens(receivedAt date: Date) throws -> OAuthTokens {
        guard let accessToken else { throw GitHubError.unexpected }
        return OAuthTokens(
            accessToken: accessToken,
            refreshToken: refreshToken,
            expiresAt: expiresIn.map { date.addingTimeInterval(TimeInterval($0)) }
        )
    }
}
