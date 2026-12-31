import OditCore
import Testing

struct FindingTests {
    @Test(arguments: [
        (4, 4, 5, 2, 40),
        (3, 3, 5, 2, 23),
        (3, 3, 4, 3, 12),
        (1, 1, 1, 5, 0),
        (5, 5, 5, 1, 125),
    ])
    func scoreDividesByEffortAndRounds(impact: Int, exposure: Int, confidence: Int, effort: Int, expected: Int) {
        let finding = Fixtures.finding(impact: impact, exposure: exposure, confidence: confidence, effort: effort)
        #expect(finding.score == expected)
    }

    @Test func scoreSurvivesAnEffortOfZero() {
        #expect(Fixtures.finding(impact: 2, exposure: 2, confidence: 2, effort: 0).score == 8)
    }

    @Test func criticalComesFirstWhateverItsScore() {
        let critical = Fixtures.finding("AUD-0001", severity: .critical, impact: 1, exposure: 1, confidence: 1)
        let high = Fixtures.finding("AUD-0002", severity: .high, impact: 5, exposure: 5, confidence: 5)
        #expect([high, critical].sorted(by: Finding.triageOrder).map(\.id) == ["AUD-0001", "AUD-0002"])
    }

    @Test func equalScoresKeepAStableOrder() {
        let findings = [Fixtures.finding("AUD-0003"), Fixtures.finding("AUD-0001"), Fixtures.finding("AUD-0002")]
        #expect(findings.sorted(by: Finding.triageOrder).map(\.id) == ["AUD-0001", "AUD-0002", "AUD-0003"])
    }

    @Test(arguments: ["timeout", "TIMEOUT", "aud-0001", "payments", "  http  ", ""])
    func searchLooksAtIdentifierTitleAndRepository(query: String) {
        #expect(Fixtures.finding().matches(search: query))
    }

    @Test func searchIgnoresAccents() {
        #expect(Fixtures.finding(title: "Pods redémarrés").matches(search: "redemarres"))
    }

    @Test func searchRejectsWhatIsNotThere() {
        #expect(!Fixtures.finding().matches(search: "kafka"))
    }
}
