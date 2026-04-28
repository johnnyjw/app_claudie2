import SwiftUI

struct ChecklistCard: View {
    let checklist: Checklist
    let slotIndex: Int  // 1-based display number

    var body: some View {
        if checklist.isEmpty {
            EmptySlotCard(slotNumber: slotIndex)
        } else {
            PopulatedCard(checklist: checklist, slotNumber: slotIndex)
        }
    }
}

// MARK: - Empty Slot

private struct EmptySlotCard: View {
    let slotNumber: Int

    var body: some View {
        HStack(spacing: 16) {
            slotBadge
            HStack {
                Image(systemName: "plus.circle.fill")
                    .font(.title3)
                    .foregroundColor(.accentBlue.opacity(0.7))
                Text("New Checklist")
                    .font(.headline)
                    .foregroundColor(.textSecondary)
            }
            Spacer()
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 20)
        .frame(maxWidth: .infinity, minHeight: 80)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(Color.cardBackground)
                .overlay(
                    RoundedRectangle(cornerRadius: 18)
                        .strokeBorder(
                            Color.cardBorder,
                            style: StrokeStyle(lineWidth: 1, dash: [8, 5])
                        )
                )
        )
    }
}

// MARK: - Populated Card

private struct PopulatedCard: View {
    let checklist: Checklist
    let slotNumber: Int

    var body: some View {
        HStack(spacing: 16) {
            slotBadge

            VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .firstTextBaseline) {
                    Text(checklist.name)
                        .font(.headline)
                        .foregroundColor(.white)
                        .lineLimit(1)

                    Spacer()

                    if checklist.isComplete {
                        Image(systemName: "checkmark.seal.fill")
                            .foregroundColor(.accentGreen)
                            .font(.title3)
                    } else {
                        Text("\(Int(checklist.progress * 100))%")
                            .font(.subheadline.bold())
                            .foregroundColor(.accentBlue)
                    }
                }

                // Progress bar
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color.progressTrack)
                            .frame(height: 5)

                        RoundedRectangle(cornerRadius: 4)
                            .fill(
                                LinearGradient(
                                    colors: checklist.isComplete
                                        ? [.accentGreen, Color(hex: "28A745")]
                                        : [.accentBlue, Color(hex: "5AC8FA")],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .frame(width: max(0, geo.size.width * checklist.progress), height: 5)
                            .animation(.spring(response: 0.5, dampingFraction: 0.7), value: checklist.progress)
                    }
                }
                .frame(height: 5)

                Text("\(checklist.checkedCount) of \(checklist.totalCount) completed")
                    .font(.caption)
                    .foregroundColor(.textSecondary)
            }
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 18)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(
                    LinearGradient(
                        colors: [Color.cardBackground, Color(hex: "0A1020")],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 18)
                        .strokeBorder(
                            LinearGradient(
                                colors: [Color.accentBlue.opacity(0.45), Color.cardBorder],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1
                        )
                )
                .shadow(color: Color.accentBlue.opacity(0.08), radius: 10, x: 0, y: 4)
        )
    }
}

// MARK: - Slot Badge extensions

private extension EmptySlotCard {
    var slotBadge: some View {
        Text("\(slotNumber)")
            .font(.caption.bold())
            .foregroundColor(.accentBlue)
            .frame(width: 28, height: 28)
            .background(
                Circle()
                    .fill(Color.accentBlue.opacity(0.12))
                    .overlay(Circle().strokeBorder(Color.accentBlue.opacity(0.25), lineWidth: 1))
            )
    }
}

private extension PopulatedCard {
    var slotBadge: some View {
        Text("\(slotNumber)")
            .font(.caption.bold())
            .foregroundColor(.accentBlue)
            .frame(width: 28, height: 28)
            .background(
                Circle()
                    .fill(Color.accentBlue.opacity(0.12))
                    .overlay(Circle().strokeBorder(Color.accentBlue.opacity(0.3), lineWidth: 1))
            )
    }
}
