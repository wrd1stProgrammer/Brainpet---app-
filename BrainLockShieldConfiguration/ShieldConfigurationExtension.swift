import Foundation
import ManagedSettings
import ManagedSettingsUI

final class ShieldConfigurationExtension: ShieldConfigurationDataSource {
    override func configuration(shielding application: Application) -> ShieldConfiguration {
        BrainLockSelfShieldRecovery.clearIfNeeded(for: application)
        return brainLockShieldConfiguration(titleSubject: application.localizedDisplayName ?? application.bundleIdentifier)
    }

    override func configuration(shielding application: Application, in category: ActivityCategory) -> ShieldConfiguration {
        BrainLockSelfShieldRecovery.clearIfNeeded(for: application)
        return brainLockShieldConfiguration(titleSubject: application.localizedDisplayName ?? category.localizedDisplayName)
    }

    override func configuration(shielding webDomain: WebDomain) -> ShieldConfiguration {
        brainLockShieldConfiguration(titleSubject: webDomain.domain)
    }

    override func configuration(shielding webDomain: WebDomain, in category: ActivityCategory) -> ShieldConfiguration {
        brainLockShieldConfiguration(titleSubject: webDomain.domain ?? category.localizedDisplayName)
    }
}

private enum BrainLockSelfShieldRecovery {
    private static let containingAppBundleIdentifiers: Set<String> = [
        "com.brainlock.app"
    ]
    private static let containingAppDisplayNames: Set<String> = [
        "BrainPet",
        "BrainLock"
    ]
    private static let appGroupIdentifier = "group.com.brainlock.app.shared"
    private static let storeName = ManagedSettingsStore.Name("BrainLockStore")
    private static let recoveryUntilKey = "screen_time_self_shield_recovery_until"
    private static let blockingEnabledKey = "screen_time_blocking_enabled"
    private static let temporaryUnlockStateKey = "screen_time_temporary_unlock_state"
    private static let pendingUnlockRequestKey = "screen_time_pending_unlock_request"
    private static let activeDetoxSessionKey = "detox_mode_active_session"
    private static let legacyDetoxSessionKey = "detox_mode_session"
    private static let recoveryWindow: TimeInterval = 5 * 60

    static func clearIfNeeded(for application: Application) {
        guard isContainingApp(application) else { return }

        ManagedSettingsStore(named: storeName).clearAllSettings()

        let defaults = UserDefaults(suiteName: appGroupIdentifier) ?? .standard
        defaults.set(false, forKey: blockingEnabledKey)
        defaults.removeObject(forKey: temporaryUnlockStateKey)
        defaults.removeObject(forKey: pendingUnlockRequestKey)
        defaults.removeObject(forKey: activeDetoxSessionKey)
        defaults.removeObject(forKey: legacyDetoxSessionKey)
        defaults.set(Date().addingTimeInterval(recoveryWindow).timeIntervalSince1970, forKey: recoveryUntilKey)
        defaults.synchronize()
    }

    private static func isContainingApp(_ application: Application) -> Bool {
        if let bundleIdentifier = application.bundleIdentifier,
           containingAppBundleIdentifiers.contains(bundleIdentifier) {
            return true
        }

        guard let displayName = application.localizedDisplayName else {
            return false
        }

        return containingAppDisplayNames.contains(displayName)
    }
}
