enum GitHubRemote {
    @Sendable static func url(of repositoryID: Repository.ID) -> String {
        "https://github.com/\(repositoryID).git"
    }
}
