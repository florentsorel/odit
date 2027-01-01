import OditCore
import SwiftUI

struct RepositoryChoiceRow: View {
    @Binding var repository: Repository

    var body: some View {
        HStack(spacing: Spacing.related) {
            Toggle(isOn: $repository.isIncluded) {
                Text(verbatim: repository.name)
            }
            .toggleStyle(.checkbox)
            if repository.isPrivate {
                Image(systemName: "lock")
                    .foregroundStyle(.secondary)
                    .accessibilityLabel("Private")
                    .help("Private")
            }
            Spacer()
            AuditModePicker(mode: $repository.mode)
                .labelsHidden()
                .pickerStyle(.menu)
                .fixedSize()
                .disabled(!repository.isIncluded)
        }
        .choiceRowInsets()
    }
}
