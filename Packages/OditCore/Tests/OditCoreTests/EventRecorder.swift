import OditCore

actor EventRecorder {
    private(set) var all: [AuditEvent] = []

    func add(_ event: AuditEvent) {
        all.append(event)
    }
}
