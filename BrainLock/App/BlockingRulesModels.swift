import Foundation
import SwiftUI

struct BlockingRulesScreenModel {
    var title: String
    var subtitle: String?
    var activeRule: BlockingRuleHighlight?
    var presetsSectionTitle: String
    var presetsSectionSubtitle: String?
    var presets: [BlockingRulePreset]
    var rulesSectionTitle: String
    var rulesSectionSubtitle: String?
    var addRuleButtonTitle: String
    var rules: [BlockingRuleSummary]
    var emptyState: BlockingRulesEmptyState?
    var footnote: String?

    init(
        title: String = "Blocking rules",
        subtitle: String? = nil,
        activeRule: BlockingRuleHighlight? = nil,
        presetsSectionTitle: String = "Quick setup",
        presetsSectionSubtitle: String? = nil,
        presets: [BlockingRulePreset] = [],
        rulesSectionTitle: String = "All rules",
        rulesSectionSubtitle: String? = nil,
        addRuleButtonTitle: String = "Add rule",
        rules: [BlockingRuleSummary] = [],
        emptyState: BlockingRulesEmptyState? = nil,
        footnote: String? = nil
    ) {
        self.title = title
        self.subtitle = subtitle
        self.activeRule = activeRule
        self.presetsSectionTitle = presetsSectionTitle
        self.presetsSectionSubtitle = presetsSectionSubtitle
        self.presets = presets
        self.rulesSectionTitle = rulesSectionTitle
        self.rulesSectionSubtitle = rulesSectionSubtitle
        self.addRuleButtonTitle = addRuleButtonTitle
        self.rules = rules
        self.emptyState = emptyState
        self.footnote = footnote
    }
}

struct BlockingRulesEmptyState {
    var title: String
    var message: String
    var actionTitle: String?
}

struct BlockingRuleHighlight: Identifiable {
    let id: UUID
    var eyebrow: String
    var title: String
    var subtitle: String
    var icon: String
    var accent: Color
    var status: BlockingRuleStatusBadge
    var isEnabled: Bool
    var highlightFacts: [BlockingRuleFact]
    var detailFacts: [BlockingRuleFact]
    var primaryActionTitle: String

    init(
        id: UUID = UUID(),
        eyebrow: String,
        title: String,
        subtitle: String,
        icon: String,
        accent: Color,
        status: BlockingRuleStatusBadge,
        isEnabled: Bool,
        highlightFacts: [BlockingRuleFact] = [],
        detailFacts: [BlockingRuleFact] = [],
        primaryActionTitle: String = "Edit rule"
    ) {
        self.id = id
        self.eyebrow = eyebrow
        self.title = title
        self.subtitle = subtitle
        self.icon = icon
        self.accent = accent
        self.status = status
        self.isEnabled = isEnabled
        self.highlightFacts = highlightFacts
        self.detailFacts = detailFacts
        self.primaryActionTitle = primaryActionTitle
    }
}

struct BlockingRulePreset: Identifiable {
    let id: UUID
    var title: String
    var subtitle: String
    var detail: String
    var icon: String
    var accent: Color
    var badgeText: String?
    var draftTemplate: BlockingRuleDraft

    init(
        id: UUID = UUID(),
        title: String,
        subtitle: String,
        detail: String,
        icon: String,
        accent: Color,
        badgeText: String? = nil,
        draftTemplate: BlockingRuleDraft
    ) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.detail = detail
        self.icon = icon
        self.accent = accent
        self.badgeText = badgeText
        self.draftTemplate = draftTemplate
    }
}

struct BlockingRuleSummary: Identifiable {
    let id: UUID
    var title: String
    var subtitle: String
    var scheduleSummary: String
    var targetsSummary: String
    var icon: String
    var accent: Color
    var status: BlockingRuleStatusBadge
    var isEnabled: Bool

    init(
        id: UUID = UUID(),
        title: String,
        subtitle: String,
        scheduleSummary: String,
        targetsSummary: String,
        icon: String,
        accent: Color,
        status: BlockingRuleStatusBadge,
        isEnabled: Bool
    ) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.scheduleSummary = scheduleSummary
        self.targetsSummary = targetsSummary
        self.icon = icon
        self.accent = accent
        self.status = status
        self.isEnabled = isEnabled
    }
}

struct BlockingRuleFact: Identifiable {
    let id: UUID
    var title: String
    var value: String
    var icon: String?

    init(id: UUID = UUID(), title: String, value: String, icon: String? = nil) {
        self.id = id
        self.title = title
        self.value = value
        self.icon = icon
    }
}

struct BlockingRuleStatusBadge {
    var text: String
    var tone: BlockingRuleStatusTone
}

enum BlockingRuleStatusTone {
    case live
    case scheduled
    case paused
    case attention
    case neutral
}

enum BlockingRuleScope: String, CaseIterable, Identifiable {
    case apps
    case categories
    case websites
    case mixed

    var id: String { rawValue }

    var title: String {
        switch self {
        case .apps:
            return "Apps"
        case .categories:
            return "Categories"
        case .websites:
            return "Websites"
        case .mixed:
            return "Mixed"
        }
    }

    var symbolName: String {
        switch self {
        case .apps:
            return "app.fill"
        case .categories:
            return "square.grid.2x2.fill"
        case .websites:
            return "globe"
        case .mixed:
            return "shield.lefthalf.filled"
        }
    }
}

struct BlockingRuleEditorConfiguration {
    var title: String
    var subtitle: String?
    var primaryActionTitle: String
    var secondaryActionTitle: String?
    var destructiveActionTitle: String?

    init(
        title: String,
        subtitle: String? = nil,
        primaryActionTitle: String = "Save rule",
        secondaryActionTitle: String? = nil,
        destructiveActionTitle: String? = nil
    ) {
        self.title = title
        self.subtitle = subtitle
        self.primaryActionTitle = primaryActionTitle
        self.secondaryActionTitle = secondaryActionTitle
        self.destructiveActionTitle = destructiveActionTitle
    }
}

struct BlockingRuleDraft {
    var title: String
    var notes: String
    var symbolName: String
    var tintHex: String
    var scope: BlockingRuleScope
    var isEnabled: Bool
    var allowTemporaryUnlocks: Bool
    var sendStartReminder: Bool
    var selectedAppsSummary: String
    var selectedCategoriesSummary: String
    var selectedWebsitesSummary: String
    var shieldMessage: String
    var schedule: BlockingRuleScheduleDraft

    init(
        title: String = "",
        notes: String = "",
        symbolName: String = "shield.lefthalf.filled",
        tintHex: String = "#4A7CFF",
        scope: BlockingRuleScope = .mixed,
        isEnabled: Bool = true,
        allowTemporaryUnlocks: Bool = true,
        sendStartReminder: Bool = false,
        selectedAppsSummary: String = "No apps selected",
        selectedCategoriesSummary: String = "No categories selected",
        selectedWebsitesSummary: String = "No websites selected",
        shieldMessage: String = "",
        schedule: BlockingRuleScheduleDraft = .init()
    ) {
        self.title = title
        self.notes = notes
        self.symbolName = symbolName
        self.tintHex = tintHex
        self.scope = scope
        self.isEnabled = isEnabled
        self.allowTemporaryUnlocks = allowTemporaryUnlocks
        self.sendStartReminder = sendStartReminder
        self.selectedAppsSummary = selectedAppsSummary
        self.selectedCategoriesSummary = selectedCategoriesSummary
        self.selectedWebsitesSummary = selectedWebsitesSummary
        self.shieldMessage = shieldMessage
        self.schedule = schedule
    }
}

struct BlockingRuleScheduleDraft {
    var mode: BlockingRuleScheduleMode
    var weekdays: Set<BlockingRuleWeekday>
    var startTime: Date
    var endTime: Date

    init(
        mode: BlockingRuleScheduleMode = .alwaysOn,
        weekdays: Set<BlockingRuleWeekday> = Set(BlockingRuleWeekday.allCases),
        startTime: Date = Calendar.current.date(from: DateComponents(hour: 22, minute: 0)) ?? .now,
        endTime: Date = Calendar.current.date(from: DateComponents(hour: 7, minute: 0)) ?? .now
    ) {
        self.mode = mode
        self.weekdays = weekdays
        self.startTime = startTime
        self.endTime = endTime
    }
}

enum BlockingRuleScheduleMode: String, CaseIterable, Identifiable {
    case alwaysOn
    case timeWindow
    case manualOnly

    var id: String { rawValue }

    var title: String {
        switch self {
        case .alwaysOn:
            return "Always on"
        case .timeWindow:
            return "Scheduled"
        case .manualOnly:
            return "Manual"
        }
    }

    var subtitle: String {
        switch self {
        case .alwaysOn:
            return "Starts as soon as the rule is enabled."
        case .timeWindow:
            return "Only blocks during selected days and hours."
        case .manualOnly:
            return "Ready to use, but starts only when toggled on."
        }
    }
}

enum BlockingRuleWeekday: Int, CaseIterable, Identifiable, Hashable {
    case monday
    case tuesday
    case wednesday
    case thursday
    case friday
    case saturday
    case sunday

    var id: Int { rawValue }

    var shortTitle: String {
        switch self {
        case .monday:
            return "M"
        case .tuesday:
            return "T"
        case .wednesday:
            return "W"
        case .thursday:
            return "T"
        case .friday:
            return "F"
        case .saturday:
            return "S"
        case .sunday:
            return "S"
        }
    }

    var displayTitle: String {
        switch self {
        case .monday:
            return "Monday"
        case .tuesday:
            return "Tuesday"
        case .wednesday:
            return "Wednesday"
        case .thursday:
            return "Thursday"
        case .friday:
            return "Friday"
        case .saturday:
            return "Saturday"
        case .sunday:
            return "Sunday"
        }
    }
}

extension BlockingRulesScreenModel {
    static let preview = BlockingRulesScreenModel(
        title: "Blocking rules",
        subtitle: "Keep one rule live, store the rest as fast presets, and edit everything from a sheet.",
        activeRule: .sleepShieldPreview,
        presetsSectionTitle: "Quick setup",
        presetsSectionSubtitle: "Start from templates and tweak details later.",
        presets: [
            .studySprintPreview,
            .sleepModePreview,
            .socialDetoxPreview
        ],
        rulesSectionTitle: "All rules",
        rulesSectionSubtitle: "Tap any row to adjust schedule, targets, or messaging.",
        addRuleButtonTitle: "New rule",
        rules: [
            .focusHoursPreview,
            .weekendResetPreview,
            .mutedMorningsPreview
        ],
        emptyState: BlockingRulesEmptyState(
            title: "No saved rules yet",
            message: "Create your first rule or start from a preset to populate this list.",
            actionTitle: "Create first rule"
        ),
        footnote: "These components are standalone so they can be embedded in a tab, sheet, or split view without assuming navigation."
    )
}

extension BlockingRuleHighlight {
    init(
        title: String,
        subtitle: String,
        symbolName: String,
        tintHex: String,
        startHour: Int,
        startMinute: Int,
        endHour: Int,
        endMinute: Int,
        weekdays: Set<BlockingRuleWeekday>,
        scope: BlockingRuleScope,
        isEnabled: Bool,
        status: BlockingRuleStatusBadge,
        targetsSummary: String,
        eyebrow: String = "Active now",
        detailFacts: [BlockingRuleFact] = [],
        primaryActionTitle: String = "Edit rule"
    ) {
        self.init(
            eyebrow: eyebrow,
            title: title,
            subtitle: subtitle,
            icon: symbolName,
            accent: Color(blockingRulesHex: tintHex),
            status: status,
            isEnabled: isEnabled,
            highlightFacts: [
                BlockingRuleFact(
                    title: "Schedule",
                    value: BlockingRuleScheduleFormatter.summary(
                        weekdays: weekdays,
                        startHour: startHour,
                        startMinute: startMinute,
                        endHour: endHour,
                        endMinute: endMinute
                    ),
                    icon: "clock"
                ),
                BlockingRuleFact(title: "Scope", value: scope.title, icon: scope.symbolName),
                BlockingRuleFact(title: "Targets", value: targetsSummary, icon: "shield")
            ],
            detailFacts: detailFacts,
            primaryActionTitle: primaryActionTitle
        )
    }

    static let sleepShieldPreview = BlockingRuleHighlight(
        eyebrow: "Active now",
        title: "Sleep Shield",
        subtitle: "Blocks short-form video and social feeds after your wind-down hour.",
        icon: "moon.stars.fill",
        accent: Color(red: 0.25, green: 0.49, blue: 0.93),
        status: BlockingRuleStatusBadge(text: "Live", tone: .live),
        isEnabled: true,
        highlightFacts: [
            BlockingRuleFact(title: "Schedule", value: "Sun-Thu, 10:00 PM-7:00 AM", icon: "clock"),
            BlockingRuleFact(title: "Coverage", value: "8 apps, 3 sites", icon: "shield.lefthalf.filled")
        ],
        detailFacts: [
            BlockingRuleFact(title: "Temporary unlocks", value: "Allowed", icon: "timer"),
            BlockingRuleFact(title: "Reminder", value: "10 minutes before start", icon: "bell")
        ],
        primaryActionTitle: "Edit active rule"
    )
}

extension BlockingRulePreset {
    static let studySprintPreview = BlockingRulePreset(
        title: "Study Sprint",
        subtitle: "Silence distraction apps for a focused hour.",
        detail: "Best for short sessions before class or deep work blocks.",
        icon: "bolt.fill",
        accent: Color(red: 0.96, green: 0.69, blue: 0.24),
        badgeText: "Popular",
        draftTemplate: .studySprintPreview
    )

    static let sleepModePreview = BlockingRulePreset(
        title: "Sleep Mode",
        subtitle: "Dim late-night scrolling automatically.",
        detail: "Weeknight schedule with a stricter app and website blocklist.",
        icon: "bed.double.fill",
        accent: Color(red: 0.33, green: 0.62, blue: 0.95),
        draftTemplate: .sleepShieldPreview
    )

    static let socialDetoxPreview = BlockingRulePreset(
        title: "Social Detox",
        subtitle: "Manual rule for weekends or travel days.",
        detail: "Starts paused so it is easy to turn on when you need a reset.",
        icon: "leaf.fill",
        accent: Color(red: 0.40, green: 0.74, blue: 0.47),
        badgeText: "Manual",
        draftTemplate: .socialDetoxPreview
    )
}

extension BlockingRuleSummary {
    init(
        title: String,
        subtitle: String,
        symbolName: String,
        tintHex: String,
        startHour: Int,
        startMinute: Int,
        endHour: Int,
        endMinute: Int,
        weekdays: Set<BlockingRuleWeekday>,
        scope: BlockingRuleScope,
        isEnabled: Bool,
        status: BlockingRuleStatusBadge,
        targetsSummary: String
    ) {
        self.init(
            title: title,
            subtitle: subtitle,
            scheduleSummary: BlockingRuleScheduleFormatter.summary(
                weekdays: weekdays,
                startHour: startHour,
                startMinute: startMinute,
                endHour: endHour,
                endMinute: endMinute
            ),
            targetsSummary: scope == .mixed ? targetsSummary : "\(scope.title) · \(targetsSummary)",
            icon: symbolName,
            accent: Color(blockingRulesHex: tintHex),
            status: status,
            isEnabled: isEnabled
        )
    }

    static let focusHoursPreview = BlockingRuleSummary(
        title: "Focus Hours",
        subtitle: "Protects your afternoon work block.",
        scheduleSummary: "Mon-Fri, 1:00 PM-4:00 PM",
        targetsSummary: "5 apps, 1 category",
        icon: "brain.head.profile",
        accent: Color(red: 0.96, green: 0.69, blue: 0.24),
        status: BlockingRuleStatusBadge(text: "Next at 1:00 PM", tone: .scheduled),
        isEnabled: true
    )

    static let weekendResetPreview = BlockingRuleSummary(
        title: "Weekend Reset",
        subtitle: "A lighter social block for Saturday mornings.",
        scheduleSummary: "Sat-Sun, 9:00 AM-12:00 PM",
        targetsSummary: "4 apps, 2 sites",
        icon: "sun.max.fill",
        accent: Color(red: 0.40, green: 0.74, blue: 0.47),
        status: BlockingRuleStatusBadge(text: "Paused", tone: .paused),
        isEnabled: false
    )

    static let mutedMorningsPreview = BlockingRuleSummary(
        title: "Muted Mornings",
        subtitle: "Keep feeds blocked until the school run is over.",
        scheduleSummary: "Every day, 6:30 AM-8:30 AM",
        targetsSummary: "3 apps, 6 sites",
        icon: "sunrise.fill",
        accent: Color(red: 0.95, green: 0.45, blue: 0.36),
        status: BlockingRuleStatusBadge(text: "Needs review", tone: .attention),
        isEnabled: true
    )
}

extension BlockingRuleDraft {
    init(
        title: String,
        subtitle: String,
        symbolName: String,
        tintHex: String,
        startHour: Int,
        startMinute: Int,
        endHour: Int,
        endMinute: Int,
        weekdays: Set<BlockingRuleWeekday>,
        scope: BlockingRuleScope,
        isEnabled: Bool,
        allowTemporaryUnlocks: Bool,
        sendStartReminder: Bool,
        selectedAppsSummary: String,
        selectedCategoriesSummary: String,
        selectedWebsitesSummary: String,
        shieldMessage: String,
        mode: BlockingRuleScheduleMode
    ) {
        self.init(
            title: title,
            notes: subtitle,
            symbolName: symbolName,
            tintHex: tintHex,
            scope: scope,
            isEnabled: isEnabled,
            allowTemporaryUnlocks: allowTemporaryUnlocks,
            sendStartReminder: sendStartReminder,
            selectedAppsSummary: selectedAppsSummary,
            selectedCategoriesSummary: selectedCategoriesSummary,
            selectedWebsitesSummary: selectedWebsitesSummary,
            shieldMessage: shieldMessage,
            schedule: BlockingRuleScheduleDraft(
                mode: mode,
                weekdays: weekdays,
                startTime: BlockingRuleScheduleFormatter.date(hour: startHour, minute: startMinute),
                endTime: BlockingRuleScheduleFormatter.date(hour: endHour, minute: endMinute)
            )
        )
    }

    static let sleepShieldPreview = BlockingRuleDraft(
        title: "Sleep Shield",
        notes: "Use this to keep the phone quiet while winding down.",
        symbolName: "moon.stars.fill",
        tintHex: "#407DEB",
        scope: .mixed,
        isEnabled: true,
        allowTemporaryUnlocks: true,
        sendStartReminder: true,
        selectedAppsSummary: "TikTok, Instagram, YouTube, X, Reddit, Discord, Snapchat, Chrome",
        selectedCategoriesSummary: "Social, Entertainment",
        selectedWebsitesSummary: "youtube.com, instagram.com, x.com",
        shieldMessage: "Sleep comes first. Come back in the morning.",
        schedule: BlockingRuleScheduleDraft(
            mode: .timeWindow,
            weekdays: [.sunday, .monday, .tuesday, .wednesday, .thursday],
            startTime: Calendar.current.date(from: DateComponents(hour: 22, minute: 0)) ?? .now,
            endTime: Calendar.current.date(from: DateComponents(hour: 7, minute: 0)) ?? .now
        )
    )

    static let studySprintPreview = BlockingRuleDraft(
        title: "Study Sprint",
        notes: "Short, intense focus window for revision blocks.",
        symbolName: "bolt.fill",
        tintHex: "#F4AF3D",
        scope: .apps,
        isEnabled: true,
        allowTemporaryUnlocks: false,
        sendStartReminder: false,
        selectedAppsSummary: "Instagram, TikTok, YouTube, X",
        selectedCategoriesSummary: "Social",
        selectedWebsitesSummary: "youtube.com, instagram.com",
        shieldMessage: "Stay with the sprint until the timer ends.",
        schedule: BlockingRuleScheduleDraft(
            mode: .manualOnly,
            weekdays: Set(BlockingRuleWeekday.allCases),
            startTime: Calendar.current.date(from: DateComponents(hour: 9, minute: 0)) ?? .now,
            endTime: Calendar.current.date(from: DateComponents(hour: 10, minute: 0)) ?? .now
        )
    )

    static let socialDetoxPreview = BlockingRuleDraft(
        title: "Social Detox",
        notes: "Use this when you want the strongest block with no quick bypass.",
        symbolName: "leaf.fill",
        tintHex: "#58B86D",
        scope: .mixed,
        isEnabled: false,
        allowTemporaryUnlocks: false,
        sendStartReminder: false,
        selectedAppsSummary: "All social apps",
        selectedCategoriesSummary: "Social, Games",
        selectedWebsitesSummary: "reddit.com, x.com, instagram.com, youtube.com",
        shieldMessage: "This break is intentional. Re-enable the rule when you are ready.",
        schedule: BlockingRuleScheduleDraft(
            mode: .alwaysOn,
            weekdays: Set(BlockingRuleWeekday.allCases),
            startTime: Calendar.current.date(from: DateComponents(hour: 0, minute: 0)) ?? .now,
            endTime: Calendar.current.date(from: DateComponents(hour: 23, minute: 59)) ?? .now
        )
    )
}

extension BlockingRuleEditorConfiguration {
    static let preview = BlockingRuleEditorConfiguration(
        title: "Edit rule",
        subtitle: "Adjust targets, schedule, and shield messaging without relying on navigation.",
        primaryActionTitle: "Save changes",
        secondaryActionTitle: "Duplicate",
        destructiveActionTitle: "Delete rule"
    )
}

enum BlockingRuleScheduleFormatter {
    private static let timeFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter
    }()

    static func summary(
        weekdays: Set<BlockingRuleWeekday>,
        startHour: Int,
        startMinute: Int,
        endHour: Int,
        endMinute: Int
    ) -> String {
        "\(weekdaySummary(for: weekdays)), \(timeString(hour: startHour, minute: startMinute))-\(timeString(hour: endHour, minute: endMinute))"
    }

    static func date(hour: Int, minute: Int) -> Date {
        Calendar.current.date(from: DateComponents(hour: hour, minute: minute)) ?? .now
    }

    static func timeString(hour: Int, minute: Int) -> String {
        timeFormatter.string(from: date(hour: hour, minute: minute))
    }

    static func weekdaySummary(for weekdays: Set<BlockingRuleWeekday>) -> String {
        let ordered = BlockingRuleWeekday.allCases.filter { weekdays.contains($0) }

        switch ordered.count {
        case 0:
            return "No days"
        case 7:
            return "Every day"
        case 5 where ordered == [.monday, .tuesday, .wednesday, .thursday, .friday]:
            return "Mon-Fri"
        case 2 where ordered == [.saturday, .sunday]:
            return "Weekend"
        default:
            return ordered.map(\.compactTitle).joined(separator: ", ")
        }
    }
}

extension BlockingRuleWeekday {
    var compactTitle: String {
        switch self {
        case .monday:
            return "Mon"
        case .tuesday:
            return "Tue"
        case .wednesday:
            return "Wed"
        case .thursday:
            return "Thu"
        case .friday:
            return "Fri"
        case .saturday:
            return "Sat"
        case .sunday:
            return "Sun"
        }
    }
}

extension Color {
    init(blockingRulesHex hex: String) {
        let sanitized = hex
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "#", with: "")
        let value = Int(sanitized, radix: 16) ?? 0x4A7CFF
        let red = Double((value >> 16) & 0xFF) / 255
        let green = Double((value >> 8) & 0xFF) / 255
        let blue = Double(value & 0xFF) / 255
        self.init(red: red, green: green, blue: blue)
    }
}
