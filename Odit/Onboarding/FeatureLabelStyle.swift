import SwiftUI

struct FeatureLabelStyle: LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: Spacing.group) {
            configuration.icon
                .font(.title2)
                .foregroundStyle(.tint)
                .frame(width: Layout.featureIconWidth)
            configuration.title
        }
    }
}
