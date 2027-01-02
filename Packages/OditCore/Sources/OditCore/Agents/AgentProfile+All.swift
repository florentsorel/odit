extension AgentProfile {
    public static let all = [claudeCode, codex, geminiCLI, antigravity, cursor]

    public static func profile(of id: Agent.ID) -> AgentProfile? {
        all.first { $0.id == id }
    }

    private static let claudeCode = AgentProfile(
        id: "Claude Code",
        command: "claude",
        signature: AgentSignature(product: "Claude", email: "noreply@anthropic.com"),
        models: .listed(
            arguments: [
                "--print", "--input-format", "stream-json", "--output-format", "stream-json", "--verbose",
                "--restricted", "--safe-mode", "--strict-mcp-config", "--no-session-persistence",
            ],
            input: AgentModel.claudeCodeQuestion,
            read: AgentModel.readClaudeCodeAnswer,
            otherwise: AgentModel.claudeCodeAliases
        ),
        efforts: [.low, .medium, .high, .veryHigh, .maximum],
        effortArguments: { ["--effort", $0.rawValue] },
        audit: .claudeCode,
        fix: .claudeCode
    )

    private static let codex = AgentProfile(
        id: "Codex",
        command: "codex",
        signature: AgentSignature(product: "Codex", email: "noreply@openai.com"),
        models: .listed(arguments: ["debug", "models"], read: AgentModel.readCodexCatalog),
        efforts: [.low, .medium, .high, .veryHigh],
        effortArguments: { ["--config", "model_reasoning_effort=\"\($0.rawValue)\""] },
        audit: .codex,
        fix: .codex
    )

    private static let geminiCLI = AgentProfile(
        id: "Gemini CLI",
        command: "gemini",
        signature: AgentSignature(product: "Gemini CLI", email: "218312386+gemini-cli[bot]@users.noreply.github.com"),
        models: .known([
            AgentModel(id: "pro", name: "Pro"),
            AgentModel(id: "flash", name: "Flash"),
            AgentModel(id: "flash-lite", name: "Flash Lite"),
        ]),
        efforts: [],
        effortArguments: { _ in [] }
    )

    private static let antigravity = AgentProfile(
        id: "Antigravity",
        command: "agy",
        signature: AgentSignature(product: "Antigravity", email: "242056456+google-antigravity@users.noreply.github.com"),
        models: .listed(arguments: ["models"], read: AgentModel.readAntigravityList),
        efforts: [.low, .medium, .high],
        effortArguments: { ["--effort", $0.rawValue] },
        audit: .antigravity,
        fix: .antigravity
    )

    private static let cursor = AgentProfile(
        id: "Cursor Agent",
        command: "cursor-agent",
        signature: AgentSignature(product: "Cursor", email: "cursoragent@cursor.com"),
        models: .known([]),
        efforts: [],
        effortArguments: { _ in [] }
    )
}
