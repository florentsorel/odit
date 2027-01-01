import Foundation
@testable import OditCore
import Testing

struct AuditInstructionsTests {
    @Test func theAgentKnowsWhatItAudits() {
        let instructions = AuditRequest(repositoryID: "acme/payments", agentID: "Claude Code", language: "French")
            .instructions(commit: "abc123")
        #expect(instructions.contains("acme/payments, at commit abc123"))
        #expect(instructions.contains("in French"))
        #expect(instructions.components(separatedBy: "  - none").count == 4)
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

    @Test func theAgentChecksWhatWasFixed() throws {
        var fixed = Finding(
            id: "AUD-0001", title: "No timeout", repositoryID: "acme/payments", category: .reliability,
            severity: .high, impact: 3, exposure: 3, confidence: 3, effort: 3, proof: "proof", fix: "fix",
            locations: [SourceLocation(path: "client.go", line: 12)]
        )
        try fixed.apply(.markAsFixed)
        let instructions = AuditRequest(repositoryID: "acme/payments", agentID: "Claude Code", knownFindings: [fixed])
            .instructions(commit: "abc123")
        let sections = instructions.components(separatedBy: "to check at the end only")
        #expect(sections.count == 2)
        #expect(!sections[0].contains("No timeout"))
        #expect(sections[1].contains("- No timeout (it was in client.go:12)"))
    }

    @Test func aLongListOfFilesIsCut() {
        let tools = ToolInstructions(text: "Only read.", files: (1...1200).map { "file\($0)" })
        #expect(tools.section.contains("file1000\n(and 200 more)"))
        #expect(!tools.section.contains("file1001"))
    }

    @Test func theSchemaIsValidAndLeavesProductionErrorsOut() throws {
        let schema = try #require(JSONSerialization.jsonObject(with: Data(AuditSchema.text.utf8)) as? [String: Any])
        #expect(schema["required"] as? [String] == ["summary", "findings"])
        #expect(AuditSchema.text.contains(#""performance", "cost", "reliability", "security""#))
        #expect(AuditSchema.text.contains(#""low", "medium", "high", "critical""#))
    }
}
