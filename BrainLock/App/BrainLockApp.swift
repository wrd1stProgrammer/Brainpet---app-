import Foundation
import SwiftUI
import WidgetKit

enum LaunchDiagnostics {
    static func mark(_ stage: String) {
        #if DEBUG
        let timestamp = ISO8601DateFormatter().string(from: Date())
        print("[BrainLockLaunch] \(timestamp) \(stage)")
        #endif
    }
}

@main
struct BrainLockApp: App {
    private let notificationCoordinator = BrainLockNotificationCoordinator.shared
    @StateObject private var authStore = AuthStore.shared
    @StateObject private var subscriptionStore = RevenueCatSubscriptionStore.shared

    init() {
        LaunchDiagnostics.mark("BrainLockApp.init.start")
        BrainLockSharedValues.migrateLegacyDefaultsIfNeeded()
        LaunchDiagnostics.mark("BrainLockApp.init.end")
    }

    var body: some Scene {
        WindowGroup {
            AuthGateView()
                .environmentObject(authStore)
                .environmentObject(subscriptionStore)
                .onAppear {
                    LaunchDiagnostics.mark("AuthGateView.onAppear")
                }
                .task {
                    LaunchDiagnostics.mark("BrainLockApp.task.start")
                    notificationCoordinator.installDelegate()
                    LaunchDiagnostics.mark("BrainLockApp.task.delegateInstalled")

                    Task { @MainActor in
                        try? await Task.sleep(for: .seconds(1))
                        WidgetCenter.shared.reloadTimelines(ofKind: "BrainLockWidget")
                        LaunchDiagnostics.mark("BrainLockApp.task.widgetReloaded")
                    }
                }
                .onChange(of: authStore.session?.user.id) { _, userID in
                    guard subscriptionStore.isConfigured else { return }
                    subscriptionStore.identify(appUserID: userID?.uuidString)
                }
        }
    }
}
