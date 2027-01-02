import Foundation

extension AuditAdapter {
    static let claudeCode = AuditAdapter(
        arguments: { schema, _ in
            ClaudeCode.arguments(tools: "Read,Grep,Glob", permissions: "dontAsk", schema: schema)
        },
        events: ClaudeCode.events,
        read: ClaudeCode.read
    )
}

extension FixAdapter {
    static let claudeCode = FixAdapter(
        arguments: { schema, _ in
            ClaudeCode.arguments(tools: "Read,Grep,Glob,Edit,Write", permissions: "acceptEdits", schema: schema)
        },
        events: ClaudeCode.events,
        read: ClaudeCode.read
    )
}

enum ClaudeCode {
    /// `--restricted` removes the shell and the web and keeps the file tools inside the current folder, links included.
    /// `--safe-mode` ignores the hooks, servers and instructions that the repository could bring.
    static func arguments(tools: String, permissions: String, schema: String) -> [String] {
        [
            "--print", "--output-format", "stream-json", "--verbose", "--include-partial-messages",
            "--restricted", "--safe-mode", "--strict-mcp-config",
            "--tools", tools,
            "--permission-mode", permissions,
            "--no-session-persistence",
            "--json-schema", schema,
        ]
    }

    @Sendable static func events(in line: String) -> [AuditEvent] {
        guard let message = try? JSONDecoder.snakeCase.decode(ClaudeCodeActivity.self, from: Data(line.utf8)) else {
            return []
        }
        if message.event?.contentBlock?.name == ClaudeCodeActivity.reportTool { return [.startedReport] }
        return (message.message?.content ?? []).compactMap(\.auditEvent)
    }

    @Sendable static func read<Report: Decodable>(_ result: CommandResult) throws(AuditError) -> AgentAnswer<Report> {
        let messages = result.output.split(separator: "\n").compactMap {
            try? JSONDecoder.snakeCase.decode(ClaudeCodeMessage<Report>.self, from: Data($0.utf8))
        }
        let end = messages.last { $0.type == "result" }
        guard let end, end.isError != true, result.hasSucceeded else {
            if let limit = messages.lazy.compactMap(\.rateLimitInfo).last, limit.status == "rejected" {
                throw .usageLimitReached(until: limit.resetsAt.map(Date.init(timeIntervalSince1970:)))
            }
            throw .agentFailure(end?.result ?? result.errors.firstLine)
        }
        guard let report = end.structuredOutput else { throw .unreadableReport }
        return AgentAnswer(report: report, model: messages.lazy.compactMap(\.model).first)
    }
}

private struct ClaudeCodeMessage<Report: Decodable>: Decodable {
    struct RateLimit: Decodable {
        let status: String
        let resetsAt: TimeInterval?
    }

    let type: String
    let model: String?
    let isError: Bool?
    let result: String?
    let structuredOutput: Report?
    let rateLimitInfo: RateLimit?
}
