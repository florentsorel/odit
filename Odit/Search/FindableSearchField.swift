import AppKit

final class FindableSearchField: NSSearchField {
    override func performKeyEquivalent(with event: NSEvent) -> Bool {
        let modifiers = event.modifierFlags.intersection(.deviceIndependentFlagsMask)
        guard modifiers == .command, event.charactersIgnoringModifiers == "f" else {
            return super.performKeyEquivalent(with: event)
        }
        return window?.makeFirstResponder(self) ?? false
    }
}
