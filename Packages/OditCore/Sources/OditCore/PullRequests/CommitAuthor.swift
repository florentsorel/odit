/// GitHub compares addresses when it squashes a pull request: a person who merges with another address than the one of
/// the commits is added as co-author of their own work.
struct CommitAuthor: Equatable, Sendable {
    let account: CommitAccount
    /// The address of the last commit of this account in the repository, so it is already public there.
    let knownEmail: String?

    var displayName: String {
        account.name.flatMap { $0.isEmpty ? nil : $0 } ?? account.login
    }

    var email: String {
        knownEmail ?? "\(account.id)+\(account.login)@users.noreply.github.com"
    }
}
