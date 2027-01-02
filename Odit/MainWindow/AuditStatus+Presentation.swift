import Foundation
import OditCore

extension AuditStatus {
    var title: LocalizedStringResource {
        switch self {
        case .disconnected: "GitHub is disconnected. Audits are on hold."
        case .connecting: "Connecting to GitHub…"
        case .auditing: "Auditing…"
        case .settingUp: "Automatic audits start after the setup"
        case .paused: "Audits paused"
        case .onlyOnRequest: "Audits only when you ask"
        case .agentNotSupported: AuditError.agentNotSupported.message
        case .agentNotFound: AuditError.agentNotFound.message
        case .noRepository: "No automatic repository"
        case .lowPowerMode: "Audits wait for the end of Low Power Mode"
        case .waitingForFix: "Next audit after the current work"
        case .dailyLimitReached: "Limit of the day reached"
        case .planned(let date, _): Self.nextAudit(at: date)
        }
    }

    var symbolName: String {
        switch self {
        case .disconnected, .agentNotSupported, .agentNotFound: "exclamationmark.triangle.fill"
        case .connecting: "network"
        case .auditing: "arrow.triangle.2.circlepath"
        case .settingUp, .waitingForFix: "hourglass"
        case .paused: "pause.circle"
        case .onlyOnRequest: "hand.raised"
        case .noRepository: "folder.badge.questionmark"
        case .lowPowerMode: "battery.25percent"
        case .dailyLimitReached: "checkmark.circle"
        case .planned: "clock"
        }
    }

    var needsAttention: Bool {
        switch self {
        case .disconnected, .agentNotSupported, .agentNotFound: true
        default: false
        }
    }

    func note(lastFailure: FailedAudit?) -> LocalizedStringResource? {
        switch self {
        case .noRepository: "Make a repository automatic, or add one to the queue."
        case .dailyLimitReached(let date): Self.nextAudit(at: date)
        case .planned(_, after: let setback?): setback.message(lastFailure: lastFailure)
        default: nil
        }
    }

    private static func nextAudit(at date: Date) -> LocalizedStringResource {
        if Calendar.current.isDateInToday(date) {
            "Next audit at \(date.formatted(date: .omitted, time: .shortened))"
        } else {
            "Next audit: \(relativeFormatter.string(from: date))"
        }
    }

    private static var relativeFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        formatter.doesRelativeDateFormatting = true
        formatter.formattingContext = .middleOfSentence
        return formatter
    }
}
