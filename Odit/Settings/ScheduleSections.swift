import OditCore
import SwiftUI

struct ScheduleSections: View {
    @Binding var schedule: Schedule

    var body: some View {
        Section {
            Picker("Audit one repository", selection: $schedule.frequency) {
                ForEach(AuditFrequency.allCases) { frequency in
                    Text(frequency.title).tag(frequency)
                }
            }
            Stepper("At most \(schedule.dailyLimit) audits a day", value: $schedule.dailyLimit, in: 1...72)
        } footer: {
            Text("The daily limit keeps audits from using up the plan of your agent.")
        }
        Section {
            Toggle("Keep auditing when the window is closed", isOn: $schedule.keepsRunningInMenuBar)
            Toggle("Open Odit at login", isOn: $schedule.opensAtLogin)
        } footer: {
            Text("Odit stays in the menu bar. Nothing runs while the Mac sleeps.")
        }
    }
}
