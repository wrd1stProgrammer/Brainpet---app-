import Combine
import FamilyControls
import Foundation
import ManagedSettings

struct BlockingAppGroup: Identifiable, Codable, Equatable {
    let id: UUID
    var name: String
    var applicationTokens: Set<ApplicationToken>
    var categoryTokens: Set<ActivityCategoryToken>
    var webDomainTokens: Set<WebDomainToken>

    init(
        id: UUID = UUID(),
        name: String,
        selection: FamilyActivitySelection = FamilyActivitySelection()
    ) {
        self.id = id
        self.name = name
        applicationTokens = selection.applicationTokens
        categoryTokens = selection.categoryTokens
        webDomainTokens = selection.webDomainTokens
    }

    init(id: UUID = UUID(), name: String, snapshot: BrainLockShieldSelectionSnapshot) {
        self.id = id
        self.name = name
        applicationTokens = snapshot.applicationTokens
        categoryTokens = snapshot.categoryTokens
        webDomainTokens = snapshot.webDomainTokens
    }

    var hasSelection: Bool {
        !applicationTokens.isEmpty || !categoryTokens.isEmpty || !webDomainTokens.isEmpty
    }

    var targetCount: Int {
        applicationTokens.count + categoryTokens.count + webDomainTokens.count
    }

    var selection: FamilyActivitySelection {
        var nextSelection = FamilyActivitySelection()
        nextSelection.applicationTokens = applicationTokens
        nextSelection.categoryTokens = categoryTokens
        nextSelection.webDomainTokens = webDomainTokens
        return nextSelection
    }

    var snapshot: BrainLockShieldSelectionSnapshot {
        BrainLockShieldSelectionSnapshot(
            applicationTokens: applicationTokens,
            categoryTokens: categoryTokens,
            webDomainTokens: webDomainTokens
        )
    }

    mutating func update(selection: FamilyActivitySelection) {
        applicationTokens = selection.applicationTokens
        categoryTokens = selection.categoryTokens
        webDomainTokens = selection.webDomainTokens
    }
}

@MainActor
final class BlockingAppGroupStore: ObservableObject {
    static let shared = BlockingAppGroupStore()

    @Published private(set) var groups: [BlockingAppGroup]
    @Published private(set) var selectedGroupID: UUID

    private let defaults = BrainLockSharedValues.defaults

    private init() {
        let loadedGroups = Self.loadGroups(from: defaults)
        let fallbackGroup = BlockingAppGroup(name: "Default")
        let initialGroups = loadedGroups.isEmpty ? [fallbackGroup] : loadedGroups

        if
            let rawValue = defaults.string(forKey: BrainLockSharedValues.selectedAppGroupIDKey),
            let id = UUID(uuidString: rawValue),
            initialGroups.contains(where: { $0.id == id })
        {
            selectedGroupID = id
        } else {
            selectedGroupID = initialGroups[0].id
        }

        groups = initialGroups
        persist()
    }

    var selectedGroup: BlockingAppGroup? {
        groups.first { $0.id == selectedGroupID }
    }

    func bootstrapFromLegacySelectionIfNeeded(_ selection: FamilyActivitySelection) {
        guard !selection.applicationTokens.isEmpty || !selection.categoryTokens.isEmpty || !selection.webDomainTokens.isEmpty else {
            return
        }

        guard groups.allSatisfy({ !$0.hasSelection }) else { return }
        syncSelectedGroup(with: selection)
    }

    func syncSelectedGroup(with selection: FamilyActivitySelection) {
        guard let index = groups.firstIndex(where: { $0.id == selectedGroupID }) else { return }
        groups[index].update(selection: selection)
        groups = groups
        persist()
    }

    @discardableResult
    func createGroup(named name: String, selection: FamilyActivitySelection = FamilyActivitySelection()) -> BlockingAppGroup {
        let group = BlockingAppGroup(name: sanitizedGroupName(name, fallback: "Group \(groups.count + 1)"), selection: selection)
        groups.append(group)
        selectedGroupID = group.id
        persist()
        return group
    }

    func updateGroup(_ id: UUID, name: String, selection: FamilyActivitySelection) {
        guard let index = groups.firstIndex(where: { $0.id == id }) else { return }
        groups[index].name = sanitizedGroupName(name, fallback: groups[index].name)
        groups[index].update(selection: selection)
        selectedGroupID = id
        groups = groups
        persist()
    }

    func selectGroup(_ id: UUID) {
        guard groups.contains(where: { $0.id == id }) else { return }
        selectedGroupID = id
        persist()
    }

    func deleteGroup(_ id: UUID) {
        groups.removeAll { $0.id == id }
        if groups.isEmpty {
            groups = [BlockingAppGroup(name: "Default")]
        }
        if selectedGroupID == id {
            selectedGroupID = groups[0].id
        }
        persist()
    }

    func renameGroup(_ id: UUID, name: String) {
        guard let index = groups.firstIndex(where: { $0.id == id }) else { return }
        groups[index].name = sanitizedGroupName(name, fallback: groups[index].name)
        groups = groups
        persist()
    }

    func selection(for id: UUID) -> FamilyActivitySelection? {
        groups.first { $0.id == id }?.selection
    }

    nonisolated static func loadGroups(from defaults: UserDefaults) -> [BlockingAppGroup] {
        guard
            let data = defaults.data(forKey: BrainLockSharedValues.appGroupsKey),
            let decoded = try? JSONDecoder().decode([BlockingAppGroup].self, from: data)
        else {
            return []
        }

        return decoded
    }

    nonisolated static func snapshot(for id: UUID?, defaults: UserDefaults) -> BrainLockShieldSelectionSnapshot? {
        guard let id else { return nil }
        return loadGroups(from: defaults).first { $0.id == id }?.snapshot
    }

    private func persist() {
        if let encoded = try? JSONEncoder().encode(groups) {
            defaults.set(encoded, forKey: BrainLockSharedValues.appGroupsKey)
        }
        defaults.set(selectedGroupID.uuidString, forKey: BrainLockSharedValues.selectedAppGroupIDKey)
    }

    private func sanitizedGroupName(_ name: String, fallback: String) -> String {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmedName.isEmpty ? fallback : String(trimmedName.prefix(28))
    }
}
