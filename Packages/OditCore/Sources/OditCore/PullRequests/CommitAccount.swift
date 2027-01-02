struct CommitAccount: Decodable, Equatable, Sendable {
    let id: Int
    let login: String
    let name: String?
}
