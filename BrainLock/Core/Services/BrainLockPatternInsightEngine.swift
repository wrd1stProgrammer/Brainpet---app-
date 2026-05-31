import Foundation

enum BrainLockPatternInsightTone: Equatable {
    case recovery
    case warning
    case habit
    case focus
    case neutral
}

struct BrainLockPatternInsight: Identifiable, Equatable {
    let id: String
    let title: String
    let body: String
    let systemImage: String
    let tone: BrainLockPatternInsightTone
    let offenderTarget: BrainLockOffenderTarget?

    init(
        id: String,
        title: String,
        body: String,
        systemImage: String,
        tone: BrainLockPatternInsightTone,
        offenderTarget: BrainLockOffenderTarget? = nil
    ) {
        self.id = id
        self.title = title
        self.body = body
        self.systemImage = systemImage
        self.tone = tone
        self.offenderTarget = offenderTarget
    }
}

private enum BrainLockPatternInsightTextKey {
    case sectionTitle
    case sectionSubtitle
    case generationNote
    case noDataTitle
    case noDataBody
    case lateNightTitle
    case lateNightBody
    case morningTitle
    case morningBody
    case afternoonTitle
    case afternoonBody
    case eveningTitle
    case eveningBody
    case habitTitle
    case habitBody
    case boredomTitle
    case boredomBody
    case stressTitle
    case stressBody
    case workTitle
    case workBody
    case practicalTitle
    case practicalBody
    case rewardTitle
    case rewardBody
    case otherReasonTitle
    case otherReasonBody
    case reboundTitle
    case reboundBody
    case attemptSpikeTitle
    case attemptSpikeBody
    case guardWinsTitle
    case guardWinsBody
    case quietStreakTitle
    case quietStreakBody
    case detoxTitle
    case detoxBody
    case topTemptationTitle
    case topTemptationBody
    case problemAppTitle
    case problemAppBody
    case highCostTitle
    case highCostBody
    case longUnlockTitle
    case longUnlockBody
    case shortUnlockTitle
    case shortUnlockBody
    case weekendRiskTitle
    case weekendRiskBody
}

private struct BrainLockPatternInsightCandidate {
    let priority: Int
    let insight: BrainLockPatternInsight
}

enum BrainLockPatternInsightEngine {
    static func sectionTitle(language: AppLanguage) -> String {
        BrainLockPatternInsightLocalizer(language: language).text(.sectionTitle)
    }

    static func sectionSubtitle(language: AppLanguage) -> String {
        BrainLockPatternInsightLocalizer(language: language).text(.sectionSubtitle)
    }

    static func generationNote(language: AppLanguage) -> String {
        BrainLockPatternInsightLocalizer(language: language).text(.generationNote)
    }

    static func weeklyInsights(
        events: [BrainLockAnalyticsEvent],
        days: [BrainLockDayMetrics],
        topOffenders: [BrainLockOffenderStat],
        language: AppLanguage,
        calendar: Calendar
    ) -> [BrainLockPatternInsight] {
        let localizer = BrainLockPatternInsightLocalizer(language: language)
        let orderedDays = days.sorted { $0.date < $1.date }
        let weeklyEvents = eventsInDisplayedDays(events, days: orderedDays, calendar: calendar)
        let grantedEvents = weeklyEvents.filter { $0.type == .grantedUnlock && $0.grantedMinutes > 0 }
        let blockedEvents = weeklyEvents.filter { $0.type == .blockedAttempt }
        let totalAttempts = orderedDays.reduce(0) { $0 + $1.blockedAttempts }
        let totalUnlocks = orderedDays.reduce(0) { $0 + $1.grantedUnlockCount }
        let totalUnlockedMinutes = orderedDays.reduce(0) { $0 + $1.unlockedMinutes }
        let totalDetoxMinutes = orderedDays.reduce(0) { $0 + $1.detoxMinutes }

        guard totalAttempts + totalUnlocks + totalUnlockedMinutes + totalDetoxMinutes > 0 else {
            return [
                BrainLockPatternInsight(
                    id: "no-data",
                    title: localizer.text(.noDataTitle),
                    body: localizer.text(.noDataBody),
                    systemImage: "sparkle.magnifyingglass",
                    tone: .neutral
                )
            ]
        }

        var candidates: [BrainLockPatternInsightCandidate] = []

        addTimeOfDayInsight(
            to: &candidates,
            events: blockedEvents + grantedEvents,
            localizer: localizer,
            calendar: calendar
        )
        addReasonInsight(to: &candidates, grantedEvents: grantedEvents, localizer: localizer)
        addTrendInsights(to: &candidates, days: orderedDays, localizer: localizer, calendar: calendar)
        addRecoveryInsights(
            to: &candidates,
            days: orderedDays,
            grantedEvents: grantedEvents,
            totalAttempts: totalAttempts,
            totalUnlocks: totalUnlocks,
            totalUnlockedMinutes: totalUnlockedMinutes,
            totalDetoxMinutes: totalDetoxMinutes,
            localizer: localizer
        )
        addOffenderInsight(
            to: &candidates,
            topOffenders: topOffenders,
            totalAttempts: totalAttempts,
            totalUnlockedMinutes: totalUnlockedMinutes,
            localizer: localizer
        )

        let insights = candidates
            .sorted { lhs, rhs in
                if lhs.priority == rhs.priority {
                    return lhs.insight.id < rhs.insight.id
                }
                return lhs.priority > rhs.priority
            }
            .map(\.insight)
            .reduce(into: [BrainLockPatternInsight]()) { result, insight in
                guard !result.contains(where: { $0.id == insight.id }) else { return }
                result.append(insight)
            }
            .prefix(3)
            .map { $0 }

        if insights.isEmpty {
            return [
                BrainLockPatternInsight(
                    id: "not-enough-pattern",
                    title: localizer.text(.noDataTitle),
                    body: localizer.text(.noDataBody),
                    systemImage: "sparkle.magnifyingglass",
                    tone: .neutral
                )
            ]
        }

        return insights
    }

    private static func eventsInDisplayedDays(
        _ events: [BrainLockAnalyticsEvent],
        days: [BrainLockDayMetrics],
        calendar: Calendar
    ) -> [BrainLockAnalyticsEvent] {
        guard let firstDay = days.first?.date, let lastDay = days.last?.date,
              let end = calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: lastDay))
        else {
            return []
        }

        let start = calendar.startOfDay(for: firstDay)
        return events.filter { $0.occurredAt >= start && $0.occurredAt < end }
    }

    private static func addTimeOfDayInsight(
        to candidates: inout [BrainLockPatternInsightCandidate],
        events: [BrainLockAnalyticsEvent],
        localizer: BrainLockPatternInsightLocalizer,
        calendar: Calendar
    ) {
        guard events.count >= 3 else { return }

        var counts: [TimeSegment: Int] = [:]
        for event in events {
            let hour = calendar.component(.hour, from: event.occurredAt)
            counts[TimeSegment(hour: hour), default: 0] += 1
        }

        guard let dominant = counts.max(by: { $0.value < $1.value }) else { return }
        let threshold = max(3, Int(ceil(Double(events.count) * 0.38)))
        guard dominant.value >= threshold else { return }

        let titleKey: BrainLockPatternInsightTextKey
        let bodyKey: BrainLockPatternInsightTextKey
        let icon: String
        switch dominant.key {
        case .lateNight:
            titleKey = .lateNightTitle
            bodyKey = .lateNightBody
            icon = "moon.zzz.fill"
        case .morning:
            titleKey = .morningTitle
            bodyKey = .morningBody
            icon = "sunrise.fill"
        case .afternoon:
            titleKey = .afternoonTitle
            bodyKey = .afternoonBody
            icon = "sun.max.fill"
        case .evening:
            titleKey = .eveningTitle
            bodyKey = .eveningBody
            icon = "moon.fill"
        }

        candidates.append(
            BrainLockPatternInsightCandidate(
                priority: 92,
                insight: BrainLockPatternInsight(
                    id: "time-\(dominant.key.rawValue)",
                    title: localizer.text(titleKey),
                    body: localizer.format(bodyKey, dominant.value),
                    systemImage: icon,
                    tone: .warning
                )
            )
        )
    }

    private static func addReasonInsight(
        to candidates: inout [BrainLockPatternInsightCandidate],
        grantedEvents: [BrainLockAnalyticsEvent],
        localizer: BrainLockPatternInsightLocalizer
    ) {
        let reasonEvents = grantedEvents.compactMap { event -> BrainLockUnlockReason? in
            guard let rawValue = event.unlockReasonRawValue else { return nil }
            return BrainLockUnlockReason(rawValue: rawValue)
        }
        guard reasonEvents.count >= 2 else { return }

        let counts = Dictionary(grouping: reasonEvents, by: { $0 }).mapValues(\.count)
        guard let dominant = counts.max(by: { $0.value < $1.value }), dominant.value >= 2 else { return }

        let titleKey: BrainLockPatternInsightTextKey
        let bodyKey: BrainLockPatternInsightTextKey
        let icon: String
        let tone: BrainLockPatternInsightTone

        switch dominant.key {
        case .habit:
            titleKey = .habitTitle
            bodyKey = .habitBody
            icon = "hand.tap.fill"
            tone = .habit
        case .boredom:
            titleKey = .boredomTitle
            bodyKey = .boredomBody
            icon = "sparkles"
            tone = .habit
        case .emotionalBreak:
            titleKey = .stressTitle
            bodyKey = .stressBody
            icon = "heart.fill"
            tone = .warning
        case .workOrSchool:
            titleKey = .workTitle
            bodyKey = .workBody
            icon = "briefcase.fill"
            tone = .focus
        case .urgentMessage:
            titleKey = .practicalTitle
            bodyKey = .practicalBody
            icon = "message.fill"
            tone = .focus
        case .quickInfo, .navigation:
            titleKey = .practicalTitle
            bodyKey = .practicalBody
            icon = dominant.key.systemImage
            tone = .focus
        case .reward:
            titleKey = .rewardTitle
            bodyKey = .rewardBody
            icon = "gift.fill"
            tone = .habit
        case .other:
            titleKey = .otherReasonTitle
            bodyKey = .otherReasonBody
            icon = "square.and.pencil"
            tone = .neutral
        }

        candidates.append(
            BrainLockPatternInsightCandidate(
                priority: 90,
                insight: BrainLockPatternInsight(
                    id: "reason-\(dominant.key.rawValue)",
                    title: localizer.text(titleKey),
                    body: localizer.format(bodyKey, dominant.value),
                    systemImage: icon,
                    tone: tone
                )
            )
        )
    }

    private static func addTrendInsights(
        to candidates: inout [BrainLockPatternInsightCandidate],
        days: [BrainLockDayMetrics],
        localizer: BrainLockPatternInsightLocalizer,
        calendar: Calendar
    ) {
        guard days.count >= 4 else { return }

        let recent = days.suffix(3)
        let previous = days.dropLast(3).suffix(3)
        let recentMinutes = recent.reduce(0) { $0 + $1.unlockedMinutes }
        let previousMinutes = previous.reduce(0) { $0 + $1.unlockedMinutes }
        if recentMinutes >= previousMinutes + 10 && Double(recentMinutes) >= Double(max(previousMinutes, 1)) * 1.35 {
            candidates.append(
                BrainLockPatternInsightCandidate(
                    priority: 88,
                    insight: BrainLockPatternInsight(
                        id: "unlock-rebound",
                        title: localizer.text(.reboundTitle),
                        body: localizer.format(.reboundBody, recentMinutes - previousMinutes),
                        systemImage: "chart.line.uptrend.xyaxis",
                        tone: .warning
                    )
                )
            )
        }

        let totalAttempts = days.reduce(0) { $0 + $1.blockedAttempts }
        let averageAttempts = Double(totalAttempts) / Double(max(days.count, 1))
        if let peakDay = days.max(by: { $0.blockedAttempts < $1.blockedAttempts }),
           peakDay.blockedAttempts >= max(Int(ceil(averageAttempts * 1.6)), Int(averageAttempts) + 3),
           peakDay.blockedAttempts >= 5 {
            candidates.append(
                BrainLockPatternInsightCandidate(
                    priority: 84,
                    insight: BrainLockPatternInsight(
                        id: "attempt-spike",
                        title: localizer.text(.attemptSpikeTitle),
                        body: localizer.format(.attemptSpikeBody, peakDay.blockedAttempts, weekdayText(for: peakDay.date, calendar: calendar, language: localizer.language)),
                        systemImage: "exclamationmark.triangle.fill",
                        tone: .warning
                    )
                )
            )
        }

        let weekendDays = days.filter { calendar.isDateInWeekend($0.date) }
        let weekdayDays = days.filter { !calendar.isDateInWeekend($0.date) }
        let weekendAverage = averageUnlockedMinutes(for: weekendDays)
        let weekdayAverage = averageUnlockedMinutes(for: weekdayDays)
        if weekendDays.count >= 2, weekdayDays.count >= 2,
           weekendAverage >= weekdayAverage + 12,
           Double(weekendAverage) >= Double(max(weekdayAverage, 1)) * 1.35 {
            candidates.append(
                BrainLockPatternInsightCandidate(
                    priority: 73,
                    insight: BrainLockPatternInsight(
                        id: "weekend-risk",
                        title: localizer.text(.weekendRiskTitle),
                        body: localizer.format(.weekendRiskBody, weekendAverage - weekdayAverage),
                        systemImage: "calendar.badge.clock",
                        tone: .warning
                    )
                )
            )
        }
    }

    private static func addRecoveryInsights(
        to candidates: inout [BrainLockPatternInsightCandidate],
        days: [BrainLockDayMetrics],
        grantedEvents: [BrainLockAnalyticsEvent],
        totalAttempts: Int,
        totalUnlocks: Int,
        totalUnlockedMinutes: Int,
        totalDetoxMinutes: Int,
        localizer: BrainLockPatternInsightLocalizer
    ) {
        let quietStreak = days.reversed().prefix { $0.grantedUnlockCount == 0 && ($0.blockedAttempts > 0 || $0.detoxMinutes > 0) }.count
        if quietStreak >= 2 {
            candidates.append(
                BrainLockPatternInsightCandidate(
                    priority: 96,
                    insight: BrainLockPatternInsight(
                        id: "quiet-streak",
                        title: localizer.text(.quietStreakTitle),
                        body: localizer.format(.quietStreakBody, quietStreak),
                        systemImage: "checkmark.seal.fill",
                        tone: .recovery
                    )
                )
            )
        }

        if totalAttempts >= 5 && (totalUnlocks == 0 || totalAttempts >= max(totalUnlocks * 4, 8)) {
            candidates.append(
                BrainLockPatternInsightCandidate(
                    priority: 86,
                    insight: BrainLockPatternInsight(
                        id: "guard-wins",
                        title: localizer.text(.guardWinsTitle),
                        body: localizer.format(.guardWinsBody, totalAttempts),
                        systemImage: "shield.lefthalf.filled",
                        tone: .recovery
                    )
                )
            )
        }

        if totalDetoxMinutes >= 30 {
            candidates.append(
                BrainLockPatternInsightCandidate(
                    priority: totalUnlockedMinutes <= totalDetoxMinutes ? 82 : 70,
                    insight: BrainLockPatternInsight(
                        id: "detox-payoff",
                        title: localizer.text(.detoxTitle),
                        body: localizer.format(.detoxBody, totalDetoxMinutes),
                        systemImage: "leaf.fill",
                        tone: .recovery
                    )
                )
            )
        }

        let estimatedPenalty = grantedEvents.reduce(0) { $0 + BrainScorePolicy.temporaryUnlockPenalty(for: $1.grantedMinutes) }
        if estimatedPenalty >= 10 {
            candidates.append(
                BrainLockPatternInsightCandidate(
                    priority: 78,
                    insight: BrainLockPatternInsight(
                        id: "high-cost",
                        title: localizer.text(.highCostTitle),
                        body: localizer.format(.highCostBody, estimatedPenalty),
                        systemImage: "bolt.heart.fill",
                        tone: .warning
                    )
                )
            )
        }

        if totalUnlocks >= 2 {
            let averageMinutes = totalUnlockedMinutes / max(totalUnlocks, 1)
            if averageMinutes >= 8 {
                candidates.append(
                    BrainLockPatternInsightCandidate(
                        priority: 76,
                        insight: BrainLockPatternInsight(
                            id: "long-unlocks",
                            title: localizer.text(.longUnlockTitle),
                            body: localizer.format(.longUnlockBody, averageMinutes),
                            systemImage: "clock.badge.exclamationmark.fill",
                            tone: .warning
                        )
                    )
                )
            } else if totalUnlocks >= 4 && averageMinutes <= 3 {
                candidates.append(
                    BrainLockPatternInsightCandidate(
                        priority: 75,
                        insight: BrainLockPatternInsight(
                            id: "short-unlocks",
                            title: localizer.text(.shortUnlockTitle),
                            body: localizer.format(.shortUnlockBody, totalUnlocks),
                            systemImage: "repeat.circle.fill",
                            tone: .habit
                        )
                    )
                )
            }
        }
    }

    private static func addOffenderInsight(
        to candidates: inout [BrainLockPatternInsightCandidate],
        topOffenders: [BrainLockOffenderStat],
        totalAttempts: Int,
        totalUnlockedMinutes: Int,
        localizer: BrainLockPatternInsightLocalizer
    ) {
        guard let topOffender = topOffenders.first else { return }
        let totalWeight = max(totalAttempts + totalUnlockedMinutes, 1)
        let offenderWeight = topOffender.blockedAttempts + topOffender.grantedMinutes
        guard offenderWeight >= 4 && Double(offenderWeight) / Double(totalWeight) >= 0.42 else { return }
        let offenderShare = Int((Double(offenderWeight) / Double(totalWeight) * 100).rounded())

        candidates.append(
            BrainLockPatternInsightCandidate(
                priority: 94,
                insight: BrainLockPatternInsight(
                    id: "problem-app",
                    title: localizer.text(.problemAppTitle),
                    body: localizer.format(.problemAppBody, offenderShare, topOffender.blockedAttempts, topOffender.grantedMinutes),
                    systemImage: "scope",
                    tone: .focus,
                    offenderTarget: topOffender.target
                )
            )
        )
    }

    private static func averageUnlockedMinutes(for days: [BrainLockDayMetrics]) -> Int {
        guard !days.isEmpty else { return 0 }
        return days.reduce(0) { $0 + $1.unlockedMinutes } / days.count
    }

    private static func weekdayText(for date: Date, calendar: Calendar, language: AppLanguage) -> String {
        let formatter = DateFormatter()
        formatter.calendar = calendar
        formatter.locale = language.locale
        formatter.setLocalizedDateFormatFromTemplate("EEE")
        return formatter.string(from: date)
    }
}

private enum TimeSegment: String {
    case lateNight
    case morning
    case afternoon
    case evening

    init(hour: Int) {
        switch hour {
        case 0..<5, 22...23:
            self = .lateNight
        case 5..<11:
            self = .morning
        case 11..<17:
            self = .afternoon
        default:
            self = .evening
        }
    }
}

private struct BrainLockPatternInsightLocalizer {
    let language: AppLanguage

    func text(_ key: BrainLockPatternInsightTextKey) -> String {
        Self.translations[language]?[key]
        ?? Self.translations[.english]?[key]
        ?? ""
    }

    func format(_ key: BrainLockPatternInsightTextKey, _ arguments: CVarArg...) -> String {
        String(format: text(key), locale: language.locale, arguments: arguments)
    }

    private static let translations: [AppLanguage: [BrainLockPatternInsightTextKey: String]] = [
        .english: [
            .sectionTitle: "Pattern insights",
            .sectionSubtitle: "Rule-based reads from your local BrainPet history.",
            .generationNote: "generated at midnight",
            .noDataTitle: "No pattern yet",
            .noDataBody: "After the first few blocked taps, BrainPet will show where you tend to slip.",
            .lateNightTitle: "Late night is the danger zone",
            .lateNightBody: "%d blocked or unlock events clustered after bedtime. A stricter night rule will help most.",
            .morningTitle: "Mornings are fragile",
            .morningBody: "%d events happened before the day settled. Consider a short morning guard.",
            .afternoonTitle: "Afternoon slump detected",
            .afternoonBody: "%d events landed in the afternoon. This looks like an energy dip, not just app choice.",
            .eveningTitle: "Evening drift is showing",
            .eveningBody: "%d events gathered in the evening. Wind-down rules should start before the scroll begins.",
            .habitTitle: "Habit taps are leading",
            .habitBody: "%d unlocks were marked as habit. Add a short delay before granting time.",
            .boredomTitle: "Boredom is opening the door",
            .boredomBody: "%d unlocks came from boredom. A tiny replacement ritual could reduce these.",
            .stressTitle: "Stress breaks are showing up",
            .stressBody: "%d unlocks were stress breaks. Use softer limits here, then tighten repeated opens.",
            .workTitle: "Necessary unlocks are real",
            .workBody: "%d unlocks were for work or school. Put these apps in a separate practical group.",
            .practicalTitle: "Practical opens need a clean lane",
            .practicalBody: "%d unlocks were for messages, info, or navigation. A small exception rule may fit better.",
            .rewardTitle: "Reward scrolls are becoming a pattern",
            .rewardBody: "%d unlocks were rewards. Keep the reward, but make the timer shorter.",
            .otherReasonTitle: "Custom reasons are useful data",
            .otherReasonBody: "%d unlocks used a written reason. Review those notes before changing rules.",
            .reboundTitle: "Recent unlock time jumped",
            .reboundBody: "The last 3 days used %d more minutes than the 3 days before.",
            .attemptSpikeTitle: "One day spiked hard",
            .attemptSpikeBody: "%d blocked taps happened on %@. That day type needs its own rule.",
            .guardWinsTitle: "The shield is doing work",
            .guardWinsBody: "BrainPet caught %d impulses this week. Keep this guard active.",
            .quietStreakTitle: "Quiet streak",
            .quietStreakBody: "%d days in a row without granting extra time. This is the behavior to reinforce.",
            .detoxTitle: "Care time is paying off",
            .detoxBody: "%d detox minutes gave your brain recovery room this week.",
            .topTemptationTitle: "One temptation dominates",
            .topTemptationBody: "Most pressure is coming from one target. Split it into its own stricter rule.",
            .problemAppTitle: "One app is the main problem",
            .problemAppBody: "About %d%% of this week's pressure came from one app or site: %d blocked taps and %d extra minutes. Give it its own stricter rule.",
            .highCostTitle: "Extra time is getting expensive",
            .highCostBody: "Unlocks cost about %d brain points this week. Shorter grants would reduce damage.",
            .longUnlockTitle: "Long unlocks are risky",
            .longUnlockBody: "Average extra time is %d minutes. Try 1-2 minute grants first.",
            .shortUnlockTitle: "Repeated small unlocks",
            .shortUnlockBody: "%d short unlocks suggest checking has become the habit.",
            .weekendRiskTitle: "Weekend rules need attention",
            .weekendRiskBody: "Weekend days averaged %d more open minutes than weekdays."
        ],
        .japanese: [
            .sectionTitle: "パターン分析",
            .sectionSubtitle: "端末内のBrainPet履歴からルールで読み取ります。",
            .generationNote: "毎日0時に生成",
            .noDataTitle: "まだパターンはありません",
            .noDataBody: "数回ブロックされると、BrainPetが崩れやすい場面を表示します。",
            .lateNightTitle: "深夜が危険ゾーンです",
            .lateNightBody: "就寝後に%d件のイベントが集中しています。夜のルールを強めるのが効きます。",
            .morningTitle: "朝が崩れやすいです",
            .morningBody: "朝の早い時間に%d件ありました。短い朝ガードが合いそうです。",
            .afternoonTitle: "午後の落ち込みがあります",
            .afternoonBody: "午後に%d件ありました。アプリよりもエネルギー低下のサインです。",
            .eveningTitle: "夜の流れが出ています",
            .eveningBody: "夜に%d件集まっています。スクロールが始まる前にルールを置きましょう。",
            .habitTitle: "無意識タップが多いです",
            .habitBody: "%d回が習慣として記録されています。許可前に短い待ち時間を入れると効きます。",
            .boredomTitle: "退屈が入口です",
            .boredomBody: "%d回が退屈からでした。小さな代替行動を決めると減らせます。",
            .stressTitle: "ストレス休憩が見えます",
            .stressBody: "%d回がストレス休憩でした。ここは優しく始め、繰り返しだけ強めましょう。",
            .workTitle: "必要な解除もあります",
            .workBody: "%d回が仕事や学校でした。実用アプリは別グループに分けましょう。",
            .practicalTitle: "実用目的は別ルートに",
            .practicalBody: "%d回が連絡、確認、ナビ目的でした。小さな例外ルールが合います。",
            .rewardTitle: "ごほうびスクロールが習慣化しています",
            .rewardBody: "%d回がごほうびでした。ごほうびは残しつつ、時間を短くしましょう。",
            .otherReasonTitle: "自由入力は良いデータです",
            .otherReasonBody: "%d回で理由が入力されました。ルール変更前にメモを見直しましょう。",
            .reboundTitle: "最近の解除時間が増えています",
            .reboundBody: "直近3日はその前の3日より%d分多く使っています。",
            .attemptSpikeTitle: "大きく跳ねた日があります",
            .attemptSpikeBody: "%d回のブロックタップが%@にありました。その曜日専用のルールが必要です。",
            .guardWinsTitle: "シールドが効いています",
            .guardWinsBody: "今週BrainPetは%d回の衝動を止めました。このガードは維持しましょう。",
            .quietStreakTitle: "静かな連続記録",
            .quietStreakBody: "%d日連続で追加時間を許可していません。この行動を強化しましょう。",
            .detoxTitle: "ケア時間が効いています",
            .detoxBody: "今週%d分のデトックスが回復の余白を作りました。",
            .topTemptationTitle: "誘惑が一つに集中しています",
            .topTemptationBody: "圧力の多くが一つの対象から来ています。より強い専用ルールに分けましょう。",
            .problemAppTitle: "問題は一つのアプリに集中",
            .problemAppBody: "今週の圧力の約%d%%が一つのアプリやサイトから来ています。ブロック%d回、追加%d分なので専用ルールにしましょう。",
            .highCostTitle: "追加時間の代償が大きいです",
            .highCostBody: "今週の解除で約%dポイント失っています。短い許可にするとダメージが減ります。",
            .longUnlockTitle: "長い解除は危険です",
            .longUnlockBody: "平均追加時間は%d分です。まず1〜2分許可にしましょう。",
            .shortUnlockTitle: "短い解除の繰り返し",
            .shortUnlockBody: "%d回の短い解除は、確認自体が習慣になっているサインです。",
            .weekendRiskTitle: "週末ルールを見直しましょう",
            .weekendRiskBody: "週末は平日より平均%d分多く開いています。"
        ],
        .korean: [
            .sectionTitle: "패턴 인사이트",
            .sectionSubtitle: "로컬 BrainPet 기록만으로 읽는 룰 기반 분석이에요.",
            .generationNote: "매일 자정에 생성",
            .noDataTitle: "아직 패턴이 없어요",
            .noDataBody: "몇 번 차단되고 나면 BrainPet이 무너지는 순간을 찾아서 보여줄게요.",
            .lateNightTitle: "밤 시간이 위험 구간이에요",
            .lateNightBody: "잠드는 시간대 이후에 %d건이 몰렸어요. 밤 규칙을 더 강하게 두는 게 가장 효과적이에요.",
            .morningTitle: "아침이 흔들리고 있어요",
            .morningBody: "하루가 시작되기 전에 %d건이 있었어요. 짧은 아침 보호 규칙이 잘 맞아요.",
            .afternoonTitle: "오후 슬럼프가 보여요",
            .afternoonBody: "오후에 %d건이 생겼어요. 앱 문제라기보다 에너지가 꺼지는 신호에 가까워요.",
            .eveningTitle: "저녁에 흐름이 풀려요",
            .eveningBody: "저녁에 %d건이 모였어요. 스크롤이 시작되기 전에 규칙을 켜야 해요.",
            .habitTitle: "습관 탭이 가장 앞서요",
            .habitBody: "%d번의 해제가 습관으로 기록됐어요. 허용 전에 짧은 지연을 넣으면 좋아요.",
            .boredomTitle: "심심함이 문을 열고 있어요",
            .boredomBody: "%d번이 심심해서였어요. 아주 작은 대체 행동을 정하면 줄어들 수 있어요.",
            .stressTitle: "기분 전환 해제가 보여요",
            .stressBody: "%d번이 스트레스성 해제였어요. 처음엔 부드럽게, 반복될 때만 더 단단하게 막는 게 좋아요.",
            .workTitle: "필요한 해제도 있어요",
            .workBody: "%d번은 업무나 학교 때문이었어요. 이 앱들은 실사용 그룹으로 따로 빼는 게 좋아요.",
            .practicalTitle: "실용 목적은 별도 통로가 필요해요",
            .practicalBody: "%d번이 연락, 정보 확인, 길찾기였어요. 작은 예외 규칙이 더 자연스러워요.",
            .rewardTitle: "보상 스크롤이 패턴이 되고 있어요",
            .rewardBody: "%d번이 보상성 해제였어요. 보상은 남기되 시간을 더 짧게 잡아보세요.",
            .otherReasonTitle: "직접 입력은 좋은 단서예요",
            .otherReasonBody: "%d번 직접 사유를 적었어요. 규칙을 바꾸기 전에 그 메모를 먼저 보면 좋아요.",
            .reboundTitle: "최근 해제 시간이 튀었어요",
            .reboundBody: "최근 3일이 그 전 3일보다 %d분 더 열렸어요.",
            .attemptSpikeTitle: "유독 많이 흔들린 날이 있어요",
            .attemptSpikeBody: "차단 탭이 %d번 %@에 있었어요. 그 요일 전용 규칙이 필요해요.",
            .guardWinsTitle: "실드가 제대로 일하고 있어요",
            .guardWinsBody: "이번 주 BrainPet이 %d번의 충동을 잡아냈어요. 이 보호는 유지하는 게 좋아요.",
            .quietStreakTitle: "조용한 연속 성공",
            .quietStreakBody: "%d일 연속 추가 시간을 허용하지 않았어요. 이 행동을 강화하면 좋아요.",
            .detoxTitle: "케어 시간이 회복을 만들었어요",
            .detoxBody: "이번 주 %d분의 디톡스가 브레인이 회복할 틈을 만들었어요.",
            .topTemptationTitle: "유혹이 한 곳에 몰려 있어요",
            .topTemptationBody: "대부분의 압력이 한 대상에서 오고 있어요. 더 강한 전용 규칙으로 분리해보세요.",
            .problemAppTitle: "문제는 한 앱에 몰려 있어요",
            .problemAppBody: "이번 주 압력의 약 %d%%가 한 앱/사이트에서 왔어요. 차단 %d번, 추가 시간 %d분이라 전용 규칙이 필요해요.",
            .highCostTitle: "추가 시간이 꽤 비싸졌어요",
            .highCostBody: "이번 주 해제로 약 %d점이 소모됐어요. 더 짧은 허용 시간이 손상을 줄여요.",
            .longUnlockTitle: "긴 해제가 위험해요",
            .longUnlockBody: "평균 추가 시간이 %d분이에요. 먼저 1-2분 허용부터 시도해보세요.",
            .shortUnlockTitle: "짧은 해제가 반복돼요",
            .shortUnlockBody: "%d번의 짧은 해제는 확인 자체가 습관이 됐다는 신호예요.",
            .weekendRiskTitle: "주말 규칙을 손봐야 해요",
            .weekendRiskBody: "주말은 평일보다 평균 %d분 더 많이 열렸어요."
        ],
        .german: [
            .sectionTitle: "Muster",
            .sectionSubtitle: "Regelbasierte Analyse aus deinem lokalen BrainPet-Verlauf.",
            .generationNote: "täglich um Mitternacht",
            .noDataTitle: "Noch kein Muster",
            .noDataBody: "Nach ein paar blockierten Taps zeigt BrainPet, wann du eher nachgibst.",
            .lateNightTitle: "Spät nachts wird es riskant",
            .lateNightBody: "%d Ereignisse lagen nach der Schlafenszeit. Eine strengere Nachtregel hilft am meisten.",
            .morningTitle: "Der Morgen ist fragil",
            .morningBody: "%d Ereignisse kamen früh am Tag. Ein kurzer Morgenschutz passt gut.",
            .afternoonTitle: "Nachmittagstief erkannt",
            .afternoonBody: "%d Ereignisse lagen am Nachmittag. Das wirkt eher wie ein Energietief.",
            .eveningTitle: "Abends driftest du ab",
            .eveningBody: "%d Ereignisse kamen abends. Die Regel sollte vor dem Scrollen starten.",
            .habitTitle: "Gewohnheit führt",
            .habitBody: "%d Freigaben waren Gewohnheit. Eine kurze Verzögerung vor der Freigabe hilft.",
            .boredomTitle: "Langeweile öffnet die Tür",
            .boredomBody: "%d Freigaben kamen aus Langeweile. Ein kleines Ersatzritual kann helfen.",
            .stressTitle: "Stresspausen tauchen auf",
            .stressBody: "%d Freigaben waren Stresspausen. Starte weich und verschärfe nur Wiederholungen.",
            .workTitle: "Notwendige Freigaben sind echt",
            .workBody: "%d Freigaben waren Arbeit oder Schule. Trenne diese Apps in eine praktische Gruppe.",
            .practicalTitle: "Praktische Öffnungen brauchen eine eigene Spur",
            .practicalBody: "%d Freigaben waren Nachrichten, Infos oder Navigation. Eine kleine Ausnahme passt besser.",
            .rewardTitle: "Belohnungs-Scrollen wird ein Muster",
            .rewardBody: "%d Freigaben waren Belohnungen. Behalte die Belohnung, aber kürze den Timer.",
            .otherReasonTitle: "Eigene Gründe sind gute Daten",
            .otherReasonBody: "%d Freigaben hatten einen freien Grund. Lies sie vor Regeländerungen.",
            .reboundTitle: "Freigabezeit steigt zuletzt",
            .reboundBody: "Die letzten 3 Tage hatten %d Minuten mehr als die 3 Tage davor.",
            .attemptSpikeTitle: "Ein Tag stach heraus",
            .attemptSpikeBody: "%d blockierte Taps gab es am %@. Dieser Tag braucht eine eigene Regel.",
            .guardWinsTitle: "Der Schutz wirkt",
            .guardWinsBody: "BrainPet hat diese Woche %d Impulse abgefangen. Lass diesen Schutz aktiv.",
            .quietStreakTitle: "Ruhige Serie",
            .quietStreakBody: "%d Tage in Folge ohne Extra-Zeit. Dieses Verhalten lohnt sich.",
            .detoxTitle: "Care-Zeit zahlt sich aus",
            .detoxBody: "%d Detox-Minuten gaben deinem Gehirn diese Woche Raum.",
            .topTemptationTitle: "Eine Versuchung dominiert",
            .topTemptationBody: "Der meiste Druck kommt von einem Ziel. Trenne es in eine strengere Regel.",
            .problemAppTitle: "Eine App ist das Hauptproblem",
            .problemAppBody: "Etwa %d%% des Drucks kam diese Woche von einer App oder Website: %d blockierte Taps und %d Extraminuten. Gib ihr eine strengere eigene Regel.",
            .highCostTitle: "Extra-Zeit wird teuer",
            .highCostBody: "Freigaben kosteten diese Woche etwa %d Brain-Punkte. Kürzere Freigaben helfen.",
            .longUnlockTitle: "Lange Freigaben sind riskant",
            .longUnlockBody: "Die durchschnittliche Extra-Zeit liegt bei %d Minuten. Versuche zuerst 1-2 Minuten.",
            .shortUnlockTitle: "Viele kleine Freigaben",
            .shortUnlockBody: "%d kurze Freigaben zeigen: Das Prüfen selbst wird zur Gewohnheit.",
            .weekendRiskTitle: "Wochenendregeln brauchen Feinschliff",
            .weekendRiskBody: "Am Wochenende waren es im Schnitt %d Minuten mehr als werktags."
        ],
        .french: [
            .sectionTitle: "Signaux",
            .sectionSubtitle: "Lecture par règles depuis l’historique local BrainPet.",
            .generationNote: "généré à minuit",
            .noDataTitle: "Pas encore de tendance",
            .noDataBody: "Après quelques blocages, BrainPet montrera les moments où tu lâches prise.",
            .lateNightTitle: "La nuit est la zone à risque",
            .lateNightBody: "%d événements se concentrent après l’heure du coucher. Une règle de nuit plus stricte aidera.",
            .morningTitle: "Le matin est fragile",
            .morningBody: "%d événements arrivent tôt. Une courte protection du matin peut suffire.",
            .afternoonTitle: "Creux de l’après-midi",
            .afternoonBody: "%d événements tombent l’après-midi. Ça ressemble à une baisse d’énergie.",
            .eveningTitle: "Le soir dérape",
            .eveningBody: "%d événements arrivent le soir. Lance la règle avant le début du scroll.",
            .habitTitle: "Le réflexe domine",
            .habitBody: "%d déblocages sont notés comme réflexe. Ajoute un court délai avant l’accord.",
            .boredomTitle: "L’ennui ouvre la porte",
            .boredomBody: "%d déblocages viennent de l’ennui. Un mini rituel de remplacement peut aider.",
            .stressTitle: "Les pauses stress apparaissent",
            .stressBody: "%d déblocages sont liés au stress. Garde une limite douce puis durcis les répétitions.",
            .workTitle: "Certains déblocages sont nécessaires",
            .workBody: "%d déblocages concernent travail ou école. Mets ces apps dans un groupe pratique.",
            .practicalTitle: "Les usages utiles méritent une voie claire",
            .practicalBody: "%d déblocages sont messages, infos ou navigation. Une petite exception serait plus juste.",
            .rewardTitle: "Le scroll récompense devient un motif",
            .rewardBody: "%d déblocages sont des récompenses. Garde la récompense, mais raccourcis le minuteur.",
            .otherReasonTitle: "Les raisons libres sont précieuses",
            .otherReasonBody: "%d déblocages ont une raison écrite. Relis-les avant de changer les règles.",
            .reboundTitle: "Le temps débloqué remonte",
            .reboundBody: "Les 3 derniers jours ont ajouté %d minutes par rapport aux 3 précédents.",
            .attemptSpikeTitle: "Une journée a explosé",
            .attemptSpikeBody: "%d taps bloqués ont eu lieu %@. Ce type de journée mérite sa règle.",
            .guardWinsTitle: "Le bouclier travaille",
            .guardWinsBody: "BrainPet a arrêté %d impulsions cette semaine. Garde cette protection.",
            .quietStreakTitle: "Série calme",
            .quietStreakBody: "%d jours de suite sans accorder de temps en plus. C’est à renforcer.",
            .detoxTitle: "Le care paie",
            .detoxBody: "%d minutes de detox ont donné de l’espace à ton cerveau cette semaine.",
            .topTemptationTitle: "Une tentation domine",
            .topTemptationBody: "La pression vient surtout d’une cible. Sépare-la avec une règle plus stricte.",
            .problemAppTitle: "Une app pose le plus problème",
            .problemAppBody: "Environ %d%% de la pression vient cette semaine d’une app ou d’un site : %d taps bloqués et %d minutes en plus. Mets-la dans sa propre règle.",
            .highCostTitle: "Le temps en plus coûte cher",
            .highCostBody: "Les déblocages ont coûté environ %d points cette semaine. Raccourcis les accords.",
            .longUnlockTitle: "Les longs déblocages sont risqués",
            .longUnlockBody: "Le temps extra moyen est de %d minutes. Essaie d’abord 1-2 minutes.",
            .shortUnlockTitle: "Petits déblocages répétés",
            .shortUnlockBody: "%d petits déblocages indiquent que vérifier devient l’habitude.",
            .weekendRiskTitle: "Le week-end doit être réglé",
            .weekendRiskBody: "Le week-end ajoute en moyenne %d minutes de plus que les jours de semaine."
        ],
        .simplifiedChinese: [
            .sectionTitle: "模式洞察",
            .sectionSubtitle: "基于本机 BrainPet 记录的规则分析。",
            .generationNote: "每天午夜生成",
            .noDataTitle: "还没有模式",
            .noDataBody: "出现几次拦截后，BrainPet 会显示你最容易失守的时刻。",
            .lateNightTitle: "深夜是危险区",
            .lateNightBody: "睡前后集中出现了 %d 次事件。更严格的夜间规则最有效。",
            .morningTitle: "早晨容易动摇",
            .morningBody: "早晨出现了 %d 次事件。可以加一个短时早晨保护。",
            .afternoonTitle: "下午低能量信号",
            .afternoonBody: "下午出现了 %d 次事件。这更像是能量下降，而不只是应用问题。",
            .eveningTitle: "晚上开始滑坡",
            .eveningBody: "晚上集中出现了 %d 次事件。规则应在开始刷之前启动。",
            .habitTitle: "习惯点击最多",
            .habitBody: "%d 次解锁被标记为习惯。允许前加一点等待会有帮助。",
            .boredomTitle: "无聊在开门",
            .boredomBody: "%d 次解锁来自无聊。设置一个小替代动作能减少它。",
            .stressTitle: "压力休息正在出现",
            .stressBody: "%d 次解锁是压力休息。先温和限制，再收紧重复打开。",
            .workTitle: "确实有必要解锁",
            .workBody: "%d 次是工作或学习。把这些应用放进单独的实用组。",
            .practicalTitle: "实用打开需要单独通道",
            .practicalBody: "%d 次是联系、查信息或导航。小例外规则会更自然。",
            .rewardTitle: "奖励式刷屏变成模式",
            .rewardBody: "%d 次是奖励。保留奖励，但把计时器调短。",
            .otherReasonTitle: "自定义原因很有价值",
            .otherReasonBody: "%d 次写了原因。改规则前先看看这些记录。",
            .reboundTitle: "最近解锁时间上升",
            .reboundBody: "最近 3 天比之前 3 天多用了 %d 分钟。",
            .attemptSpikeTitle: "有一天明显失控",
            .attemptSpikeBody: "%d 次被拦截点击发生在 %@。那类日子需要单独规则。",
            .guardWinsTitle: "屏障正在发挥作用",
            .guardWinsBody: "本周 BrainPet 抓住了 %d 次冲动。继续保持这个保护。",
            .quietStreakTitle: "安静连续成功",
            .quietStreakBody: "连续 %d 天没有允许额外时间。这值得强化。",
            .detoxTitle: "护理时间正在回报",
            .detoxBody: "本周 %d 分钟 detox 给大脑留出了恢复空间。",
            .topTemptationTitle: "一个诱惑占主导",
            .topTemptationBody: "大部分压力来自一个目标。把它拆成更严格的单独规则。",
            .problemAppTitle: "主要问题集中在一个应用",
            .problemAppBody: "本周约 %d%% 的压力来自一个应用或网站：%d 次拦截、%d 分钟额外时间。建议单独设更严格的规则。",
            .highCostTitle: "额外时间变贵了",
            .highCostBody: "本周解锁大约消耗了 %d 点脑力。更短授权能减少损耗。",
            .longUnlockTitle: "长时间解锁有风险",
            .longUnlockBody: "平均额外时间为 %d 分钟。先试试 1-2 分钟。",
            .shortUnlockTitle: "小解锁反复出现",
            .shortUnlockBody: "%d 次短解锁说明“检查一下”本身成了习惯。",
            .weekendRiskTitle: "周末规则需要调整",
            .weekendRiskBody: "周末平均比工作日多打开 %d 分钟。"
        ],
        .traditionalChinese: [
            .sectionTitle: "模式洞察",
            .sectionSubtitle: "根據本機 BrainPet 紀錄做出的規則分析。",
            .generationNote: "每天午夜產生",
            .noDataTitle: "還沒有模式",
            .noDataBody: "出現幾次攔截後，BrainPet 會顯示你最容易失守的時刻。",
            .lateNightTitle: "深夜是危險區",
            .lateNightBody: "睡前後集中出現了 %d 次事件。更嚴格的夜間規則最有效。",
            .morningTitle: "早晨容易動搖",
            .morningBody: "早晨出現了 %d 次事件。可以加一個短時早晨保護。",
            .afternoonTitle: "下午低能量訊號",
            .afternoonBody: "下午出現了 %d 次事件。這更像是能量下降，而不只是 App 問題。",
            .eveningTitle: "晚上開始滑坡",
            .eveningBody: "晚上集中出現了 %d 次事件。規則應在開始滑之前啟動。",
            .habitTitle: "習慣點擊最多",
            .habitBody: "%d 次解鎖被標記為習慣。允許前加一點等待會有幫助。",
            .boredomTitle: "無聊正在開門",
            .boredomBody: "%d 次解鎖來自無聊。設定一個小替代動作能減少它。",
            .stressTitle: "壓力休息正在出現",
            .stressBody: "%d 次解鎖是壓力休息。先溫和限制，再收緊重複開啟。",
            .workTitle: "確實有必要解鎖",
            .workBody: "%d 次是工作或學校。把這些 App 放進單獨的實用群組。",
            .practicalTitle: "實用開啟需要單獨通道",
            .practicalBody: "%d 次是聯絡、查資訊或導航。小例外規則會更自然。",
            .rewardTitle: "獎勵式滑動變成模式",
            .rewardBody: "%d 次是獎勵。保留獎勵，但把計時器調短。",
            .otherReasonTitle: "自訂原因很有價值",
            .otherReasonBody: "%d 次寫了原因。改規則前先看看這些紀錄。",
            .reboundTitle: "最近解鎖時間上升",
            .reboundBody: "最近 3 天比之前 3 天多用了 %d 分鐘。",
            .attemptSpikeTitle: "有一天明顯失控",
            .attemptSpikeBody: "%d 次被攔截點擊發生在 %@。那類日子需要單獨規則。",
            .guardWinsTitle: "屏障正在發揮作用",
            .guardWinsBody: "本週 BrainPet 抓住了 %d 次衝動。繼續保持這個保護。",
            .quietStreakTitle: "安靜連續成功",
            .quietStreakBody: "連續 %d 天沒有允許額外時間。這值得強化。",
            .detoxTitle: "護理時間正在回報",
            .detoxBody: "本週 %d 分鐘 detox 給大腦留出了恢復空間。",
            .topTemptationTitle: "一個誘惑占主導",
            .topTemptationBody: "大部分壓力來自一個目標。把它拆成更嚴格的單獨規則。",
            .problemAppTitle: "主要問題集中在一個 App",
            .problemAppBody: "本週約 %d%% 的壓力來自一個 App 或網站：%d 次攔截、%d 分鐘額外時間。建議單獨設更嚴格的規則。",
            .highCostTitle: "額外時間變貴了",
            .highCostBody: "本週解鎖大約消耗了 %d 點腦力。更短授權能減少損耗。",
            .longUnlockTitle: "長時間解鎖有風險",
            .longUnlockBody: "平均額外時間為 %d 分鐘。先試試 1-2 分鐘。",
            .shortUnlockTitle: "小解鎖反覆出現",
            .shortUnlockBody: "%d 次短解鎖表示「看一下」本身成了習慣。",
            .weekendRiskTitle: "週末規則需要調整",
            .weekendRiskBody: "週末平均比平日多開啟 %d 分鐘。"
        ],
        .spanish: [
            .sectionTitle: "Patrones",
            .sectionSubtitle: "Lectura por reglas desde tu historial local de BrainPet.",
            .generationNote: "se genera a medianoche",
            .noDataTitle: "Aún no hay patrón",
            .noDataBody: "Tras algunos bloqueos, BrainPet mostrará en qué momentos sueles caer.",
            .lateNightTitle: "La noche es la zona de riesgo",
            .lateNightBody: "%d eventos se concentraron después de dormir. Una regla nocturna más estricta ayudará.",
            .morningTitle: "Las mañanas son frágiles",
            .morningBody: "%d eventos ocurrieron temprano. Prueba una protección corta por la mañana.",
            .afternoonTitle: "Bajón de la tarde",
            .afternoonBody: "%d eventos cayeron por la tarde. Parece una caída de energía.",
            .eveningTitle: "La noche se desordena",
            .eveningBody: "%d eventos llegaron por la noche. La regla debe empezar antes del scroll.",
            .habitTitle: "Gana el toque por hábito",
            .habitBody: "%d desbloqueos fueron por hábito. Añade una pequeña espera antes de permitir.",
            .boredomTitle: "El aburrimiento abre la puerta",
            .boredomBody: "%d desbloqueos vinieron del aburrimiento. Un mini reemplazo puede reducirlos.",
            .stressTitle: "Aparecen pausas por estrés",
            .stressBody: "%d desbloqueos fueron por estrés. Empieza suave y endurece las repeticiones.",
            .workTitle: "Hay desbloqueos necesarios",
            .workBody: "%d desbloqueos fueron trabajo o estudio. Separa esas apps en un grupo práctico.",
            .practicalTitle: "Lo práctico necesita una vía clara",
            .practicalBody: "%d desbloqueos fueron mensajes, información o navegación. Conviene una pequeña excepción.",
            .rewardTitle: "El scroll de recompensa se repite",
            .rewardBody: "%d desbloqueos fueron recompensa. Mantén la recompensa, pero acorta el temporizador.",
            .otherReasonTitle: "Los motivos escritos sirven",
            .otherReasonBody: "%d desbloqueos tuvieron motivo escrito. Revísalos antes de cambiar reglas.",
            .reboundTitle: "Subió el tiempo desbloqueado",
            .reboundBody: "Los últimos 3 días usaron %d minutos más que los 3 anteriores.",
            .attemptSpikeTitle: "Un día se disparó",
            .attemptSpikeBody: "%d toques bloqueados ocurrieron el %@. Ese tipo de día necesita su propia regla.",
            .guardWinsTitle: "El escudo está funcionando",
            .guardWinsBody: "BrainPet frenó %d impulsos esta semana. Mantén esta protección.",
            .quietStreakTitle: "Racha tranquila",
            .quietStreakBody: "%d días seguidos sin conceder tiempo extra. Refuerza ese comportamiento.",
            .detoxTitle: "El tiempo de cuidado paga",
            .detoxBody: "%d minutos de detox dieron margen de recuperación esta semana.",
            .topTemptationTitle: "Una tentación domina",
            .topTemptationBody: "La mayoría de la presión viene de un objetivo. Sepáralo con una regla más estricta.",
            .problemAppTitle: "Una app es el problema principal",
            .problemAppBody: "Cerca del %d%% de la presión de esta semana vino de una app o sitio: %d toques bloqueados y %d minutos extra. Dale su propia regla.",
            .highCostTitle: "El tiempo extra cuesta caro",
            .highCostBody: "Los desbloqueos costaron unos %d puntos esta semana. Permisos más cortos reducen daño.",
            .longUnlockTitle: "Los desbloqueos largos son riesgosos",
            .longUnlockBody: "El tiempo extra medio es de %d minutos. Prueba primero 1-2 minutos.",
            .shortUnlockTitle: "Muchos desbloqueos pequeños",
            .shortUnlockBody: "%d desbloqueos cortos indican que revisar ya es el hábito.",
            .weekendRiskTitle: "El fin de semana necesita reglas",
            .weekendRiskBody: "El fin de semana promedió %d minutos más que entre semana."
        ],
        .portugueseBrazil: [
            .sectionTitle: "Padrões",
            .sectionSubtitle: "Leitura por regras do histórico local do BrainPet.",
            .generationNote: "gerado à meia-noite",
            .noDataTitle: "Ainda sem padrão",
            .noDataBody: "Depois de alguns bloqueios, o BrainPet mostra onde você costuma escorregar.",
            .lateNightTitle: "A madrugada é zona de risco",
            .lateNightBody: "%d eventos se concentraram depois da hora de dormir. Uma regra noturna mais forte ajuda.",
            .morningTitle: "A manhã está frágil",
            .morningBody: "%d eventos apareceram cedo. Uma proteção curta de manhã pode funcionar.",
            .afternoonTitle: "Queda da tarde detectada",
            .afternoonBody: "%d eventos caíram à tarde. Parece mais queda de energia do que escolha de app.",
            .eveningTitle: "A noite está escorregando",
            .eveningBody: "%d eventos vieram à noite. A regra deve começar antes do scroll.",
            .habitTitle: "O toque por hábito lidera",
            .habitBody: "%d desbloqueios foram hábito. Um pequeno atraso antes de liberar ajuda.",
            .boredomTitle: "O tédio está abrindo a porta",
            .boredomBody: "%d desbloqueios vieram do tédio. Um mini ritual substituto pode reduzir isso.",
            .stressTitle: "Pausas por estresse aparecem",
            .stressBody: "%d desbloqueios foram por estresse. Comece leve e aperte só nas repetições.",
            .workTitle: "Alguns desbloqueios são necessários",
            .workBody: "%d desbloqueios foram trabalho ou escola. Separe esses apps em um grupo prático.",
            .practicalTitle: "Usos práticos precisam de caminho limpo",
            .practicalBody: "%d desbloqueios foram mensagens, informação ou navegação. Uma pequena exceção combina melhor.",
            .rewardTitle: "Scroll de recompensa virou padrão",
            .rewardBody: "%d desbloqueios foram recompensa. Mantenha a recompensa, mas reduza o tempo.",
            .otherReasonTitle: "Motivos escritos são bons dados",
            .otherReasonBody: "%d desbloqueios tiveram motivo escrito. Revise antes de mudar regras.",
            .reboundTitle: "O tempo desbloqueado subiu",
            .reboundBody: "Os últimos 3 dias tiveram %d minutos a mais que os 3 anteriores.",
            .attemptSpikeTitle: "Um dia disparou",
            .attemptSpikeBody: "%d toques bloqueados aconteceram em %@. Esse tipo de dia precisa de regra própria.",
            .guardWinsTitle: "O escudo está funcionando",
            .guardWinsBody: "O BrainPet pegou %d impulsos nesta semana. Mantenha essa proteção.",
            .quietStreakTitle: "Sequência tranquila",
            .quietStreakBody: "%d dias seguidos sem liberar tempo extra. Vale reforçar esse comportamento.",
            .detoxTitle: "O tempo de cuidado está rendendo",
            .detoxBody: "%d minutos de detox deram espaço de recuperação nesta semana.",
            .topTemptationTitle: "Uma tentação domina",
            .topTemptationBody: "A maior parte da pressão vem de um alvo. Separe com uma regra mais rígida.",
            .problemAppTitle: "Um app é o principal problema",
            .problemAppBody: "Cerca de %d%% da pressão desta semana veio de um app ou site: %d bloqueios e %d min extras. Dê a ele uma regra própria mais rígida.",
            .highCostTitle: "Tempo extra está ficando caro",
            .highCostBody: "Os desbloqueios custaram cerca de %d pontos nesta semana. Liberações curtas reduzem o dano.",
            .longUnlockTitle: "Desbloqueios longos são arriscados",
            .longUnlockBody: "O tempo extra médio é de %d minutos. Teste 1-2 minutos primeiro.",
            .shortUnlockTitle: "Pequenos desbloqueios repetidos",
            .shortUnlockBody: "%d desbloqueios curtos indicam que checar virou o hábito.",
            .weekendRiskTitle: "O fim de semana precisa de ajuste",
            .weekendRiskBody: "O fim de semana teve média de %d minutos a mais que dias úteis."
        ]
    ]
}
