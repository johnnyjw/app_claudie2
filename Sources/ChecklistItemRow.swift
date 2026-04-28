import SwiftUI

struct ChecklistItemRow: View {
    let item: ChecklistItem
    let onToggle: () -> Void

    @State private var pressed = false

    var body: some View {
        Button(action: onToggle) {
            HStack(spacing: 14) {
                checkboxView

                Text(item.title)
                    .font(.body)
                    .foregroundColor(item.isChecked ? .textSecondary : .white)
                    .strikethrough(item.isChecked, color: .textSecondary.opacity(0.7))
                    .animation(.easeInOut(duration: 0.2), value: item.isChecked)
                    .multilineTextAlignment(.leading)

                Spacer()
            }
            .padding(.vertical, 13)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .scaleEffect(pressed ? 0.98 : 1)
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in withAnimation(.easeInOut(duration: 0.08)) { pressed = true } }
                .onEnded   { _ in withAnimation(.easeInOut(duration: 0.15)) { pressed = false } }
        )
    }

    private var checkboxView: some View {
        ZStack {
            Circle()
                .strokeBorder(
                    item.isChecked ? Color.accentGreen : Color.cardBorder,
                    lineWidth: 2
                )
                .frame(width: 26, height: 26)

            if item.isChecked {
                Circle()
                    .fill(Color.accentGreen)
                    .frame(width: 26, height: 26)
                    .transition(.scale.combined(with: .opacity))

                Image(systemName: "checkmark")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(.white)
            }
        }
        .animation(.spring(response: 0.25, dampingFraction: 0.6), value: item.isChecked)
    }
}
