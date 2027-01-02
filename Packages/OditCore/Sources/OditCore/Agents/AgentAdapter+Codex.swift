import Foundation

extension AuditAdapter {
    static let codex = AuditAdapter(
        arguments: { Codex.arguments(codeAccess: "read", folders: $1) },
        events: Codex.events,
        read: Codex.read,
        toolInstructions: Codex.tools,
        readsSchemaFile: true
    )
}

extension FixAdapter {
    static let codex = FixAdapter(
        arguments: { Codex.arguments(codeAccess: "write", folders: $1) },
        events: Codex.events,
        read: Codex.read,
        toolInstructions: Codex.tools + " Change files with apply_patch.",
        readsSchemaFile: true
    )
}

/// Codex has no tool to read a file: it starts commands. Its own sandbox keeps each of them in the code, without the
/// network. The sandbox of Odit cannot be added around it, because macOS refuses a sandbox inside another one.
enum Codex {
    static let tools = """
    Read and search files with simple commands such as rg, sed and cat. The network, git and everything outside of \
    the current folder are refused, and so are the builds and the tests: do not try them.
    """

    private static let profile = "odit"

    /// With `--strict-config`, a version of Codex that no longer knows one of these limits stops instead of ignoring it.
    ///
    /// Without the settings of the person, Codex trusts no repository: it ignores the hooks, servers and settings that
    /// the repository could bring.
    static func arguments(codeAccess: String, folders: AgentFolders) -> [String] {
        let temporary = folders.temporary.path(percentEncoded: false)
        return [
            "exec", "--json", "--ephemeral", "--skip-git-repo-check",
            "--strict-config", "--ignore-user-config", "--ignore-rules",
            "--web-search", "disabled", "--no-subagents",
            "--disable", "hooks", "--disable", "plugins", "--disable", "apps",
            "--output-schema", folders.schemaFile.path(percentEncoded: false),
        ] + settings([
            ("approval_policy", text("never")),
            ("project_doc_max_bytes", "0"),
            ("skills.include_instructions", "false"),
            ("skills.bundled.enabled", "false"),
            ("allow_login_shell", "false"),
            ("shell_environment_policy.inherit", text("core")),
            ("shell_environment_policy.set", table([("TMPDIR", temporary), ("TMPPREFIX", "\(temporary)/zsh")])),
            ("default_permissions", text(profile)),
            ("permissions.\(profile).filesystem", table(access(toCode: codeAccess, temporary: temporary))),
        ])
    }

    /// What is not listed is refused, except the shared temporary folders: Codex opens them unless it is told not to.
    private static func access(toCode codeAccess: String, temporary: String) -> [(String, String)] {
        [
            (":minimal", "read"),
            (":workspace_roots", codeAccess),
            ("/private/tmp", "deny"),
            ("/private/var/tmp", "deny"),
            (temporary, "write"),
        ]
    }

    private static func settings(_ values: [(String, String)]) -> [String] {
        values.flatMap { ["--config", "\($0)=\($1)"] }
    }

    private static func table(_ values: [(String, String)]) -> String {
        "{\(values.map { "\(text($0))=\(text($1))" }.joined(separator: ","))}"
    }

    private static func text(_ value: String) -> String {
        "\"\(value.replacing("\\", with: "\\\\").replacing("\"", with: "\\\""))\""
    }

    @Sendable static func events(in line: String) -> [AuditEvent] {
        (try? JSONDecoder.snakeCase.decode(CodexMessage.self, from: Data(line.utf8)))?.auditEvents ?? []
    }

    @Sendable static func read<Report: Decodable>(_ result: CommandResult) throws(AuditError) -> AgentAnswer<Report> {
        let messages = result.output.split(separator: "\n").compactMap {
            try? JSONDecoder.snakeCase.decode(CodexMessage.self, from: Data($0.utf8))
        }
        guard result.hasSucceeded, messages.contains(where: { $0.type == "turn.completed" }) else {
            throw .agentFailure(messages.lazy.compactMap(\.failure).last ?? failure(in: result.errors))
        }
        let answer = messages.last { $0.item?.type == "agent_message" }?.item?.text ?? ""
        guard let report = try? JSONDecoder.snakeCase.decode(Report.self, from: Data(answer.utf8)) else {
            throw .unreadableReport
        }
        return AgentAnswer(report: report, model: nil)
    }

    /// Codex writes its warnings before the error.
    private static func failure(in errors: String) -> String {
        errors.split(separator: "\n").last { $0.hasPrefix("Error: ") }.map { String($0.dropFirst("Error: ".count)) }
            ?? errors.firstLine
    }
}
