import OditCore
import SwiftUI

enum Shortcuts {
    static let auditNow = KeyboardShortcut("r")
    static let stopAudit = KeyboardShortcut(".")
    static let allRepositories = KeyboardShortcut("o", modifiers: [.command, .shift])
    static let auditNext = KeyboardShortcut("r", modifiers: [.command, .shift])
    static let deleteFinding = KeyboardShortcut(.delete, modifiers: [.command, .option])
    static let quit = KeyboardShortcut("q")

    static func shortcut(for action: FindingAction) -> KeyboardShortcut {
        switch action {
        case .fixLocally: KeyboardShortcut(.return, modifiers: .command)
        case .handToRemoteAgent: KeyboardShortcut("m", modifiers: [.command, .shift])
        case .createTicket: KeyboardShortcut("t", modifiers: [.command, .shift])
        case .reject: KeyboardShortcut(.delete, modifiers: .command)
        case .markAsFixed: KeyboardShortcut("d", modifiers: [.command, .shift])
        case .reopen: KeyboardShortcut("u", modifiers: [.command, .shift])
        case .createPullRequest: KeyboardShortcut("p", modifiers: [.command, .shift])
        case .discardFix: KeyboardShortcut("k", modifiers: [.command, .shift])
        }
    }
}
