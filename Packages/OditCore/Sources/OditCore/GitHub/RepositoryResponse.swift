struct RepositoryResponse: Decodable {
    let name: String
    let owner: AccountResponse
    let archived: Bool
    let disabled: Bool

    var isActive: Bool {
        !archived && !disabled
    }

    var entry: GitHubCatalog.Entry {
        GitHubCatalog.Entry(organizationID: owner.login, name: name)
    }
}
