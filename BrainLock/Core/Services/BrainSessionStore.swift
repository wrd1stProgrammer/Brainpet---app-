import Foundation
import ManagedSettings
import SwiftUI
import WidgetKit

struct BrainScoreChange: Equatable {
    let scoreBefore: Int
    let scoreAfter: Int

    var delta: Int {
        scoreAfter - scoreBefore
    }
}

enum BrainScorePolicy {
    static let initialScore = 88

    static func temporaryUnlockPenalty(for minutes: Int) -> Int {
        switch minutes {
        case ...0:
            return 0
        case 1:
            return 1
        case 2:
            return 2
        case 3...5:
            return 3
        case 6...15:
            return 7
        default:
            return min(22, 12 + Int(ceil(Double(minutes - 15) / 15.0)) * 4)
        }
    }

    static func detoxReward(
        elapsedMinutes: Int,
        isLegendaryMode: Bool,
        completedPlannedDuration: Bool,
        blockScopeRawValue: String?
    ) -> Int {
        guard elapsedMinutes >= 5 else { return 0 }

        let baseReward = isLegendaryMode ? elapsedMinutes / 4 : elapsedMinutes / 5
        let completionBonus = completedPlannedDuration ? 3 : 0
        let allAppsBonus = blockScopeRawValue == DetoxBlockScope.allApps.rawValue ? 2 : 0
        let milestoneBonus = elapsedMinutes >= 15 ? min(elapsedMinutes / 30 + 1, 3) : 0
        let cap = isLegendaryMode ? 22 : 18

        return min(max(baseReward + completionBonus + allAppsBonus + milestoneBonus, 1), cap)
    }

    static func dailyRecoveryReward(for metrics: BrainLockDashboardMetrics) -> Int {
        dailyRecoveryReward(
            grantedUnlockCount: metrics.grantedUnlockCount,
            blockedAttempts: metrics.blockedAttempts,
            detoxMinutes: metrics.detoxMinutes,
            unlockedMinutes: metrics.unlockedMinutes
        )
    }

    static func dailyRecoveryReward(for metrics: BrainLockDayMetrics) -> Int {
        dailyRecoveryReward(
            grantedUnlockCount: metrics.grantedUnlockCount,
            blockedAttempts: metrics.blockedAttempts,
            detoxMinutes: metrics.detoxMinutes,
            unlockedMinutes: metrics.unlockedMinutes
        )
    }

    private static func dailyRecoveryReward(
        grantedUnlockCount: Int,
        blockedAttempts: Int,
        detoxMinutes: Int,
        unlockedMinutes: Int
    ) -> Int {
        guard grantedUnlockCount > 0 || blockedAttempts > 0 || detoxMinutes > 0 else {
            return 0
        }

        let multiplier: Double
        if unlockedMinutes <= 5 {
            multiplier = 1.0
        } else if unlockedMinutes <= 15 {
            multiplier = 0.5
        } else {
            multiplier = 0.0
        }

        let basePoints: Int
        if grantedUnlockCount == 0 && blockedAttempts == 0 {
            basePoints = 5
        } else if blockedAttempts >= 9 {
            basePoints = 2
        } else if blockedAttempts >= 4 {
            basePoints = 3
        } else {
            basePoints = 4
        }

        let detoxBonusPoints = detoxMinutes >= 60 ? 1 : 0

        let totalReward = Double(basePoints + detoxBonusPoints) * multiplier
        return min(max(Int(round(totalReward)), 0), 7)
    }
}

enum BrainLockDemoMode: String, CaseIterable, Identifiable {
    case off
    case healthy
    case steady
    case drained

    var id: String { rawValue }

    static var current: BrainLockDemoMode {
        BrainLockDemoMode(
            rawValue: BrainLockSharedValues.defaults.string(forKey: BrainLockSharedValues.demoModeKey) ?? ""
        ) ?? .off
    }

    var healthScore: Int? {
        switch self {
        case .off:
            return nil
        case .healthy:
            return 95
        case .steady:
            return 85
        case .drained:
            return 10
        }
    }

    var isEnabled: Bool {
        self != .off
    }
}

@MainActor
final class BrainSessionStore: ObservableObject {
    static let shared = BrainSessionStore()

    @Published private(set) var healthScore: Int {
        didSet {
            guard healthScore != oldValue else { return }
            BrainLockSharedValues.defaults.set(healthScore, forKey: BrainLockSharedValues.healthScoreKey)
            WidgetCenter.shared.reloadTimelines(ofKind: "BrainLockWidget")
        }
    }

    private init() {
        BrainLockSharedValues.migrateLegacyDefaultsIfNeeded()

        let storedScore = BrainLockSharedValues.defaults.object(forKey: BrainLockSharedValues.healthScoreKey) as? Int
        healthScore = BrainSessionStore.clampedScore(storedScore ?? BrainScorePolicy.initialScore)
        if storedScore == nil {
            BrainLockSharedValues.defaults.set(healthScore, forKey: BrainLockSharedValues.healthScoreKey)
            WidgetCenter.shared.reloadTimelines(ofKind: "BrainLockWidget")
        }
    }

    var healthProgress: Double {
        let rawValue = Double(healthScore) / 100.0
        guard rawValue.isFinite else { return 0 }
        return min(max(rawValue, 0), 1)
    }

    func refreshSharedState() {
        let storedScore = BrainLockSharedValues.defaults.object(forKey: BrainLockSharedValues.healthScoreKey) as? Int
        let refreshedScore = BrainSessionStore.clampedScore(storedScore ?? healthScore)

        guard refreshedScore != healthScore else { return }
        healthScore = refreshedScore
    }

    @discardableResult
    func applyHealthPenalty(for minutes: Int) -> BrainScoreChange {
        let scoreBefore = healthScore
        let penalty = BrainScorePolicy.temporaryUnlockPenalty(for: minutes)

        healthScore = BrainSessionStore.clampedScore(healthScore - penalty)
        return BrainScoreChange(scoreBefore: scoreBefore, scoreAfter: healthScore)
    }

    @discardableResult
    func applyDetoxReward(
        for elapsedMinutes: Int,
        isLegendaryMode: Bool,
        completedPlannedDuration: Bool = false,
        sessionID: UUID? = nil,
        blockScopeRawValue: String? = nil
    ) -> BrainScoreChange? {
        guard elapsedMinutes > 0 else { return nil }
        if let sessionID, BrainLockAnalyticsStore.shared.hasDetoxCompletion(sessionID: sessionID) {
            return nil
        }

        let scoreBefore = healthScore
        let reward = BrainScorePolicy.detoxReward(
            elapsedMinutes: elapsedMinutes,
            isLegendaryMode: isLegendaryMode,
            completedPlannedDuration: completedPlannedDuration,
            blockScopeRawValue: blockScopeRawValue
        )
        guard reward > 0 else { return nil }

        healthScore = BrainSessionStore.clampedScore(healthScore + reward)
        BrainLockAnalyticsStore.shared.recordDetoxCompletion(
            minutes: elapsedMinutes,
            healthScoreBefore: scoreBefore,
            resultingHealthScore: healthScore,
            detoxSessionID: sessionID,
            detoxIsLegendaryMode: isLegendaryMode,
            detoxBlockScopeRawValue: blockScopeRawValue
        )
        return BrainScoreChange(scoreBefore: scoreBefore, scoreAfter: healthScore)
    }

    @discardableResult
    func applyDailyRecoveryIfNeeded(
        referenceDate: Date = .now,
        analyticsStore providedAnalyticsStore: BrainLockAnalyticsStore? = nil
    ) -> BrainScoreChange? {
        let analyticsStore = providedAnalyticsStore ?? BrainLockAnalyticsStore.shared
        let calendar = Calendar.autoupdatingCurrent
        let todayStart = calendar.startOfDay(for: referenceDate)
        guard let yesterdayStart = calendar.date(byAdding: .day, value: -1, to: todayStart) else { return nil }

        let lastRecoveredDay = BrainLockSharedValues.defaults.object(
            forKey: BrainLockSharedValues.lastDailyRecoveryDayKey
        ) as? Date
        let firstDayToProcess: Date

        if let lastRecoveredDay,
           let nextDay = calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: lastRecoveredDay)) {
            guard nextDay <= yesterdayStart else { return nil }
            firstDayToProcess = nextDay
        } else {
            firstDayToProcess = yesterdayStart
        }

        guard firstDayToProcess <= yesterdayStart else { return nil }

        let totalScoreBefore = healthScore
        var day = firstDayToProcess
        while day <= yesterdayStart {
            let metrics = analyticsStore.dayMetrics(for: day)
            let reward = BrainScorePolicy.dailyRecoveryReward(for: metrics)

            if reward > 0 {
                let scoreBefore = healthScore
                healthScore = BrainSessionStore.clampedScore(healthScore + reward)
                analyticsStore.recordDailyRecovery(
                    occurredAt: day,
                    healthScoreBefore: scoreBefore,
                    resultingHealthScore: healthScore
                )
            }

            guard let nextDay = calendar.date(byAdding: .day, value: 1, to: day) else { break }
            day = nextDay
        }

        BrainLockSharedValues.defaults.set(yesterdayStart, forKey: BrainLockSharedValues.lastDailyRecoveryDayKey)
        guard healthScore > totalScoreBefore else { return nil }
        return BrainScoreChange(scoreBefore: totalScoreBefore, scoreAfter: healthScore)
    }

    private static func clampedScore(_ value: Int) -> Int {
        min(max(value, 0), 100)
    }

    /// Sets the initial health score based on the brain stage selected during onboarding.
    /// Each stage maps to the **top** of its score range so the pet starts at its best within
    /// the chosen band.
    func setInitialScore(forBrainStage stage: Int) {
        let score: Int
        switch stage {
        case 1:
            score = 100
        case 2:
            score = 89
        case 3:
            score = 74
        case 4:
            score = 59
        case 5:
            score = 44
        case 6:
            score = 29
        default:
            score = 14
        }
        healthScore = BrainSessionStore.clampedScore(score)
    }
}

enum BrainLockAnalyticsEventType: String, Codable {
    case blockedAttempt
    case grantedUnlock
    case detoxCompleted
    case dailyRecovery
}

struct BrainLockAnalyticsEvent: Identifiable, Codable, Equatable {
    let id: UUID
    let type: BrainLockAnalyticsEventType
    let occurredAt: Date
    let grantedMinutes: Int
    let detoxMinutes: Int
    let healthScoreBefore: Int?
    let resultingHealthScore: Int?
    let detoxSessionID: UUID?
    let detoxIsLegendaryMode: Bool?
    let detoxBlockScopeRawValue: String?
    let unlockReasonRawValue: String?
    let unlockReasonNote: String?
    let applicationTokens: Set<ApplicationToken>
    let categoryTokens: Set<ActivityCategoryToken>
    let webDomainTokens: Set<WebDomainToken>

    init(
        id: UUID = UUID(),
        type: BrainLockAnalyticsEventType,
        occurredAt: Date = .now,
        grantedMinutes: Int = 0,
        detoxMinutes: Int = 0,
        healthScoreBefore: Int? = nil,
        resultingHealthScore: Int? = nil,
        detoxSessionID: UUID? = nil,
        detoxIsLegendaryMode: Bool? = nil,
        detoxBlockScopeRawValue: String? = nil,
        unlockReasonRawValue: String? = nil,
        unlockReasonNote: String? = nil,
        applicationTokens: Set<ApplicationToken> = [],
        categoryTokens: Set<ActivityCategoryToken> = [],
        webDomainTokens: Set<WebDomainToken> = []
    ) {
        self.id = id
        self.type = type
        self.occurredAt = occurredAt
        self.grantedMinutes = grantedMinutes
        self.detoxMinutes = detoxMinutes
        self.healthScoreBefore = healthScoreBefore
        self.resultingHealthScore = resultingHealthScore
        self.detoxSessionID = detoxSessionID
        self.detoxIsLegendaryMode = detoxIsLegendaryMode
        self.detoxBlockScopeRawValue = detoxBlockScopeRawValue
        self.unlockReasonRawValue = unlockReasonRawValue
        self.unlockReasonNote = unlockReasonNote
        self.applicationTokens = applicationTokens
        self.categoryTokens = categoryTokens
        self.webDomainTokens = webDomainTokens
    }
}

enum BrainLockOffenderTarget: Hashable {
    case application(ApplicationToken)
    case category(ActivityCategoryToken)
    case webDomain(WebDomainToken)
}

struct BrainLockOffenderStat: Identifiable, Hashable {
    let target: BrainLockOffenderTarget
    let grantedMinutes: Int
    let blockedAttempts: Int

    var id: String {
        switch target {
        case .application(let token):
            return "app-\(stableTokenString(for: token))"
        case .category(let token):
            return "category-\(stableTokenString(for: token))"
        case .webDomain(let token):
            return "web-\(stableTokenString(for: token))"
        }
    }

    private func stableTokenString<T: Encodable>(for token: T) -> String {
        let data = (try? JSONEncoder().encode(token)) ?? Data()
        return data.base64EncodedString()
    }
}

struct BrainLockDashboardMetrics {
    let blockedAttempts: Int
    let grantedUnlockCount: Int
    let unlockedMinutes: Int
    let detoxMinutes: Int
    let topOffenders: [BrainLockOffenderStat]
}

struct BrainLockDayMetrics: Identifiable {
    let date: Date
    let blockedAttempts: Int
    let grantedUnlockCount: Int
    let unlockedMinutes: Int
    let detoxMinutes: Int
    let healthScore: Int?

    var id: Date { date }

    var netRotMinutes: Int {
        max(unlockedMinutes - detoxMinutes, 0)
    }
}

struct BrainLockMonthMetrics {
    let monthStart: Date
    let dayMetrics: [BrainLockDayMetrics]
    let totalRotMinutes: Int
    let averageDailyRotMinutes: Int
    let worstDay: BrainLockDayMetrics?
    let biggestOffender: BrainLockOffenderStat?
}

@MainActor
final class BrainLockAnalyticsStore: ObservableObject {
    static let shared = BrainLockAnalyticsStore()

    @Published private(set) var events: [BrainLockAnalyticsEvent]

    private let defaults = BrainLockSharedValues.defaults

    private static let analyticsEventsKey = "brainlock.analytics.events"
    private static let maxStoredEvents = 1_200

    private init() {
        BrainLockSharedValues.migrateLegacyDefaultsIfNeeded()
        events = Self.loadEvents(from: BrainLockSharedValues.defaults)
    }

    var todayMetrics: BrainLockDashboardMetrics {
        dashboardMetrics(for: .now)
    }

    func refreshSharedState() {
        let refreshedEvents = Self.loadEvents(from: defaults)
        guard refreshedEvents != events else { return }
        events = refreshedEvents
    }

    func recordGrantedUnlock(
        minutes: Int,
        request: BrainLockPendingUnlockRequest,
        unlockReason: BrainLockUnlockReason? = nil,
        unlockReasonNote: String? = nil,
        healthScoreBefore: Int? = nil,
        resultingHealthScore: Int? = nil
    ) {
        guard minutes > 0, request.hasAnyTargets else { return }
        let sanitizedReasonNote = unlockReasonNote?
            .components(separatedBy: .newlines)
            .joined(separator: " ")
            .replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression)
            .trimmingCharacters(in: .whitespacesAndNewlines)
        let storedReasonNote = sanitizedReasonNote.map { String($0.prefix(120)) }.flatMap { $0.isEmpty ? nil : $0 }

        append(
            BrainLockAnalyticsEvent(
                type: .grantedUnlock,
                grantedMinutes: minutes,
                healthScoreBefore: healthScoreBefore,
                resultingHealthScore: resultingHealthScore,
                unlockReasonRawValue: unlockReason?.rawValue,
                unlockReasonNote: storedReasonNote,
                applicationTokens: request.applicationTokens,
                categoryTokens: request.categoryTokens,
                webDomainTokens: request.webDomainTokens
            )
        )
    }

    func recordDetoxCompletion(
        minutes: Int,
        healthScoreBefore: Int? = nil,
        resultingHealthScore: Int? = nil,
        detoxSessionID: UUID? = nil,
        detoxIsLegendaryMode: Bool? = nil,
        detoxBlockScopeRawValue: String? = nil
    ) {
        guard minutes > 0 else { return }
        if let detoxSessionID, hasDetoxCompletion(sessionID: detoxSessionID) {
            return
        }

        append(
            BrainLockAnalyticsEvent(
                type: .detoxCompleted,
                detoxMinutes: minutes,
                healthScoreBefore: healthScoreBefore,
                resultingHealthScore: resultingHealthScore,
                detoxSessionID: detoxSessionID,
                detoxIsLegendaryMode: detoxIsLegendaryMode,
                detoxBlockScopeRawValue: detoxBlockScopeRawValue
            )
        )
    }

    func recordDailyRecovery(
        occurredAt: Date,
        healthScoreBefore: Int,
        resultingHealthScore: Int
    ) {
        guard resultingHealthScore > healthScoreBefore else { return }

        append(
            BrainLockAnalyticsEvent(
                type: .dailyRecovery,
                occurredAt: occurredAt,
                healthScoreBefore: healthScoreBefore,
                resultingHealthScore: resultingHealthScore
            )
        )
    }

    func hasDetoxCompletion(sessionID: UUID) -> Bool {
        events.contains { event in
            event.type == .detoxCompleted && event.detoxSessionID == sessionID
        }
    }

    func dashboardMetrics(for date: Date) -> BrainLockDashboardMetrics {
        if BrainLockDemoMode.current.isEnabled {
            return Self.demoDashboardMetrics(for: date)
        }

        let dayEvents = events(inDayOf: date)
        let offenders = aggregateOffenders(from: dayEvents)

        return BrainLockDashboardMetrics(
            blockedAttempts: dayEvents.filter { $0.type == .blockedAttempt }.count,
            grantedUnlockCount: dayEvents.filter { $0.type == .grantedUnlock }.count,
            unlockedMinutes: dayEvents.reduce(0) { $0 + $1.grantedMinutes },
            detoxMinutes: dayEvents.reduce(0) { $0 + $1.detoxMinutes },
            topOffenders: offenders
        )
    }

    func healthScoreDeltaComparedToPreviousDay(for date: Date, currentScore: Int) -> Int? {
        switch BrainLockDemoMode.current {
        case .off:
            break
        case .healthy:
            return 7
        case .steady:
            return 3
        case .drained:
            return -18
        }

        let calendar = Calendar.autoupdatingCurrent
        let dayStart = calendar.startOfDay(for: date)
        guard let nextDayStart = calendar.date(byAdding: .day, value: 1, to: dayStart) else { return nil }

        let selectedScore: Int
        if calendar.isDateInToday(dayStart) {
            selectedScore = currentScore
        } else if let historicalScore = latestHealthScore(before: nextDayStart) {
            selectedScore = historicalScore
        } else {
            return nil
        }

        guard let previousScore = latestHealthScore(before: dayStart) else {
            return 0
        }
        return selectedScore - previousScore
    }

    func dayMetrics(for date: Date) -> BrainLockDayMetrics {
        if BrainLockDemoMode.current.isEnabled {
            return Self.demoDayMetrics(for: date)
        }

        let calendar = Calendar.autoupdatingCurrent
        let dayStart = calendar.startOfDay(for: date)
        let dayEvents = events(inDayOf: date)
        return BrainLockDayMetrics(
            date: dayStart,
            blockedAttempts: dayEvents.filter { $0.type == .blockedAttempt }.count,
            grantedUnlockCount: dayEvents.filter { $0.type == .grantedUnlock }.count,
            unlockedMinutes: dayEvents.reduce(0) { $0 + $1.grantedMinutes },
            detoxMinutes: dayEvents.reduce(0) { $0 + $1.detoxMinutes },
            healthScore: healthScoreForDay(startingAt: dayStart, calendar: calendar)
        )
    }

    func monthMetrics(for monthDate: Date) -> BrainLockMonthMetrics {
        if BrainLockDemoMode.current.isEnabled {
            return Self.demoMonthMetrics(for: monthDate)
        }

        let calendar = Calendar.autoupdatingCurrent
        let monthStart = calendar.date(from: calendar.dateComponents([.year, .month], from: monthDate)) ?? monthDate
        guard let monthInterval = calendar.dateInterval(of: .month, for: monthStart) else {
            return BrainLockMonthMetrics(
                monthStart: monthStart,
                dayMetrics: [],
                totalRotMinutes: 0,
                averageDailyRotMinutes: 0,
                worstDay: nil,
                biggestOffender: nil
            )
        }

        let monthEvents = events.filter { monthInterval.contains($0.occurredAt) }
        let dayMetrics = buildDayMetrics(for: monthStart, monthInterval: monthInterval, events: monthEvents)
        let totalRotMinutes = dayMetrics.reduce(0) { $0 + $1.netRotMinutes }
        let averageDailyRotMinutes = totalRotMinutes / max(dayDivisor(for: monthStart, interval: monthInterval, calendar: calendar), 1)
        let worstDay = dayMetrics.filter { $0.netRotMinutes > 0 }.max { lhs, rhs in
            if lhs.netRotMinutes == rhs.netRotMinutes {
                return lhs.date < rhs.date
            }
            return lhs.netRotMinutes < rhs.netRotMinutes
        }

        return BrainLockMonthMetrics(
            monthStart: monthStart,
            dayMetrics: dayMetrics,
            totalRotMinutes: totalRotMinutes,
            averageDailyRotMinutes: averageDailyRotMinutes,
            worstDay: worstDay,
            biggestOffender: aggregateOffenders(from: monthEvents).first
        )
    }

    private func append(_ event: BrainLockAnalyticsEvent) {
        var updatedEvents = Self.loadEvents(from: defaults)
        updatedEvents.append(event)

        if updatedEvents.count > Self.maxStoredEvents {
            updatedEvents.removeFirst(updatedEvents.count - Self.maxStoredEvents)
        }

        Self.save(updatedEvents, to: defaults)
        events = updatedEvents
        SupabaseSyncStore.shared.scheduleSync(reason: .analytics)
    }

    private func events(inDayOf date: Date) -> [BrainLockAnalyticsEvent] {
        let calendar = Calendar.autoupdatingCurrent
        return events.filter { calendar.isDate($0.occurredAt, inSameDayAs: date) }
    }

    private func buildDayMetrics(
        for monthStart: Date,
        monthInterval: DateInterval,
        events: [BrainLockAnalyticsEvent]
    ) -> [BrainLockDayMetrics] {
        let calendar = Calendar.autoupdatingCurrent
        let groupedEvents = Dictionary(grouping: events) { calendar.startOfDay(for: $0.occurredAt) }
        let dayCount = calendar.range(of: .day, in: .month, for: monthStart)?.count ?? 0

        guard dayCount > 0 else { return [] }

        return (0..<dayCount).compactMap { index in
            guard let dayDate = calendar.date(byAdding: .day, value: index, to: monthStart), monthInterval.contains(dayDate) else {
                return nil
            }

            let dayStart = calendar.startOfDay(for: dayDate)
            let dayEvents = groupedEvents[dayStart] ?? []
            return BrainLockDayMetrics(
                date: dayStart,
                blockedAttempts: dayEvents.filter { $0.type == .blockedAttempt }.count,
                grantedUnlockCount: dayEvents.filter { $0.type == .grantedUnlock }.count,
                unlockedMinutes: dayEvents.reduce(0) { $0 + $1.grantedMinutes },
                detoxMinutes: dayEvents.reduce(0) { $0 + $1.detoxMinutes },
                healthScore: healthScoreForDay(startingAt: dayStart, calendar: calendar)
            )
        }
    }

    private func dayDivisor(for monthStart: Date, interval: DateInterval, calendar: Calendar) -> Int {
        guard calendar.isDate(monthStart, equalTo: .now, toGranularity: .month) else {
            return calendar.range(of: .day, in: .month, for: monthStart)?.count ?? 1
        }

        return calendar.component(.day, from: .now)
    }

    private func aggregateOffenders(from events: [BrainLockAnalyticsEvent]) -> [BrainLockOffenderStat] {
        struct AggregateValue {
            var grantedMinutes = 0
            var blockedAttempts = 0
        }

        var aggregates: [BrainLockOffenderTarget: AggregateValue] = [:]

        for event in events {
            let blockedAttemptIncrement = event.type == .blockedAttempt ? 1 : 0

            for token in event.applicationTokens {
                let key = BrainLockOffenderTarget.application(token)
                var value = aggregates[key] ?? AggregateValue()
                value.grantedMinutes += event.grantedMinutes
                value.blockedAttempts += blockedAttemptIncrement
                aggregates[key] = value
            }

            for token in event.categoryTokens {
                let key = BrainLockOffenderTarget.category(token)
                var value = aggregates[key] ?? AggregateValue()
                value.grantedMinutes += event.grantedMinutes
                value.blockedAttempts += blockedAttemptIncrement
                aggregates[key] = value
            }

            for token in event.webDomainTokens {
                let key = BrainLockOffenderTarget.webDomain(token)
                var value = aggregates[key] ?? AggregateValue()
                value.grantedMinutes += event.grantedMinutes
                value.blockedAttempts += blockedAttemptIncrement
                aggregates[key] = value
            }
        }

        return aggregates
            .map { target, value in
                BrainLockOffenderStat(
                    target: target,
                    grantedMinutes: value.grantedMinutes,
                    blockedAttempts: value.blockedAttempts
                )
            }
            .sorted { lhs, rhs in
                if lhs.grantedMinutes == rhs.grantedMinutes {
                    if lhs.blockedAttempts == rhs.blockedAttempts {
                        return lhs.id < rhs.id
                    }

                    return lhs.blockedAttempts > rhs.blockedAttempts
                }

                return lhs.grantedMinutes > rhs.grantedMinutes
            }
    }

    private func latestHealthScore(before date: Date) -> Int? {
        events
            .filter { $0.occurredAt < date }
            .compactMap { event -> (Date, Int)? in
                guard let score = event.resultingHealthScore else { return nil }
                return (event.occurredAt, score)
            }
            .max { lhs, rhs in lhs.0 < rhs.0 }?
            .1
    }

    private func healthScoreForDay(startingAt dayStart: Date, calendar: Calendar) -> Int? {
        let todayStart = calendar.startOfDay(for: .now)
        guard dayStart <= todayStart else {
            return nil
        }

        if calendar.isDateInToday(dayStart) {
            return BrainSessionStore.shared.healthScore
        }

        guard let nextDayStart = calendar.date(byAdding: .day, value: 1, to: dayStart) else {
            return nil
        }

        return latestHealthScore(before: nextDayStart)
    }

    private static func loadEvents(from defaults: UserDefaults) -> [BrainLockAnalyticsEvent] {
        guard
            let data = defaults.data(forKey: analyticsEventsKey),
            let storedEvents = try? JSONDecoder().decode([BrainLockAnalyticsEvent].self, from: data)
        else {
            return []
        }

        return storedEvents.sorted { $0.occurredAt < $1.occurredAt }
    }

    private static func save(_ events: [BrainLockAnalyticsEvent], to defaults: UserDefaults) {
        guard let encoded = try? JSONEncoder().encode(events) else { return }
        defaults.set(encoded, forKey: analyticsEventsKey)
    }

    private static func demoDashboardMetrics(for date: Date) -> BrainLockDashboardMetrics {
        let metrics = demoDayMetrics(for: date)
        let mode = BrainLockDemoMode.current
        let todayBlockedAttempts: Int
        let todayUnlockedMinutes: Int

        switch mode {
        case .off, .healthy, .drained:
            todayBlockedAttempts = 177
            todayUnlockedMinutes = 317
        case .steady:
            todayBlockedAttempts = 142
            todayUnlockedMinutes = 168
        }

        return BrainLockDashboardMetrics(
            blockedAttempts: Calendar.autoupdatingCurrent.isDateInToday(date) ? todayBlockedAttempts : metrics.blockedAttempts,
            grantedUnlockCount: metrics.grantedUnlockCount,
            unlockedMinutes: Calendar.autoupdatingCurrent.isDateInToday(date) ? todayUnlockedMinutes : metrics.unlockedMinutes,
            detoxMinutes: metrics.detoxMinutes,
            topOffenders: []
        )
    }

    private static func demoDayMetrics(for date: Date) -> BrainLockDayMetrics {
        let calendar = Calendar.autoupdatingCurrent
        let dayStart = calendar.startOfDay(for: date)
        let todayStart = calendar.startOfDay(for: .now)
        let dayOffset = calendar.dateComponents([.day], from: dayStart, to: todayStart).day ?? 0
        let mode = BrainLockDemoMode.current

        if calendar.isDateInToday(dayStart) {
            let todayScore: Int?
            let todayUnlocks: Int
            let todayUnlockedMinutes: Int
            let todayDetoxMinutes: Int

            switch mode {
            case .off:
                todayScore = mode.healthScore
                todayUnlocks = 28
                todayUnlockedMinutes = 317
                todayDetoxMinutes = 0
            case .healthy:
                todayScore = 88
                todayUnlocks = 28
                todayUnlockedMinutes = 317
                todayDetoxMinutes = 58
            case .steady:
                todayScore = 85
                todayUnlocks = 13
                todayUnlockedMinutes = 168
                todayDetoxMinutes = 36
            case .drained:
                todayScore = mode.healthScore
                todayUnlocks = 28
                todayUnlockedMinutes = 317
                todayDetoxMinutes = 0
            }

            return BrainLockDayMetrics(
                date: dayStart,
                blockedAttempts: mode == .steady ? 142 : 177,
                grantedUnlockCount: todayUnlocks,
                unlockedMinutes: todayUnlockedMinutes,
                detoxMinutes: todayDetoxMinutes,
                healthScore: todayScore
            )
        }

        let healthyMinutes = [42, 28, 63, 35, 76, 24, 51]
        let steadyMinutes = [84, 112, 73, 128, 96, 65, 101]
        let drainedMinutes = [255, 372, 318, 284, 426, 339, 301]
        let guardedTaps = [132, 98, 145, 118, 166, 87, 154]
        let steadyGuardedTaps = [92, 126, 84, 138, 101, 74, 116]
        let unlocks = [9, 6, 12, 8, 15, 5, 10]
        let steadyUnlocks = [7, 11, 6, 12, 9, 5, 10]
        let healthyScores = [86, 78, 90, 72, 84, 67, 54]
        let steadyScores = [82, 84, 86, 81, 85, 88, 83]
        let drainedScores = [14, 22, 9, 31, 18, 27, 12]
        let index = abs(dayOffset) % healthyMinutes.count
        let unlockedMinutes: Int
        let blockedAttempts: Int
        let grantedUnlockCount: Int
        let detoxMinutes: Int
        let healthScore: Int?

        switch mode {
        case .off, .healthy:
            unlockedMinutes = healthyMinutes[index]
            blockedAttempts = guardedTaps[index]
            grantedUnlockCount = unlocks[index]
            detoxMinutes = [24, 32, 18, 45, 21, 55, 28][index]
            healthScore = healthyScores[index]
        case .steady:
            unlockedMinutes = steadyMinutes[index]
            blockedAttempts = steadyGuardedTaps[index]
            grantedUnlockCount = steadyUnlocks[index]
            detoxMinutes = [18, 24, 20, 16, 22, 31, 19][index]
            healthScore = steadyScores[index]
        case .drained:
            unlockedMinutes = drainedMinutes[index]
            blockedAttempts = guardedTaps[index]
            grantedUnlockCount = unlocks[index]
            detoxMinutes = [0, 0, 12, 0, 0, 8, 0][index]
            healthScore = drainedScores[index]
        }

        return BrainLockDayMetrics(
            date: dayStart,
            blockedAttempts: blockedAttempts,
            grantedUnlockCount: grantedUnlockCount,
            unlockedMinutes: unlockedMinutes,
            detoxMinutes: detoxMinutes,
            healthScore: healthScore
        )
    }

    private static func demoMonthMetrics(for monthDate: Date) -> BrainLockMonthMetrics {
        let calendar = Calendar.autoupdatingCurrent
        let monthStart = calendar.date(from: calendar.dateComponents([.year, .month], from: monthDate)) ?? monthDate
        let dayCount = calendar.range(of: .day, in: .month, for: monthStart)?.count ?? 0
        let days = (0..<dayCount).compactMap { index -> BrainLockDayMetrics? in
            guard let day = calendar.date(byAdding: .day, value: index, to: monthStart) else { return nil }
            return demoDayMetrics(for: day)
        }
        let totalRotMinutes = days.reduce(0) { $0 + $1.netRotMinutes }
        let averageDailyRotMinutes = totalRotMinutes / max(dayDivisorStatic(for: monthStart, calendar: calendar), 1)
        let worstDay = days.filter { $0.netRotMinutes > 0 }.max { lhs, rhs in
            if lhs.netRotMinutes == rhs.netRotMinutes {
                return lhs.date < rhs.date
            }
            return lhs.netRotMinutes < rhs.netRotMinutes
        }

        return BrainLockMonthMetrics(
            monthStart: monthStart,
            dayMetrics: days,
            totalRotMinutes: totalRotMinutes,
            averageDailyRotMinutes: averageDailyRotMinutes,
            worstDay: worstDay,
            biggestOffender: nil
        )
    }

    private static func dayDivisorStatic(for monthStart: Date, calendar: Calendar) -> Int {
        guard calendar.isDate(monthStart, equalTo: .now, toGranularity: .month) else {
            return calendar.range(of: .day, in: .month, for: monthStart)?.count ?? 1
        }

        return calendar.component(.day, from: .now)
    }
}
