import AppKit
import SwiftUI

/// SwiftUI only offers the search field of the Mac in a toolbar, through `searchable`. Remove this once it has one for a view.
struct SearchField: NSViewRepresentable {
    @Binding var text: String
    let prompt: LocalizedStringResource
    var controlSize = NSControl.ControlSize.regular

    func makeNSView(context: Context) -> NSSearchField {
        let field = FindableSearchField()
        field.controlSize = controlSize
        field.placeholderString = String(localized: prompt)
        field.delegate = context.coordinator
        return field
    }

    func updateNSView(_ field: NSSearchField, context: Context) {
        context.coordinator.text = $text
        if field.stringValue != text {
            field.stringValue = text
        }
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(text: $text)
    }

    final class Coordinator: NSObject, NSSearchFieldDelegate {
        var text: Binding<String>

        init(text: Binding<String>) {
            self.text = text
        }

        func controlTextDidChange(_ notification: Notification) {
            if let field = notification.object as? NSSearchField {
                text.wrappedValue = field.stringValue
            }
        }
    }
}
