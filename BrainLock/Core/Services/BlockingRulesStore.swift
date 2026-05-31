import DeviceActivity
import FamilyControls
import Foundation
import SwiftUI

enum BrainLockRuleScope: String, Codable, CaseIterable, Identifiable {
    case selectedApps
    case allApps

    var id: String { rawValue }
}

struct BlockingRule: Identifiable, Codable, Equatable {
    let id: UUID
    var title: String
    var subtitle: String
    var symbolName: String
    var tintHex: String
    var startHour: Int
    var startMinute: Int
    var endHour: Int
    var endMinute: Int
    var weekdays: [Int]
    var scope: BrainLockRuleScope
    var appGroupID: UUID?
    var appGroupName: String?
    var isEnabled: Bool

    init(
        id: UUID = UUID(),
        title: String,
        subtitle: String,
        symbolName: String,
        tintHex: String,
        startHour: Int,
        startMinute: Int,
        endHour: Int,
        endMinute: Int,
        weekdays: [Int],
        scope: BrainLockRuleScope,
        appGroupID: UUID? = nil,
        appGroupName: String? = nil,
        isEnabled: Bool = true
    ) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.symbolName = symbolName
        self.tintHex = tintHex
        self.startHour = startHour
        self.startMinute = startMinute
        self.endHour = endHour
        self.endMinute = endMinute
        self.weekdays = weekdays.sorted()
        self.scope = scope
        self.appGroupID = appGroupID
        self.appGroupName = appGroupName
        self.isEnabled = isEnabled
    }

    var startTotalMinutes: Int {
        (startHour * 60) + startMinute
    }

    var endTotalMinutes: Int {
        (endHour * 60) + endMinute
    }

    var isOvernight: Bool {
        endTotalMinutes <= startTotalMinutes
    }

    func isActive(on date: Date, calendar: Calendar = .current) -> Bool {
        guard isEnabled else { return false }

        let components = calendar.dateComponents([.weekday, .hour, .minute], from: date)
        guard let weekday = components.weekday else { return false }
        let minuteOfDay = (components.hour ?? 0) * 60 + (components.minute ?? 0)

        if isOvernight {
            let previousWeekday = weekday == 1 ? 7 : weekday - 1

            if weekdays.contains(weekday), minuteOfDay >= startTotalMinutes {
                return true
            }

            if weekdays.contains(previousWeekday), minuteOfDay < endTotalMinutes {
                return true
            }

            return false
        }

        guard weekdays.contains(weekday) else { return false }
        return minuteOfDay >= startTotalMinutes && minuteOfDay < endTotalMinutes
    }
}

struct BlockingRuleTemplate: Identifiable {
    let id: String
    let titleKey: AppTextKey?
    let subtitleKey: AppTextKey?
    let title: String
    let subtitle: String
    let symbolName: String
    let tintHex: String
    let startHour: Int
    let startMinute: Int
    let endHour: Int
    let endMinute: Int
    let weekdays: [Int]
    let scope: BrainLockRuleScope

    func makeRule(appGroupID: UUID? = nil, appGroupName: String? = nil) -> BlockingRule {
        BlockingRule(
            title: title,
            subtitle: subtitle,
            symbolName: symbolName,
            tintHex: tintHex,
            startHour: startHour,
            startMinute: startMinute,
            endHour: endHour,
            endMinute: endMinute,
            weekdays: weekdays,
            scope: scope,
            appGroupID: appGroupID,
            appGroupName: appGroupName
        )
    }
}

struct BlockingRulesPolicySnapshot: Equatable {
    var selectedTargetsSnapshot: BrainLockShieldSelectionSnapshot?
    var blocksAllApps = false
    var activeRules: [BlockingRule] = []

    var blocksSelectedApps: Bool {
        selectedTargetsSnapshot?.hasAnySelection == true
    }

    var hasSelectedTargets: Bool {
        selectedTargetsSnapshot?.hasAnySelection == true
    }

    var selectedTargetsSelection: FamilyActivitySelection {
        selectedTargetsSnapshot?.selection ?? FamilyActivitySelection()
    }

    var hasActiveRules: Bool {
        hasSelectedTargets || blocksAllApps
    }
}

@MainActor
final class BlockingRulesStore: ObservableObject {
    static let shared = BlockingRulesStore()

    @Published private(set) var rules: [BlockingRule]

    private let defaults = BrainLockSharedValues.defaults
    private let center = DeviceActivityCenter()

    private static let rulesKey = "blocking_rules_store"
    private static let registeredActivityNamesKey = "blocking_rules_registered_activities"
    private static let activityPrefix = "brainlock.rule."

    static let quickTemplates: [BlockingRuleTemplate] = [
        BlockingRuleTemplate(
            id: "weekend-detox",
            titleKey: .quickWeekendDetoxTitle,
            subtitleKey: .quickWeekendDetoxSubtitle,
            title: "Weekend Detox",
            subtitle: "Blocks distracting apps all day on weekends",
            symbolName: "sun.max.fill",
            tintHex: "#6D8DFF",
            startHour: 0,
            startMinute: 0,
            endHour: 23,
            endMinute: 59,
            weekdays: [1, 7],
            scope: .selectedApps
        ),
        BlockingRuleTemplate(
            id: "evening-wind-down",
            titleKey: .quickEveningWindDownTitle,
            subtitleKey: .quickEveningWindDownSubtitle,
            title: "Evening Wind Down",
            subtitle: "Block distracting apps from 8 PM to 11 PM",
            symbolName: "moon.fill",
            tintHex: "#5A7BEF",
            startHour: 20,
            startMinute: 0,
            endHour: 23,
            endMinute: 0,
            weekdays: [1, 2, 3, 4, 5, 6, 7],
            scope: .selectedApps
        ),
        BlockingRuleTemplate(
            id: "work-focus",
            titleKey: .quickWorkFocusTitle,
            subtitleKey: .quickWorkFocusSubtitle,
            title: "Work Focus",
            subtitle: "Block distracting apps from 9 AM to 5 PM on weekdays",
            symbolName: "briefcase.fill",
            tintHex: "#73A7FF",
            startHour: 9,
            startMinute: 0,
            endHour: 17,
            endMinute: 0,
            weekdays: [2, 3, 4, 5, 6],
            scope: .selectedApps
        ),
        BlockingRuleTemplate(
            id: "mindful-morning",
            titleKey: .quickMindfulMorningTitle,
            subtitleKey: .quickMindfulMorningSubtitle,
            title: "Mindful Morning",
            subtitle: "Block distracting apps from 6 AM to 9 AM",
            symbolName: "sunrise.fill",
            tintHex: "#F2B649",
            startHour: 6,
            startMinute: 0,
            endHour: 9,
            endMinute: 0,
            weekdays: [1, 2, 3, 4, 5, 6, 7],
            scope: .selectedApps
        )
    ]

    private init() {
        BrainLockSharedValues.migrateLegacyDefaultsIfNeeded()
        rules = Self.loadRules(from: BrainLockSharedValues.defaults)
    }

    var activePolicy: BlockingRulesPolicySnapshot {
        Self.policySnapshot(from: defaults)
    }

    func refreshSharedState() {
        let loadedRules = Self.loadRules(from: defaults)
        if loadedRules != rules {
            rules = loadedRules
        }

        syncMonitoring()
    }

    func performDeferredMonitoringReconciliation() async {
        await Task.yield()
        try? await Task.sleep(for: .milliseconds(450))
        refreshSharedState()
    }

    func addTemplate(_ template: BlockingRuleTemplate) {
        var updatedRules = rules
        updatedRules.insert(template.makeRule(), at: 0)
        persist(updatedRules)
    }

    func save(rule: BlockingRule) {
        var updatedRules = rules

        if let index = updatedRules.firstIndex(where: { $0.id == rule.id }) {
            updatedRules[index] = rule
        } else {
            updatedRules.insert(rule, at: 0)
        }

        persist(updatedRules)
    }

    func delete(ruleID: UUID) {
        persist(rules.filter { $0.id != ruleID })
    }

    func updateAppGroupName(_ groupID: UUID, name: String) {
        var updatedRules = rules
        var didChange = false

        for index in updatedRules.indices where updatedRules[index].appGroupID == groupID {
            if updatedRules[index].appGroupName != name {
                updatedRules[index].appGroupName = name
                didChange = true
            }
        }

        guard didChange else { return }
        persist(updatedRules)
    }

    func setEnabled(_ isEnabled: Bool, for ruleID: UUID) {
        guard let index = rules.firstIndex(where: { $0.id == ruleID }) else { return }
        var updatedRules = rules
        updatedRules[index].isEnabled = isEnabled
        persist(updatedRules)
    }

    func rule(withID id: UUID) -> BlockingRule? {
        rules.first(where: { $0.id == id })
    }

    static func policySnapshot(from defaults: UserDefaults, now: Date = .now) -> BlockingRulesPolicySnapshot {
        let activeRules = loadRules(from: defaults).filter { $0.isActive(on: now) }
        let appGroups = BlockingAppGroupStore.loadGroups(from: defaults)
        let legacySelectionSnapshot = loadLegacySelectionSnapshot(from: defaults)
        var selectedTargetsSnapshot = BrainLockShieldSelectionSnapshot(
            applicationTokens: [],
            categoryTokens: [],
            webDomainTokens: []
        )

        for rule in activeRules where rule.scope == .selectedApps {
            if let groupID = rule.appGroupID {
                guard
                    let group = appGroups.first(where: { $0.id == groupID }),
                    group.hasSelection
                else {
                    continue
                }

                selectedTargetsSnapshot.formUnion(group.snapshot)
            } else if let legacySelectionSnapshot {
                selectedTargetsSnapshot.formUnion(legacySelectionSnapshot)
            }
        }

        return BlockingRulesPolicySnapshot(
            selectedTargetsSnapshot: selectedTargetsSnapshot.hasAnySelection ? selectedTargetsSnapshot : nil,
            blocksAllApps: activeRules.contains(where: { $0.scope == .allApps }),
            activeRules: activeRules
        )
    }

    private func persist(_ updatedRules: [BlockingRule]) {
        rules = updatedRules

        guard let encoded = try? JSONEncoder().encode(updatedRules) else { return }
        defaults.set(encoded, forKey: Self.rulesKey)
        defaults.synchronize()
        syncMonitoring()
        SupabaseSyncStore.shared.scheduleSync(reason: .rules)
    }

    private func syncMonitoring() {
        guard AuthorizationCenter.shared.authorizationStatus == .approved else {
            return
        }

        let previouslyRegisteredNames = (defaults.stringArray(forKey: Self.registeredActivityNamesKey) ?? [])
            .map { DeviceActivityName($0) }

        if !previouslyRegisteredNames.isEmpty {
            center.stopMonitoring(previouslyRegisteredNames)
        }

        var nextRegisteredNames: [String] = []

        for rule in rules where rule.isEnabled {
            for weekday in rule.weekdays {
                if rule.isOvernight {
                    let startName = Self.activityName(for: rule.id, weekday: weekday, suffix: "late")
                    let startSchedule = DeviceActivitySchedule(
                        intervalStart: DateComponents(hour: rule.startHour, minute: rule.startMinute, weekday: weekday),
                        intervalEnd: DateComponents(hour: 23, minute: 59, weekday: weekday),
                        repeats: true
                    )
                    let overnightWeekday = weekday == 7 ? 1 : weekday + 1
                    let overnightName = Self.activityName(for: rule.id, weekday: overnightWeekday, suffix: "overnight")
                    let overnightSchedule = DeviceActivitySchedule(
                        intervalStart: DateComponents(hour: 0, minute: 0, weekday: overnightWeekday),
                        intervalEnd: DateComponents(hour: rule.endHour, minute: rule.endMinute, weekday: overnightWeekday),
                        repeats: true
                    )

                    do {
                        try center.startMonitoring(startName, during: startSchedule)
                        nextRegisteredNames.append(startName.rawValue)
                    } catch {
                        continue
                    }

                    do {
                        try center.startMonitoring(overnightName, during: overnightSchedule)
                        nextRegisteredNames.append(overnightName.rawValue)
                    } catch {
                        continue
                    }
                } else {
                    let name = Self.activityName(for: rule.id, weekday: weekday)
                    let schedule = DeviceActivitySchedule(
                        intervalStart: DateComponents(hour: rule.startHour, minute: rule.startMinute, weekday: weekday),
                        intervalEnd: DateComponents(hour: rule.endHour, minute: rule.endMinute, weekday: weekday),
                        repeats: true
                    )

                    do {
                        try center.startMonitoring(name, during: schedule)
                        nextRegisteredNames.append(name.rawValue)
                    } catch {
                        continue
                    }
                }
            }
        }

        defaults.set(nextRegisteredNames, forKey: Self.registeredActivityNamesKey)
        defaults.synchronize()
    }

    private static func loadRules(from defaults: UserDefaults) -> [BlockingRule] {
        guard
            let data = defaults.data(forKey: rulesKey),
            let decoded = try? JSONDecoder().decode([BlockingRule].self, from: data)
        else {
            return []
        }

        return decoded
    }

    private static func loadLegacySelectionSnapshot(from defaults: UserDefaults) -> BrainLockShieldSelectionSnapshot? {
        guard
            let data = defaults.data(forKey: BrainLockSharedValues.selectionSnapshotKey),
            let snapshot = try? JSONDecoder().decode(BrainLockShieldSelectionSnapshot.self, from: data),
            snapshot.hasAnySelection
        else {
            return nil
        }

        return snapshot
    }

    private static func activityName(for ruleID: UUID, weekday: Int, suffix: String = "base") -> DeviceActivityName {
        DeviceActivityName("\(activityPrefix)\(ruleID.uuidString.lowercased()).\(weekday).\(suffix)")
    }
}

extension BlockingRule {
    var tintColor: Color {
        Color(hex: tintHex)
    }
}

extension Color {
    fileprivate init(hex: String) {
        let rawHex = hex.replacingOccurrences(of: "#", with: "")
        let scanner = Scanner(string: rawHex)
        var value: UInt64 = 0
        scanner.scanHexInt64(&value)

        let red = Double((value & 0xFF0000) >> 16) / 255.0
        let green = Double((value & 0x00FF00) >> 8) / 255.0
        let blue = Double(value & 0x0000FF) / 255.0

        self.init(red: red, green: green, blue: blue)
    }
}
