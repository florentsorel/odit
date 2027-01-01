import OditCore
import SwiftUI

struct OnboardingFooter: View {
    let step: OnboardingStep
    let canContinue: Bool
    let back: () -> Void
    let advance: () -> Void

    var body: some View {
        HStack(spacing: Spacing.related) {
            Text("Step \(step.number) of \(OnboardingStep.allCases.count)")
                .foregroundStyle(.secondary)
            Spacer()
            if step.previous != nil {
                Button("Back", action: back)
            }
            Button(action: advance) {
                Text(step.continueTitle)
            }
            .buttonStyle(.borderedProminent)
            .keyboardShortcut(.defaultAction)
            .disabled(!canContinue)
        }
        .controlSize(.large)
        .padding(.horizontal, Spacing.pageMargin)
        .padding(.vertical, Spacing.group)
    }
}
