public enum FindingActionError: Error, Equatable {
    case findingNotFound
    case notAvailable
    /// A rejected finding is never reported again, so the reason has to be kept.
    case missingReason
}
