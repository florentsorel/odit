import Foundation
import OditCore
import Testing

struct ScheduleTests {
    @Test(arguments: AuditFrequency.allCases)
    func scheduleSurvivesARoundTrip(frequency: AuditFrequency) throws {
        let schedule = Schedule(frequency: frequency, dailyLimit: 3, keepsRunningInMenuBar: false)
        #expect(try JSONDecoder().decode(Schedule.self, from: JSONEncoder().encode(schedule)) == schedule)
    }
}
