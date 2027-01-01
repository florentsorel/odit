import Foundation

extension AgentModel {
    static func readCodexCatalog(_ output: String) -> [AgentModel] {
        let catalog = try? JSONDecoder.snakeCase.decode(CodexCatalog.self, from: Data(output.utf8))
        return (catalog?.models ?? []).filter { $0.visibility == "list" }.map { model in
            AgentModel(
                id: model.slug,
                name: model.displayName,
                efforts: model.supportedReasoningLevels.map { AgentEffort(rawValue: $0.effort) }
            )
        }
    }
}

private struct CodexCatalog: Decodable {
    struct Model: Decodable {
        struct Level: Decodable {
            let effort: String
        }

        let slug: String
        let displayName: String
        let visibility: String
        let supportedReasoningLevels: [Level]
    }

    let models: [Model]
}
