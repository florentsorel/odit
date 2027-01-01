/// GitHub shows the account that owns the address. An address made up for an agent can belong to a person who has nothing
/// to do with it, so this is the one of the official account of the agent, or the `noreply` one that GitHub gives to it.
struct AgentSignature: Sendable {
    let product: String
    let email: String

    /// The models of Claude already have its name, and Antigravity runs the models of others.
    func name(withModel model: String?) -> String {
        guard let model, !model.isEmpty else { return product }
        return model.hasPrefix(product) ? model : "\(product) (\(model))"
    }
}
