import Foundation
import ManagedSettings

final class ShieldActionExtension: ShieldActionDelegate {
    override func handle(action: ShieldAction, for application: ApplicationToken, completionHandler: @escaping (ShieldActionResponse) -> Void) {
        switch action {
        case .primaryButtonPressed:
            BrainLockShieldActionCoordinator.recordBlockedAttempt(applications: [application])
            completionHandler(.close)
        case .secondaryButtonPressed:
            BrainLockShieldActionCoordinator.savePendingUnlockRequest(applications: [application])
            completionHandler(.none)
        @unknown default:
            completionHandler(.close)
        }
    }

    override func handle(action: ShieldAction, for webDomain: WebDomainToken, completionHandler: @escaping (ShieldActionResponse) -> Void) {
        switch action {
        case .primaryButtonPressed:
            BrainLockShieldActionCoordinator.recordBlockedAttempt(webDomains: [webDomain])
            completionHandler(.close)
        case .secondaryButtonPressed:
            BrainLockShieldActionCoordinator.savePendingUnlockRequest(webDomains: [webDomain])
            completionHandler(.none)
        @unknown default:
            completionHandler(.close)
        }
    }

    override func handle(action: ShieldAction, for category: ActivityCategoryToken, completionHandler: @escaping (ShieldActionResponse) -> Void) {
        switch action {
        case .primaryButtonPressed:
            BrainLockShieldActionCoordinator.recordBlockedAttempt(categories: [category])
            completionHandler(.close)
        case .secondaryButtonPressed:
            BrainLockShieldActionCoordinator.savePendingUnlockRequest(categories: [category])
            completionHandler(.none)
        @unknown default:
            completionHandler(.close)
        }
    }
}
