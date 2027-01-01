import Foundation

extension GitHubAPI {
    func pullRequests(
        at pages: Set<URL>,
        token: String,
        known: [URL: PullRequestAnswer]
    ) async -> [URL: Result<PullRequestAnswer, GitHubError>] {
        await withTaskGroup { group in
            for page in pages {
                group.addTask { (page, await result(at: page, token: token, known: known[page])) }
            }
            return await group.reduce(into: [:]) { $0[$1.0] = $1.1 }
        }
    }

    private func result(at page: URL, token: String, known: PullRequestAnswer?) async -> Result<PullRequestAnswer, GitHubError> {
        do {
            return .success(try await pullRequest(at: page, token: token, known: known))
        } catch {
            return .failure(GitHubError(error))
        }
    }
}
