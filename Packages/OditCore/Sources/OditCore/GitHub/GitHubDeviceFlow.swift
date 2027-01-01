import Foundation

struct GitHubDeviceFlow: Sendable {
    private static let codeURL = "https://github.com/login/device/code"
    private static let tokenURL = "https://github.com/login/oauth/access_token"

    let transport: any HTTPTransport
    let now: @Sendable () -> Date
    let sleep: @Sendable (Duration) async throws -> Void

    func requestCode() async throws -> DeviceCode {
        let fields = ["client_id": GitHubOAuthApp.clientID, "scope": GitHubOAuthApp.scopes.joined(separator: " ")]
        let (data, _) = try await transport.send(.gitHubForm(URL(Self.codeURL, strategy: .url), fields: fields))
        return try JSONDecoder.snakeCase.decode(DeviceCodeResponse.self, from: data).code(receivedAt: now())
    }

    func waitForApproval(of code: DeviceCode) async throws -> OAuthTokens {
        var interval = code.pollingInterval
        while now() < code.expiresAt {
            try await sleep(.seconds(interval))
            guard let response = try await pollIgnoringConnectionLoss(code) else { continue }
            switch response.error {
            case nil: return try response.tokens(receivedAt: now())
            case "authorization_pending": continue
            case "slow_down": interval = response.interval ?? interval + 5
            case "access_denied": throw GitHubError.approvalDenied
            case "expired_token": throw GitHubError.codeExpired
            default: throw GitHubError.unexpected
            }
        }
        throw GitHubError.codeExpired
    }

    func refresh(_ tokens: OAuthTokens) async throws -> OAuthTokens {
        guard let refreshToken = tokens.refreshToken else { throw GitHubError.signInExpired }
        let response = try await requestTokens(["grant_type": "refresh_token", "refresh_token": refreshToken])
        guard response.error == nil else { throw GitHubError.signInExpired }
        return try response.tokens(receivedAt: now())
    }

    private func pollIgnoringConnectionLoss(_ code: DeviceCode) async throws -> TokenResponse? {
        do {
            return try await requestTokens([
                "device_code": code.secret,
                "grant_type": "urn:ietf:params:oauth:grant-type:device_code",
            ])
        } catch is URLError {
            return nil
        }
    }

    private func requestTokens(_ fields: [String: String]) async throws -> TokenResponse {
        let fields = fields.merging(["client_id": GitHubOAuthApp.clientID]) { current, _ in current }
        let (data, _) = try await transport.send(.gitHubForm(URL(Self.tokenURL, strategy: .url), fields: fields))
        return try JSONDecoder.snakeCase.decode(TokenResponse.self, from: data)
    }
}
