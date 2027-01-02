import Foundation

extension AuditAdapter {
    static let antigravity = AuditAdapter(
        arguments: { schema, _ in Antigravity.arguments(settings: Antigravity.auditSettings, schema: schema) },
        events: Antigravity.events,
        read: Antigravity.read,
        sandbox: { Antigravity.sandbox($0) },
        toolInstructions: Antigravity.readingTools
    )
}

extension FixAdapter {
    /// The link to the repository stays protected: git trusts it to find the settings of the repository.
    static let antigravity = FixAdapter(
        arguments: { schema, _ in Antigravity.arguments(settings: Antigravity.fixSettings, schema: schema) },
        events: Antigravity.events,
        read: Antigravity.read,
        sandbox: { folders in
            let code = folders.code.path(percentEncoded: false)
            return Antigravity.sandbox(folders, writable: [code], protected: ["\(code)/.git"])
        },
        toolInstructions: Antigravity.readingTools + " Change a file with edit_file and create one with write_file."
    )
}

/// The options of Antigravity are not enough: it runs the hooks of the repository even when every command is refused.
/// The sandbox stops them.
enum Antigravity {
    static let readingTools = """
    Every command is refused, and so are subagents and the web: do not try them. Read files with read_file, search text \
    with grep_search and find files with find_by_name.
    """

    static let auditSettings = """
    {"permissions":{"deny":["command(*)","write_file(*)","read_url(*)","execute_url(*)","mcp(*)"]},\
    "allowNonWorkspaceAccess":false,"agentMode":"","sharedServer":"off"}
    """

    static let fixSettings = """
    {"permissions":{"deny":["command(*)","read_url(*)","execute_url(*)","mcp(*)"]},\
    "allowNonWorkspaceAccess":false,"agentMode":"accept-edits","sharedServer":"off"}
    """

    static func arguments(settings: String, schema: String) -> [String] {
        [
            "--output-format", "stream-json",
            "--json-schema", schema,
            "--settings", settings,
            "--no-server", "--disable-slash-commands",
        ]
    }

    /// Antigravity keeps its sign-in in the Keychain and reads it with the `security` command. Its own settings and
    /// programs stay protected: a change there would outlive the run and work outside of the sandbox.
    static func sandbox(_ folders: AgentFolders, writable: [String] = [], protected: [String] = []) -> Sandbox {
        func home(_ path: String) -> String {
            folders.home.appending(path: path).path(percentEncoded: false)
        }
        let state = home(".gemini/antigravity-cli")
        return Sandbox(
            readable: [
                folders.code.path(percentEncoded: false),
                home(".gemini/config"),
                home("Library/Keychains/login.keychain-db"),
                home("Library/Application Support/Antigravity/credential-user-scope"),
            ],
            writable: [state, folders.temporary.path(percentEncoded: false)] + writable,
            programs: ["/usr/bin/security"],
            protected: ["settings.json", "bin", "builtin", "plugins"].map { "\(state)/\($0)" } + protected
        )
    }

    @Sendable static func events(in line: String) -> [AuditEvent] {
        let step = try? JSONDecoder.snakeCase.decode(AntigravityMessage<NoReport>.self, from: Data(line.utf8)).stepUpdate
        return step?.auditEvent.map { [$0] } ?? []
    }

    @Sendable static func read<Report: Decodable>(_ result: CommandResult) throws(AuditError) -> AgentAnswer<Report> {
        let messages = result.output.split(separator: "\n").compactMap {
            try? JSONDecoder.snakeCase.decode(AntigravityMessage<Report>.self, from: Data($0.utf8))
        }
        let end = messages.lazy.compactMap(\.result).last
        guard let end, end.status == "SUCCESS", result.hasSucceeded else {
            throw .agentFailure(end?.error ?? result.errors.firstLine)
        }
        guard let report = end.structuredOutput else { throw .unreadableReport }
        return AgentAnswer(report: report, model: messages.lazy.compactMap(\.`init`?.model).first)
    }
}

private struct NoReport: Decodable {}
