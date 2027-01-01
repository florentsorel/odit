/// The address is the one GitHub gives to every account, so that a commit never shows a private one.
struct CommitAuthor: Decodable, Equatable, Sendable {
    let id: Int
    let login: String
    let name: String?

    var displayName: String {
        name.flatMap { $0.isEmpty ? nil : $0 } ?? login
    }

    var email: String {
        "\(id)+\(login)@users.noreply.github.com"
    }
}
