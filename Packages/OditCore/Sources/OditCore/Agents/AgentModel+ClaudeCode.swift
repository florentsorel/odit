import Foundation

extension AgentModel {
    /// Asks Claude Code what it offers, without sending anything to a model.
    static let claudeCodeQuestion = #"{"type":"control_request","request_id":"models","request":{"subtype":"initialize"}}"# + "\n"

    /// For a version of Claude Code that does not answer.
    static let claudeCodeAliases = ["Fable", "Opus", "Sonnet", "Haiku"].map { name in
        AgentModel(id: name.lowercased(), name: name, efforts: [.low, .medium, .high, .veryHigh, .maximum])
    }

    static func readClaudeCodeAnswer(_ output: String) -> [AgentModel] {
        let models = output.split(separator: "\n").lazy
            .compactMap { try? JSONDecoder().decode(ClaudeCodeAnswer.self, from: Data($0.utf8)) }
            .first?.response.response.models ?? []
        let aliases = models.filter(\.isAlias)
        let versions = models.filter { $0.value != ClaudeCodeModel.defaultValue }
            .reduce(into: [AgentModel]()) { versions, model in
                if !versions.contains(where: { $0.id == model.resolvedModel }) { versions.append(model.version) }
            }
        return aliases.map(\.alias) + versions.sorted {
            $0.name.localizedStandardCompare($1.name) == .orderedDescending
        }.groupedByFamily
    }
}

private struct ClaudeCodeAnswer: Decodable {
    struct Response: Decodable {
        struct Content: Decodable {
            let models: [ClaudeCodeModel]
        }

        let response: Content
    }

    let response: Response
}

private struct ClaudeCodeModel: Decodable {
    static let defaultValue = "default"

    let value: String
    let resolvedModel: String
    let displayName: String
    let supportedEffortLevels: [String]?

    var isAlias: Bool {
        value != Self.defaultValue && value != resolvedModel && number != nil
    }

    var alias: AgentModel {
        AgentModel(id: value, name: displayName.family, currentVersion: number, efforts: efforts)
    }

    var version: AgentModel {
        AgentModel(id: resolvedModel, name: displayName, efforts: efforts)
    }

    private var number: String? {
        displayName.split(separator: " ").last.map(String.init).flatMap { $0.first?.isNumber == true ? $0 : nil }
    }

    private var efforts: [AgentEffort] {
        (supportedEffortLevels ?? []).map(AgentEffort.init)
    }
}

extension String {
    /// `Opus` in `Opus 5.5`.
    fileprivate var family: String {
        split(separator: " ").prefix { $0.first?.isNumber != true }.joined(separator: " ")
    }
}

extension [AgentModel] {
    /// The families in alphabetical order, each one from its latest version to its oldest.
    fileprivate var groupedByFamily: [AgentModel] {
        Dictionary(grouping: self, by: \.name.family).sorted { $0.key < $1.key }.flatMap(\.value)
    }
}
