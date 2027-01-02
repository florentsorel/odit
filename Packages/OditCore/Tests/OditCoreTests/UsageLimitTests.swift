@testable import OditCore
import Testing

struct UsageLimitTests {
    @Test(arguments: [
        "You've hit your session limit · resets 3pm", "You've hit your org's monthly spend limit",
        "Claude usage limit reached", "5-hour limit reached ∙ resets 3pm", "Weekly limit reached",
        "You've reached your usage limit", "You have reached your weekly usage limit.",
    ])
    func theLimitOfAPlanIsRecognized(message: String) {
        #expect(AuditError.agentFailure(message) == .usageLimitReached(until: nil))
    }

    @Test(arguments: [
        "Context limit reached · /compact or /clear to continue", "Limit reached", "Rate limit reached in client.go",
        "Login reached its time limit", "The file is over the size limit", "You've hit your head. There is no limit",
    ])
    func anotherLimitIsAFailure(message: String) {
        #expect(AuditError.agentFailure(message) == .agentFailed(details: message))
    }
}
