import DeviceActivity

class DeviceActivityMonitorExtension: DeviceActivityMonitor {
    override func intervalWillEndWarning(for activity: DeviceActivityName) {
        super.intervalWillEndWarning(for: activity)
        BrainLockDeviceActivityCoordinator.applyCurrentShieldState()
    }

    override func intervalDidEnd(for activity: DeviceActivityName) {
        super.intervalDidEnd(for: activity)
        BrainLockDeviceActivityCoordinator.applyCurrentShieldState()
        BrainLockDeviceActivityCoordinator.notifyScheduledRuleDidEnd(for: activity)
    }

    override func intervalDidStart(for activity: DeviceActivityName) {
        super.intervalDidStart(for: activity)
        guard !BrainLockDeviceActivityCoordinator.isTemporaryUnlockActivity(activity) else {
            return
        }

        BrainLockDeviceActivityCoordinator.applyCurrentShieldState()
        BrainLockDeviceActivityCoordinator.notifyScheduledRuleDidStart(for: activity)
    }
}
