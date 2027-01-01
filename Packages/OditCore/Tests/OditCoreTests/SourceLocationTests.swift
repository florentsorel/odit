import Foundation
import OditCore
import Testing

struct SourceLocationTests {
    @Test func aLocationHasItsPageOnGitHub() {
        let location = SourceLocation(path: "src/my file.go", line: 12)
        #expect(
            location.page(in: "acme/payments", at: "abc123")?.absoluteString
                == "https://github.com/acme/payments/blob/abc123/src/my%20file.go#L12"
        )
    }
}
