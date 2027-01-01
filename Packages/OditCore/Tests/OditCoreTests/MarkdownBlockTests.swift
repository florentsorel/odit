import Foundation
import OditCore
import Testing

struct MarkdownBlockTests {
    @Test func paragraphsAreSeparateBlocks() {
        #expect(blocks("One.\n\nTwo.") == ["paragraph: One.", "paragraph: Two."])
    }

    @Test func plainTextStaysOneParagraph() {
        #expect(blocks("The client in http/client.go has no timeout.") == [
            "paragraph: The client in http/client.go has no timeout.",
        ])
    }

    @Test func listsKeepTheirMarkersAndTheirDepth() {
        #expect(blocks("- a\n- b\n  1. c\n  2. d") == ["• 0: a", "• 0: b", "1. 1: c", "2. 1: d"])
    }

    @Test func aSecondParagraphOfAnItemHasNoMarker() {
        #expect(blocks("- a\n\n  more") == ["• 0: a", " 0: more"])
    }

    @Test func codeKeepsItsLines() {
        #expect(blocks("```go\na := 1\n  b := 2\n```") == ["code: a := 1\n  b := 2"])
    }

    @Test func headingsAreRecognized() {
        #expect(blocks("## Why\nBecause.") == ["heading: Why", "paragraph: Because."])
    }

    @Test func linksAreNotClickable() {
        let block = MarkdownBlock.blocks(in: "See [this](https://example.com) and https://example.com.").first
        #expect(block?.text.runs.allSatisfy { $0.link == nil } == true)
        #expect(block.map { String($0.text.characters) } == "See this and https://example.com.")
    }

    private func blocks(_ markdown: String) -> [String] {
        MarkdownBlock.blocks(in: markdown).map { block in
            let text = String(block.text.characters)
            return switch block.kind {
            case .paragraph: "paragraph: \(text)"
            case .heading: "heading: \(text)"
            case .code: "code: \(text)"
            case .listItem(let marker, let depth): "\(marker) \(depth): \(text)"
            }
        }
    }
}
