import OditCore
import SwiftUI

struct CurrentActivityLabel: View {
    let progress: AuditProgress

    var body: some View {
        activity
            .lineLimit(1)
            .truncationMode(.middle)
    }

    private var activity: Text {
        switch progress.step {
        case .download: Text("Downloading the repository…")
        case .report: Text("Writing the report…")
        case .reading: readingActivity
        }
    }

    private var readingActivity: Text {
        switch progress.entries.last?.content {
        case .said(let text): Text(MarkdownBlock.blocks(in: text).first?.text ?? AttributedString(text))
        case .read(let paths): Text("Reading \(paths.last ?? "")")
        case .edited(let paths): Text("Editing \(paths.last ?? "")")
        case .searched(let patterns): Text("Searching \(patterns.last ?? "")")
        case .ran(let commands): Text("Running \(commands.last ?? "")")
        case .downloaded, nil: Text("Starting the agent…")
        }
    }
}
