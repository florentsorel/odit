public enum FindingNews: Equatable, Sendable {
    case fixReady
    case fixFailed(AuditError)
    case answerReady
    case answerFailed(AuditError)
    case reviewComments(count: Int)
    case merged

    func place(of id: Finding.ID) -> NoticePlace {
        switch self {
        case .fixReady: .fix(id)
        case .fixFailed, .merged: .finding(id)
        case .answerReady, .answerFailed, .reviewComments: .reviews(id)
        }
    }
}
