/// The agent that wrote a fix, as a commit names it.
public struct CoAuthor: Equatable, Sendable {
    public let name: String
    let email: String

    /// `nil` for an agent that Odit does not know.
    public init?(agentID: Agent.ID, model: String?) {
        guard let signature = AgentProfile.profile(of: agentID)?.signature else { return nil }
        name = signature.name(withModel: model?.readableModelName)
        email = signature.email
    }

    var trailer: String {
        "Co-Authored-By: \(name) <\(email)>"
    }
}
