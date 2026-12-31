import OditCore
import Testing

struct AuditStatusTests {
    @Test(arguments: [
        (false, true, true, AuditFrequency.hourly, AuditStatus.disconnected),
        (true, true, true, .hourly, .auditing),
        (true, false, true, .onlyOnRequest, .paused),
        (true, false, false, .onlyOnRequest, .onlyOnRequest),
        (true, false, false, .every20Minutes, .scheduled),
    ])
    func theMostBlockingStateWins(
        isSignedIn: Bool,
        isAuditing: Bool,
        isPaused: Bool,
        frequency: AuditFrequency,
        expected: AuditStatus
    ) {
        let status = AuditStatus.resolve(
            isSignedIn: isSignedIn,
            isAuditing: isAuditing,
            isPaused: isPaused,
            frequency: frequency
        )
        #expect(status == expected)
    }
}
