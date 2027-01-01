import Foundation

struct RepositoryCloner: Sendable {
    let git: GitCommandLine

    func clone(_ repositoryID: Repository.ID, token: String, into folder: URL) async throws -> String {
        let path = folder.path(percentEncoded: false)
        try await git.output(
            [
                "clone", "--quiet", "--depth", "1", "--single-branch", "--no-tags",
                GitHubRemote.url(of: repositoryID), path,
            ],
            token: token
        )
        return try await git.output(["-C", path, "rev-parse", "HEAD"]).firstLine
    }
}
