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
            Text("The daily limit reduces how much of your agent's plan the audits use. It never blocks an audit you start yourself.")
        }
        Section {
            Toggle("Keep auditing when the window is closed", isOn: $schedule.keepsRunningInMenuBar)
            LoginItemToggle()
        } footer: {
            Text("Odit stays in the menu bar. Nothing runs while the Mac sleeps.")
        }
        NotificationSection()
    }
}
