import Foundation
@testable import OditCore
import Testing

struct GitHubDeviceFlowTests {
    private static let tokenPath = "/login/oauth/access_token"
    private static let pending = StubTransport.Reply.json(#"{"error":"authorization_pending"}"#)
    private static let granted = StubTransport.Reply.json(
        #"{"access_token":"access","refresh_token":"refresh","expires_in":28800,"token_type":"bearer"}"#
    )

    private let clock = TestClock()

    @Test func requestsACodeForTheApp() async throws {
        let transport = StubTransport(["/login/device/code": [.json("""
            {"device_code":"secret","user_code":"ABCD-1234","verification_uri":"https://github.com/login/device",
            "expires_in":900,"interval":5}
            """)]])
        let code = try await flow(transport).requestCode()
        #expect(code.userCode == "ABCD-1234")
        #expect(code.verificationURL.absoluteString == "https://github.com/login/device")
        #expect(code.expiresAt == clock.start.addingTimeInterval(900))
        #expect(await transport.bodies(at: "/login/device/code") == ["client_id=\(GitHubOAuthApp.clientID)&scope=repo%20read:org"])
    }

    @Test func waitsUntilThePersonApproves() async throws {
        let transport = StubTransport([Self.tokenPath: [Self.pending, Self.pending, Self.granted]])
        let tokens = try await flow(transport).waitForApproval(of: code())
        #expect(tokens == OAuthTokens(
            accessToken: "access", refreshToken: "refresh", expiresAt: clock.start.addingTimeInterval(15 + 28800)
        ))
        #expect(clock.sleeps == [5, 5, 5])
    }

    @Test func slowsDownWhenGitHubAsks() async throws {
        let transport = StubTransport([Self.tokenPath: [.json(#"{"error":"slow_down","interval":10}"#), Self.granted]])
        _ = try await flow(transport).waitForApproval(of: code())
        #expect(clock.sleeps == [5, 10])
    }

    @Test func keepsWaitingWhenTheConnectionDrops() async throws {
        let transport = StubTransport([Self.tokenPath: [.failure(.notConnectedToInternet), Self.granted]])
        #expect(try await flow(transport).waitForApproval(of: code()).accessToken == "access")
    }

    @Test(arguments: [
        ("access_denied", GitHubError.approvalDenied),
        ("expired_token", .codeExpired),
        ("device_flow_disabled", .unexpected),
    ])
    func stopsOnAFinalAnswer(answer: String, expected: GitHubError) async {
        let transport = StubTransport([Self.tokenPath: [.json(#"{"error":"\#(answer)"}"#)]])
        await #expect(throws: expected) { try await flow(transport).waitForApproval(of: code()) }
    }

    @Test func stopsWhenTheCodeExpires() async {
        let transport = StubTransport([Self.tokenPath: [Self.pending, Self.pending, Self.pending]])
        await #expect(throws: GitHubError.codeExpired) { try await flow(transport).waitForApproval(of: code(lifetime: 10)) }
    }

    @Test func refreshesWithoutAClientSecret() async throws {
        let transport = StubTransport([Self.tokenPath: [Self.granted]])
        let old = OAuthTokens(accessToken: "old", refreshToken: "old-refresh", expiresAt: clock.start)
        #expect(try await flow(transport).refresh(old).accessToken == "access")
        #expect(await transport.bodies(at: Self.tokenPath)
            == ["client_id=\(GitHubOAuthApp.clientID)&grant_type=refresh_token&refresh_token=old-refresh"])
    }

    @Test func aRefusedRefreshEndsTheSignIn() async {
        let transport = StubTransport([Self.tokenPath: [.json(#"{"error":"bad_refresh_token"}"#)]])
        let old = OAuthTokens(accessToken: "old", refreshToken: "old-refresh", expiresAt: clock.start)
        await #expect(throws: GitHubError.signInExpired) { try await flow(transport).refresh(old) }
    }

    private func flow(_ transport: StubTransport) -> GitHubDeviceFlow {
        GitHubDeviceFlow(transport: transport, now: { [clock] in clock.now }, sleep: { [clock] in clock.sleep($0) })
    }

    private func code(lifetime: TimeInterval = 900) -> DeviceCode {
        DeviceCode(
            userCode: "ABCD-1234",
            verificationURL: URL(string: "https://github.com/login/device")!,
            secret: "secret",
            expiresAt: clock.start.addingTimeInterval(lifetime),
            pollingInterval: 5
        )
    }
}
