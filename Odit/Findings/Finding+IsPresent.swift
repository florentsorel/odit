import OditCore

extension Finding? {
    /// For an alert about a finding: closing the alert forgets the finding.
    var isPresent: Bool {
        get { self != nil }
        set { if !newValue { self = nil } }
    }
}
