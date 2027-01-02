import Foundation
import OditCore

extension Notice {
    var title: LocalizedStringResource {
        switch self {
        case .newFindings(let findings, let id): "\(findings.count) new findings in \(Repository.name(of: id))"
        case .news(let news, let finding): news.title(in: Repository.name(of: finding.repositoryID))
        case .auditsStopped(.disconnected): "Audits are on hold"
        case .auditsStopped(.repeatedFailures): "Several audits failed in a row"
        }
    }

    var body: String {
        switch self {
        case .newFindings(let findings, _): findings.worst.map(Self.summary) ?? ""
        case .news(let news, let finding): news.body(about: finding)
        case .auditsStopped(.disconnected): String(localized: "GitHub is disconnected. Sign in again in the settings.")
        case .auditsStopped(.repeatedFailures(let audit)):
            String(localized: AuditSetback.failure.message(lastFailure: audit))
        }
    }

    private static func summary(of finding: Finding) -> String {
        "\(String(localized: finding.severity.title)) · \(finding.title)"
    }
}

extension FindingNews {
    func title(in repository: String) -> LocalizedStringResource {
        switch self {
        case .fixReady: "Fix ready to review in \(repository)"
        case .fixFailed: "The fix failed in \(repository)"
        case .answerReady: "Answer to the review ready in \(repository)"
        case .answerFailed: "The answer to the review failed in \(repository)"
        case .reviewComments(let count): "\(count) review comments to answer in \(repository)"
        case .merged: "Pull request merged in \(repository)"
        }
    }

    func body(about finding: Finding) -> String {
        switch self {
        case .fixFailed(let error), .answerFailed(let error): "\(finding.title)\n\(String(localized: error.message))"
        case .fixReady, .answerReady, .reviewComments, .merged: finding.title
        }
    }
}
