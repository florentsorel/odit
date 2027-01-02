import Foundation
import OditCore

extension AuditProgress.Step {
    var title: LocalizedStringResource {
        switch self {
        case .download: "Download"
        case .reading: "Read the code"
        case .report: "Write the report"
        }
    }
}

extension AuditProgress.Entry.Content {
    var title: LocalizedStringResource? {
        switch self {
        case .downloaded: "Downloaded at commit"
        case .said: nil
        case .read(let paths): "Read \(paths.count) files"
        case .searched: "Searched"
        case .edited(let paths): "Edited \(paths.count) files"
        case .ran: "Ran"
        }
    }

    var symbolName: String {
        switch self {
        case .downloaded: "arrow.down.circle"
        case .said: "text.bubble"
        case .read: "doc.text"
        case .searched: "magnifyingglass"
        case .edited: "pencil"
        case .ran: "terminal"
        }
    }

    var details: String {
        switch self {
        case .downloaded(let commit): String(commit.prefix(Layout.shortCommitLength))
        case .said(let text): text
        case .read(let paths), .edited(let paths): paths.formatted(.list(type: .and, width: .narrow))
        case .searched(let patterns): patterns.joined(separator: "  ")
        case .ran(let commands): commands.joined(separator: "\n")
        }
    }
}
