import SwiftUI

// Wrapper so sheet(item:) can identify which slot to edit
struct EditTarget: Identifiable {
    let id: Int  // checklist slot index (0-based)
}

struct ContentView: View {
    @EnvironmentObject var store: ChecklistStore
    @State private var editTarget: EditTarget?

    var body: some View {
        NavigationStack {
            ZStack {
                Color.appBackground.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 14) {
                        ForEach(0..<ChecklistStore.maxChecklists, id: \.self) { index in
                            checklistRow(index: index)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 16)
                }
            }
            .navigationTitle("Checklists")
            .navigationBarTitleDisplayMode(.large)
            .toolbarBackground(Color.appBackground, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
        .sheet(item: $editTarget) { target in
            EditChecklistView(
                checklist: store.checklists[target.id],
                onSave: { updated in
                    store.setChecklist(updated, at: target.id)
                },
                onClear: {
                    store.clearChecklist(at: target.id)
                }
            )
        }
        .preferredColorScheme(.dark)
    }

    @ViewBuilder
    private func checklistRow(index: Int) -> some View {
        if store.checklists[index].isEmpty {
            ChecklistCard(checklist: store.checklists[index], slotIndex: index + 1)
                .onTapGesture {
                    editTarget = EditTarget(id: index)
                }
        } else {
            NavigationLink {
                ChecklistDetailView(index: index)
            } label: {
                ChecklistCard(checklist: store.checklists[index], slotIndex: index + 1)
            }
            .buttonStyle(.plain)
            .contextMenu {
                Button {
                    editTarget = EditTarget(id: index)
                } label: {
                    Label("Edit Checklist", systemImage: "pencil")
                }
                Divider()
                Button(role: .destructive) {
                    store.clearChecklist(at: index)
                } label: {
                    Label("Clear Slot", systemImage: "trash")
                }
            } preview: {
                ChecklistContextPreview(checklist: store.checklists[index])
            }
        }
    }
}

// Shown as the preview when long-pressing a card
private struct ChecklistContextPreview: View {
    let checklist: Checklist

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(checklist.name)
                .font(.headline)
                .foregroundColor(.white)
            ForEach(checklist.items.prefix(5)) { item in
                HStack(spacing: 8) {
                    Image(systemName: item.isChecked ? "checkmark.circle.fill" : "circle")
                        .foregroundColor(item.isChecked ? .accentGreen : .textSecondary)
                        .font(.subheadline)
                    Text(item.title)
                        .font(.subheadline)
                        .foregroundColor(item.isChecked ? .textSecondary : .white)
                        .strikethrough(item.isChecked)
                }
            }
            if checklist.totalCount > 5 {
                Text("+ \(checklist.totalCount - 5) more items")
                    .font(.caption)
                    .foregroundColor(.textSecondary)
            }
        }
        .padding(16)
        .background(Color.cardBackground)
        .preferredColorScheme(.dark)
    }
}
