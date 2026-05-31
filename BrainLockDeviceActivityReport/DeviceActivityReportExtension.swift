import DeviceActivity
import Foundation
import ManagedSettings
import SwiftUI

private extension DeviceActivityReport.Context {
    static let brainLockUsage = Self("BrainLockUsage")
}

@main
struct BrainLockUsageReportExtension: DeviceActivityReportExtension {
    var body: some DeviceActivityReportScene {
        BrainLockUsageReportScene()
    }
}

struct BrainLockUsageReportScene: DeviceActivityReportScene {
    let context: DeviceActivityReport.Context = .brainLockUsage
    let content: (BrainLockUsageReportConfiguration) -> BrainLockUsageReportView = { configuration in
        BrainLockUsageReportView(configuration: configuration)
    }

    func makeConfiguration(
        representing data: DeviceActivityResults<DeviceActivityData>
    ) async -> BrainLockUsageReportConfiguration {
        var totalDuration: TimeInterval = 0
        var totalPickups = 0
        var totalNotifications = 0
        var appBuckets: [String: BrainLockUsageAppSummary] = [:]

        for await deviceData in data {
            for await segment in deviceData.activitySegments {
                totalDuration += segment.totalActivityDuration
                totalPickups += segment.totalPickupsWithoutApplicationActivity

                for await category in segment.categories {
                    for await application in category.applications {
                        let appName = application.application.localizedDisplayName ?? "App"
                        var summary = appBuckets[appName] ?? BrainLockUsageAppSummary(
                            id: appName,
                            name: appName,
                            duration: 0,
                            pickups: 0,
                            notifications: 0
                        )

                        summary.duration += application.totalActivityDuration
                        summary.pickups += application.numberOfPickups
                        summary.notifications += application.numberOfNotifications
                        appBuckets[appName] = summary
                        totalPickups += application.numberOfPickups
                        totalNotifications += application.numberOfNotifications
                    }
                }
            }
        }

        let topApps = appBuckets.values
            .sorted { lhs, rhs in
                if lhs.duration == rhs.duration {
                    return lhs.pickups > rhs.pickups
                }

                return lhs.duration > rhs.duration
            }
            .prefix(5)

        return BrainLockUsageReportConfiguration(
            totalDuration: totalDuration,
            totalPickups: totalPickups,
            totalNotifications: totalNotifications,
            topApps: Array(topApps)
        )
    }
}

struct BrainLockUsageReportConfiguration: Equatable {
    var totalDuration: TimeInterval
    var totalPickups: Int
    var totalNotifications: Int
    var topApps: [BrainLockUsageAppSummary]
}

struct BrainLockUsageAppSummary: Identifiable, Equatable {
    var id: String
    var name: String
    var duration: TimeInterval
    var pickups: Int
    var notifications: Int
}

struct BrainLockUsageReportView: View {
    let configuration: BrainLockUsageReportConfiguration

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Screen Time")
                        .font(.system(size: 13, weight: .black, design: .rounded))
                        .foregroundStyle(Color.black.opacity(0.42))

                    Text(formatDuration(configuration.totalDuration))
                        .font(.system(size: 30, weight: .black, design: .rounded))
                        .foregroundStyle(.black)
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 4) {
                    Text("\(configuration.totalPickups)")
                        .font(.system(size: 24, weight: .black, design: .rounded))
                        .foregroundStyle(.black)

                    Text("pickups")
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .foregroundStyle(Color.black.opacity(0.45))
                }
            }

            if configuration.topApps.isEmpty {
                Text("No Screen Time usage yet.")
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                    .foregroundStyle(Color.black.opacity(0.45))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.vertical, 18)
            } else {
                VStack(spacing: 8) {
                    ForEach(configuration.topApps) { app in
                        BrainLockUsageAppRow(app: app, maxDuration: configuration.topApps.first?.duration ?? app.duration)
                    }
                }
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(Color.white.opacity(0.70))
        )
    }

    private func formatDuration(_ duration: TimeInterval) -> String {
        let totalMinutes = max(Int(duration / 60), 0)
        let hours = totalMinutes / 60
        let minutes = totalMinutes % 60

        if hours > 0 {
            return "\(hours)h \(minutes)m"
        }

        return "\(minutes)m"
    }
}

private struct BrainLockUsageAppRow: View {
    let app: BrainLockUsageAppSummary
    let maxDuration: TimeInterval

    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            HStack {
                Text(app.name)
                    .font(.system(size: 14, weight: .black, design: .rounded))
                    .foregroundStyle(.black)
                    .lineLimit(1)

                Spacer()

                Text(formatDuration(app.duration))
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .foregroundStyle(Color.black.opacity(0.52))
            }

            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule(style: .continuous)
                        .fill(Color.black.opacity(0.08))

                    Capsule(style: .continuous)
                        .fill(Color(red: 0.31, green: 0.66, blue: 0.96))
                        .frame(width: barWidth(containerWidth: proxy.size.width))
                }
            }
            .frame(height: 6)
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color.white.opacity(0.58))
        )
    }

    private func barWidth(containerWidth: CGFloat) -> CGFloat {
        guard containerWidth.isFinite, containerWidth > 0, maxDuration > 0 else {
            return 12
        }

        let progress = min(max(app.duration / maxDuration, 0), 1)
        return max(containerWidth * CGFloat(progress), 12)
    }

    private func formatDuration(_ duration: TimeInterval) -> String {
        let totalMinutes = max(Int(duration / 60), 0)
        let hours = totalMinutes / 60
        let minutes = totalMinutes % 60

        if hours > 0 {
            return "\(hours)h \(minutes)m"
        }

        return "\(minutes)m"
    }
}
