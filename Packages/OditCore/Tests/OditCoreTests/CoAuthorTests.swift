@testable import OditCore
import Testing

struct CoAuthorTests {
    @Test(arguments: [
        ("Claude Code", "claude-opus-5-6", "Claude Opus 5.6 <noreply@anthropic.com>"),
        ("Claude Code", nil, "Claude <noreply@anthropic.com>"),
        ("Codex", "gpt-5.6-codex", "Codex (GPT 5.6 Codex) <noreply@openai.com>"),
        ("Gemini CLI", "gemini-4-neon", "Gemini CLI (Gemini 4 Neon) <218312386+gemini-cli[bot]@users.noreply.github.com>"),
        (
            "Antigravity", "gemini-4-neon",
            "Antigravity (Gemini 4 Neon) <242056456+google-antigravity@users.noreply.github.com>"
        ),
        ("Cursor Agent", "", "Cursor <cursoragent@cursor.com>"),
    ] as [(Agent.ID, String?, String)])
    func eachAgentSignsWithItsModel(agentID: Agent.ID, model: String?, expected: String) {
        #expect(CoAuthor(agentID: agentID, model: model)?.trailer == "Co-Authored-By: \(expected)")
    }

    @Test func anUnknownAgentDoesNotSign() {
        #expect(CoAuthor(agentID: "Something else", model: "model") == nil)
    }

    @Test(arguments: [
        ("claude-haiku-4-5-20251001", "Claude Haiku 4.5"), ("claude-opus-5-6[1m]", "Claude Opus 5.6"),
        ("claude-sonnet-5", "Claude Sonnet 5"), ("opus", "Opus"), ("", ""),
        ("x> <a@b.c>\nSigned-off-by: y", "X A B.c Signed Off By Y"),
    ])
    func aModelIdentifierBecomesAName(id: String, name: String) {
        #expect(id.readableModelName == name)
    }
}
