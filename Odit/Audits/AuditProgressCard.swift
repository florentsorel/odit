import OditCore
import SwiftUI

struct AuditProgressCard<Header: View, Status: View, Trailing: View>: View {
    @AppStorage(DefaultsKey.showsAuditDetails) private var showsDetails = false
    @Environment(\.accessibilityReduceMotion) private var reducesMotion
    let progress: AuditProgress
    @ViewBuilder let header: Header
    @ViewBuilder let status: Status
    @ViewBuilder let trailing: Trailing

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.related) {
            header
            Divider()
            HStack(spacing: Spacing.related) {
                Button(action: toggleDetails) {
                    HStack(spacing: Spacing.related) {
                        Image(systemName: "chevron.forward")
                            .rotationEffect(.degrees(showsDetails ? 90 : 0))
                            .foregroundStyle(.secondary)
                            .accessibilityHidden(true)
                        status
                    }
                    .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .accessibilityHint(showsDetails ? Text("Hides the details") : Text("Shows the details"))
                Spacer(minLength: Spacing.related)
                trailing
            }
            if showsDetails {
                AuditLog(entries: progress.entries)
            }
        }
        .padding(Spacing.group)
        .background(.quaternary.opacity(0.5), in: .rect(cornerRadius: Layout.cardCornerRadius))
        .padding(.horizontal, Spacing.group)
        .padding(.top, Spacing.group)
        .padding(.bottom, Spacing.related)
    }

    private func toggleDetails() {
        withAnimation(reducesMotion ? nil : .default) {
            showsDetails.toggle()
        }
    }
}
