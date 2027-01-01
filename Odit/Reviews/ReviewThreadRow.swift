import OditCore
import SwiftUI

struct ReviewThreadRow: View {
    let thread: ReviewThread
    @Binding var isSelected: Bool

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: Spacing.related) {
            Toggle(isOn: $isSelected) {
                Text("Fix this comment")
            }
            .toggleStyle(.checkbox)
            .labelsHidden()
            VStack(alignment: .leading, spacing: Spacing.related) {
                header
                if let excerpt {
                    ReviewExcerpt(hunk: excerpt)
                }
                ForEach(Array(thread.comments.enumerated()), id: \.offset) { _, comment in
                    ReviewCommentView(comment: comment)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var excerpt: FileDiff.Hunk? {
        thread.excerpt(atLeast: Layout.reviewExcerptMinLineCount, atMost: Layout.reviewExcerptMaxLineCount)
    }

    private var header: some View {
        HStack(spacing: Spacing.related) {
            if let place = thread.place {
                Text(verbatim: place)
                    .font(.headline)
                    .lineLimit(1)
                    .truncationMode(.middle)
            } else {
                Text("On the whole pull request")
                    .font(.headline)
            }
            if thread.isOutdated {
                Text("The code changed since")
                    .foregroundStyle(.secondary)
            }
            Spacer()
            if let page = thread.comments.first?.page {
                Link("Open on GitHub", destination: page)
            }
        }
    }
}
