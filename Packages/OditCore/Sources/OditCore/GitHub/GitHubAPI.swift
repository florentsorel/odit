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
    func pullRequest(at page: URL, token: String) async throws -> PullRequest {
        guard let path = page.path().wholeMatch(of: /\/([^\/]+\/[^\/]+)\/pull\/(\d+)/) else { throw GitHubError.unexpected }
        let (data, _) = try await get(URL("\(Self.host)/repos/\(path.1)/pulls/\(path.2)", strategy: .url), token: token)
        return try JSONDecoder.snakeCase.decode(PullRequestResponse.self, from: data).pullRequest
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
        let (data, response) = try await transport.send(.gitHubAPI(url, token: token))
        switch response.statusCode {
        case 200: return (data, response)
        case 401: throw GitHubError.unauthorized
        case 403, 429: throw response.hasNoRequestLeft ? GitHubError.rateLimited : GitHubError.unexpected
        default: throw GitHubError.unexpected
        }
    }
}
