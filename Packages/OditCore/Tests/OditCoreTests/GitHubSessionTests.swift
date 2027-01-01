import Foundation
@testable import OditCore
import Testing

struct GitHubSessionTests {
    private static let tokenPath = "/login/oauth/access_token"
    private static let emptyCatalog: [String: [StubTransport.Reply]] = [
        "/user/orgs": [.json("[]"), .json("[]")],
        "/user/repos": [.json("[]"), .json("[]")],
    ]

    private let clock = TestClock()

    @Test func signInKeepsTheAccount() async throws {
        let store = StubAccountStore()
        let session = session(store, StubTransport(["/user": [.json(#"{"login":"octocat"}"#)]]))
        let account = try await session.signIn(with: .token("pasted"))
        #expect(account == GitHubAccount(login: "octocat", credential: .token("pasted")))
        #expect(store.load() == account)
    }

    @Test func aRefusedTokenIsNotKept() async {
        let store = StubAccountStore()
        let session = session(store, StubTransport(["/user": [.json("{}", status: 401)]]))
        await #expect(throws: GitHubError.unauthorized) { try await session.signIn(with: .token("wrong")) }
        #expect(store.load() == nil)
    }

    @Test func theCommandLineTokenIsNeverStored() async throws {
        let store = StubAccountStore()
        let transport = StubTransport(["/user": [.json(#"{"login":"octocat"}"#)]])
        _ = try await session(store, transport).signIn(with: .commandLine)
        #expect(store.load()?.credential == .commandLine)
        #expect(await transport.authorizations(at: "/user") == ["Bearer cli-token"])
    }

    @Test func aValidTokenIsUsedAsIs() async throws {
        let transport = StubTransport(Self.emptyCatalog)
        let session = session(StubAccountStore(account(expiresIn: 3600)), transport)
        _ = try await session.restore()
        _ = try await session.catalog()
        #expect(await transport.bodies(at: Self.tokenPath).isEmpty)
    }

    @Test func callersShareOneRefreshAndTheNewTokensAreKept() async throws {
        let store = StubAccountStore(account(expiresIn: 60))
        let refreshed = #"{"access_token":"new","refresh_token":"new-refresh","expires_in":28800}"#
        let transport = StubTransport(Self.emptyCatalog.merging([Self.tokenPath: [.json(refreshed)]]) { $1 })
        let session = session(store, transport)
        _ = try await session.restore()
        async let first = session.catalog()
        async let second = session.catalog()
        _ = try await (first, second)
        #expect(await transport.bodies(at: Self.tokenPath).count == 1)
        #expect(await transport.authorizations(at: "/user/repos") == ["Bearer new", "Bearer new"])
        #expect(store.load()?.credential == .browser(OAuthTokens(
            accessToken: "new", refreshToken: "new-refresh", expiresAt: clock.start.addingTimeInterval(28800)
        )))
    }

    @Test func signOutForgetsTheAccount() async throws {
        let store = StubAccountStore(account(expiresIn: 3600))
        let session = session(store, StubTransport([:]))
        _ = try await session.restore()
        try await session.signOut()
        #expect(store.load() == nil)
        await #expect(throws: GitHubError.signInExpired) { try await session.catalog() }
    }

    private func session(_ store: StubAccountStore, _ transport: StubTransport) -> GitHubSession {
        GitHubSession(
            store: store,
            commandLine: StubCommandLine(),
            transport: transport,
            now: { [clock] in clock.now },
            sleep: { [clock] in clock.sleep($0) }
        )
    }

    private func account(expiresIn seconds: TimeInterval) -> GitHubAccount {
        GitHubAccount(login: "octocat", credential: .browser(OAuthTokens(
            accessToken: "old", refreshToken: "old-refresh", expiresAt: clock.start.addingTimeInterval(seconds)
        )))
    }
}
