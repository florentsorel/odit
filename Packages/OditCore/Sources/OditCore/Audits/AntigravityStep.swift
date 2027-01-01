struct AntigravityStep: Decodable {
    struct Tool: Decodable {
        let parameters: Parameters?
    }

    struct Parameters: Decodable {
        enum CodingKeys: String, CodingKey {
            case path = "Path"
            case query = "Query"
            case pattern = "Pattern"
        }

        let path: String?
        let query: String?
        let pattern: String?
    }

    let state: String
    let stepType: String
    let toolName: String?
    let textDelta: String?
    let toolInfo: Tool?

    /// The report comes as the text of the last answer, so an answer that starts like JSON is the report.
    var auditEvent: AuditEvent? {
        switch (stepType, toolName, state) {
        case ("agent_response", _, _):
            return textDelta.map { $0.hasPrefix("{") ? .startedReport : .continued($0) }
        case ("tool", "read_file", "ACTIVE"):
            return toolInfo?.parameters?.path.map(AuditEvent.read)
        case ("tool", "edit_file", "ACTIVE"), ("tool", "write_file", "ACTIVE"),
             ("tool", "multi_replace_file_content", "ACTIVE"), ("tool", "sed_file", "ACTIVE"):
            return toolInfo?.parameters?.path.map(AuditEvent.edited)
        case ("tool", "grep_search", "ACTIVE"), ("tool", "find_by_name", "ACTIVE"):
            return (toolInfo?.parameters?.query ?? toolInfo?.parameters?.pattern).map(AuditEvent.searched)
        default:
            return nil
        }
    }
}
