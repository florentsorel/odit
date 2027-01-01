import Foundation

struct GitHubAPI: Sendable {
    private static let host = "https://api.github.com"

    let transport: any HTTPTransport

    func login(token: String) async throws -> String {
        let (data, _) = try await get(URL("\(Self.host)/user", strategy: .url), token: token)
        return try JSONDecoder.snakeCase.decode(AccountResponse.self, from: data).login
    }

    func catalog(token: String) async throws -> GitHubCatalog {
        async let organizations: [AccountResponse] = allPages(of: "user/orgs", token: token)
        async let repositories: [RepositoryResponse] = allPages(of: "user/repos", token: token)
        return try await GitHubCatalog(
            organizationIDs: organizations.map(\.login),
            repositories: repositories.filter(\.isActive).map(\.entry)
        )
    }

    /// The page of a pull request and its address in the API differ by one letter: `/pull/7` and `/pulls/7`.
    func pullRequest(at page: URL, token: String, known: PullRequestAnswer? = nil) async throws -> PullRequestAnswer {
        guard let path = page.path().wholeMatch(of: /\/([^\/]+\/[^\/]+)\/pull\/(\d+)/) else { throw GitHubError.unexpected }
        var request = URLRequest.gitHubAPI(try URL("\(Self.host)/repos/\(path.1)/pulls/\(path.2)", strategy: .url), token: token)
        request.setValue(known?.tag, forHTTPHeaderField: "If-None-Match")
        let (data, response) = try await answer(to: request)
        if response.statusCode == 304, let known { return known }
        return PullRequestAnswer(
            pullRequest: try JSONDecoder.snakeCase.decode(PullRequestResponse.self, from: data).pullRequest,
            tag: response.value(forHTTPHeaderField: "ETag")
        )
    }

    func reviewThreads(at page: URL, token: String) async throws -> [ReviewThread] {
        guard let path = page.path().wholeMatch(of: /\/([^\/]+)\/([^\/]+)\/pull\/(\d+)/), let number = Int(path.3) else {
            throw GitHubError.unexpected
        }
        var request = URLRequest.gitHubAPI(try URL("\(Self.host)/graphql", strategy: .url), token: token)
        request.httpMethod = "POST"
        request.httpBody = try JSONEncoder().encode(
            ReviewQuery(variables: .init(owner: String(path.1), name: String(path.2), number: number))
        )
        let (data, _) = try await answer(to: request)
        return try JSONDecoder().decode(ReviewResponse.self, from: data).threads
    }

    private func allPages<Item: Decodable & Sendable>(of path: String, token: String) async throws -> [Item] {
        var items: [Item] = []
        var nextURL: URL? = try URL("\(Self.host)/\(path)?per_page=100", strategy: .url)
        while let url = nextURL {
            let (data, response) = try await get(url, token: token)
            items += try JSONDecoder.snakeCase.decode([Item].self, from: data)
            nextURL = response.nextPageURL
        }
        return items
    }

    private func get(_ url: URL, token: String) async throws -> (Data, HTTPURLResponse) {
        try await answer(to: .gitHubAPI(url, token: token))
    }

    private func answer(to request: URLRequest) async throws -> (Data, HTTPURLResponse) {
        let (data, response) = try await transport.send(request)
        switch response.statusCode {
        case 200, 304: return (data, response)
        case 401: throw GitHubError.unauthorized
        case 403, 429: throw response.isRateLimited ? GitHubError.rateLimited(until: response.rateLimitEnd(from: .now)) : GitHubError.unexpected
        default: throw GitHubError.unexpected
        }
    }
}
