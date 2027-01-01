/// The tag asks GitHub for this pull request again only if it changed. An unchanged one does not count in the limit of
/// requests of the account.
struct PullRequestAnswer: Equatable, Sendable {
    let pullRequest: PullRequest
    let tag: String?
}
