import OditCore

extension Finding? {
    /// For an alert about a finding: closing the alert forgets the finding.
    var isPresent: Bool {
        get { self != nil }
        set { if !newValue { self = nil } }
    }
}

extension [Finding] {
    /// For an alert about several findings: closing the alert forgets them.
    var isPresent: Bool {
        get { !isEmpty }
        set { if !newValue { self = [] } }
    }
}
