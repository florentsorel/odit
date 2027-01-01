import OditCore
import SwiftUI

struct ReviewCommentView: View {
    let comment: ReviewThread.Comment

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.tight) {
            Label {
                Text(verbatim: comment.author)
            } icon: {
                Image(systemName: comment.isBot ? "gearshape" : "person.crop.circle")
                    .accessibilityLabel(comment.isBot ? Text("Bot") : Text("Person"))
            }
            .font(.callout)
            .foregroundStyle(.secondary)
            MarkdownText(markdown: comment.body)
        }
    }
}
