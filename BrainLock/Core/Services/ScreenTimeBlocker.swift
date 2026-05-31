import Combine
import DeviceActivity
import FamilyControls
import Foundation
import ManagedSettings

struct BrainLockTemporaryUnlockGrant: Codable, Equatable, Identifiable {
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

struct BrainLockTemporaryUnlockState: Codable, Equatable {
    var grants: [BrainLockTemporaryUnlockGrant]

    var activeGrants: [BrainLockTemporaryUnlockGrant] {
        grants.filter(\.isActive)
    }

    var until: Date? {
        activeGrants.map(\.until).max()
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

    var isActive: Bool {
        !activeGrants.isEmpty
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

struct BrainLockPendingUnlockRequest: Codable, Equatable {
    var applicationTokens: Set<ApplicationToken>
    var categoryTokens: Set<ActivityCategoryToken>
    var webDomainTokens: Set<WebDomainToken>
    var createdAt: Date

    var hasAnyTargets: Bool {
        !applicationTokens.isEmpty || !categoryTokens.isEmpty || !webDomainTokens.isEmpty
    }
}

struct BrainLockShieldSelectionSnapshot: Codable, Equatable {
    var applicationTokens: Set<ApplicationToken>
    var categoryTokens: Set<ActivityCategoryToken>
    var webDomainTokens: Set<WebDomainToken>

    init(
        applicationTokens: Set<ApplicationToken>,
        categoryTokens: Set<ActivityCategoryToken>,
        webDomainTokens: Set<WebDomainToken>
    ) {
        self.applicationTokens = applicationTokens
        self.categoryTokens = categoryTokens
        self.webDomainTokens = webDomainTokens
    }

    init(selection: FamilyActivitySelection) {
        applicationTokens = selection.applicationTokens
        categoryTokens = selection.categoryTokens
        webDomainTokens = selection.webDomainTokens
    }

    var hasAnySelection: Bool {
        !applicationTokens.isEmpty || !categoryTokens.isEmpty || !webDomainTokens.isEmpty
    }

    var selection: FamilyActivitySelection {
        var nextSelection = FamilyActivitySelection()
        nextSelection.applicationTokens = applicationTokens
        nextSelection.categoryTokens = categoryTokens
        nextSelection.webDomainTokens = webDomainTokens
        return nextSelection
    }

    mutating func formUnion(_ other: BrainLockShieldSelectionSnapshot) {
        applicationTokens.formUnion(other.applicationTokens)
        categoryTokens.formUnion(other.categoryTokens)
        webDomainTokens.formUnion(other.webDomainTokens)
    }
}

enum BrainLockSharedValues {
    static let appGroupIdentifier = "group.com.brainlock.app.shared"
    static let storeName = ManagedSettingsStore.Name("BrainLockStore")

    static let selectionKey = "screen_time_selection"
    static let selectionSnapshotKey = "screen_time_selection_snapshot"
    static let blockingEnabledKey = "screen_time_blocking_enabled"
    static let pendingUnlockRequestKey = "screen_time_pending_unlock_request"
    static let temporaryUnlockStateKey = "screen_time_temporary_unlock_state"
    static let temporaryUnlockActivityName = "brainlock.temporary-unlock.expiration"
    static let healthScoreKey = "brain_health_score"
    static let lastDailyRecoveryDayKey = "brain_score_last_daily_recovery_day"
    static let selectedLanguageKey = "selected_app_language"
    static let unlockPresetMinutesKey = "screen_time_unlock_preset_minutes"
    static let appGroupsKey = "screen_time_app_groups"
    static let selectedAppGroupIDKey = "screen_time_selected_app_group_id"
    static let demoModeKey = "brainlock_demo_mode"
    static let onboardingPetNameKey = "brainpet.onboarding.petName"
    static let onboardingDiscoverySourceKey = "brainpet.onboarding.discoverySource"
    static let selfShieldRecoveryUntilKey = "screen_time_self_shield_recovery_until"
    static let paywallAnnualVariantKey = "brainpet.paywall.annualVariant"
    static let hasSeenBlockingSetupPromptKey = "brainpet.home.blockingSetupPrompt.seen"
    static let hasShownFirstHomeHelpKey = "brainpet.home.firstHelp.seen"
    static let lastCustomUnlockReasonNoteKey = "brainpet.unlock.lastCustomReasonNote"

    static var defaults: UserDefaults {
        UserDefaults(suiteName: appGroupIdentifier) ?? .standard
    }

    static func migrateLegacyDefaultsIfNeeded() {
        let sharedDefaults = defaults
        let legacyDefaults = UserDefaults.standard

        [selectionKey,
         selectionSnapshotKey,
         temporaryUnlockStateKey,
         pendingUnlockRequestKey,
         healthScoreKey,
         lastDailyRecoveryDayKey,
         selectedLanguageKey,
         unlockPresetMinutesKey,
         appGroupsKey,
         selectedAppGroupIDKey,
         demoModeKey,
         onboardingPetNameKey,
         onboardingDiscoverySourceKey].forEach { key in
            guard sharedDefaults.object(forKey: key) == nil else { return }
            guard let value = legacyDefaults.object(forKey: key) else { return }
            sharedDefaults.set(value, forKey: key)
        }

        if sharedDefaults.object(forKey: blockingEnabledKey) == nil,
           legacyDefaults.object(forKey: blockingEnabledKey) != nil {
            sharedDefaults.set(legacyDefaults.bool(forKey: blockingEnabledKey), forKey: blockingEnabledKey)
        }
    }
}

private struct EffectiveShieldSelection: Equatable {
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

@MainActor
final class ScreenTimeBlocker: ObservableObject {
    static let shared = ScreenTimeBlocker()

    @Published var selection: FamilyActivitySelection {
        didSet {
            persistSelection()
            BlockingAppGroupStore.shared.syncSelectedGroup(with: selection)
            syncShieldState(showStatus: isBlockingEnabled)
        }
    }

    @Published var isBlockingEnabled: Bool {
        didSet {
            if suppressNextBlockingPreferenceWrite {
                suppressNextBlockingPreferenceWrite = false
                return
            }

            guard oldValue != isBlockingEnabled else { return }

            if isBlockingEnabled {
                guard authorizationStatus == .approved else {
                    restoreBlockingPreference(oldValue)
                    errorKey = .msgAuthorizeFirst
                    return
                }

                guard hasSelection else {
                    restoreBlockingPreference(oldValue)
                    errorKey = .msgChooseTargetFirst
                    return
                }

                defaults.set(true, forKey: BrainLockSharedValues.blockingEnabledKey)
                syncShieldState(showStatus: true)
            } else {
                defaults.set(false, forKey: BrainLockSharedValues.blockingEnabledKey)
                temporaryUnlockState = nil
                syncShieldState(showStatus: true)
            }
        }
    }

    @Published var isPickerPresented = false
    @Published private(set) var authorizationStatus: AuthorizationStatus
    @Published private(set) var temporaryUnlockState: BrainLockTemporaryUnlockState? {
        didSet {
            persistTemporaryUnlockState()
            scheduleTemporaryUnlockExpiration()
        }
    }
    @Published private(set) var pendingUnlockRequest: BrainLockPendingUnlockRequest? {
        didSet {
            persistPendingUnlockRequest()
        }
    }
    @Published var unlockPresetMinutes: Int {
        didSet {
            guard Self.allowedPresetMinutes.contains(unlockPresetMinutes) else {
                unlockPresetMinutes = Self.defaultPresetMinutes
                return
            }

            defaults.set(unlockPresetMinutes, forKey: BrainLockSharedValues.unlockPresetMinutesKey)
        }
    }
    @Published var errorKey: AppTextKey?
    @Published var infoKey: AppTextKey?

    static let allowedPresetMinutes = [1, 2, 5, 15]
    static let defaultPresetMinutes = 5

    private let authorizationCenter = AuthorizationCenter.shared
    private let store = ManagedSettingsStore(named: BrainLockSharedValues.storeName)
    private let activityCenter = DeviceActivityCenter()
    private let defaults = BrainLockSharedValues.defaults
    private var cancellables = Set<AnyCancellable>()
    private var temporaryUnlockTask: Task<Void, Never>?
    private var lastAppliedEffectiveSelection: EffectiveShieldSelection?
    private var isShieldStateCleared = false
    private var suppressNextBlockingPreferenceWrite = false
    private static let temporaryUnlockMonitorStartDelay: TimeInterval = 1
    private static let temporaryUnlockMonitorEndPadding: TimeInterval = 3
    private static let minimumTemporaryUnlockMonitorDuration: TimeInterval = 16 * 60
    private static let temporaryUnlockGrantApplyDelayNanoseconds: UInt64 = 120_000_000

    private init() {
        BrainLockSharedValues.migrateLegacyDefaultsIfNeeded()

        authorizationStatus = authorizationCenter.authorizationStatus
        selection = Self.loadSelection(from: BrainLockSharedValues.defaults)
        isBlockingEnabled = BrainLockSharedValues.defaults.bool(forKey: BrainLockSharedValues.blockingEnabledKey)
        temporaryUnlockState = Self.loadTemporaryUnlockState(from: BrainLockSharedValues.defaults)
        pendingUnlockRequest = Self.loadPendingUnlockRequest(from: BrainLockSharedValues.defaults)

        let storedPreset = BrainLockSharedValues.defaults.object(forKey: BrainLockSharedValues.unlockPresetMinutesKey) as? Int
        unlockPresetMinutes = Self.allowedPresetMinutes.contains(storedPreset ?? Self.defaultPresetMinutes) ? (storedPreset ?? Self.defaultPresetMinutes) : Self.defaultPresetMinutes

        authorizationCenter.$authorizationStatus
            .receive(on: RunLoop.main)
            .sink { [weak self] status in
                guard let self else { return }

                self.authorizationStatus = status

                if status == .approved {
                    self.refreshSharedState()
                } else {
                    self.temporaryUnlockState = nil
                    self.setBlockingUIStateWithoutPersisting(false)
                }
            }
            .store(in: &cancellables)
    }

    var hasSelection: Bool {
        !selection.applicationTokens.isEmpty ||
        !selection.categoryTokens.isEmpty ||
        !selection.webDomainTokens.isEmpty
    }

    var isTemporaryUnlockActive: Bool {
        temporaryUnlockState?.isActive == true
    }

    var temporaryUnlockUntil: Date? {
        temporaryUnlockState?.until
    }

    func requestAuthorization() {
        Task {
            do {
                try await authorizationCenter.requestAuthorization(for: .individual)
                BrainLockNotificationCoordinator.shared.requestAuthorizationIfNeeded()
                errorKey = nil
                infoKey = .msgCanManage
                syncShieldState(showStatus: false)
            } catch {
                errorKey = .msgAuthorizationFailed
                infoKey = nil
            }
        }
    }

    func showPicker() {
        guard authorizationStatus == .approved else {
            errorKey = .msgAuthorizeBeforeChoosing
            return
        }

        isPickerPresented = true
        infoKey = nil
    }

    func refreshSharedState() {
        let refreshedSelection = Self.loadSelection(from: defaults)
        if refreshedSelection != selection {
            selection = refreshedSelection
        }

        let refreshedBlockingEnabled = defaults.bool(forKey: BrainLockSharedValues.blockingEnabledKey)
        if refreshedBlockingEnabled != isBlockingEnabled {
            isBlockingEnabled = refreshedBlockingEnabled
        }

        let refreshedTemporaryUnlockState = Self.loadTemporaryUnlockState(from: defaults)
        if refreshedTemporaryUnlockState != temporaryUnlockState {
            temporaryUnlockState = refreshedTemporaryUnlockState
        }

        let refreshedPendingUnlockRequest = Self.loadPendingUnlockRequest(from: defaults)
        if refreshedPendingUnlockRequest != pendingUnlockRequest {
            pendingUnlockRequest = refreshedPendingUnlockRequest
        }

        let storedPreset = defaults.object(forKey: BrainLockSharedValues.unlockPresetMinutesKey) as? Int
        let refreshedPreset = Self.allowedPresetMinutes.contains(storedPreset ?? Self.defaultPresetMinutes) ? (storedPreset ?? Self.defaultPresetMinutes) : Self.defaultPresetMinutes
        if refreshedPreset != unlockPresetMinutes {
            unlockPresetMinutes = refreshedPreset
        }

        syncShieldState(showStatus: false)
        scheduleTemporaryUnlockExpiration()
    }

    func performDeferredStartupReconciliation() async {
        await Task.yield()
        try? await Task.sleep(for: .milliseconds(300))
        persistSelection()
        BlockingAppGroupStore.shared.bootstrapFromLegacySelectionIfNeeded(selection)
        refreshSharedState()
    }

    func clearSelectionAndBlocking() {
        selection = FamilyActivitySelection()
        BlockingAppGroupStore.shared.syncSelectedGroup(with: selection)
        temporaryUnlockState = nil
        isBlockingEnabled = false
        defaults.removeObject(forKey: BrainLockSharedValues.selectionKey)
        defaults.removeObject(forKey: BrainLockSharedValues.selectionSnapshotKey)
        defaults.removeObject(forKey: BrainLockSharedValues.pendingUnlockRequestKey)
        defaults.removeObject(forKey: BrainLockSharedValues.temporaryUnlockStateKey)
        infoKey = .msgClearedSelection
        errorKey = nil
    }

    func resumeBlockingNow() {
        temporaryUnlockState = nil
        syncShieldState(showStatus: false)
        infoKey = isBlockingEnabled && hasSelection ? .msgBlockingRestored : nil
    }

    func dismissPendingUnlockRequest() {
        pendingUnlockRequest = nil
    }

    func grantPendingUnlock(minutes: Int) -> BrainLockPendingUnlockRequest? {
        guard let pendingUnlockRequest else { return nil }
        self.pendingUnlockRequest = nil

        guard canGrantTemporaryUnlock(minutes: minutes, request: pendingUnlockRequest) else { return nil }

        Task { @MainActor [weak self] in
            try? await Task.sleep(nanoseconds: Self.temporaryUnlockGrantApplyDelayNanoseconds)

            guard self?.grantTemporaryUnlock(minutes: minutes, request: pendingUnlockRequest) == true else {
                print("BrainLock temporary unlock grant failed after pending request was dismissed.")
                return
            }
        }

        return pendingUnlockRequest
    }

    func consumePendingUnlockRequestIfAvailable() -> Bool {
        refreshSharedState()
        return pendingUnlockRequest != nil
    }

    private func syncShieldState(showStatus: Bool) {
        let activeTemporaryUnlockState = Self.activeTemporaryUnlockState(from: temporaryUnlockState)
        if activeTemporaryUnlockState != temporaryUnlockState {
            temporaryUnlockState = activeTemporaryUnlockState
        }

        let activeRulesPolicy = BlockingRulesStore.policySnapshot(from: defaults)
        let activeDetoxSession = Self.loadActiveDetoxSession(from: defaults)
        let isSelfShieldRecoveryActive = Self.isSelfShieldRecoveryActive(in: defaults)
        var baseSelectionSnapshot = BrainLockShieldSelectionSnapshot(selection: selection)
        if let scheduledTargets = activeRulesPolicy.selectedTargetsSnapshot {
            baseSelectionSnapshot.formUnion(scheduledTargets)
        }

        let shouldShieldSelectedTargets = (isBlockingEnabled && hasSelection) || activeRulesPolicy.hasSelectedTargets
        let shouldShieldAllApplications = !isSelfShieldRecoveryActive && (activeRulesPolicy.blocksAllApps || activeDetoxSession?.shieldsAllApplications == true)

        guard authorizationStatus == .approved else {
            if showStatus {
                errorKey = .msgNotAuthorized
            }
            return
        }

        guard shouldShieldSelectedTargets || shouldShieldAllApplications || activeDetoxSession?.hasAnyShieldTargets == true else {
            clearBlocking(showStatus: showStatus)
            return
        }

        guard baseSelectionSnapshot.hasAnySelection || shouldShieldAllApplications || activeDetoxSession?.hasAnyShieldTargets == true else {
            clearShieldIfNeeded()

            if showStatus {
                errorKey = .msgChooseTargetFirst
            }
            return
        }

        let effectiveSelection = Self.makeEffectiveShieldSelection(
            from: baseSelectionSnapshot,
            temporaryUnlockState: activeTemporaryUnlockState,
            requiresSelectedTargetShield: shouldShieldSelectedTargets,
            requiresAllApplicationsShield: shouldShieldAllApplications,
            detoxSession: activeDetoxSession
        )

        guard effectiveSelection.hasAnyShielding else {
            clearShieldIfNeeded()
            errorKey = nil
            infoKey = nil
            return
        }

        applyShield(effectiveSelection)
        errorKey = nil

        if showStatus {
            infoKey = activeTemporaryUnlockState == nil ? .msgSelectedAppsShielded : nil
        }
    }

    private func applyShield(_ effectiveSelection: EffectiveShieldSelection) {
        guard isShieldStateCleared || lastAppliedEffectiveSelection != effectiveSelection else { return }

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

        lastAppliedEffectiveSelection = effectiveSelection
        isShieldStateCleared = false
    }

    private func clearBlocking(showStatus: Bool) {
        clearShieldIfNeeded()
        errorKey = nil

        if showStatus {
            infoKey = hasSelection ? .msgBlockingOffSavedSelection : nil
        }
    }

    private func clearShieldIfNeeded() {
        guard !isShieldStateCleared || lastAppliedEffectiveSelection != nil else { return }
        store.clearAllSettings()
        lastAppliedEffectiveSelection = nil
        isShieldStateCleared = true
    }

    private func persistSelection() {
        guard let encoded = try? JSONEncoder().encode(selection) else { return }
        defaults.set(encoded, forKey: BrainLockSharedValues.selectionKey)

        guard let snapshot = try? JSONEncoder().encode(BrainLockShieldSelectionSnapshot(selection: selection)) else { return }
        defaults.set(snapshot, forKey: BrainLockSharedValues.selectionSnapshotKey)
        defaults.synchronize()
    }

    private func persistTemporaryUnlockState() {
        if let temporaryUnlockState = Self.activeTemporaryUnlockState(from: temporaryUnlockState) {
            guard let encoded = try? JSONEncoder().encode(temporaryUnlockState) else { return }
            defaults.set(encoded, forKey: BrainLockSharedValues.temporaryUnlockStateKey)
        } else {
            defaults.removeObject(forKey: BrainLockSharedValues.temporaryUnlockStateKey)
        }
        defaults.synchronize()
    }

    private func persistPendingUnlockRequest() {
        if let pendingUnlockRequest {
            guard let encoded = try? JSONEncoder().encode(pendingUnlockRequest) else { return }
            defaults.set(encoded, forKey: BrainLockSharedValues.pendingUnlockRequestKey)
        } else {
            defaults.removeObject(forKey: BrainLockSharedValues.pendingUnlockRequestKey)
        }
        defaults.synchronize()
    }

    private func scheduleTemporaryUnlockExpiration() {
        temporaryUnlockTask?.cancel()

        guard
            let temporaryUnlockState,
            let nextExpirationDate = temporaryUnlockState.nextExpirationDate,
            nextExpirationDate > .now
        else {
            stopSystemTemporaryUnlockExpirationMonitor()
            return
        }

        scheduleSystemTemporaryUnlockExpirationMonitor(expiringAt: nextExpirationDate)

        temporaryUnlockTask = Task { [weak self] in
            let waitNanoseconds = UInt64(max(nextExpirationDate.timeIntervalSinceNow, 0) * 1_000_000_000)
            try? await Task.sleep(nanoseconds: waitNanoseconds)

            guard !Task.isCancelled else { return }

            await MainActor.run {
                self?.finishTemporaryUnlockIfNeeded(expectedExpiration: nextExpirationDate)
            }
        }
    }

    private func finishTemporaryUnlockIfNeeded(expectedExpiration: Date) {
        guard
            let currentTemporaryUnlockState = temporaryUnlockState,
            currentTemporaryUnlockState.grants.contains(where: {
                abs($0.until.timeIntervalSince(expectedExpiration)) < 1 && $0.until <= .now
            })
        else {
            return
        }

        temporaryUnlockState = Self.activeTemporaryUnlockState(from: currentTemporaryUnlockState)
        syncShieldState(showStatus: false)
        infoKey = isBlockingEnabled && hasSelection ? .msgTemporaryUnlockEnded : nil
    }

    private func restoreBlockingPreference(_ restoredValue: Bool) {
        setBlockingUIStateWithoutPersisting(restoredValue)
    }

    private func setBlockingUIStateWithoutPersisting(_ value: Bool) {
        guard isBlockingEnabled != value else { return }
        suppressNextBlockingPreferenceWrite = true
        isBlockingEnabled = value
    }

    private func scheduleSystemTemporaryUnlockExpirationMonitor(expiringAt expirationDate: Date) {
        stopSystemTemporaryUnlockExpirationMonitor()

        let now = Date()
        guard expirationDate > now else { return }

        let intervalStart = now.addingTimeInterval(Self.temporaryUnlockMonitorStartDelay)
        let requestedIntervalEnd = expirationDate.addingTimeInterval(Self.temporaryUnlockMonitorEndPadding)
        let minimumIntervalEnd = intervalStart.addingTimeInterval(Self.minimumTemporaryUnlockMonitorDuration)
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

        do {
            try activityCenter.startMonitoring(
                DeviceActivityName(BrainLockSharedValues.temporaryUnlockActivityName),
                during: schedule
            )
        } catch {
            print("BrainLock temporary unlock monitor scheduling failed: \(error.localizedDescription)")
            // The local timer remains as a foreground fallback. DeviceActivity handles background expiry when available.
        }
    }

    private func stopSystemTemporaryUnlockExpirationMonitor() {
        let activityNames = [DeviceActivityName(BrainLockSharedValues.temporaryUnlockActivityName)]
        Task.detached(priority: .utility) {
            DeviceActivityCenter().stopMonitoring(activityNames)
        }
    }

    private static func makeEffectiveShieldSelection(
        from selection: BrainLockShieldSelectionSnapshot,
        temporaryUnlockState: BrainLockTemporaryUnlockState?,
        requiresSelectedTargetShield: Bool,
        requiresAllApplicationsShield: Bool,
        detoxSession: DetoxSession?
    ) -> EffectiveShieldSelection {
        let activeTemporaryUnlockState = activeTemporaryUnlockState(from: temporaryUnlockState)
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

        let directApplications = baseApplications.subtracting(activeTemporaryUnlockState?.applicationTokens ?? [])
        let directWebDomains = baseWebDomains.subtracting(activeTemporaryUnlockState?.webDomainTokens ?? [])
        let categoryTokens = baseCategories.subtracting(activeTemporaryUnlockState?.categoryTokens ?? [])
        let webDomainCategoryTokens = baseCategories.subtracting(activeTemporaryUnlockState?.categoryTokens ?? [])

        return EffectiveShieldSelection(
            applicationTokens: directApplications,
            categoryTokens: categoryTokens,
            webDomainTokens: directWebDomains,
            webDomainCategoryTokens: webDomainCategoryTokens,
            applicationExceptions: activeTemporaryUnlockState?.applicationTokens ?? [],
            webDomainExceptions: activeTemporaryUnlockState?.webDomainTokens ?? [],
            blocksAllApplications: requiresAllApplicationsShield
        )
    }

    private static func activeTemporaryUnlockState(from state: BrainLockTemporaryUnlockState?) -> BrainLockTemporaryUnlockState? {
        guard let state else { return nil }
        let activeGrants = state.activeGrants
        guard !activeGrants.isEmpty else { return nil }
        return BrainLockTemporaryUnlockState(grants: activeGrants)
    }

    private static func isSelfShieldRecoveryActive(in defaults: UserDefaults) -> Bool {
        let recoveryUntil = defaults.double(forKey: BrainLockSharedValues.selfShieldRecoveryUntilKey)
        guard recoveryUntil > 0 else { return false }

        if recoveryUntil > Date().timeIntervalSince1970 {
            return true
        }

        defaults.removeObject(forKey: BrainLockSharedValues.selfShieldRecoveryUntilKey)
        return false
    }

    private func grantTemporaryUnlock(minutes: Int, request: BrainLockPendingUnlockRequest) -> Bool {
        guard canGrantTemporaryUnlock(minutes: minutes, request: request) else { return false }

        let until = Date().addingTimeInterval(TimeInterval(minutes * 60))
        let newGrant = BrainLockTemporaryUnlockGrant(
            id: UUID(),
            until: until,
            applicationTokens: request.applicationTokens,
            categoryTokens: request.categoryTokens,
            webDomainTokens: request.webDomainTokens,
            grantedMinutes: minutes
        )
        var activeGrants = Self.activeTemporaryUnlockState(from: temporaryUnlockState)?.grants ?? []
        activeGrants.append(newGrant)

        temporaryUnlockState = BrainLockTemporaryUnlockState(grants: activeGrants)
        syncShieldState(showStatus: false)
        return true
    }

    private func canGrantTemporaryUnlock(minutes: Int, request: BrainLockPendingUnlockRequest) -> Bool {
        guard minutes > 0 else { return false }
        guard authorizationStatus == .approved else { return false }
        guard
            isBlockingEnabled ||
            defaults.bool(forKey: BrainLockSharedValues.blockingEnabledKey) ||
            BlockingRulesStore.policySnapshot(from: defaults).hasActiveRules ||
            Self.loadActiveDetoxSession(from: defaults) != nil
        else {
            return false
        }
        guard request.hasAnyTargets else { return false }
        return true
    }

    private static func loadSelection(from defaults: UserDefaults) -> FamilyActivitySelection {
        guard
            let data = defaults.data(forKey: BrainLockSharedValues.selectionKey),
            let selection = try? JSONDecoder().decode(FamilyActivitySelection.self, from: data)
        else {
            return FamilyActivitySelection()
        }

        return selection
    }

    private static func loadTemporaryUnlockState(from defaults: UserDefaults) -> BrainLockTemporaryUnlockState? {
        guard
            let data = defaults.data(forKey: BrainLockSharedValues.temporaryUnlockStateKey),
            let state = try? JSONDecoder().decode(BrainLockTemporaryUnlockState.self, from: data)
        else {
            return nil
        }

        return activeTemporaryUnlockState(from: state)
    }

    private static func loadPendingUnlockRequest(from defaults: UserDefaults) -> BrainLockPendingUnlockRequest? {
        guard
            let data = defaults.data(forKey: BrainLockSharedValues.pendingUnlockRequestKey),
            let request = try? JSONDecoder().decode(BrainLockPendingUnlockRequest.self, from: data),
            request.hasAnyTargets
        else {
            return nil
        }

        return request
    }

    private static func loadActiveDetoxSession(from defaults: UserDefaults) -> DetoxSession? {
        let sessionData =
            defaults.data(forKey: "detox_mode_active_session") ??
            defaults.data(forKey: "detox_mode_session")

        guard
            let sessionData,
            let session = try? JSONDecoder().decode(DetoxSession.self, from: sessionData),
            session.isActive
        else {
            return nil
        }

        return session
    }
}
