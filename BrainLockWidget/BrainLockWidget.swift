import SwiftUI
import WidgetKit

private let appGroupIdentifier = "group.com.brainlock.app.shared"
private let healthScoreKey = "brain_health_score"
private let demoModeKey = "brainlock_demo_mode"
private let widgetCareStateKey = "detox_mode_widget_care_state"
private let widgetCareIsActiveKey = "detox_mode_widget_care_is_active"
private let widgetCareStartedAtKey = "detox_mode_widget_care_started_at"
private let widgetCareEndsAtKey = "detox_mode_widget_care_ends_at"
private let widgetCareDurationMinutesKey = "detox_mode_widget_care_duration_minutes"
private let widgetCareLegendaryModeKey = "detox_mode_widget_care_is_legendary_mode"
private let activeDetoxSessionKey = "detox_mode_active_session"
private let legacyDetoxSessionKey = "detox_mode_session"

struct BrainPetEntry: TimelineEntry {
    let date: Date
    let score: Int
    let stage: BrainStage
    let detoxState: WidgetDetoxState?
}

struct WidgetDetoxState: Codable, Equatable {
    let startedAt: Date
    let endsAt: Date?
    let durationMinutes: Int?
    let isLegendaryMode: Bool

    func isActive(at date: Date) -> Bool {
        endsAt.map { $0 > date } ?? true
    }
}

struct BrainStage {
    let index: Int
    let assetName: String
    let statusName: String
    let tint: Color

    static func from(score rawScore: Int) -> BrainStage {
        let score = min(max(rawScore, 0), 100)
        let index: Int
        switch score {
        case 90...:
            index = 1
        case 75...89:
            index = 2
        case 60...74:
            index = 3
        case 45...59:
            index = 4
        case 30...44:
            index = 5
        case 15...29:
            index = 6
        default:
            index = 7
        }
        let statuses = [
            1: ("Glowing", Color(red: 0.44, green: 0.77, blue: 0.48)),
            2: ("Content", Color(red: 0.38, green: 0.72, blue: 0.58)),
            3: ("Sleepy", Color(red: 0.94, green: 0.78, blue: 0.28)),
            4: ("Restless", Color(red: 0.97, green: 0.61, blue: 0.30)),
            5: ("Wilted", Color(red: 0.93, green: 0.43, blue: 0.38)),
            6: ("Fragile", Color(red: 0.86, green: 0.33, blue: 0.50)),
            7: ("Hibernating", Color(red: 0.68, green: 0.19, blue: 0.32))
        ]
        let status = statuses[index] ?? statuses[1]!

        return BrainStage(
            index: index,
            assetName: "BrainStage\(index)",
            statusName: status.0,
            tint: status.1
        )
    }
}

struct BrainPetProvider: TimelineProvider {
    func placeholder(in context: Context) -> BrainPetEntry {
        BrainPetEntry(date: .now, score: 72, stage: .from(score: 72), detoxState: nil)
    }

    func getSnapshot(in context: Context, completion: @escaping (BrainPetEntry) -> Void) {
        completion(makeEntry())
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<BrainPetEntry>) -> Void) {
        let now = Date()
        let entry = makeEntry(date: now)
        if let detoxState = entry.detoxState {
            if let endsAt = detoxState.endsAt, endsAt > now {
                let clearedEntry = makeEntry(date: endsAt.addingTimeInterval(1))
                completion(Timeline(entries: [entry, clearedEntry], policy: .after(endsAt.addingTimeInterval(5))))
            } else {
                let refreshDate = Calendar.current.date(byAdding: .minute, value: 5, to: now) ?? now
                completion(Timeline(entries: [entry], policy: .after(refreshDate)))
            }
        } else {
            let refreshDate = Calendar.current.date(byAdding: .minute, value: 5, to: entry.date) ?? entry.date
            completion(Timeline(entries: [entry], policy: .after(refreshDate)))
        }
    }

    private func makeEntry(date: Date = .now) -> BrainPetEntry {
        let defaults = UserDefaults(suiteName: appGroupIdentifier)
        let score = displayedScore(from: defaults)
        return BrainPetEntry(
            date: date,
            score: min(max(score, 0), 100),
            stage: .from(score: score),
            detoxState: activeDetoxState(from: defaults, now: date)
        )
    }

    private func activeDetoxState(from defaults: UserDefaults?, now: Date) -> WidgetDetoxState? {
        if let primitiveState = activePrimitiveDetoxState(from: defaults, now: now) {
            return primitiveState
        }

        guard
            let sessionData = defaults?.data(forKey: widgetCareStateKey) ??
                defaults?.data(forKey: activeDetoxSessionKey) ??
                defaults?.data(forKey: legacyDetoxSessionKey),
            let session = try? JSONDecoder().decode(WidgetDetoxState.self, from: sessionData),
            session.isActive(at: now)
        else {
            return nil
        }

        return session
    }

    private func activePrimitiveDetoxState(from defaults: UserDefaults?, now: Date) -> WidgetDetoxState? {
        guard
            let defaults,
            defaults.bool(forKey: widgetCareIsActiveKey)
        else {
            return nil
        }

        let startedAtTimestamp = defaults.double(forKey: widgetCareStartedAtKey)
        guard startedAtTimestamp > 0 else { return nil }

        let endsAtTimestamp = defaults.double(forKey: widgetCareEndsAtKey)
        let endsAt = endsAtTimestamp > 0 ? Date(timeIntervalSince1970: endsAtTimestamp) : nil
        let durationMinutes = defaults.integer(forKey: widgetCareDurationMinutesKey)
        let state = WidgetDetoxState(
            startedAt: Date(timeIntervalSince1970: startedAtTimestamp),
            endsAt: endsAt,
            durationMinutes: durationMinutes > 0 ? durationMinutes : nil,
            isLegendaryMode: defaults.bool(forKey: widgetCareLegendaryModeKey)
        )

        return state.isActive(at: now) ? state : nil
    }

    private func displayedScore(from defaults: UserDefaults?) -> Int {
        switch defaults?.string(forKey: demoModeKey) {
        case "healthy":
            return 95
        case "steady":
            return 85
        case "drained":
            return 10
        default:
            return readScore(from: defaults?.object(forKey: healthScoreKey))
        }
    }

    private func readScore(from value: Any?) -> Int {
        switch value {
        case let score as Int:
            score
        case let score as Double:
            Int(score.rounded())
        case let score as Float:
            Int(score.rounded())
        case let score as String:
            Int(score) ?? 0
        default:
            88
        }
    }
}

struct BrainLockWidgetEntryView: View {
    let entry: BrainPetEntry

    var body: some View {
        Group {
            if let detoxState = entry.detoxState {
                WidgetDetoxContent(detoxState: detoxState)
            } else {
                WidgetHealthContent(entry: entry)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(.vertical, 8)
        .padding(.horizontal, 8)
        .redacted(reason: [])
        .unredacted()
        .privacySensitive(false)
        .containerBackground(for: .widget) {
            widgetBackground
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityLabel)
    }

    @ViewBuilder
    private var widgetBackground: some View {
        if entry.detoxState != nil {
            LinearGradient(
                colors: [
                    Color(red: 1.00, green: 0.98, blue: 0.92),
                    Color(red: 0.97, green: 0.93, blue: 0.84)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
        } else {
            Color(red: 1.00, green: 0.98, blue: 0.88)
        }
    }

    private var accessibilityLabel: String {
        if let detoxState = entry.detoxState {
            return WidgetLocalizedText.careAccessibility(isLegendary: detoxState.isLegendaryMode)
        }

        return "Brain health score \(entry.score), \(entry.stage.statusName)"
    }
}

private struct WidgetHealthContent: View {
    let entry: BrainPetEntry

    var body: some View {
        VStack(spacing: 3) {
            Spacer(minLength: 0)

            WidgetBrainStageImage(assetName: entry.stage.assetName, tint: entry.stage.tint)
                .frame(width: 168, height: 112)
                .scaleEffect(1.25)
                .padding(.top, -5)
                .padding(.bottom, -8)
                .unredacted()

            Text("\(entry.score)")
                .font(.system(size: 30, weight: .black, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(Color(red: 0.10, green: 0.10, blue: 0.10))
                .lineLimit(1)
                .minimumScaleFactor(0.75)
                .unredacted()

            WidgetHealthGauge(progress: Double(entry.score) / 100.0, tint: entry.stage.tint)
                .padding(.horizontal, 12)
                .padding(.top, 1)
                .accessibilityHidden(true)
                .unredacted()

            Spacer(minLength: 2)
        }
    }
}

private struct WidgetDetoxContent: View {
    let detoxState: WidgetDetoxState
    private let careTint = Color(red: 0.57, green: 0.30, blue: 0.82)

    var body: some View {
        VStack(spacing: 2) {
            Spacer(minLength: 0)

            WidgetBrainStageImage(assetName: "DetoxTab", tint: careTint)
                .frame(width: 132, height: 86)
                .scaleEffect(1.04)
                .padding(.top, -2)
                .padding(.bottom, -5)
                .unredacted()

            Group {
                if let endsAt = detoxState.endsAt {
                    Text(endsAt, style: .timer)
                } else {
                    Text(detoxState.startedAt, style: .timer)
                }
            }
            .font(.system(size: 31, weight: .black, design: .rounded))
            .monospacedDigit()
            .foregroundStyle(careTint)
            .lineLimit(1)
            .minimumScaleFactor(0.62)
            .contentTransition(.numericText())
            .unredacted()

            Text(WidgetLocalizedText.careStatus(isLegendary: detoxState.isLegendaryMode))
                .font(.system(size: 10, weight: .black, design: .rounded))
                .foregroundStyle(careTint.opacity(0.72))
                .lineLimit(1)
                .minimumScaleFactor(0.72)
                .padding(.top, -1)

            Spacer(minLength: 0)
        }
    }
}

private struct WidgetBrainStageImage: View {
    let assetName: String
    let tint: Color

    var body: some View {
        Image(assetName, bundle: .main)
            .renderingMode(.original)
            .resizable()
            .interpolation(.high)
            .scaledToFit()
            .shadow(color: tint.opacity(0.22), radius: 4, y: 2)
            .accessibilityHidden(true)
            .unredacted()
    }
}

private struct WidgetHealthGauge: View {
    let progress: Double
    let tint: Color

    var body: some View {
        GeometryReader { proxy in
            let clampedProgress = min(max(progress, 0), 1)
            let fillWidth = max(proxy.size.width * CGFloat(clampedProgress), 18)

            ZStack(alignment: .leading) {
                Capsule(style: .continuous)
                    .fill(Color.black.opacity(0.10))
                    .frame(height: 8)
                    .overlay(
                        Capsule(style: .continuous)
                            .stroke(Color.white.opacity(0.82), lineWidth: 1)
                    )

                Capsule(style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [
                                tint.opacity(0.88),
                                tint,
                                Color.white.opacity(0.42)
                            ],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(width: fillWidth, height: 8)
                    .shadow(color: tint.opacity(0.30), radius: 8, y: 2)

                Circle()
                    .fill(Color.white)
                    .frame(width: 14, height: 14)
                    .overlay(
                        Circle()
                            .stroke(tint.opacity(0.75), lineWidth: 2)
                    )
                    .shadow(color: tint.opacity(0.28), radius: 7, y: 2)
                    .offset(x: max(fillWidth - 7, 0))
                    .opacity(clampedProgress > 0.02 ? 1 : 0)
            }
        }
        .frame(height: 14)
    }
}

@main
struct BrainLockWidget: Widget {
    let kind = "BrainLockWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: BrainPetProvider()) { entry in
            BrainLockWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("BrainPet")
        .description("Keep your BrainPet health score visible.")
        .supportedFamilies([.systemSmall])
        .contentMarginsDisabled()
    }
}

#Preview(as: .systemSmall) {
    BrainLockWidget()
} timeline: {
    BrainPetEntry(date: .now, score: 72, stage: .from(score: 72), detoxState: nil)
    BrainPetEntry(
        date: .now,
        score: 72,
        stage: .from(score: 72),
        detoxState: WidgetDetoxState(
            startedAt: .now,
            endsAt: Calendar.current.date(byAdding: .minute, value: 30, to: .now),
            durationMinutes: 30,
            isLegendaryMode: false
        )
    )
}

private enum WidgetLocalizedText {
    static func careStatus(isLegendary: Bool) -> String {
        switch languageCode {
        case "ko":
            return isLegendary ? "깊은 케어 중" : "케어 중"
        case "ja":
            return isLegendary ? "深いケア中" : "ケア中"
        case "de":
            return isLegendary ? "Tiefe Pflege" : "Pflege"
        case "fr":
            return isLegendary ? "Soin profond" : "En soin"
        case "zh":
            return isLegendary ? "深度护理中" : "护理中"
        case "es":
            return isLegendary ? "Cuidado profundo" : "Cuidando"
        case "pt":
            return isLegendary ? "Cuidado profundo" : "Cuidando"
        default:
            return isLegendary ? "Deep care" : "Caring"
        }
    }

    static func careAccessibility(isLegendary: Bool) -> String {
        switch languageCode {
        case "ko":
            return isLegendary ? "BrainPet 깊은 케어가 진행 중입니다." : "BrainPet 케어 시간이 남아 있습니다."
        case "ja":
            return isLegendary ? "BrainPetの深いケア中です。" : "BrainPetのケア時間が残っています。"
        case "de":
            return isLegendary ? "BrainPet ist in tiefer Pflege." : "BrainPet Pflegezeit läuft."
        case "fr":
            return isLegendary ? "Soin profond de BrainPet en cours." : "Temps de soin BrainPet restant."
        case "zh":
            return isLegendary ? "BrainPet 正在深度护理。" : "BrainPet 护理时间仍在进行。"
        case "es":
            return isLegendary ? "Cuidado profundo de BrainPet en curso." : "Tiempo de cuidado de BrainPet en curso."
        case "pt":
            return isLegendary ? "Cuidado profundo do BrainPet em andamento." : "Tempo de cuidado do BrainPet em andamento."
        default:
            return isLegendary ? "BrainPet deep care is active." : "BrainPet care time is active."
        }
    }

    private static var languageCode: String {
        Locale.current.language.languageCode?.identifier ?? "en"
    }
}
