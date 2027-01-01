import Foundation

extension AuditAdapter {
    /// The options of Antigravity are not enough: it runs the hooks of the audited repository even when every command is
    /// refused. The sandbox stops them.
    static let antigravity = AuditAdapter(
        arguments: { schema in
            [
                "--output-format", "stream-json",
                "--json-schema", schema,
                "--settings", antigravitySettings,
                "--no-server", "--disable-slash-commands",
            ]
        },
        events: antigravityEvents,
        read: readAntigravity,
        sandbox: antigravitySandbox,
        toolInstructions: """
        Every command is refused, and so are subagents and the web: do not try them. Read files with read_file, search \
        text with grep_search and find files with find_by_name.
        """
    )

    private static let antigravitySettings = """
    {"permissions":{"deny":["command(*)","write_file(*)","read_url(*)","execute_url(*)","mcp(*)"]},\
    "allowNonWorkspaceAccess":false,"agentMode":"","sharedServer":"off"}
    """

    /// Antigravity keeps its sign-in in the Keychain and reads it with the `security` command. Its own settings and
    /// programs stay protected: a change there would outlive the audit and run outside of the sandbox.
    private static func antigravitySandbox(_ folders: AuditFolders) -> Sandbox {
        func home(_ path: String) -> String {
            folders.home.appending(path: path).path(percentEncoded: false)
        }
        let state = home(".gemini/antigravity-cli")
        return Sandbox(
            readable: [
                folders.clone.path(percentEncoded: false),
                home(".gemini/config"),
                home("Library/Keychains/login.keychain-db"),
                home("Library/Application Support/Antigravity/credential-user-scope"),
            ],
            writable: [state, folders.temporary.path(percentEncoded: false)],
            programs: ["/usr/bin/security"],
            protected: ["settings.json", "bin", "builtin", "plugins"].map { "\(state)/\($0)" }
        )
    }

    private static func antigravityEvents(in line: String) -> [AuditEvent] {
        let step = try? JSONDecoder.snakeCase.decode(AntigravityMessage.self, from: Data(line.utf8)).stepUpdate
        return step?.auditEvent.map { [$0] } ?? []
    }

    private static func readAntigravity(_ result: CommandResult) throws(AuditError) -> AgentAnswer {
        let messages = result.output.split(separator: "\n").compactMap {
            try? JSONDecoder.snakeCase.decode(AntigravityMessage.self, from: Data($0.utf8))
        }
        let end = messages.lazy.compactMap(\.result).last
        guard let end, end.status == "SUCCESS", result.hasSucceeded else {
            throw .agentFailed(details: end?.error ?? result.errors.firstLine)
        }
        guard let report = end.structuredOutput else { throw .unreadableReport }
        return AgentAnswer(report: report, model: messages.lazy.compactMap(\.`init`?.model).first)
    }
}
