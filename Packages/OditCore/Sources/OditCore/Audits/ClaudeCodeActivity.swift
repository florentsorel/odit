import Foundation

struct ClaudeCodeActivity: Decodable {
    static let reportTool = "StructuredOutput"

    struct Message: Decodable {
        let content: [Block]
    }

    struct Event: Decodable {
        let contentBlock: Block?
    }

    struct Block: Decodable {
        struct Input: Decodable {
            let filePath: String?
            let pattern: String?
        }

        let type: String
        let name: String?
        let text: String?
        let input: Input?

        var auditEvent: AuditEvent? {
            switch (type, name) {
            case ("text", _):
                let said = text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
                return said.isEmpty ? nil : .said(said)
            case ("tool_use", "Read"):
                return input?.filePath.map(AuditEvent.read)
            case ("tool_use", "Edit"), ("tool_use", "Write"):
                return input?.filePath.map(AuditEvent.edited)
            case ("tool_use", "Grep"), ("tool_use", "Glob"):
                return input?.pattern.map(AuditEvent.searched)
            default:
                return nil
            }
        }
    }

    let message: Message?
    let event: Event?
}
