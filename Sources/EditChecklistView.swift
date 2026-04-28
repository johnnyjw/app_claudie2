import SwiftUI
import UniformTypeIdentifiers

struct EditChecklistView: View {
    @Environment(\.dismiss) private var dismiss

    // Initial values (read-only)
    private let originalChecklist: Checklist
    private let onSave: (Checklist) -> Void
    private let onClear: () -> Void

    // Local editable state
    @State private var name: String
    @State private var items: [ChecklistItem]

    // UI state
    @State private var showingFilePicker = false
    @State private var showingClearAlert = false
    @State private var importAlert: ImportAlert?
    @FocusState private var focusedItemID: UUID?

    init(checklist: Checklist, onSave: @escaping (Checklist) -> Void, onClear: @escaping () -> Void) {
        self.originalChecklist = checklist
        self.onSave = onSave
        self.onClear = onClear
        _name  = State(initialValue: checklist.name)
        _items = State(initialValue: checklist.items)
    }

    private var isAtLimit: Bool { items.count >= ChecklistStore.maxItems }
    private var canSave: Bool { !name.trimmingCharacters(in: .whitespaces).isEmpty }

    var body: some View {
        NavigationStack {
            ZStack {
                Color.appBackground.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 20) {
                        nameSection
                        itemsSection
                        importButton
                        if !originalChecklist.isEmpty { clearButton }
                    }
                    .padding(20)
                    .padding(.bottom, 40)
                }
            }
            .navigationTitle(originalChecklist.isEmpty ? "New Checklist" : "Edit Checklist")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Color.appBackground, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundColor(.textSecondary)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { saveAndDismiss() }
                        .foregroundColor(canSave ? .accentBlue : .textSecondary)
                        .disabled(!canSave)
                }
            }
        }
        // File picker
        .fileImporter(
            isPresented: $showingFilePicker,
            allowedContentTypes: [.plainText],
            allowsMultipleSelection: false,
            onCompletion: handleFileImport
        )
        // Alerts
        .alert(item: $importAlert) { alert in
            Alert(title: Text(alert.title), message: Text(alert.message), dismissButton: .default(Text("OK")))
        }
        .alert("Clear Checklist?", isPresented: $showingClearAlert) {
            Button("Clear", role: .destructive) { onClear(); dismiss() }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This will permanently delete \"\(originalChecklist.name)\" and all its items.")
        }
        .preferredColorScheme(.dark)
    }

    // MARK: - Sections

    private var nameSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            sectionLabel("NAME")

            TextField("Checklist Name", text: $name)
                .font(.headline)
                .foregroundColor(.white)
                .padding(14)
                .background(cardBackground)
                .submitLabel(.done)
        }
    }

    private var itemsSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                sectionLabel("ITEMS")
                Spacer()
                Text("\(items.count) / \(ChecklistStore.maxItems)")
                    .font(.caption.bold())
                    .foregroundColor(isAtLimit ? .accentRed : .textSecondary)
            }

            VStack(spacing: 0) {
                ForEach($items) { $item in
                    itemRow(item: $item)

                    if item.id != items.last?.id {
                        Divider().background(Color.cardBorder).padding(.horizontal, 14)
                    }
                }

                if !items.isEmpty && !isAtLimit {
                    Divider().background(Color.cardBorder).padding(.horizontal, 14)
                }

                if !isAtLimit {
                    addItemButton
                }
            }
            .background(cardBackground)
        }
    }

    private func itemRow(item: Binding<ChecklistItem>) -> some View {
        HStack(spacing: 10) {
            Image(systemName: "line.3.horizontal")
                .foregroundColor(.textSecondary.opacity(0.6))
                .font(.subheadline)

            TextField("Item text", text: item.title)
                .font(.body)
                .foregroundColor(.white)
                .focused($focusedItemID, equals: item.wrappedValue.id)
                .submitLabel(isAtLimit ? .done : .next)
                .onSubmit {
                    guard !isAtLimit else { return }
                    let newItem = ChecklistItem(title: "")
                    withAnimation { items.append(newItem) }
                    focusedItemID = newItem.id
                }

            Button {
                withAnimation(.spring(response: 0.3)) {
                    items.removeAll { $0.id == item.wrappedValue.id }
                }
            } label: {
                Image(systemName: "minus.circle.fill")
                    .foregroundColor(.accentRed.opacity(0.8))
                    .font(.title3)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
    }

    private var addItemButton: some View {
        Button {
            let newItem = ChecklistItem(title: "")
            withAnimation(.spring(response: 0.3)) { items.append(newItem) }
            focusedItemID = newItem.id
        } label: {
            HStack(spacing: 8) {
                Image(systemName: "plus.circle.fill")
                    .foregroundColor(.accentBlue)
                    .font(.title3)
                Text("Add Item")
                    .font(.body)
                    .foregroundColor(.accentBlue)
                Spacer()
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private var importButton: some View {
        Button { showingFilePicker = true } label: {
            HStack {
                Image(systemName: "doc.text.fill")
                    .foregroundColor(.accentBlue)
                Text("Import from Text File")
                    .foregroundColor(.accentBlue)
                Spacer()
                Image(systemName: "chevron.right")
                    .foregroundColor(.textSecondary)
                    .font(.caption)
            }
            .font(.body)
            .padding(16)
            .background(cardBackground)
            .contentShape(RoundedRectangle(cornerRadius: 14))
        }
        .buttonStyle(.plain)
    }

    private var clearButton: some View {
        Button { showingClearAlert = true } label: {
            HStack {
                Spacer()
                Image(systemName: "trash")
                Text("Clear Checklist")
                Spacer()
            }
            .font(.body.weight(.medium))
            .foregroundColor(.accentRed)
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(Color.accentRed.opacity(0.1))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14)
                            .strokeBorder(Color.accentRed.opacity(0.3), lineWidth: 1)
                    )
            )
        }
        .buttonStyle(.plain)
    }

    // MARK: - Helpers

    private var cardBackground: some View {
        RoundedRectangle(cornerRadius: 14)
            .fill(Color.cardBackground)
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .strokeBorder(Color.cardBorder, lineWidth: 1)
            )
    }

    private func sectionLabel(_ text: String) -> some View {
        Text(text)
            .font(.caption.bold())
            .foregroundColor(.textSecondary)
            .padding(.horizontal, 4)
    }

    private func saveAndDismiss() {
        let cleanItems = items.filter { !$0.title.trimmingCharacters(in: .whitespaces).isEmpty }
        let updated = Checklist(
            id: originalChecklist.id,
            name: name.trimmingCharacters(in: .whitespaces),
            items: cleanItems
        )
        onSave(updated)
        dismiss()
    }

    // MARK: - File Import

    private func handleFileImport(_ result: Result<[URL], Error>) {
        switch result {
        case .failure(let error):
            importAlert = ImportAlert(title: "Import Failed", message: error.localizedDescription)

        case .success(let urls):
            guard let url = urls.first else { return }

            let accessed = url.startAccessingSecurityScopedResource()
            defer { if accessed { url.stopAccessingSecurityScopedResource() } }

            do {
                let raw = try String(contentsOf: url, encoding: .utf8)
                let lines = raw
                    .components(separatedBy: .newlines)
                    .map { $0.trimmingCharacters(in: .whitespaces) }
                    .filter { !$0.isEmpty }

                guard !lines.isEmpty else {
                    importAlert = ImportAlert(title: "Empty File", message: "The file contained no text lines.")
                    return
                }

                let importedItems = lines.prefix(ChecklistStore.maxItems)
                    .map { ChecklistItem(title: $0) }

                withAnimation(.spring(response: 0.4)) {
                    items = Array(importedItems)
                }

                // Use filename as checklist name if the name field is blank
                if name.trimmingCharacters(in: .whitespaces).isEmpty {
                    name = url.deletingPathExtension().lastPathComponent
                }

                // Warn if lines were truncated
                if lines.count > ChecklistStore.maxItems {
                    importAlert = ImportAlert(
                        title: "Import Truncated",
                        message: "The file had \(lines.count) lines. Only the first \(ChecklistStore.maxItems) were imported."
                    )
                }
            } catch {
                importAlert = ImportAlert(title: "Read Error", message: "Could not read the file: \(error.localizedDescription)")
            }
        }
    }
}

// MARK: - Alert Model

private struct ImportAlert: Identifiable {
    let id = UUID()
    let title: String
    let message: String
}
