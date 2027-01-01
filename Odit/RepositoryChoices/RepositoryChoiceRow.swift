import OditCore
import SwiftUI

struct RepositoryChoiceRow: View {
    @Environment(AppModel.self) private var model
    let repository: Repository

    var body: some View {
        @Bindable var model = model
        HStack(spacing: Spacing.related) {
            Toggle(isOn: $model[isIncluded: target]) {
                Text(verbatim: repository.name)
                    .lineLimit(1)
                    .truncationMode(.middle)
            }
            .toggleStyle(.checkbox)
            if repository.isPrivate {
                Image(systemName: "lock")
                    .foregroundStyle(.secondary)
                    .accessibilityLabel("Private")
                    .help("Private")
            }
            Spacer()
            if repository.isIncluded {
                AuditModePicker(mode: $model[modeOf: target])
                    .labelsHidden()
                    .pickerStyle(.menu)
                    .fixedSize()
            } else if let lastPush = repository.lastPush {
                Text("Pushed \(lastPush, format: .relative(presentation: .named))")
                    .foregroundStyle(.secondary)
            }
        }
        .frame(minHeight: Layout.choiceRowMinHeight)
    }

    private var target: RepositoryTarget {
        .repository(repository.id)
    }
}
