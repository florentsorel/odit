import Foundation

public struct MarkdownBlock: Identifiable, Equatable, Sendable {
    public enum Kind: Equatable, Sendable {
        case paragraph
        case heading
        case listItem(marker: String, depth: Int)
        case code
    }

    public let id: Int
    public let kind: Kind
    public let text: AttributedString

    public static func blocks(in markdown: String) -> [MarkdownBlock] {
        let options = AttributedString.MarkdownParsingOptions(
            interpretedSyntax: .full,
            failurePolicy: .returnPartiallyParsedIfPossible
        )
        guard let document = try? AttributedString(markdown: markdown, options: options) else {
            return [MarkdownBlock(id: 0, kind: .paragraph, text: AttributedString(markdown))]
        }
        var markedItems: Set<Int> = []
        return document.runs[\.presentationIntent].enumerated().map { index, run in
            let (intent, range) = run
            return MarkdownBlock(
                id: index,
                kind: kind(of: intent, markedItems: &markedItems),
                text: plainText(document[range])
            )
        }
    }

    /// The text comes from an agent that read untrusted code, so a link in it could lead anywhere.
    private static func plainText(_ slice: AttributedSubstring) -> AttributedString {
        var text = AttributedString(slice)
        text.link = nil
        text.imageURL = nil
        text.presentationIntent = nil
        while text.characters.last?.isNewline == true {
            text.characters.removeLast()
        }
        return text
    }

    private static func kind(of intent: PresentationIntent?, markedItems: inout Set<Int>) -> Kind {
        let components = intent?.components ?? []
        if components.contains(where: \.isCode) { return .code }
        if components.contains(where: \.isHeading) { return .heading }
        guard let item = components.first(where: { $0.ordinal != nil }), let ordinal = item.ordinal else {
            return .paragraph
        }
        let isFirstBlock = markedItems.insert(item.identity).inserted
        let marker = components.first(where: \.isList)?.kind == .orderedList ? "\(ordinal)." : "•"
        return .listItem(marker: isFirstBlock ? marker : "", depth: components.count(where: \.isList) - 1)
    }
}

extension PresentationIntent.IntentType {
    fileprivate var ordinal: Int? {
        if case .listItem(let ordinal) = kind { ordinal } else { nil }
    }

    fileprivate var isList: Bool {
        kind == .orderedList || kind == .unorderedList
    }

    fileprivate var isHeading: Bool {
        if case .header = kind { true } else { false }
    }

    fileprivate var isCode: Bool {
        if case .codeBlock = kind { true } else { false }
    }
}
