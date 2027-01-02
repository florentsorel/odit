import Foundation

extension Date {
    /// "tomorrow at 2:20 PM", in the middle of a sentence.
    var relativeText: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        formatter.doesRelativeDateFormatting = true
        formatter.formattingContext = .middleOfSentence
        return formatter.string(from: self)
    }
}
