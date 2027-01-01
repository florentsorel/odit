import SwiftUI

/// `HSplitView` opens its first column at its maximum width and forgets the width the person chose.
/// Remove this once it respects the ideal width.
struct ColumnResizer: View {
    let title: LocalizedStringResource
    @Binding var width: Double
    let widths: ClosedRange<Double>
    @State private var widthBeforeDrag: Double?

    var body: some View {
        Divider()
            .overlay {
                Color.clear
                    .frame(width: Layout.resizerGrabWidth)
                    .contentShape(.rect)
                    .pointerStyle(.columnResize)
                    .gesture(drag)
            }
            .zIndex(1)
            .accessibilityElement()
            .accessibilityLabel(Text(title))
            .accessibilityValue(Text(width, format: .number.precision(.fractionLength(0))))
            .accessibilityAdjustableAction(adjust)
    }

    private var drag: some Gesture {
        DragGesture(minimumDistance: 1, coordinateSpace: .global)
            .onChanged { value in
                let start = widthBeforeDrag ?? width
                widthBeforeDrag = start
                resize(to: start + value.translation.width)
            }
            .onEnded { _ in widthBeforeDrag = nil }
    }

    private func adjust(_ direction: AccessibilityAdjustmentDirection) {
        switch direction {
        case .increment: resize(to: width + Spacing.group)
        case .decrement: resize(to: width - Spacing.group)
        @unknown default: break
        }
    }

    private func resize(to newWidth: Double) {
        width = min(max(newWidth, widths.lowerBound), widths.upperBound)
    }
}
