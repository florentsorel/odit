import Foundation
@testable import OditCore
import Testing

struct ReviewThreadsTests {
    private static let answer = ##"""
    {"data":{"repository":{"pullRequest":{
      "reviews":{"nodes":[
        {"id":"R1","author":{"login":"octocat","__typename":"User"},"body":" Rename the option. ","url":"https://github.com/a/b/pull/7#r1"},
        {"id":"R2","author":{"login":"scanner","__typename":"Bot"},"body":"Overview","url":null},
        {"id":"R3","author":{"login":"octocat","__typename":"User"},"body":"","url":null}]},
      "reviewThreads":{"nodes":[
        {"id":"T1","isResolved":false,"isOutdated":false,"path":"src/a.swift","startLine":10,"line":12,"originalStartLine":8,"originalLine":10,"comments":{"nodes":[
          {"author":{"login":"scanner","__typename":"Bot"},"body":"Use a filter.","url":"https://github.com/a/b/pull/7#t1","diffHunk":"@@ -1,9 +1,9 @@ func run() {\n one\n-two\n+three\n four"},
          {"author":null,"body":"Agreed.","url":null,"diffHunk":"@@"}]}},
        {"id":"T2","isResolved":true,"isOutdated":false,"path":"src/a.swift","startLine":null,"line":1,"originalStartLine":null,"originalLine":1,"comments":{"nodes":[]}},
        {"id":"T3","isResolved":false,"isOutdated":true,"path":"src/b.swift","startLine":null,"line":null,"originalStartLine":null,"originalLine":3,"comments":{"nodes":[]}}]}}}}}
    """##

    @Test func onlyWhatIsLeftToAnswerIsRead() async throws {
        let transport = StubTransport(["/graphql": [.json(Self.answer)]])
        let threads = try await threads(transport)
        #expect(threads.map(\.id) == ["R1", "T1", "T3"])
        #expect(threads.map(\.place) == [nil, "src/a.swift:10-12", "src/b.swift:3"])
        #expect(threads.map(\.isOutdated) == [false, false, true])
        #expect(threads[0].comments.map(\.body) == ["Rename the option."])
        #expect(threads[1].comments.map(\.author) == ["scanner", "ghost"])
        #expect(threads[1].comments.map(\.isBot) == [true, false])
        let body = try #require(await transport.bodies(at: "/graphql").first)
        #expect(body.contains(#""variables":{"#))
        #expect(body.contains(#""number":7"#))
        #expect(!body.contains("mutation"))
    }

    @Test func theExcerptEndsOnTheRemark() async throws {
        let thread = try await threads(StubTransport(["/graphql": [.json(Self.answer)]]))[1]
        #expect(thread.excerpt(atLeast: 1, atMost: 2)?.lines.map(\.text) == ["three", "four"])
        #expect(thread.excerpt(atLeast: 1, atMost: 9)?.lines.map(\.text) == ["two", "three", "four"])
        #expect(thread.excerpt(atLeast: 9, atMost: 9)?.lines.count == 4)
        #expect(ReviewThread(id: "a", comments: []).excerpt(atLeast: 2, atMost: 2) == nil)
        #expect(ReviewThread(id: "a", path: "logo.png", comments: []).excerpt(atLeast: 2, atMost: 2) == nil)
    }

    @Test(arguments: [#"{"data":null,"errors":[{"message":"no"}]}"#, #"{"data":{"repository":null}}"#])
    func aRefusalIsAnError(answer: String) async {
        await #expect(throws: (any Error).self) {
            try await threads(StubTransport(["/graphql": [.json(answer)]]))
        }
    }

    private func threads(_ transport: StubTransport) async throws -> [ReviewThread] {
        let page = try #require(URL(string: "https://github.com/acme/payments/pull/7"))
        return try await GitHubAPI(transport: transport).reviewThreads(at: page, token: "secret")
    }
}
