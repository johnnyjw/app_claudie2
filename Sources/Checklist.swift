import Foundation

struct Checklist: Identifiable, Codable {
    var id: UUID
    var name: String
    var items: [ChecklistItem]

    init(id: UUID = UUID(), name: String, items: [ChecklistItem] = []) {
        self.id = id
        self.name = name
        self.items = items
    }

    var checkedCount: Int { items.filter(\.isChecked).count }
    var totalCount: Int { items.count }

    var progress: Double {
        guard totalCount > 0 else { return 0 }
        return Double(checkedCount) / Double(totalCount)
    }

    var isEmpty: Bool {
        name.trimmingCharacters(in: .whitespaces).isEmpty && items.isEmpty
    }

    var isComplete: Bool {
        totalCount > 0 && checkedCount == totalCount
    }
}
