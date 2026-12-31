import OditCore
import Testing

struct FindingFilterTests {
    @Test(arguments: FindingStatus.allCases)
    func everyStatusBelongsToExactlyOneFilter(status: FindingStatus) {
        #expect(FindingFilter.allCases.count { $0.contains(status) } == 1)
    }

    @Test(arguments: FindingFilter.allCases)
    func noFilterIsEmpty(filter: FindingFilter) {
        #expect(FindingStatus.allCases.contains { filter.contains($0) })
    }
}
