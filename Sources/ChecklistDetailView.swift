import SwiftUI

struct ChecklistDetailView: View {
    @EnvironmentObject var store: ChecklistStore
    let index: Int

    @State private var showingEdit = false
    @State private var showingResetAlert = false

    private var checklist: Checklist {
        guard store.checklists.indices.contains(index) else {
            return Checklist(name: "", items: [])
        }
        return store.checklists[index]
    }

    var body: some View {
        ZStack {
            Color.appBackground.ignoresSafeArea()

            VStack(spacing: 0) {
                progressHeader
                    .padding(.horizontal, 20)
                    .padding(.top, 12)
                    .padding(.bottom, 6)

                ScrollView {
                    itemsList
                        .padding(.horizontal, 20)
                        .padding(.top, 8)
                        .padding(.bottom, 32)
                }
            }
        }
        .navigationTitle(checklist.name)
        .navigationBarTitleDisplayMode(.large)
        .toolbarBackground(Color.appBackground, for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .toolbar {
            ToolbarItemGroup(placement: .navigationBarTrailing) {
                Button {
                    showingResetAlert = true
                } label: {
                    Image(systemName: "arrow.counterclockwise")
                        .foregroundColor(checklist.checkedCount > 0 ? .accentBlue : .textSecondary)
                }
                .disabled(checklist.checkedCount == 0)
                .accessibilityLabel("Reset all items")

                Button {
                    showingEdit = true
                } label: {
                    Image(systemName: "pencil")
                        .foregroundColor(.accentBlue)
                }
                .accessibilityLabel("Edit checklist")
            }
        }
        .alert("Reset Checklist?", isPresented: $showingResetAlert) {
            Button("Reset", role: .destructive) {
                withAnimation { store.uncheckAll(at: index) }
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This will uncheck all \(checklist.checkedCount) completed item\(checklist.checkedCount == 1 ? "" : "s").")
        }
        .sheet(isPresented: $showingEdit) {
            EditChecklistView(
                checklist: checklist,
                onSave: { updated in store.setChecklist(updated, at: index) },
                onClear: { store.clearChecklist(at: index) }
            )
        }
    }

    // MARK: - Progress Header

    private var progressHeader: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("\(checklist.checkedCount) of \(checklist.totalCount) completed")
                    .font(.subheadline)
                    .foregroundColor(.textSecondary)

                Spacer()

                if checklist.isComplete {
                    Label("All done!", systemImage: "checkmark.seal.fill")
                        .font(.subheadline.bold())
                        .foregroundColor(.accentGreen)
                } else {
                    Text("\(Int(checklist.progress * 100))%")
                        .font(.subheadline.bold())
                        .foregroundColor(.accentBlue)
                }
            }

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 5)
                        .fill(Color.progressTrack)
                        .frame(height: 8)

                    RoundedRectangle(cornerRadius: 5)
                        .fill(
                            LinearGradient(
                                colors: checklist.isComplete
                                    ? [.accentGreen, Color(hex: "28A745")]
                                    : [.accentBlue, Color(hex: "5AC8FA")],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: max(0, geo.size.width * checklist.progress), height: 8)
                        .animation(.spring(response: 0.45, dampingFraction: 0.7), value: checklist.progress)
                }
            }
            .frame(height: 8)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.cardBackground)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .strokeBorder(Color.cardBorder, lineWidth: 1)
                )
        )
    }

    // MARK: - Items List

    private var itemsList: some View {
        VStack(spacing: 0) {
            ForEach(checklist.items.indices, id: \.self) { i in
                ChecklistItemRow(item: checklist.items[i]) {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.65)) {
                        store.toggleItem(listIndex: index, itemIndex: i)
                    }
                }
                .padding(.horizontal, 16)

                if i < checklist.items.count - 1 {
                    Divider()
                        .background(Color.cardBorder)
                        .padding(.horizontal, 16)
                }
            }
        }
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(Color.cardBackground)
                .overlay(
                    RoundedRectangle(cornerRadius: 18)
                        .strokeBorder(Color.cardBorder, lineWidth: 1)
                )
        )
    }
}
