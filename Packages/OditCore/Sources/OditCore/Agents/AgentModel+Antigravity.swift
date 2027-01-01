import Foundation

extension AgentModel {
    /// Antigravity lists one line per model and effort, as in `gemini-pro-high<TAB>Gemini Pro (High)`.
    static func readAntigravityList(_ output: String) -> [AgentModel] {
        var models: [AgentModel] = []
        for entry in output.split(separator: "\n").compactMap(antigravityEntry) {
            if let index = models.firstIndex(where: { $0.id == entry.id }) {
                models[index] = models[index].adding(entry.efforts)
            } else {
                models.append(entry)
            }
        }
        return models
    }

    private static func antigravityEntry(_ line: Substring) -> AgentModel? {
        let columns = line.split(separator: "\t").map { $0.trimmingCharacters(in: .whitespaces) }
        guard columns.count == 2 else { return nil }
        let (id, name) = (columns[0], columns[1])
        guard let effort = AgentEffort.ascending.first(where: { id.hasSuffix("-\($0.rawValue)") }) else {
            return AgentModel(id: id, name: name)
        }
        return AgentModel(
            id: String(id.dropLast(effort.rawValue.count + 1)),
            name: name.replacing(/\ \([^)]*\)$/, with: ""),
            efforts: [effort]
        )
    }

    private func adding(_ newEfforts: [AgentEffort]) -> AgentModel {
        let all = Set(efforts + newEfforts)
        return AgentModel(id: id, name: name, efforts: AgentEffort.ascending.filter(all.contains))
    }
}
