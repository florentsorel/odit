import Foundation

extension AuditAdapter {
    /// `--restricted` removes the shell and the web and keeps the file tools inside the current folder, links included.
    /// `--safe-mode` ignores the hooks, servers and instructions that the audited repository could bring.
    static let claudeCode = AuditAdapter(
        arguments: { schema in
            [
                "--print", "--output-format", "stream-json", "--verbose", "--include-partial-messages",
                "--restricted", "--safe-mode", "--strict-mcp-config",
                "--tools", "Read,Grep,Glob",
                "--permission-mode", "dontAsk",
                "--no-session-persistence",
                "--json-schema", schema,
            ]
        },
        events: claudeCodeEvents,
        read: readClaudeCode
    )

    private static func claudeCodeEvents(in line: String) -> [AuditEvent] {
        guard let message = try? JSONDecoder.snakeCase.decode(ClaudeCodeActivity.self, from: Data(line.utf8)) else {
            return []
        }
        if message.event?.contentBlock?.name == ClaudeCodeActivity.reportTool { return [.startedReport] }
        return (message.message?.content ?? []).compactMap(\.auditEvent)
    }

    private static func readClaudeCode(_ result: CommandResult) throws(AuditError) -> AgentAnswer {
        let messages = result.output.split(separator: "\n").compactMap {
            try? JSONDecoder.snakeCase.decode(ClaudeCodeMessage.self, from: Data($0.utf8))
        }
        let end = messages.last { $0.type == "result" }
        guard let end, end.isError != true, result.hasSucceeded else {
            throw .agentFailed(details: end?.result ?? result.errors.firstLine)
        }
        guard let report = end.structuredOutput else { throw .unreadableReport }
        return AgentAnswer(report: report, model: messages.lazy.compactMap(\.model).first)
    }
}

private struct ClaudeCodeMessage: Decodable {
    let type: String
    let model: String?
    let isError: Bool?
    let result: String?
    let structuredOutput: AuditReport?
}
