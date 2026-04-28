import Foundation

class ChecklistStore: ObservableObject {
    static let maxChecklists = 5
    static let maxItems = 20

    @Published var checklists: [Checklist]

    private let saveKey = "ChecklistAppData_v1"

    init() {
        self.checklists = Self.load()
    }

    // MARK: - Persistence

    private static func load() -> [Checklist] {
        guard
            let data = UserDefaults.standard.data(forKey: "ChecklistAppData_v1"),
            let decoded = try? JSONDecoder().decode([Checklist].self, from: data)
        else {
            return (0..<maxChecklists).map { _ in Checklist(name: "", items: []) }
        }
        var result = decoded
        while result.count < maxChecklists {
            result.append(Checklist(name: "", items: []))
        }
        return Array(result.prefix(maxChecklists))
    }

    private func save() {
        guard let encoded = try? JSONEncoder().encode(checklists) else { return }
        UserDefaults.standard.set(encoded, forKey: saveKey)
    }

    // MARK: - Mutations

    func setChecklist(_ checklist: Checklist, at index: Int) {
        guard checklists.indices.contains(index) else { return }
        checklists[index] = checklist
        save()
    }

    func toggleItem(listIndex: Int, itemIndex: Int) {
        guard checklists.indices.contains(listIndex),
              checklists[listIndex].items.indices.contains(itemIndex)
        else { return }
        checklists[listIndex].items[itemIndex].isChecked.toggle()
        save()
    }

    func uncheckAll(at index: Int) {
        guard checklists.indices.contains(index) else { return }
        for i in checklists[index].items.indices {
            checklists[index].items[i].isChecked = false
        }
        save()
    }

    func clearChecklist(at index: Int) {
        guard checklists.indices.contains(index) else { return }
        checklists[index] = Checklist(name: "", items: [])
        save()
    }
}
