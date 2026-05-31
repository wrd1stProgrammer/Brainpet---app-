import Combine
import DeviceActivity
import FamilyControls
import Foundation
import ManagedSettings
import WidgetKit

enum DetoxBlockScope: String, Codable, CaseIterable {
    case allApps
    case selectedApps
}

struct DetoxSession: Codable, Equatable, Identifiable {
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

private enum DetoxModeStoreError: LocalizedError {
    case emptySelection
    case invalidDuration
    case monitoringFailed(Error)

    var errorDescription: String? {
        switch self {
        case .emptySelection:
            return "Detox mode requires an app selection or all-apps scope."
        case .invalidDuration:
            return "Detox mode duration must be greater than zero."
        case .monitoringFailed(let error):
            return error.localizedDescription
        }
    }
}

private struct DetoxModeShieldSelectionSnapshot: Codable, Equatable {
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

private struct DetoxModeTemporaryUnlockGrant: Codable, Equatable {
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

private struct DetoxModeTemporaryUnlockState: Codable, Equatable {
    var grants: [DetoxModeTemporaryUnlockGrant]

    var activeGrants: [DetoxModeTemporaryUnlockGrant] {
        grants.filter(\.isActive)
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

    var isActive: Bool {
        !activeGrants.isEmpty
    }

    var hasAnyExemptions: Bool {
        !applicationTokens.isEmpty || !categoryTokens.isEmpty || !webDomainTokens.isEmpty
    }

    init(grants: [DetoxModeTemporaryUnlockGrant]) {
        self.grants = grants
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        if let grants = try container.decodeIfPresent([DetoxModeTemporaryUnlockGrant].self, forKey: .grants) {
            self.grants = grants
            return
        }

        let legacyUntil = try container.decode(Date.self, forKey: .until)
        let legacyApplicationTokens = try container.decodeIfPresent(Set<ApplicationToken>.self, forKey: .applicationTokens) ?? []
        let legacyCategoryTokens = try container.decodeIfPresent(Set<ActivityCategoryToken>.self, forKey: .categoryTokens) ?? []
        let legacyWebDomainTokens = try container.decodeIfPresent(Set<WebDomainToken>.self, forKey: .webDomainTokens) ?? []
        let legacyGrantedMinutes = try container.decodeIfPresent(Int.self, forKey: .grantedMinutes) ?? 0

        grants = [
            DetoxModeTemporaryUnlockGrant(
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

private struct DetoxModeEffectiveShieldSelection {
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

private enum DetoxModeSharedValues {
    static let appGroupIdentifier = "group.com.brainlock.app.shared"
    static let storeName = ManagedSettingsStore.Name("BrainLockStore")

    static let selectionSnapshotKey = "screen_time_selection_snapshot"
    static let blockingEnabledKey = "screen_time_blocking_enabled"
    static let temporaryUnlockStateKey = "screen_time_temporary_unlock_state"

    static let activeSessionKey = "detox_mode_active_session"
    static let legacySessionKey = "detox_mode_session"
    static let widgetCareStateKey = "detox_mode_widget_care_state"
    static let widgetCareIsActiveKey = "detox_mode_widget_care_is_active"
    static let widgetCareStartedAtKey = "detox_mode_widget_care_started_at"
    static let widgetCareEndsAtKey = "detox_mode_widget_care_ends_at"
    static let widgetCareDurationMinutesKey = "detox_mode_widget_care_duration_minutes"
    static let widgetCareLegendaryModeKey = "detox_mode_widget_care_is_legendary_mode"
    static let widgetCareUpdatedAtKey = "detox_mode_widget_care_updated_at"
    static let selectedDurationMinutesKey = "detox_mode_selected_duration_minutes"
    static let selectedBlockScopeKey = "detox_mode_selected_block_scope"
    static let legendaryModeKey = "detox_mode_is_legendary_mode"
    static let selfShieldRecoveryUntilKey = "screen_time_self_shield_recovery_until"

    static let defaultDurationMinutes = 30
    static let detoxActivityNamePrefix = "brainlock.detox."

    static var defaults: UserDefaults {
        UserDefaults(suiteName: appGroupIdentifier) ?? .standard
    }

    static var detoxActivityNames: [DeviceActivityName] {
        DeviceActivityCenter().activities.filter { $0.rawValue.hasPrefix(detoxActivityNamePrefix) }
    }

    static func migrateBlockingKeysIfNeeded() {
        let sharedDefaults = defaults
        let legacyDefaults = UserDefaults.standard

        [selectionSnapshotKey,
         temporaryUnlockStateKey,
         selectedDurationMinutesKey,
         selectedBlockScopeKey,
         legendaryModeKey].forEach { key in
            guard sharedDefaults.object(forKey: key) == nil else { return }
            guard let value = legacyDefaults.object(forKey: key) else { return }
            sharedDefaults.set(value, forKey: key)
        }

        if sharedDefaults.object(forKey: blockingEnabledKey) == nil,
           legacyDefaults.object(forKey: blockingEnabledKey) != nil {
            sharedDefaults.set(legacyDefaults.bool(forKey: blockingEnabledKey), forKey: blockingEnabledKey)
        }

        if sharedDefaults.object(forKey: activeSessionKey) == nil,
           let legacySession = legacyDefaults.data(forKey: legacySessionKey) {
            sharedDefaults.set(legacySession, forKey: activeSessionKey)
            sharedDefaults.set(legacySession, forKey: legacySessionKey)
        }
    }
}

private struct DetoxModeWidgetCareState: Codable {
    let startedAt: Date
    let endsAt: Date?
    let durationMinutes: Int?
    let isLegendaryMode: Bool

    init(session: DetoxSession) {
        startedAt = session.startedAt
        endsAt = session.endsAt
        durationMinutes = session.durationMinutes
        isLegendaryMode = session.isLegendaryMode
    }
}

@MainActor
final class DetoxModeStore: ObservableObject {
    static let shared = DetoxModeStore()

    @Published var selectedDurationMinutes: Int {
        didSet {
            let sanitizedValue = Self.sanitizedDurationMinutes(selectedDurationMinutes)
            guard sanitizedValue == selectedDurationMinutes else {
                selectedDurationMinutes = sanitizedValue
                return
            }

            defaults.set(sanitizedValue, forKey: DetoxModeSharedValues.selectedDurationMinutesKey)
            SupabaseSyncStore.shared.scheduleSync(reason: .settings)
        }
    }

    @Published var selectedBlockScope: DetoxBlockScope {
        didSet {
            defaults.set(selectedBlockScope.rawValue, forKey: DetoxModeSharedValues.selectedBlockScopeKey)
            SupabaseSyncStore.shared.scheduleSync(reason: .settings)
        }
    }

    @Published var isLegendaryMode: Bool {
        didSet {
            defaults.set(isLegendaryMode, forKey: DetoxModeSharedValues.legendaryModeKey)
            SupabaseSyncStore.shared.scheduleSync(reason: .settings)
        }
    }

    @Published private(set) var activeSession: DetoxSession? {
        didSet {
            persistActiveSession(activeSession)
            scheduleLocalExpirationIfNeeded()
            requestWidgetTimelineReloads()
        }
    }

    private let defaults = DetoxModeSharedValues.defaults
    private let shieldStore = ManagedSettingsStore(named: DetoxModeSharedValues.storeName)
    private let authorizationCenter = AuthorizationCenter.shared
    private let activityCenter = DeviceActivityCenter()
    private var expirationTask: Task<Void, Never>?

    private init() {
        DetoxModeSharedValues.migrateBlockingKeysIfNeeded()

        let storedDuration = DetoxModeSharedValues.defaults.object(forKey: DetoxModeSharedValues.selectedDurationMinutesKey) as? Int
        selectedDurationMinutes = Self.sanitizedDurationMinutes(storedDuration ?? DetoxModeSharedValues.defaultDurationMinutes)

        let storedScope = DetoxModeSharedValues.defaults.string(forKey: DetoxModeSharedValues.selectedBlockScopeKey)
        selectedBlockScope = DetoxBlockScope(rawValue: storedScope ?? DetoxBlockScope.allApps.rawValue) ?? .allApps

        isLegendaryMode = DetoxModeSharedValues.defaults.bool(forKey: DetoxModeSharedValues.legendaryModeKey)
        activeSession = Self.loadActiveSession(from: DetoxModeSharedValues.defaults)
        persistActiveSession(activeSession)
        scheduleLocalExpirationIfNeeded()
        requestWidgetTimelineReloads()
    }

    var isDetoxActive: Bool {
        activeSession?.isActive == true
    }

    var remainingTimeInterval: TimeInterval? {
        guard let endsAt = activeSession?.endsAt else { return nil }
        return max(endsAt.timeIntervalSinceNow, 0)
    }

    var elapsedTimeInterval: TimeInterval? {
        guard let startedAt = activeSession?.startedAt else { return nil }
        return max(Date().timeIntervalSince(startedAt), 0)
    }

    func refreshSharedState() {
        let storedDuration = defaults.object(forKey: DetoxModeSharedValues.selectedDurationMinutesKey) as? Int
        let refreshedDuration = Self.sanitizedDurationMinutes(storedDuration ?? selectedDurationMinutes)
        if refreshedDuration != selectedDurationMinutes {
            selectedDurationMinutes = refreshedDuration
        }

        let storedScope = DetoxBlockScope(
            rawValue: defaults.string(forKey: DetoxModeSharedValues.selectedBlockScopeKey) ?? selectedBlockScope.rawValue
        ) ?? selectedBlockScope
        if storedScope != selectedBlockScope {
            selectedBlockScope = storedScope
        }

        let refreshedLegendaryMode = defaults.bool(forKey: DetoxModeSharedValues.legendaryModeKey)
        if refreshedLegendaryMode != isLegendaryMode {
            isLegendaryMode = refreshedLegendaryMode
        }

        reconcileStoredState(applyShielding: authorizationCenter.authorizationStatus == .approved)
    }

    func performDeferredStartupReconciliation() async {
        await Task.yield()
        try? await Task.sleep(for: .milliseconds(350))
        refreshSharedState()
    }

    func startDetox(using blockerSelection: FamilyActivitySelection) -> Bool {
        guard authorizationCenter.authorizationStatus == .approved else {
            return false
        }

        let durationMinutes = Self.sanitizedDurationMinutes(selectedDurationMinutes)

        guard durationMinutes > 0 else {
            return false
        }

        let sessionID = UUID()
        let startedAt = Date()
        let endsAt = isLegendaryMode ? nil : startedAt.addingTimeInterval(TimeInterval(durationMinutes * 60))
        let session = DetoxSession(
            id: sessionID,
            activityNameRawValue: DetoxModeSharedValues.detoxActivityNamePrefix + sessionID.uuidString.lowercased(),
            startedAt: startedAt,
            endsAt: endsAt,
            durationMinutes: isLegendaryMode ? nil : durationMinutes,
            isLegendaryMode: isLegendaryMode,
            blockScope: selectedBlockScope,
            applicationTokens: selectedBlockScope == .allApps ? [] : blockerSelection.applicationTokens,
            categoryTokens: selectedBlockScope == .allApps ? [] : blockerSelection.categoryTokens,
            webDomainTokens: selectedBlockScope == .allApps ? [] : blockerSelection.webDomainTokens
        )

        guard session.hasAnyShieldTargets else {
            return false
        }

        if !session.isLegendaryMode {
            do {
                try scheduleMonitoring(for: session)
            } catch {
                return false
            }
        }

        stopMonitoring(except: session.activityNameRawValue)
        activeSession = session
        persistWidgetCareState(for: session)
        requestWidgetTimelineReloads()
        applyDetoxShield(for: session)
        SupabaseSyncStore.shared.scheduleSync(reason: .detox)
        return true
    }

    @discardableResult
    func endDetox() -> BrainScoreChange? {
        let scoreChange: BrainScoreChange?
        if let activeSession {
            scoreChange = completeDetoxSession(activeSession, endedAt: .now)
        } else {
            scoreChange = nil
        }

        clearDetoxSession(reapplyFallbackShielding: true)
        SupabaseSyncStore.shared.scheduleSync(reason: .detox)
        return scoreChange
    }

    private func reconcileStoredState(applyShielding: Bool) {
        let persistedSession = Self.loadPersistedSession(from: defaults)
        let storedSession = Self.loadActiveSession(from: persistedSession)

        if
            storedSession == nil,
            let currentSession = activeSession,
            currentSession.isActive
        {
            persistActiveSession(currentSession)
            scheduleLocalExpirationIfNeeded()
            if applyShielding {
                applyDetoxShield(for: currentSession)
            }
            return
        }

        if let persistedSession, storedSession == nil {
            _ = completeDetoxSession(persistedSession, endedAt: persistedSession.endsAt ?? .now)
        }

        if storedSession != activeSession {
            activeSession = storedSession
        } else {
            scheduleLocalExpirationIfNeeded()
        }

        if persistedSession != storedSession {
            persistActiveSession(storedSession)
        } else if storedSession != nil {
            persistWidgetCareState(for: storedSession)
        }

        guard applyShielding else { return }

        if let storedSession {
            applyDetoxShield(for: storedSession)
        } else {
            applyFallbackShielding()
        }
    }

    private func scheduleMonitoring(for session: DetoxSession) throws {
        guard authorizationCenter.authorizationStatus == .approved else {
            throw DetoxModeStoreError.monitoringFailed(NSError(domain: "BrainLock.DetoxModeStore", code: 1))
        }

        let schedule = try Self.makeDeviceActivitySchedule(for: session)
        do {
            try activityCenter.startMonitoring(DeviceActivityName(session.activityNameRawValue), during: schedule)
        } catch {
            throw DetoxModeStoreError.monitoringFailed(error)
        }
    }

    private func stopMonitoring(except retainedActivityName: String? = nil) {
        let activityNames = DetoxModeSharedValues.detoxActivityNames.filter { activityName in
            guard let retainedActivityName else { return true }
            return activityName.rawValue != retainedActivityName
        }

        guard !activityNames.isEmpty else { return }
        Task.detached(priority: .utility) {
            DeviceActivityCenter().stopMonitoring(activityNames)
        }
    }

    private func clearDetoxSession(reapplyFallbackShielding: Bool) {
        expirationTask?.cancel()
        expirationTask = nil
        activeSession = nil
        stopMonitoring()

        if reapplyFallbackShielding {
            applyFallbackShielding()
        }
    }

    private func scheduleLocalExpirationIfNeeded() {
        expirationTask?.cancel()

        guard let activeSession, let endsAt = activeSession.endsAt, endsAt > .now else { return }

        expirationTask = Task { [weak self] in
            let remainingTime = max(endsAt.timeIntervalSinceNow, 0)
            try? await Task.sleep(nanoseconds: UInt64(remainingTime * 1_000_000_000))

            guard !Task.isCancelled else { return }

            await MainActor.run {
                self?.finishDetoxIfNeeded(sessionID: activeSession.id, expectedEndDate: endsAt)
            }
        }
    }

    private func finishDetoxIfNeeded(sessionID: UUID, expectedEndDate: Date) {
        guard
            let activeSession,
            activeSession.id == sessionID,
            let endsAt = activeSession.endsAt,
            abs(endsAt.timeIntervalSince(expectedEndDate)) < 1,
            endsAt <= .now
        else {
            return
        }

        _ = completeDetoxSession(activeSession, endedAt: expectedEndDate)
        clearDetoxSession(reapplyFallbackShielding: true)
    }

    private func completeDetoxSession(_ session: DetoxSession, endedAt: Date) -> BrainScoreChange? {
        let elapsedMinutes = Self.elapsedMinutes(for: session, endedAt: endedAt)
        let completedPlannedDuration = Self.completedPlannedDuration(for: session, endedAt: endedAt)

        return BrainSessionStore.shared.applyDetoxReward(
            for: elapsedMinutes,
            isLegendaryMode: session.isLegendaryMode,
            completedPlannedDuration: completedPlannedDuration,
            sessionID: session.id,
            blockScopeRawValue: session.blockScope.rawValue
        )
    }

    private func persistActiveSession(_ session: DetoxSession?) {
        if let session {
            if let encoded = try? JSONEncoder().encode(session) {
                defaults.set(encoded, forKey: DetoxModeSharedValues.activeSessionKey)
                defaults.set(encoded, forKey: DetoxModeSharedValues.legacySessionKey)
            }
            persistWidgetCareState(for: session)
        } else {
            defaults.removeObject(forKey: DetoxModeSharedValues.activeSessionKey)
            defaults.removeObject(forKey: DetoxModeSharedValues.legacySessionKey)
            clearWidgetCareState()
        }
        defaults.synchronize()
    }

    private func persistWidgetCareState(for session: DetoxSession?) {
        guard let session else {
            clearWidgetCareState()
            defaults.synchronize()
            return
        }

        if let widgetState = try? JSONEncoder().encode(DetoxModeWidgetCareState(session: session)) {
            defaults.set(widgetState, forKey: DetoxModeSharedValues.widgetCareStateKey)
        }
        defaults.set(true, forKey: DetoxModeSharedValues.widgetCareIsActiveKey)
        defaults.set(session.startedAt.timeIntervalSince1970, forKey: DetoxModeSharedValues.widgetCareStartedAtKey)
        defaults.set(session.endsAt?.timeIntervalSince1970 ?? 0, forKey: DetoxModeSharedValues.widgetCareEndsAtKey)
        defaults.set(session.durationMinutes ?? 0, forKey: DetoxModeSharedValues.widgetCareDurationMinutesKey)
        defaults.set(session.isLegendaryMode, forKey: DetoxModeSharedValues.widgetCareLegendaryModeKey)
        defaults.set(Date().timeIntervalSince1970, forKey: DetoxModeSharedValues.widgetCareUpdatedAtKey)
        defaults.synchronize()
    }

    private func clearWidgetCareState() {
        defaults.removeObject(forKey: DetoxModeSharedValues.widgetCareStateKey)
        defaults.set(false, forKey: DetoxModeSharedValues.widgetCareIsActiveKey)
        defaults.removeObject(forKey: DetoxModeSharedValues.widgetCareStartedAtKey)
        defaults.removeObject(forKey: DetoxModeSharedValues.widgetCareEndsAtKey)
        defaults.removeObject(forKey: DetoxModeSharedValues.widgetCareDurationMinutesKey)
        defaults.removeObject(forKey: DetoxModeSharedValues.widgetCareLegendaryModeKey)
        defaults.set(Date().timeIntervalSince1970, forKey: DetoxModeSharedValues.widgetCareUpdatedAtKey)
    }

    private func requestWidgetTimelineReloads() {
        reloadConfiguredWidgetTimelines()

        Task { @MainActor in
            for delay in [0.7, 2.0, 5.0] {
                try? await Task.sleep(nanoseconds: UInt64(delay * 1_000_000_000))
                reloadConfiguredWidgetTimelines()
            }
        }
    }

    private func reloadConfiguredWidgetTimelines() {
        WidgetCenter.shared.reloadTimelines(ofKind: "BrainLockWidget")
        WidgetCenter.shared.reloadAllTimelines()

        WidgetCenter.shared.getCurrentConfigurations { result in
            guard case .success(let widgets) = result else { return }
            let configuredKinds = Set(widgets.map(\.kind))
            for kind in configuredKinds {
                WidgetCenter.shared.reloadTimelines(ofKind: kind)
            }
        }
    }

    private func applyDetoxShield(for session: DetoxSession) {
        guard authorizationCenter.authorizationStatus == .approved else { return }

        guard session.isActive else {
            _ = completeDetoxSession(session, endedAt: session.endsAt ?? .now)
            clearDetoxSession(reapplyFallbackShielding: true)
            return
        }

        let activeTemporaryUnlockState = loadActiveTemporaryUnlockState()

        if session.shieldsAllApplications {
            guard !isSelfShieldRecoveryActive() else {
                shieldStore.clearAllSettings()
                return
            }

            shieldStore.shield.applications = nil
            shieldStore.shield.webDomains = nil
            shieldStore.shield.applicationCategories = .all(except: activeTemporaryUnlockState?.applicationTokens ?? [])
            shieldStore.shield.webDomainCategories = .all(except: activeTemporaryUnlockState?.webDomainTokens ?? [])
            return
        }

        shieldStore.shield.applications = session.applicationTokens.subtracting(activeTemporaryUnlockState?.applicationTokens ?? []).isEmpty ? nil : session.applicationTokens.subtracting(activeTemporaryUnlockState?.applicationTokens ?? [])
        shieldStore.shield.webDomains = session.webDomainTokens.subtracting(activeTemporaryUnlockState?.webDomainTokens ?? []).isEmpty ? nil : session.webDomainTokens.subtracting(activeTemporaryUnlockState?.webDomainTokens ?? [])

        let detoxCategories = session.categoryTokens.subtracting(activeTemporaryUnlockState?.categoryTokens ?? [])
        if detoxCategories.isEmpty {
            shieldStore.shield.applicationCategories = nil
            shieldStore.shield.webDomainCategories = nil
            return
        }

        shieldStore.shield.applicationCategories = .specific(detoxCategories, except: activeTemporaryUnlockState?.applicationTokens ?? [])
        shieldStore.shield.webDomainCategories = .specific(detoxCategories, except: activeTemporaryUnlockState?.webDomainTokens ?? [])
    }

    private func applyFallbackShielding() {
        guard authorizationCenter.authorizationStatus == .approved else { return }

        let activeRulesPolicy = BlockingRulesStore.policySnapshot(from: defaults)
        var selection = loadSelectionSnapshot() ?? DetoxModeShieldSelectionSnapshot(
            applicationTokens: [],
            categoryTokens: [],
            webDomainTokens: []
        )
        if let scheduledSelection = activeRulesPolicy.selectedTargetsSnapshot {
            selection.formUnion(scheduledSelection)
        }
        let shouldShieldSelectedTargets = (defaults.bool(forKey: DetoxModeSharedValues.blockingEnabledKey) && selection.hasAnySelection) || activeRulesPolicy.hasSelectedTargets
        let shouldShieldAllApplications = !isSelfShieldRecoveryActive() && activeRulesPolicy.blocksAllApps

        guard shouldShieldSelectedTargets || shouldShieldAllApplications else {
            persistTemporaryUnlockState(nil)
            shieldStore.clearAllSettings()
            return
        }

        guard selection.hasAnySelection || shouldShieldAllApplications else {
            persistTemporaryUnlockState(nil)
            shieldStore.clearAllSettings()
            return
        }

        let activeTemporaryUnlockState = loadActiveTemporaryUnlockState()
        let effectiveSelection = makeEffectiveShieldSelection(
            from: selection,
            temporaryUnlockState: activeTemporaryUnlockState,
            requiresSelectedTargetShield: shouldShieldSelectedTargets,
            requiresAllApplicationsShield: shouldShieldAllApplications
        )

        guard effectiveSelection.hasAnyShielding else {
            shieldStore.clearAllSettings()
            return
        }

        shieldStore.shield.applications = effectiveSelection.applicationTokens.isEmpty ? nil : effectiveSelection.applicationTokens
        shieldStore.shield.webDomains = effectiveSelection.webDomainTokens.isEmpty ? nil : effectiveSelection.webDomainTokens

        if effectiveSelection.blocksAllApplications {
            shieldStore.shield.applicationCategories = .all(except: effectiveSelection.applicationExceptions)
        } else if effectiveSelection.categoryTokens.isEmpty {
            shieldStore.shield.applicationCategories = nil
        } else {
            shieldStore.shield.applicationCategories = .specific(
                effectiveSelection.categoryTokens,
                except: effectiveSelection.applicationExceptions
            )
        }

        if effectiveSelection.blocksAllApplications {
            shieldStore.shield.webDomainCategories = .all(except: effectiveSelection.webDomainExceptions)
        } else if effectiveSelection.webDomainCategoryTokens.isEmpty {
            shieldStore.shield.webDomainCategories = nil
        } else {
            shieldStore.shield.webDomainCategories = .specific(
                effectiveSelection.webDomainCategoryTokens,
                except: effectiveSelection.webDomainExceptions
            )
        }
    }

    private func makeEffectiveShieldSelection(
        from selection: DetoxModeShieldSelectionSnapshot,
        temporaryUnlockState: DetoxModeTemporaryUnlockState?,
        requiresSelectedTargetShield: Bool,
        requiresAllApplicationsShield: Bool
    ) -> DetoxModeEffectiveShieldSelection {
        let activeTemporaryUnlockState = loadActiveTemporaryUnlockState(from: temporaryUnlockState)
        let baseApplications = requiresSelectedTargetShield ? selection.applicationTokens : []
        let baseCategories = requiresSelectedTargetShield ? selection.categoryTokens : []
        let baseWebDomains = requiresSelectedTargetShield ? selection.webDomainTokens : []

        return DetoxModeEffectiveShieldSelection(
            applicationTokens: baseApplications.subtracting(activeTemporaryUnlockState?.applicationTokens ?? []),
            categoryTokens: baseCategories.subtracting(activeTemporaryUnlockState?.categoryTokens ?? []),
            webDomainTokens: baseWebDomains.subtracting(activeTemporaryUnlockState?.webDomainTokens ?? []),
            webDomainCategoryTokens: baseCategories.subtracting(activeTemporaryUnlockState?.categoryTokens ?? []),
            applicationExceptions: activeTemporaryUnlockState?.applicationTokens ?? [],
            webDomainExceptions: activeTemporaryUnlockState?.webDomainTokens ?? [],
            blocksAllApplications: requiresAllApplicationsShield
        )
    }

    private func loadSelectionSnapshot() -> DetoxModeShieldSelectionSnapshot? {
        guard
            let data = defaults.data(forKey: DetoxModeSharedValues.selectionSnapshotKey),
            let snapshot = try? JSONDecoder().decode(DetoxModeShieldSelectionSnapshot.self, from: data)
        else {
            return nil
        }

        return snapshot
    }

    private func loadActiveTemporaryUnlockState() -> DetoxModeTemporaryUnlockState? {
        loadActiveTemporaryUnlockState(from: loadStoredTemporaryUnlockState())
    }

    private func isSelfShieldRecoveryActive() -> Bool {
        let recoveryUntil = defaults.double(forKey: DetoxModeSharedValues.selfShieldRecoveryUntilKey)
        guard recoveryUntil > 0 else { return false }

        if recoveryUntil > Date().timeIntervalSince1970 {
            return true
        }

        defaults.removeObject(forKey: DetoxModeSharedValues.selfShieldRecoveryUntilKey)
        return false
    }

    private func loadActiveTemporaryUnlockState(from state: DetoxModeTemporaryUnlockState?) -> DetoxModeTemporaryUnlockState? {
        guard let state, state.isActive else {
            if state != nil {
                persistTemporaryUnlockState(nil)
            }
            return nil
        }

        return state
    }

    private func loadStoredTemporaryUnlockState() -> DetoxModeTemporaryUnlockState? {
        guard
            let data = defaults.data(forKey: DetoxModeSharedValues.temporaryUnlockStateKey),
            let state = try? JSONDecoder().decode(DetoxModeTemporaryUnlockState.self, from: data)
        else {
            return nil
        }

        return state
    }

    private func persistTemporaryUnlockState(_ state: DetoxModeTemporaryUnlockState?) {
        if let state {
            guard let encoded = try? JSONEncoder().encode(state) else { return }
            defaults.set(encoded, forKey: DetoxModeSharedValues.temporaryUnlockStateKey)
        } else {
            defaults.removeObject(forKey: DetoxModeSharedValues.temporaryUnlockStateKey)
        }
        defaults.synchronize()
    }

    private static func sanitizedDurationMinutes(_ value: Int) -> Int {
        max(value, 1)
    }

    private static func loadPersistedSession(from defaults: UserDefaults) -> DetoxSession? {
        let sessionData =
            defaults.data(forKey: DetoxModeSharedValues.activeSessionKey) ??
            defaults.data(forKey: DetoxModeSharedValues.legacySessionKey)

        guard
            let sessionData,
            let session = try? JSONDecoder().decode(DetoxSession.self, from: sessionData)
        else {
            return nil
        }

        return session
    }

    private static func loadActiveSession(from defaults: UserDefaults) -> DetoxSession? {
        loadActiveSession(from: loadPersistedSession(from: defaults))
    }

    private static func loadActiveSession(from session: DetoxSession?) -> DetoxSession? {
        guard let session, session.isActive else { return nil }
        return session
    }

    private static func elapsedMinutes(for session: DetoxSession, endedAt: Date) -> Int {
        let cappedEndDate = session.endsAt.map { min(endedAt, $0) } ?? endedAt
        return max(Int(cappedEndDate.timeIntervalSince(session.startedAt) / 60), 0)
    }

    private static func completedPlannedDuration(for session: DetoxSession, endedAt: Date) -> Bool {
        guard !session.isLegendaryMode, let endsAt = session.endsAt else { return false }
        return endedAt >= endsAt.addingTimeInterval(-1)
    }

    private static func makeDeviceActivitySchedule(for session: DetoxSession) throws -> DeviceActivitySchedule {
        guard session.hasAnyShieldTargets else {
            throw DetoxModeStoreError.emptySelection
        }

        guard
            let endsAt = session.endsAt,
            endsAt > session.startedAt,
            (session.durationMinutes ?? 0) > 0
        else {
            throw DetoxModeStoreError.invalidDuration
        }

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

        return DeviceActivitySchedule(
            intervalStart: calendar.dateComponents(components, from: session.startedAt),
            intervalEnd: calendar.dateComponents(components, from: endsAt),
            repeats: false
        )
    }
}
