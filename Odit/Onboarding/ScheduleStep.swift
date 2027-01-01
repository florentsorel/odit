import SwiftUI

struct ScheduleStep: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        @Bindable var model = model
        VStack(alignment: .leading, spacing: Spacing.group) {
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
            // Hack: a grouped form insets its sections and offers no way to remove that inset.
            // The negative padding lines the sections up with the header. Remove it if SwiftUI
            // ever lets a grouped form go edge to edge.
            .padding(.horizontal, -Layout.groupedFormInset)
            .padding(.top, -Layout.groupedFormInset)
        }
    }
}
