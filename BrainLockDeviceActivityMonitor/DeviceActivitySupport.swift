import Foundation
import DeviceActivity
import ManagedSettings
import UserNotifications

private struct BrainLockShieldSelectionSnapshot: Codable, Equatable {
    var applicationTokens: Set<ApplicationToken>
    var categoryTokens: Set<ActivityCategoryToken>
    var webDomainTokens: Set<WebDomainToken>

    var hasAnySelection: Bool {
        !applicationTokens.isEmpty || !categoryTokens.isEmpty || !webDomainTokens.isEmpty
    }

    mutating func formUnion(_ other: BrainLockShieldSelectionSnapshot) {
        applicationTokens.formUnion(other.applicationTokens)
        categoryTokens.formUnion(other.categoryTokens)
        webDomainTokens.formUnion(other.webDomainTokens)
    }
}

private struct BrainLockAppGroup: Codable, Equatable {
    var id: UUID
    var name: String
    var applicationTokens: Set<ApplicationToken>
    var categoryTokens: Set<ActivityCategoryToken>
    var webDomainTokens: Set<WebDomainToken>

    var hasSelection: Bool {
        !applicationTokens.isEmpty || !categoryTokens.isEmpty || !webDomainTokens.isEmpty
    }

    var snapshot: BrainLockShieldSelectionSnapshot {
        BrainLockShieldSelectionSnapshot(
            applicationTokens: applicationTokens,
            categoryTokens: categoryTokens,
            webDomainTokens: webDomainTokens
        )
    }
}

private struct BrainLockTemporaryUnlockGrant: Codable, Equatable {
    var id: UUID
    var until: Date
    var applicationTokens: Set<ApplicationToken>
    var categoryTokens: Set<ActivityCategoryToken>
    var webDomainTokens: Set<WebDomainToken>
    var grantedMinutes: Int

    var isActive: Bool {
        until > .now && hasAnyExemptions
    }

    var hasAnyExemptions: Bool {
        !applicationTokens.isEmpty || !categoryTokens.isEmpty || !webDomainTokens.isEmpty
    }
}

private struct BrainLockTemporaryUnlockState: Codable, Equatable {
    var grants: [BrainLockTemporaryUnlockGrant]

    var activeGrants: [BrainLockTemporaryUnlockGrant] {
        grants.filter(\.isActive)
    }

    var nextExpirationDate: Date? {
        activeGrants.map(\.until).min()
    }

    var applicationTokens: Set<ApplicationToken> {
        activeGrants.reduce(into: []) { result, grant in
            result.formUnion(grant.applicationTokens)
        }
    }

    var categoryTokens: Set<ActivityCategoryToken> {
        activeGrants.reduce(into: []) { result, grant in
            result.formUnion(grant.categoryTokens)
        }
    }

    var webDomainTokens: Set<WebDomainToken> {
        activeGrants.reduce(into: []) { result, grant in
            result.formUnion(grant.webDomainTokens)
        }
    }

    var hasAnyExemptions: Bool {
        !applicationTokens.isEmpty || !categoryTokens.isEmpty || !webDomainTokens.isEmpty
    }

    init(grants: [BrainLockTemporaryUnlockGrant]) {
        self.grants = grants
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        if let grants = try container.decodeIfPresent([BrainLockTemporaryUnlockGrant].self, forKey: .grants) {
            self.grants = grants
            return
        }

        let legacyUntil = try container.decode(Date.self, forKey: .until)
        let legacyApplicationTokens = try container.decodeIfPresent(Set<ApplicationToken>.self, forKey: .applicationTokens) ?? []
        let legacyCategoryTokens = try container.decodeIfPresent(Set<ActivityCategoryToken>.self, forKey: .categoryTokens) ?? []
        let legacyWebDomainTokens = try container.decodeIfPresent(Set<WebDomainToken>.self, forKey: .webDomainTokens) ?? []
        let legacyGrantedMinutes = try container.decodeIfPresent(Int.self, forKey: .grantedMinutes) ?? 0

        grants = [
            BrainLockTemporaryUnlockGrant(
                id: UUID(),
                until: legacyUntil,
                applicationTokens: legacyApplicationTokens,
                categoryTokens: legacyCategoryTokens,
                webDomainTokens: legacyWebDomainTokens,
                grantedMinutes: legacyGrantedMinutes
            )
        ]
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(grants, forKey: .grants)
    }

    private enum CodingKeys: String, CodingKey {
        case grants
        case until
        case applicationTokens
        case categoryTokens
        case webDomainTokens
        case grantedMinutes
    }
}

private enum BrainLockRuleScope: String, Codable {
    case selectedApps
    case allApps
}

private struct BrainLockScheduledRule: Codable, Equatable {
    var id: UUID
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

    func isActive(on date: Date, calendar: Calendar = .current) -> Bool {
        guard isEnabled else { return false }

        let components = calendar.dateComponents([.weekday, .hour, .minute], from: date)
        guard let weekday = components.weekday else { return false }
        let minuteOfDay = (components.hour ?? 0) * 60 + (components.minute ?? 0)
        let startTotalMinutes = startHour * 60 + startMinute
        let endTotalMinutes = endHour * 60 + endMinute
        let isOvernight = endTotalMinutes <= startTotalMinutes

        if isOvernight {
            let previousWeekday = weekday == 1 ? 7 : weekday - 1
            if weekdays.contains(weekday), minuteOfDay >= startTotalMinutes { return true }
            if weekdays.contains(previousWeekday), minuteOfDay < endTotalMinutes { return true }
            return false
        }

        guard weekdays.contains(weekday) else { return false }
        return minuteOfDay >= startTotalMinutes && minuteOfDay < endTotalMinutes
    }
}

private struct BrainLockScheduledRulesPolicy {
    var selectedTargetsSnapshot: BrainLockShieldSelectionSnapshot?
    var blocksAllApps = false

    var hasSelectedTargets: Bool {
        selectedTargetsSnapshot?.hasAnySelection == true
    }
}

private enum DetoxBlockScope: String, Codable {
    case allApps
    case selectedApps
}

private struct DetoxSession: Codable, Equatable {
    var id: UUID
    var activityNameRawValue: String
    var startedAt: Date
    var endsAt: Date?
    var durationMinutes: Int?
    var isLegendaryMode: Bool
    var blockScope: DetoxBlockScope
    var applicationTokens: Set<ApplicationToken>
    var categoryTokens: Set<ActivityCategoryToken>
    var webDomainTokens: Set<WebDomainToken>

    var shieldsAllApplications: Bool {
        blockScope == .allApps
    }

    var hasAnyShieldTargets: Bool {
        shieldsAllApplications ||
        !applicationTokens.isEmpty ||
        !categoryTokens.isEmpty ||
        !webDomainTokens.isEmpty
    }

    var isActive: Bool {
        hasAnyShieldTargets && (endsAt == nil || endsAt.map { $0 > .now } == true)
    }
}

private struct EffectiveShieldSelection {
    let applicationTokens: Set<ApplicationToken>
    let categoryTokens: Set<ActivityCategoryToken>
    let webDomainTokens: Set<WebDomainToken>
    let webDomainCategoryTokens: Set<ActivityCategoryToken>
    let applicationExceptions: Set<ApplicationToken>
    let webDomainExceptions: Set<WebDomainToken>
    let blocksAllApplications: Bool

    var hasAnyShielding: Bool {
        blocksAllApplications ||
        !applicationTokens.isEmpty ||
        !categoryTokens.isEmpty ||
        !webDomainTokens.isEmpty ||
        !webDomainCategoryTokens.isEmpty
    }
}

private enum BrainLockDeviceActivitySharedValues {
    static let appGroupIdentifier = "group.com.brainlock.app.shared"
    static let storeName = ManagedSettingsStore.Name("BrainLockStore")

    static let scheduledRuleActivityPrefix = "brainlock.rule."
    static let scheduledRuleNotificationThreadIdentifier = "brainlock.scheduled-rule-thread"
    static let lastScheduledRuleNotificationKeyPrefix = "screen_time_scheduled_rule_notification_last."
    static let selectionSnapshotKey = "screen_time_selection_snapshot"
    static let blockingEnabledKey = "screen_time_blocking_enabled"
    static let temporaryUnlockStateKey = "screen_time_temporary_unlock_state"
    static let temporaryUnlockActivityName = "brainlock.temporary-unlock.expiration"
    static let activeDetoxSessionKey = "detox_mode_active_session"
    static let legacyDetoxSessionKey = "detox_mode_session"
    static let rulesKey = "blocking_rules_store"
    static let appGroupsKey = "screen_time_app_groups"
    static let selfShieldRecoveryUntilKey = "screen_time_self_shield_recovery_until"

    static var defaults: UserDefaults {
        UserDefaults(suiteName: appGroupIdentifier) ?? .standard
    }
}

private struct BrainLockScheduledRuleActivityEvent {
    enum Segment: String {
        case base
        case late
        case overnight

        var shouldNotifyOnStart: Bool {
            self == .base || self == .late
        }

        var shouldNotifyOnEnd: Bool {
            self == .base || self == .overnight
        }
    }

    let ruleID: UUID
    let weekday: Int
    let segment: Segment

    init?(activity: DeviceActivityName) {
        let rawValue = activity.rawValue
        guard rawValue.hasPrefix(BrainLockDeviceActivitySharedValues.scheduledRuleActivityPrefix) else {
            return nil
        }

        let suffix = rawValue.dropFirst(BrainLockDeviceActivitySharedValues.scheduledRuleActivityPrefix.count)
        let parts = suffix.split(separator: ".")
        guard
            parts.count == 3,
            let ruleID = UUID(uuidString: String(parts[0])),
            let weekday = Int(parts[1]),
            let segment = Segment(rawValue: String(parts[2]))
        else {
            return nil
        }

        self.ruleID = ruleID
        self.weekday = weekday
        self.segment = segment
    }
}

private enum BrainLockScheduledRuleNotificationKind: String {
    case started
    case ended
}

private enum BrainLockDeviceActivityTextKey {
    case scheduledRuleFallbackTitle
    case scheduledRuleStartedTitleFormat
    case scheduledRuleStartedBody
    case scheduledRuleEndedTitleFormat
    case scheduledRuleEndedBody
}

private enum BrainLockDeviceActivityLanguage: String {
    case english
    case japanese
    case korean
    case german
    case french
    case simplifiedChinese
    case traditionalChinese
    case spanish
    case portuguese

    static func preferred() -> BrainLockDeviceActivityLanguage {
        let preferredCodes = Locale.preferredLanguages
        for code in preferredCodes {
            let normalized = code.lowercased()

            if normalized.hasPrefix("ko") { return .korean }
            if normalized.hasPrefix("ja") { return .japanese }
            if normalized.hasPrefix("de") { return .german }
            if normalized.hasPrefix("fr") { return .french }
            if normalized.hasPrefix("es") { return .spanish }
            if normalized.hasPrefix("pt") { return .portuguese }

            if normalized.hasPrefix("zh") {
                if normalized.contains("hant") || normalized.contains("tw") || normalized.contains("hk") || normalized.contains("mo") {
                    return .traditionalChinese
                }
                return .simplifiedChinese
            }

            if normalized.hasPrefix("en") { return .english }
        }

        return .english
    }
}

private struct BrainLockDeviceActivityLocalizer {
    let language: BrainLockDeviceActivityLanguage

    static func current() -> BrainLockDeviceActivityLocalizer {
        BrainLockDeviceActivityLocalizer(language: .preferred())
    }

    func text(_ key: BrainLockDeviceActivityTextKey) -> String {
        Self.translations[language]?[key] ?? Self.translations[.english]?[key] ?? ""
    }

    func text(_ key: BrainLockDeviceActivityTextKey, ruleTitle: String) -> String {
        String(format: text(key), ruleTitle)
    }

    private static let translations: [BrainLockDeviceActivityLanguage: [BrainLockDeviceActivityTextKey: String]] = [
        .english: [
            .scheduledRuleFallbackTitle: "Scheduled rule",
            .scheduledRuleStartedTitleFormat: "%@ is active",
            .scheduledRuleStartedBody: "BrainPet is protecting the apps in this window now.",
            .scheduledRuleEndedTitleFormat: "%@ ended",
            .scheduledRuleEndedBody: "The scheduled block is off. Your apps are open again."
        ],
        .japanese: [
            .scheduledRuleFallbackTitle: "予約ルール",
            .scheduledRuleStartedTitleFormat: "%@ が有効になりました",
            .scheduledRuleStartedBody: "この時間帯の対象アプリをBrainPetが守っています。",
            .scheduledRuleEndedTitleFormat: "%@ が終了しました",
            .scheduledRuleEndedBody: "予約ブロックはオフになりました。アプリをまた開けます。"
        ],
        .korean: [
            .scheduledRuleFallbackTitle: "예약 규칙",
            .scheduledRuleStartedTitleFormat: "%@ 규칙이 켜졌어요",
            .scheduledRuleStartedBody: "지금부터 BrainPet이 이 시간대의 앱을 보호해요.",
            .scheduledRuleEndedTitleFormat: "%@ 규칙이 끝났어요",
            .scheduledRuleEndedBody: "예약 차단이 해제되었어요. 이제 앱을 다시 열 수 있어요."
        ],
        .german: [
            .scheduledRuleFallbackTitle: "Geplante Regel",
            .scheduledRuleStartedTitleFormat: "%@ ist aktiv",
            .scheduledRuleStartedBody: "BrainPet schützt jetzt die Apps in diesem Zeitfenster.",
            .scheduledRuleEndedTitleFormat: "%@ ist beendet",
            .scheduledRuleEndedBody: "Die geplante Blockierung ist aus. Deine Apps sind wieder offen."
        ],
        .french: [
            .scheduledRuleFallbackTitle: "Règle planifiée",
            .scheduledRuleStartedTitleFormat: "%@ est active",
            .scheduledRuleStartedBody: "BrainPet protège maintenant les apps de ce créneau.",
            .scheduledRuleEndedTitleFormat: "%@ est terminée",
            .scheduledRuleEndedBody: "Le blocage planifié est désactivé. Tes apps sont de nouveau ouvertes."
        ],
        .simplifiedChinese: [
            .scheduledRuleFallbackTitle: "定时规则",
            .scheduledRuleStartedTitleFormat: "%@ 已开启",
            .scheduledRuleStartedBody: "BrainPet 正在保护这个时间段内的应用。",
            .scheduledRuleEndedTitleFormat: "%@ 已结束",
            .scheduledRuleEndedBody: "定时屏蔽已关闭。现在可以再次打开应用。"
        ],
        .traditionalChinese: [
            .scheduledRuleFallbackTitle: "排程規則",
            .scheduledRuleStartedTitleFormat: "%@ 已開啟",
            .scheduledRuleStartedBody: "BrainPet 正在保護這個時段內的 App。",
            .scheduledRuleEndedTitleFormat: "%@ 已結束",
            .scheduledRuleEndedBody: "排程封鎖已關閉。現在可以再次開啟 App。"
        ],
        .spanish: [
            .scheduledRuleFallbackTitle: "Regla programada",
            .scheduledRuleStartedTitleFormat: "%@ está activa",
            .scheduledRuleStartedBody: "BrainPet está protegiendo las apps de este horario.",
            .scheduledRuleEndedTitleFormat: "%@ terminó",
            .scheduledRuleEndedBody: "El bloqueo programado se desactivó. Tus apps vuelven a estar abiertas."
        ],
        .portuguese: [
            .scheduledRuleFallbackTitle: "Regra agendada",
            .scheduledRuleStartedTitleFormat: "%@ está ativa",
            .scheduledRuleStartedBody: "O BrainPet está protegendo os apps deste horário.",
            .scheduledRuleEndedTitleFormat: "%@ terminou",
            .scheduledRuleEndedBody: "O bloqueio agendado foi desativado. Seus apps estão abertos de novo."
        ]
    ]
}

enum BrainLockDeviceActivityCoordinator {
    private static let temporaryUnlockExpirationTolerance: TimeInterval = 3
    private static let temporaryUnlockMonitorStartDelay: TimeInterval = 1
    private static let temporaryUnlockMonitorEndPadding: TimeInterval = 3
    private static let minimumTemporaryUnlockMonitorDuration: TimeInterval = 16 * 60

    static func applyCurrentShieldState() {
        let store = ManagedSettingsStore(named: BrainLockDeviceActivitySharedValues.storeName)
        applyStoredScreenTimeShieldState(to: store)
        scheduleNextTemporaryUnlockExpirationMonitorIfNeeded()
    }

    static func isTemporaryUnlockActivity(_ activity: DeviceActivityName) -> Bool {
        activity.rawValue == BrainLockDeviceActivitySharedValues.temporaryUnlockActivityName
    }

    static func notifyScheduledRuleDidStart(for activity: DeviceActivityName) {
        guard
            let event = BrainLockScheduledRuleActivityEvent(activity: activity),
            event.segment.shouldNotifyOnStart
        else {
            return
        }

        scheduleScheduledRuleNotification(for: event, activity: activity, kind: .started)
    }

    static func notifyScheduledRuleDidEnd(for activity: DeviceActivityName) {
        guard
            let event = BrainLockScheduledRuleActivityEvent(activity: activity),
            event.segment.shouldNotifyOnEnd
        else {
            return
        }

        scheduleScheduledRuleNotification(for: event, activity: activity, kind: .ended)
    }

    private static func applyStoredScreenTimeShieldState(to store: ManagedSettingsStore) {
        var selection = loadSelectionSnapshot() ?? BrainLockShieldSelectionSnapshot(
            applicationTokens: [],
            categoryTokens: [],
            webDomainTokens: []
        )
        let activeRulesPolicy = loadActiveScheduledRulesPolicy()
        if let selectedTargetsSnapshot = activeRulesPolicy.selectedTargetsSnapshot {
            selection.formUnion(selectedTargetsSnapshot)
        }
        let activeDetoxSession = loadActiveDetoxSession()
        let shouldShieldSelectedTargets = (BrainLockDeviceActivitySharedValues.defaults.bool(forKey: BrainLockDeviceActivitySharedValues.blockingEnabledKey) && selection.hasAnySelection) || activeRulesPolicy.hasSelectedTargets
        let shouldShieldAllApplications = !isSelfShieldRecoveryActive() && (activeRulesPolicy.blocksAllApps || activeDetoxSession?.shieldsAllApplications == true)

        guard shouldShieldSelectedTargets || shouldShieldAllApplications || activeDetoxSession?.hasAnyShieldTargets == true else {
            persistTemporaryUnlockState(nil)
            store.clearAllSettings()
            return
        }

        guard selection.hasAnySelection || shouldShieldAllApplications || activeDetoxSession?.hasAnyShieldTargets == true else {
            persistTemporaryUnlockState(nil)
            store.clearAllSettings()
            return
        }

        let activeTemporaryUnlockState = loadActiveTemporaryUnlockState()
        let effectiveSelection = makeEffectiveShieldSelection(
            from: selection,
            temporaryUnlockState: activeTemporaryUnlockState,
            requiresSelectedTargetShield: shouldShieldSelectedTargets,
            requiresAllApplicationsShield: shouldShieldAllApplications,
            detoxSession: activeDetoxSession
        )

        guard effectiveSelection.hasAnyShielding else {
            store.clearAllSettings()
            return
        }

        store.shield.applications = effectiveSelection.applicationTokens.isEmpty ? nil : effectiveSelection.applicationTokens
        store.shield.webDomains = effectiveSelection.webDomainTokens.isEmpty ? nil : effectiveSelection.webDomainTokens

        if effectiveSelection.blocksAllApplications {
            store.shield.applicationCategories = .all(except: effectiveSelection.applicationExceptions)
        } else if effectiveSelection.categoryTokens.isEmpty {
            store.shield.applicationCategories = nil
        } else {
            store.shield.applicationCategories = .specific(
                effectiveSelection.categoryTokens,
                except: effectiveSelection.applicationExceptions
            )
        }

        if effectiveSelection.blocksAllApplications {
            store.shield.webDomainCategories = .all(except: effectiveSelection.webDomainExceptions)
        } else if effectiveSelection.webDomainCategoryTokens.isEmpty {
            store.shield.webDomainCategories = nil
        } else {
            store.shield.webDomainCategories = .specific(
                effectiveSelection.webDomainCategoryTokens,
                except: effectiveSelection.webDomainExceptions
            )
        }
    }

    private static func makeEffectiveShieldSelection(
        from selection: BrainLockShieldSelectionSnapshot,
        temporaryUnlockState: BrainLockTemporaryUnlockState?,
        requiresSelectedTargetShield: Bool,
        requiresAllApplicationsShield: Bool,
        detoxSession: DetoxSession?
    ) -> EffectiveShieldSelection {
        let activeTemporaryUnlockState = loadActiveTemporaryUnlockState(from: temporaryUnlockState)
        let baseApplications: Set<ApplicationToken>
        let baseCategories: Set<ActivityCategoryToken>
        let baseWebDomains: Set<WebDomainToken>

        if let detoxSession, detoxSession.isActive, !detoxSession.shieldsAllApplications {
            baseApplications = detoxSession.applicationTokens.union(requiresSelectedTargetShield ? selection.applicationTokens : [])
            baseCategories = detoxSession.categoryTokens.union(requiresSelectedTargetShield ? selection.categoryTokens : [])
            baseWebDomains = detoxSession.webDomainTokens.union(requiresSelectedTargetShield ? selection.webDomainTokens : [])
        } else if requiresSelectedTargetShield {
            baseApplications = selection.applicationTokens
            baseCategories = selection.categoryTokens
            baseWebDomains = selection.webDomainTokens
        } else {
            baseApplications = []
            baseCategories = []
            baseWebDomains = []
        }

        return EffectiveShieldSelection(
            applicationTokens: baseApplications.subtracting(activeTemporaryUnlockState?.applicationTokens ?? []),
            categoryTokens: baseCategories.subtracting(activeTemporaryUnlockState?.categoryTokens ?? []),
            webDomainTokens: baseWebDomains.subtracting(activeTemporaryUnlockState?.webDomainTokens ?? []),
            webDomainCategoryTokens: baseCategories.subtracting(activeTemporaryUnlockState?.categoryTokens ?? []),
            applicationExceptions: activeTemporaryUnlockState?.applicationTokens ?? [],
            webDomainExceptions: activeTemporaryUnlockState?.webDomainTokens ?? [],
            blocksAllApplications: requiresAllApplicationsShield
        )
    }

    private static func loadSelectionSnapshot() -> BrainLockShieldSelectionSnapshot? {
        guard
            let data = BrainLockDeviceActivitySharedValues.defaults.data(forKey: BrainLockDeviceActivitySharedValues.selectionSnapshotKey),
            let snapshot = try? JSONDecoder().decode(BrainLockShieldSelectionSnapshot.self, from: data)
        else {
            return nil
        }

        return snapshot
    }

    private static func isSelfShieldRecoveryActive() -> Bool {
        let defaults = BrainLockDeviceActivitySharedValues.defaults
        let recoveryUntil = defaults.double(forKey: BrainLockDeviceActivitySharedValues.selfShieldRecoveryUntilKey)
        guard recoveryUntil > 0 else { return false }

        if recoveryUntil > Date().timeIntervalSince1970 {
            return true
        }

        defaults.removeObject(forKey: BrainLockDeviceActivitySharedValues.selfShieldRecoveryUntilKey)
        return false
    }

    private static func loadAppGroups() -> [BrainLockAppGroup] {
        guard
            let data = BrainLockDeviceActivitySharedValues.defaults.data(forKey: BrainLockDeviceActivitySharedValues.appGroupsKey),
            let groups = try? JSONDecoder().decode([BrainLockAppGroup].self, from: data)
        else {
            return []
        }

        return groups
    }

    private static func loadActiveDetoxSession() -> DetoxSession? {
        let persistedSession = loadPersistedDetoxSession()
        return persistedSession.flatMap(loadActiveDetoxSession(from:))
    }

    private static func loadPersistedDetoxSession() -> DetoxSession? {
        let sessionData =
            BrainLockDeviceActivitySharedValues.defaults.data(forKey: BrainLockDeviceActivitySharedValues.activeDetoxSessionKey) ??
            BrainLockDeviceActivitySharedValues.defaults.data(forKey: BrainLockDeviceActivitySharedValues.legacyDetoxSessionKey)

        guard
            let sessionData,
            let session = try? JSONDecoder().decode(DetoxSession.self, from: sessionData)
        else {
            return nil
        }

        return session
    }

    private static func loadActiveScheduledRulesPolicy() -> BrainLockScheduledRulesPolicy {
        let rules = loadScheduledRules()
        guard !rules.isEmpty else {
            return BrainLockScheduledRulesPolicy()
        }

        let activeRules = rules.filter { $0.isActive(on: .now) }
        let appGroups = loadAppGroups()
        let legacySelectionSnapshot = loadSelectionSnapshot()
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

        return BrainLockScheduledRulesPolicy(
            selectedTargetsSnapshot: selectedTargetsSnapshot.hasAnySelection ? selectedTargetsSnapshot : nil,
            blocksAllApps: activeRules.contains(where: { $0.scope == .allApps })
        )
    }

    private static func loadScheduledRules() -> [BrainLockScheduledRule] {
        guard
            let data = BrainLockDeviceActivitySharedValues.defaults.data(forKey: BrainLockDeviceActivitySharedValues.rulesKey),
            let rules = try? JSONDecoder().decode([BrainLockScheduledRule].self, from: data)
        else {
            return []
        }

        return rules
    }

    private static func loadScheduledRule(id: UUID) -> BrainLockScheduledRule? {
        loadScheduledRules().first { $0.id == id && $0.isEnabled }
    }

    private static func scheduleScheduledRuleNotification(
        for event: BrainLockScheduledRuleActivityEvent,
        activity: DeviceActivityName,
        kind: BrainLockScheduledRuleNotificationKind
    ) {
        guard
            let rule = loadScheduledRule(id: event.ruleID),
            shouldEmitScheduledRuleTransitionNotification(for: rule, kind: kind),
            shouldSendScheduledRuleNotification(for: activity, kind: kind)
        else {
            return
        }

        let localizer = BrainLockDeviceActivityLocalizer.current()
        let sanitizedRuleTitle = rule.title
            .components(separatedBy: .newlines)
            .joined(separator: " ")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        let ruleTitle = sanitizedRuleTitle.isEmpty ? localizer.text(.scheduledRuleFallbackTitle) : String(sanitizedRuleTitle.prefix(28))

        let content = UNMutableNotificationContent()
        switch kind {
        case .started:
            content.title = localizer.text(.scheduledRuleStartedTitleFormat, ruleTitle: ruleTitle)
            content.body = localizer.text(.scheduledRuleStartedBody)
        case .ended:
            content.title = localizer.text(.scheduledRuleEndedTitleFormat, ruleTitle: ruleTitle)
            content.body = localizer.text(.scheduledRuleEndedBody)
        }
        content.sound = .default
        content.threadIdentifier = BrainLockDeviceActivitySharedValues.scheduledRuleNotificationThreadIdentifier

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        let identifier = "brainlock.scheduled-rule.\(kind.rawValue).\(event.ruleID.uuidString.lowercased()).\(event.weekday).\(event.segment.rawValue).\(Int(Date().timeIntervalSince1970))"
        let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)

        UNUserNotificationCenter.current().add(request)
    }

    private static func shouldEmitScheduledRuleTransitionNotification(
        for rule: BrainLockScheduledRule,
        kind: BrainLockScheduledRuleNotificationKind,
        now: Date = .now
    ) -> Bool {
        let transitionTolerance: TimeInterval = 90
        let isActiveNow = rule.isActive(on: now)
        let isActiveSoon = rule.isActive(on: now.addingTimeInterval(transitionTolerance))

        switch kind {
        case .started:
            return isActiveNow || isActiveSoon
        case .ended:
            return !isActiveNow && !isActiveSoon
        }
    }

    private static func shouldSendScheduledRuleNotification(
        for activity: DeviceActivityName,
        kind: BrainLockScheduledRuleNotificationKind
    ) -> Bool {
        let defaults = BrainLockDeviceActivitySharedValues.defaults
        let key = "\(BrainLockDeviceActivitySharedValues.lastScheduledRuleNotificationKeyPrefix)\(activity.rawValue).\(kind.rawValue)"
        let now = Date().timeIntervalSince1970
        let previous = defaults.double(forKey: key)
        guard now - previous > 90 else { return false }

        defaults.set(now, forKey: key)
        defaults.synchronize()
        return true
    }

    private static func loadActiveDetoxSession(from session: DetoxSession) -> DetoxSession? {
        session.isActive ? session : nil
    }

    private static func loadActiveTemporaryUnlockState() -> BrainLockTemporaryUnlockState? {
        loadActiveTemporaryUnlockState(from: loadStoredTemporaryUnlockState())
    }

    private static func loadActiveTemporaryUnlockState(from state: BrainLockTemporaryUnlockState?) -> BrainLockTemporaryUnlockState? {
        guard let state else { return nil }

        let expirationCutoff = Date().addingTimeInterval(temporaryUnlockExpirationTolerance)
        let activeGrants = state.grants.filter { grant in
            grant.hasAnyExemptions && grant.until > expirationCutoff
        }

        guard !activeGrants.isEmpty else {
            persistTemporaryUnlockState(nil)
            return nil
        }

        let activeState = BrainLockTemporaryUnlockState(grants: activeGrants)
        if activeState != state {
            persistTemporaryUnlockState(activeState)
        }
        return activeState
    }

    private static func loadStoredTemporaryUnlockState() -> BrainLockTemporaryUnlockState? {
        guard
            let data = BrainLockDeviceActivitySharedValues.defaults.data(forKey: BrainLockDeviceActivitySharedValues.temporaryUnlockStateKey),
            let state = try? JSONDecoder().decode(BrainLockTemporaryUnlockState.self, from: data)
        else {
            return nil
        }

        return state
    }

    private static func persistTemporaryUnlockState(_ state: BrainLockTemporaryUnlockState?) {
        if let state {
            guard let encoded = try? JSONEncoder().encode(state) else { return }
            BrainLockDeviceActivitySharedValues.defaults.set(encoded, forKey: BrainLockDeviceActivitySharedValues.temporaryUnlockStateKey)
        } else {
            BrainLockDeviceActivitySharedValues.defaults.removeObject(forKey: BrainLockDeviceActivitySharedValues.temporaryUnlockStateKey)
        }
        BrainLockDeviceActivitySharedValues.defaults.synchronize()
    }

    private static func persistDetoxSession(_ session: DetoxSession?) {
        if let session {
            guard let encoded = try? JSONEncoder().encode(session) else { return }
            BrainLockDeviceActivitySharedValues.defaults.set(encoded, forKey: BrainLockDeviceActivitySharedValues.activeDetoxSessionKey)
            BrainLockDeviceActivitySharedValues.defaults.set(encoded, forKey: BrainLockDeviceActivitySharedValues.legacyDetoxSessionKey)
        } else {
            BrainLockDeviceActivitySharedValues.defaults.removeObject(forKey: BrainLockDeviceActivitySharedValues.activeDetoxSessionKey)
            BrainLockDeviceActivitySharedValues.defaults.removeObject(forKey: BrainLockDeviceActivitySharedValues.legacyDetoxSessionKey)
        }
        BrainLockDeviceActivitySharedValues.defaults.synchronize()
    }

    private static func scheduleNextTemporaryUnlockExpirationMonitorIfNeeded() {
        let activityName = DeviceActivityName(BrainLockDeviceActivitySharedValues.temporaryUnlockActivityName)
        let center = DeviceActivityCenter()
        center.stopMonitoring([activityName])

        guard
            let activeState = loadActiveTemporaryUnlockState(),
            let nextExpirationDate = activeState.nextExpirationDate,
            nextExpirationDate > .now
        else {
            return
        }

        scheduleTemporaryUnlockExpirationMonitor(expiringAt: nextExpirationDate, activityName: activityName, center: center)
    }

    private static func scheduleTemporaryUnlockExpirationMonitor(
        expiringAt expirationDate: Date,
        activityName: DeviceActivityName,
        center: DeviceActivityCenter
    ) {
        let now = Date()
        guard expirationDate > now else { return }

        let intervalStart = now.addingTimeInterval(temporaryUnlockMonitorStartDelay)
        let requestedIntervalEnd = expirationDate.addingTimeInterval(temporaryUnlockMonitorEndPadding)
        let minimumIntervalEnd = intervalStart.addingTimeInterval(minimumTemporaryUnlockMonitorDuration)
        let intervalEnd = max(requestedIntervalEnd, minimumIntervalEnd)
        guard intervalEnd > intervalStart else { return }

        let warningLeadSeconds = max(Int(ceil(intervalEnd.timeIntervalSince(expirationDate))), 1)
        let calendar = Calendar.autoupdatingCurrent
        let components: Set<Calendar.Component> = [
            .calendar,
            .timeZone,
            .year,
            .month,
            .day,
            .hour,
            .minute,
            .second
        ]
        let schedule = DeviceActivitySchedule(
            intervalStart: calendar.dateComponents(components, from: intervalStart),
            intervalEnd: calendar.dateComponents(components, from: intervalEnd),
            repeats: false,
            warningTime: DateComponents(second: warningLeadSeconds)
        )

        try? center.startMonitoring(activityName, during: schedule)
    }
}
