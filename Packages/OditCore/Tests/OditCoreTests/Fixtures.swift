import Foundation
import OditCore

enum Fixtures {
    static let deviceCode = DeviceCode(
        userCode: "ABCD-1234",
        verificationURL: URL(string: "https://github.com/login/device")!,
        secret: "secret",
        expiresAt: .distantFuture,
        pollingInterval: 5
    )

    static func finding(
        _ id: String = "AUD-0001",
        title: String = "Client HTTP sans timeout",
        repositoryID: Repository.ID = "acme/payments",
        severity: Severity = .medium,
        impact: Int = 3,
        exposure: Int = 3,
        confidence: Int = 3,
        effort: Int = 3,
        status: FindingStatus = .toTriage
    ) -> Finding {
        Finding(
            id: id,
            title: title,
            repositoryID: repositoryID,
            category: .reliability,
            severity: severity,
            impact: impact,
            exposure: exposure,
            confidence: confidence,
            effort: effort,
            proof: "proof",
            fix: "fix",
            status: status
        )
    }

    static func workspace(findings: [Finding] = []) -> Workspace {
        Workspace(
            organizations: [
                Organization(id: "acme", isSelected: true),
                Organization(id: "other", isSelected: false),
            ],
            repositories: [
                Repository(organizationID: "acme", name: "payments"),
                Repository(organizationID: "acme", name: "tracker", isIncluded: false),
                Repository(organizationID: "other", name: "tool"),
            ],
            findings: findings
        )
    }
}
