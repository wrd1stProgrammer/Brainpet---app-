import Foundation
import UserNotifications

final class BrainLockNotificationCoordinator: NSObject {
    static let shared = BrainLockNotificationCoordinator()

    private var isActivated = false

    private override init() {
        super.init()
    }

    func installDelegate() {
        let center = UNUserNotificationCenter.current()
        center.delegate = self
    }

    func requestAuthorizationIfNeeded() {
        let center = UNUserNotificationCenter.current()
        center.delegate = self

        guard !isActivated else { return }
        isActivated = true

        center.getNotificationSettings { settings in
            guard settings.authorizationStatus == .notDetermined else { return }

            center.requestAuthorization(options: [.alert, .sound, .badge]) { _, _ in
            }
        }
    }
}

extension BrainLockNotificationCoordinator: UNUserNotificationCenterDelegate {
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        completionHandler([.banner, .list, .sound])
    }
}
