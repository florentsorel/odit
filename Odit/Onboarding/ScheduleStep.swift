import SwiftUI

struct ScheduleStep: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        @Bindable var model = model
        VStack(alignment: .leading) {
            OnboardingStepHeader(
                title: "Set the pace",
                subtitle: "Each audit takes one repository and uses the plan of your agent. You can change this in Settings."
            )
            Form {
                ScheduleSections(schedule: $model.schedule)
            }
            .formStyle(.grouped)
            .scrollDisabled(true)
            .fixedSize(horizontal: false, vertical: true)
        }
    }
}
