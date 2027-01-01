import Foundation

public actor GitHubSession {
    private let store: any GitHubAccountStore
    private let commandLine: any GitHubCommandLine
    private let api: GitHubAPI
    private let deviceFlow: GitHubDeviceFlow
    private let now: @Sendable () -> Date
    private var account: GitHubAccount?
    private var refresh: Task<OAuthTokens, any Error>?
    private var pullRequests: [URL: PullRequestAnswer] = [:]

    public init(
        store: any GitHubAccountStore,
        commandLine: any GitHubCommandLine = InstalledGitHubCommandLine(),
        transport: any HTTPTransport = URLSessionTransport(),
        now: @escaping @Sendable () -> Date = { .now },
        sleep: @escaping @Sendable (Duration) async throws -> Void = { try await Task.sleep(for: $0) }
    ) {
        self.store = store
        self.commandLine = commandLine
        self.api = GitHubAPI(transport: transport)
        self.deviceFlow = GitHubDeviceFlow(transport: transport, now: now, sleep: sleep)
        self.now = now
    }

    public func restore() throws -> GitHubAccount? {
        account = try store.load()
        return account
    }

    public func requestCode() async throws -> DeviceCode {
        try await deviceFlow.requestCode()
    }

    public func signIn(approving code: DeviceCode) async throws -> GitHubAccount {
        try await signIn(with: .browser(deviceFlow.waitForApproval(of: code)))
    }

    public func signIn(with credential: GitHubCredential) async throws -> GitHubAccount {
        let login = try await api.login(token: accessToken(for: credential))
        try Task.checkCancellation()
        return try keep(GitHubAccount(login: login, credential: credential))
    }

    public func signOut() throws {
        account = nil
        pullRequests = [:]
        try store.delete()
    }

    public func catalog() async throws -> GitHubCatalog {
        try await api.catalog(token: accessToken())
    }

    /// One pull request that cannot be read does not hide the others.
    public func pullRequests(at pages: Set<URL>) async throws -> [URL: Result<PullRequest, GitHubError>] {
        let answers = await api.pullRequests(at: pages, token: try await accessToken(), known: pullRequests)
        pullRequests.merge(answers.compactMapValues { try? $0.get() }) { $1 }
        return answers.mapValues { $0.map(\.pullRequest) }
    }

    public func reviewThreads(at page: URL) async throws -> [ReviewThread] {
        try await api.reviewThreads(at: page, token: accessToken())
    }

    public func accessToken() async throws -> String {
        guard let account else { throw GitHubError.signInExpired }
        return try await accessToken(for: account.credential)
    }

    private func accessToken(for credential: GitHubCredential) async throws -> String {
        switch credential {
        case .browser(let tokens): try await validTokens(from: tokens).accessToken
        case .commandLine: try await commandLine.token()
        case .token(let token): token
        }
    }

    /// GitHub accepts a refresh token only once, so callers that arrive together share the same request.
    private func validTokens(from tokens: OAuthTokens) async throws -> OAuthTokens {
        guard tokens.needsRefresh(at: now()) else { return tokens }
        if let refresh { return try await refresh.value }
        let request = Task { [deviceFlow] in try await deviceFlow.refresh(tokens) }
        refresh = request
        defer { refresh = nil }
        let freshTokens = try await request.value
        try replace(tokens, with: freshTokens)
        return freshTokens
    }

    private func replace(_ tokens: OAuthTokens, with freshTokens: OAuthTokens) throws {
        guard var account, account.credential == .browser(tokens) else { throw GitHubError.signInExpired }
        account.credential = .browser(freshTokens)
        _ = try keep(account)
    }

    private func keep(_ account: GitHubAccount) throws -> GitHubAccount {
        self.account = account
        try store.save(account)
        return account
    }
}
