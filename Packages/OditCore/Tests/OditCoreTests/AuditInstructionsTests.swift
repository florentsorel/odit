import Foundation
@testable import OditCore
import Testing

struct AuditInstructionsTests {
    @Test func theAgentKnowsWhatItAudits() {
        let instructions = AuditRequest(repositoryID: "acme/payments", agentID: "Claude Code", language: "French")
            .instructions(commit: "abc123")
        #expect(instructions.contains("acme/payments, at commit abc123"))
        #expect(instructions.contains("in French"))
        #expect(instructions.components(separatedBy: "  - none").count == 3)
    }

    @Test func theAgentKnowsWhatWasAlreadySaid() throws {
        var rejected = Fixtures.finding(title: "No cache")
        try rejected.apply(.reject, reason: "On purpose")
        let instructions = AuditRequest(
            repositoryID: "acme/payments",
            agentID: "Claude Code",
            knownFindings: [rejected, Fixtures.finding(title: "No timeout")],
            pastSummaries: ["Looked at the client."]
        ).instructions(commit: "abc123")
        #expect(instructions.contains("- No cache (rejected, because: On purpose)"))
        #expect(instructions.contains("- No timeout (toTriage)"))
        #expect(instructions.contains("- Looked at the client."))
    }

    @Test func theSchemaIsValidAndLeavesProductionErrorsOut() throws {
        let schema = try #require(JSONSerialization.jsonObject(with: Data(AuditSchema.text.utf8)) as? [String: Any])
        #expect(schema["required"] as? [String] == ["summary", "findings"])
        #expect(AuditSchema.text.contains(#""performance", "cost", "reliability", "security""#))
        #expect(AuditSchema.text.contains(#""low", "medium", "high", "critical""#))
    }
}
