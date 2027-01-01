import Foundation

struct RepositoryResponse: Decodable {
    let name: String
    let owner: AccountResponse
    let `private`: Bool
    let archived: Bool
    let disabled: Bool
    let pushedAt: Date?

    var isActive: Bool {
        !archived && !disabled
    }

    var entry: GitHubCatalog.Entry {
        GitHubCatalog.Entry(organizationID: owner.login, name: name, isPrivate: `private`, lastPush: pushedAt)
    }
}
