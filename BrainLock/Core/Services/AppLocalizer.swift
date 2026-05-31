import Foundation
import FamilyControls
import SwiftUI

enum AppLanguage: String, CaseIterable, Identifiable {
    case system
    case english
    case japanese
    case korean
    case german
    case french
    case simplifiedChinese
    case traditionalChinese
    case spanish
    case portugueseBrazil

    var id: String { rawValue }

    var localeIdentifier: String {
        switch self {
        case .system:
            return AppLanguage.detectedSystemLanguage.localeIdentifier
        case .english:
            return "en"
        case .japanese:
            return "ja"
        case .korean:
            return "ko"
        case .german:
            return "de"
        case .french:
            return "fr"
        case .simplifiedChinese:
            return "zh-Hans"
        case .traditionalChinese:
            return "zh-Hant"
        case .spanish:
            return "es"
        case .portugueseBrazil:
            return "pt-BR"
        }
    }

    var nativeDisplayName: String {
        switch self {
        case .system:
            return "System"
        case .english:
            return "English"
        case .japanese:
            return "日本語"
        case .korean:
            return "한국어"
        case .german:
            return "Deutsch"
        case .french:
            return "Français"
        case .simplifiedChinese:
            return "简体中文"
        case .traditionalChinese:
            return "繁體中文"
        case .spanish:
            return "Español"
        case .portugueseBrazil:
            return "Português (Brasil)"
        }
    }

    var englishDisplayName: String {
        switch self {
        case .system:
            return "System"
        case .english:
            return "English"
        case .japanese:
            return "Japanese"
        case .korean:
            return "Korean"
        case .german:
            return "German"
        case .french:
            return "French"
        case .simplifiedChinese:
            return "Simplified Chinese"
        case .traditionalChinese:
            return "Traditional Chinese"
        case .spanish:
            return "Spanish"
        case .portugueseBrazil:
            return "Portuguese (Brazil)"
        }
    }

    var locale: Locale {
        Locale(identifier: localeIdentifier)
    }

    static var supportedCases: [AppLanguage] {
        [.english, .japanese, .korean, .german, .french, .simplifiedChinese, .traditionalChinese, .spanish, .portugueseBrazil]
    }

    static var selectableCases: [AppLanguage] {
        [.system] + supportedCases
    }

    static var detectedSystemLanguage: AppLanguage {
        for identifier in Locale.preferredLanguages {
            let normalized = identifier.lowercased()

            if normalized.hasPrefix("ja") {
                return .japanese
            }

            if normalized.hasPrefix("ko") {
                return .korean
            }

            if normalized.hasPrefix("de") {
                return .german
            }

            if normalized.hasPrefix("fr") {
                return .french
            }

            if normalized.hasPrefix("es") {
                return .spanish
            }

            if normalized.hasPrefix("pt") {
                return .portugueseBrazil
            }

            if normalized.hasPrefix("zh-hans") || normalized.contains("zh-cn") || normalized.contains("zh-sg") {
                return .simplifiedChinese
            }

            if normalized.hasPrefix("zh-hant") || normalized.contains("zh-tw") || normalized.contains("zh-hk") || normalized.contains("zh-mo") {
                return .traditionalChinese
            }

            if normalized.hasPrefix("en") {
                return .english
            }
        }

        return .english
    }
}

enum AppTextKey: String {
    case tabHome
    case tabStats
    case tabBlocking
    case tabSettings
    case tabDetox
    case endDetox
    case today
    case help
    case homeHelpTitle
    case homeHelpIntro
    case homeHelpEnergyTitle
    case homeHelpEnergyBody
    case homeHelpRecoveryTitle
    case homeHelpRecoveryBody
    case homeHelpUsageTitle
    case homeHelpUsageBody
    case homeHelpGuardTitle
    case homeHelpGuardBody
    case scoreHelpTitle
    case scoreHelpIntro
    case scoreHelpUpCareTitle
    case scoreHelpUpCareBody
    case scoreHelpUpQuietTitle
    case scoreHelpUpQuietBody
    case scoreHelpDownExtraTitle
    case scoreHelpDownExtraBody
    case scoreHelpDownRepeatedTitle
    case scoreHelpDownRepeatedBody
    case brainEnergy
    case health
    case screenTimeLabel
    case screenTimeValue
    case pickupsLabel
    case pickupsValue
    case screenTimeReportTitle
    case screenTimeReportSubtitle
    case screenTimeReportMonthTitle
    case screenTimeReportMonthSubtitle
    case topOffenders
    case brainArtSlot
    case brainMascotAccessibility
    case calendarTitle
    case weeklyReportTitle
    case lastSevenDays
    case reportTotal
    case reportDailyAverage
    case reportPeakDay
    case reportPickups
    case reportPickupsPerDayFormat
    case weeklyCarePerDay
    case weeklyTemptations
    case reportOpenCalendar
    case monthlyRotSummary
    case totalRot
    case totalRotValue
    case averageDailyRot
    case averageDailyRotValue
    case worstDay
    case worstDayValue
    case biggestOffender
    case biggestOffenderValue
    case blockingRules
    case brainlockApps
    case authorization
    case authorize
    case authorized
    case chooseAppsToBlock
    case allRules
    case blockSelectedAppsNow
    case blockSelectedAppsSubtitle
    case clearSelectedApps
    case appsCountLabel
    case categoriesCountLabel
    case sitesCountLabel
    case selectionSummaryFormat
    case pickerHeader
    case pickerFooter
    case settingsTitle
    case settingsDescription
    case settingsAppSection
    case settingsSubscriptionSection
    case settingsAccountSection
    case settingsLegalSection
    case appLanguage
    case languageTitle
    case languageSettingsDescription
    case languageAutomatic
    case languageDetectedFormat
    case characterArt
    case screenTimeControls
    case subscription
    case subscriptionStatus
    case subscriptionActive
    case subscriptionInactive
    case manageSubscription
    case account
    case manageAccount
    case restorePurchases
    case restorePurchasesLoading
    case privacyPolicy
    case termsOfService
    case openLegalDocument
    case signOut
    case signOutConfirmationTitle
    case signOutConfirmationMessage
    case deleteAccount
    case deleteAccountTitle
    case deleteAccountDescription
    case deleteAccountReasonTitle
    case deleteAccountReasonPlaceholder
    case submitDeletionRequest
    case deletionRequestSubmitting
    case demoHealthyMode
    case demoSteadyMode
    case demoDrainedMode
    case notSignedIn
    case petNameSetting
    case petNameEditTitle
    case petNameEditDescription
    case petNamePlaceholder
    case save
    case cancel
    case blockingHelpTitle
    case blockingHelpIntro
    case blockingHelpManualTitle
    case blockingHelpManualBody
    case blockingHelpScheduleTitle
    case blockingHelpScheduleBody
    case blockingHelpTemporaryTitle
    case blockingHelpTemporaryBody
    case blockingSetupPromptTitle
    case blockingSetupPromptBody
    case blockingSetupPromptGroupTitle
    case blockingSetupPromptGroupBody
    case blockingSetupPromptRuleTitle
    case blockingSetupPromptRuleBody
    case blockingSetupPromptConfirm
    case blockingSetupPromptCancel
    case placeholderReady
    case liveOnDevice
    case comingLater
    case statusAuthorized
    case statusDenied
    case statusNotRequested
    case statusUnknown
    case msgCanManage
    case msgSelectedAppsShielded
    case msgBlockingOffSavedSelection
    case msgClearedSelection
    case msgAuthorizeFirst
    case msgChooseTargetFirst
    case msgNotAuthorized
    case msgAuthorizeBeforeChoosing
    case msgAuthorizationFailed
    case offenderInstagramDuration
    case offenderXDuration
    case offenderYoutubeDuration
    case previewBlockedFlow
    case previewBlockedFlowSubtitle
    case simulateBlockedApp
    case shieldEnoughFormat
    case shieldDontYouThink
    case shieldYoureRight
    case shieldLetMeInAnyway
    case unlockNotificationTitle
    case unlockNotificationSubtitle
    case unlockNotificationNow
    case extraTimePrompt
    case extraTimeSubtitle
    case unlockDurationFormat
    case temporaryUnlockActive
    case temporaryUnlockRemainingFormat
    case resumeBlockingNow
    case extraTimeAffectsHealth
    case msgBlockingRestored
    case msgTemporaryUnlockEnded
    case detoxSetupTitle
    case detoxSetupSubtitle
    case detoxDuration
    case detoxAppsToBlock
    case detoxAllApps
    case detoxSelectedApps
    case detoxLegendaryMode
    case detoxLegendarySubtitle
    case detoxStartAction
    case detoxRegenerating
    case detoxTimeLeft
    case detoxBlocking
    case detoxHealing
    case detoxNeedsSelection
    case detoxNeedsAuthorization
    case quickSetup
    case quickWeekendDetoxTitle
    case quickWeekendDetoxSubtitle
    case quickEveningWindDownTitle
    case quickEveningWindDownSubtitle
    case quickWorkFocusTitle
    case quickWorkFocusSubtitle
    case quickMindfulMorningTitle
    case quickMindfulMorningSubtitle
    case savedRules
    case schedules
    case ruleDetails
    case startTimeLabel
    case endTimeLabel
    case activeDays
    case ruleScope
    case deleteRule
    case noRulesYet
    case addFromQuickSetup
    case legendaryActive
    case endsAtFormat
    case blockingNowTitle
    case brickModeTitle
    case statusLive
    case statusPaused
    case statusScheduled
    case saveRule
    case updateRule
    case customRule
    case newBadge
    case scheduleNoDays
    case scheduleEveryDay
    case scheduleWeekdays
    case scheduleWeekend
    case petEnergy
    case homePetStatusFormat
    case scoreBandGlowing
    case scoreBandContent
    case scoreBandSleepy
    case scoreBandRestless
    case scoreBandWilted
    case scoreBandFragile
    case scoreBandHibernating
    case petMoodGlowing1
    case petMoodGlowing2
    case petMoodGlowing3
    case petMoodGlowing4
    case petMoodGlowing5
    case petMoodGlowing6
    case petMoodGlowing7
    case petMoodGlowing8
    case petMoodGlowing9
    case petMoodGlowing10
    case petMoodContent1
    case petMoodContent2
    case petMoodContent3
    case petMoodContent4
    case petMoodContent5
    case petMoodContent6
    case petMoodContent7
    case petMoodContent8
    case petMoodContent9
    case petMoodContent10
    case petMoodSleepy1
    case petMoodSleepy2
    case petMoodSleepy3
    case petMoodSleepy4
    case petMoodSleepy5
    case petMoodSleepy6
    case petMoodSleepy7
    case petMoodSleepy8
    case petMoodSleepy9
    case petMoodSleepy10
    case petMoodRestless1
    case petMoodRestless2
    case petMoodRestless3
    case petMoodRestless4
    case petMoodRestless5
    case petMoodRestless6
    case petMoodRestless7
    case petMoodRestless8
    case petMoodRestless9
    case petMoodRestless10
    case petMoodWilted1
    case petMoodWilted2
    case petMoodWilted3
    case petMoodWilted4
    case petMoodWilted5
    case petMoodWilted6
    case petMoodWilted7
    case petMoodWilted8
    case petMoodWilted9
    case petMoodWilted10
    case petMoodFragile1
    case petMoodFragile2
    case petMoodFragile3
    case petMoodFragile4
    case petMoodFragile5
    case petMoodFragile6
    case petMoodFragile7
    case petMoodFragile8
    case petMoodFragile9
    case petMoodFragile10
    case petMoodHibernating1
    case petMoodHibernating2
    case petMoodHibernating3
    case petMoodHibernating4
    case petMoodHibernating5
    case petMoodHibernating6
    case petMoodHibernating7
    case petMoodHibernating8
    case petMoodHibernating9
    case petMoodHibernating10
    case petDiaryTitle
    case monthlyPetDiarySummary
    case totalFreeRoamTime
    case averageDailyFreeRoam
    case hardestPetDay
    case biggestTemptation
    case temporaryUnlockPenaltyFeedbackFormat
    case detoxRewardFeedbackFormat
    case dailyRecoveryRewardFeedbackFormat
    case dailyUsedApps
}

@MainActor
final class AppLocalizer: ObservableObject {
    static let shared = AppLocalizer()

    @Published var selectedLanguage: AppLanguage {
        didSet {
            defaults.set(selectedLanguage.rawValue, forKey: Self.selectedLanguageKey)
            SupabaseSyncStore.shared.scheduleSync(reason: .settings)
        }
    }

    private let defaults = BrainLockSharedValues.defaults

    private static let selectedLanguageKey = BrainLockSharedValues.selectedLanguageKey

    private init() {
        BrainLockSharedValues.migrateLegacyDefaultsIfNeeded()
        let storedLanguage = defaults.string(forKey: Self.selectedLanguageKey)
        selectedLanguage = AppLanguage(rawValue: storedLanguage ?? "") ?? .system
    }

    var resolvedLanguage: AppLanguage {
        selectedLanguage == .system ? AppLanguage.detectedSystemLanguage : selectedLanguage
    }

    var locale: Locale {
        resolvedLanguage.locale
    }

    var selectedLanguageDisplayName: String {
        if selectedLanguage == .system {
            return text(.languageAutomatic)
        }

        return selectedLanguage.nativeDisplayName
    }

    func text(_ key: AppTextKey) -> String {
        if let localized = appTranslations[resolvedLanguage]?[key] {
            return Self.applyCurrentBrandName(to: localized)
        }

        return Self.applyCurrentBrandName(to: appTranslations[.english]?[key] ?? key.rawValue)
    }

    private static func applyCurrentBrandName(to text: String) -> String {
        text
            .replacingOccurrences(of: "BrainLock", with: "BrainPet")
            .replacingOccurrences(of: "brainlock", with: "brainpet")
            .replacingOccurrences(of: "Brain Lock", with: "Brain Pet")
    }

    func format(_ key: AppTextKey, _ arguments: CVarArg...) -> String {
        String(format: text(key), locale: locale, arguments: arguments)
    }

    func languageTitle(for option: AppLanguage) -> String {
        option == .system ? text(.languageAutomatic) : option.nativeDisplayName
    }

    func languageSubtitle(for option: AppLanguage) -> String? {
        if option == .system {
            return format(.languageDetectedFormat, resolvedLanguage.nativeDisplayName)
        }

        if option.nativeDisplayName == option.englishDisplayName {
            return nil
        }

        return option.englishDisplayName
    }

    func authorizationText(for status: AuthorizationStatus) -> String {
        switch status {
        case .approved, .approvedWithDataAccess:
            return text(.statusAuthorized)
        case .denied:
            return text(.statusDenied)
        case .notDetermined:
            return text(.statusNotRequested)
        @unknown default:
            return text(.statusUnknown)
        }
    }

    func selectionSummary(apps: Int, categories: Int, websites: Int) -> String {
        format(.selectionSummaryFormat, apps, categories, websites)
    }

    func unlockDurationLabel(minutes: Int) -> String {
        format(.unlockDurationFormat, minutes)
    }

    func calendarMonthTitle(for date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = locale
        formatter.dateFormat = "LLLL yyyy"
        return formatter.string(from: date)
    }

    func veryShortWeekdaySymbols() -> [String] {
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = locale
        return calendar.veryShortStandaloneWeekdaySymbols
    }

    func orderedVeryShortWeekdaySymbols() -> [String] {
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = locale

        let symbols = calendar.veryShortStandaloneWeekdaySymbols
        let startIndex = max(calendar.firstWeekday - 1, 0)
        guard startIndex < symbols.count else { return symbols }
        return Array(symbols[startIndex...] + symbols[..<startIndex])
    }

    func veryShortWeekdaySymbol(calendarWeekday: Int) -> String {
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = locale
        return weekdaySymbol(calendarWeekday: calendarWeekday, symbols: calendar.veryShortStandaloneWeekdaySymbols)
    }

    func shortWeekdaySymbol(calendarWeekday: Int) -> String {
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = locale
        return weekdaySymbol(calendarWeekday: calendarWeekday, symbols: calendar.shortStandaloneWeekdaySymbols)
    }

    func fullWeekdaySymbol(calendarWeekday: Int) -> String {
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = locale
        return weekdaySymbol(calendarWeekday: calendarWeekday, symbols: calendar.standaloneWeekdaySymbols)
    }

    func compactDuration(minutes: Int, maximumUnitCount: Int = 2) -> String {
        let formatter = DateComponentsFormatter()
        formatter.allowedUnits = [.day, .hour, .minute]
        formatter.unitsStyle = .abbreviated
        formatter.maximumUnitCount = maximumUnitCount
        formatter.zeroFormattingBehavior = [.dropAll]
        formatter.calendar?.locale = locale

        if let formatted = formatter.string(from: TimeInterval(max(minutes, 0) * 60)), !formatted.isEmpty {
            return formatted
        }

        return "0m"
    }

    func shortMonthDayString(for date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = locale
        formatter.setLocalizedDateFormatFromTemplate("MMM d")
        return formatter.string(from: date)
    }

    func dayAndDurationString(for date: Date, minutes: Int) -> String {
        "\(shortMonthDayString(for: date)) · \(compactDuration(minutes: minutes))"
    }

    private func weekdaySymbol(calendarWeekday: Int, symbols: [String]) -> String {
        guard !symbols.isEmpty else { return "" }
        let index = min(max(calendarWeekday - 1, 0), symbols.count - 1)
        return symbols[index]
    }
}

private let appTranslations: [AppLanguage: [AppTextKey: String]] = {
    var translations: [AppLanguage: [AppTextKey: String]] = [
    .english: [
        .tabHome: "home",
        .tabStats: "history",
        .tabBlocking: "blocking",
        .tabSettings: "settings",
        .tabDetox: "detox",
        .endDetox: "end detox",
        .today: "today",
        .help: "help",
        .health: "health",
        .screenTimeLabel: "brainlock screen time",
        .screenTimeValue: "2h 13m",
        .pickupsLabel: "pickups",
        .pickupsValue: "29",
        .screenTimeReportTitle: "actual Screen Time",
        .screenTimeReportSubtitle: "Apple Screen Time report rendered from this device.",
        .screenTimeReportMonthTitle: "monthly Screen Time",
        .screenTimeReportMonthSubtitle: "Apple report for the selected calendar month.",
        .topOffenders: "top offenders",
        .brainArtSlot: "brain art slot",
        .brainMascotAccessibility: "Brain mascot",
        .calendarTitle: "brainlock calendar",
        .weeklyReportTitle: "BrainPet report",
        .lastSevenDays: "last 7 days",
        .reportTotal: "total",
        .reportDailyAverage: "daily avg",
        .reportPeakDay: "peak day",
        .reportPickups: "pickups",
        .reportPickupsPerDayFormat: "%d/day",
        .weeklyCarePerDay: "daily requested time",
        .weeklyTemptations: "weekly offenders",
        .monthlyRotSummary: "monthly rot summary",
        .totalRot: "total rot",
        .totalRotValue: "2d 6h 20m",
        .averageDailyRot: "average daily rot",
        .averageDailyRotValue: "3h 1m",
        .worstDay: "worst day",
        .worstDayValue: "Apr 25 · 5h 35m",
        .biggestOffender: "biggest offender",
        .biggestOffenderValue: "X · 1d 4h 56m",
        .blockingRules: "blocking rules",
        .brainlockApps: "brainlock apps",
        .authorization: "authorization",
        .authorize: "authorize",
        .authorized: "authorized",
        .chooseAppsToBlock: "choose apps to block",
        .allRules: "all rules",
        .blockSelectedAppsNow: "block selected apps now",
        .blockSelectedAppsSubtitle: "uses Screen Time shielding on this device",
        .clearSelectedApps: "clear selected apps",
        .appsCountLabel: "apps",
        .categoriesCountLabel: "categories",
        .sitesCountLabel: "sites",
        .selectionSummaryFormat: "%d apps · %d categories · %d websites",
        .pickerHeader: "Choose the apps, categories, or websites BrainLock should shield.",
        .pickerFooter: "You can change this selection at any time.",
        .settingsTitle: "settings",
        .settingsDescription: "Choose app language now. Login, subscriptions, and onboarding can be added on top later.",
        .appLanguage: "app language",
        .languageTitle: "language",
        .languageSettingsDescription: "Choose between automatic detection and a fixed app language.",
        .languageAutomatic: "use system",
        .languageDetectedFormat: "Detected language: %@",
        .characterArt: "character art",
        .screenTimeControls: "screen time controls",
        .subscription: "subscription",
        .account: "account",
        .demoHealthyMode: "demo: healthy pet",
        .demoSteadyMode: "demo: steady pet",
        .demoDrainedMode: "demo: drained pet",
        .placeholderReady: "placeholder ready",
        .liveOnDevice: "live on device",
        .comingLater: "coming later",
        .statusAuthorized: "Authorized",
        .statusDenied: "Denied",
        .statusNotRequested: "Not requested",
        .statusUnknown: "Unknown",
        .msgCanManage: "BrainLock can now manage Screen Time restrictions on this device.",
        .msgSelectedAppsShielded: "Selected apps are now shielded by Screen Time.",
        .msgBlockingOffSavedSelection: "Blocking is off. Your selection is still saved.",
        .msgClearedSelection: "Cleared selected apps and active restrictions.",
        .msgAuthorizeFirst: "Authorize BrainLock first.",
        .msgChooseTargetFirst: "Choose at least one app, category, or website to block.",
        .msgNotAuthorized: "BrainLock is not authorized to manage Screen Time.",
        .msgAuthorizeBeforeChoosing: "Authorize BrainLock before choosing apps.",
        .msgAuthorizationFailed: "BrainLock couldn't request authorization. Check Family Controls capability and try again.",
        .offenderInstagramDuration: "1h 8m",
        .offenderXDuration: "1h 4m",
        .offenderYoutubeDuration: "34m",
        .previewBlockedFlow: "blocked app flow",
        .previewBlockedFlowSubtitle: "Blocked app -> shield screen -> tap let me in anyway -> tap the alert -> choose time in BrainLock.",
        .simulateBlockedApp: "simulate blocked app",
        .shieldEnoughFormat: "bruh enough %@",
        .shieldDontYouThink: "don't you think?",
        .shieldYoureRight: "ok fine",
        .shieldLetMeInAnyway: "let me in anyway",
        .unlockNotificationTitle: "this app is blocked",
        .unlockNotificationSubtitle: "tap here to ask your brain for permission",
        .unlockNotificationNow: "now",
        .extraTimePrompt: "how long?",
        .extraTimeSubtitle: "alright, more scrolling it is, but don't say i didn't try.",
        .unlockDurationFormat: "%d min",
        .temporaryUnlockActive: "extra scroll time active",
        .temporaryUnlockRemainingFormat: "screen time shielding returns in %@",
        .resumeBlockingNow: "resume blocking now",
        .extraTimeAffectsHealth: "each extra minute lowers brain health",
        .msgBlockingRestored: "Blocking is active again.",
        .msgTemporaryUnlockEnded: "Extra scroll time ended. Blocking is active again.",
        .detoxSetupTitle: "Brain Detox",
        .detoxSetupSubtitle: "Detox to heal your brain health",
        .detoxDuration: "Duration",
        .detoxAppsToBlock: "Apps to Block",
        .detoxAllApps: "All Apps",
        .detoxSelectedApps: "Selected Apps",
        .detoxLegendaryMode: "Legendary Mode",
        .detoxLegendarySubtitle: "Detox for as long as you can",
        .detoxStartAction: "Start",
        .detoxRegenerating: "Recovering",
        .detoxTimeLeft: "TIME LEFT",
        .detoxBlocking: "Blocking",
        .detoxHealing: "In Brain Care mode. App is blocked.",
        .detoxNeedsSelection: "Choose apps to block before starting a selected-app detox.",
        .detoxNeedsAuthorization: "Authorize BrainLock before starting detox mode.",
        .quickSetup: "Quick Setup",
        .savedRules: "Saved Rules",
        .ruleDetails: "Rule Details",
        .startTimeLabel: "Start Time",
        .endTimeLabel: "End Time",
        .activeDays: "Active Days",
        .ruleScope: "Rule Scope",
        .deleteRule: "Delete Rule",
        .noRulesYet: "No scheduled rules yet",
        .addFromQuickSetup: "Add one from Quick Setup to automate blocking windows.",
        .legendaryActive: "Legendary mode is active",
        .endsAtFormat: "Ends at %@"
    ],
    .japanese: [
        .tabHome: "ホーム",
        .tabStats: "統計",
        .tabBlocking: "制限",
        .tabSettings: "設定",
        .today: "今日",
        .help: "ヘルプ",
        .health: "健康度",
        .screenTimeLabel: "BrainLock使用時間",
        .screenTimeValue: "2時間13分",
        .pickupsLabel: "手に取った回数",
        .pickupsValue: "29",
        .topOffenders: "使いすぎアプリ",
        .brainArtSlot: "脳イメージ差し替え枠",
        .brainMascotAccessibility: "脳キャラクター",
        .calendarTitle: "BrainLockカレンダー",
        .monthlyRotSummary: "月間 rot サマリー",
        .totalRot: "合計 rot",
        .totalRotValue: "2日6時間20分",
        .averageDailyRot: "1日平均 rot",
        .averageDailyRotValue: "3時間1分",
        .worstDay: "最悪の日",
        .worstDayValue: "4月25日・5時間35分",
        .biggestOffender: "最大の原因",
        .biggestOffenderValue: "X・1日4時間56分",
        .blockingRules: "ブロックルール",
        .brainlockApps: "BrainLock対象アプリ",
        .authorization: "権限",
        .authorize: "許可する",
        .authorized: "許可済み",
        .chooseAppsToBlock: "ブロック対象を選ぶ",
        .allRules: "すべてのルール",
        .blockSelectedAppsNow: "選択したアプリを今すぐブロック",
        .blockSelectedAppsSubtitle: "この端末でScreen Timeのシールドを使います",
        .clearSelectedApps: "選択をクリア",
        .appsCountLabel: "アプリ",
        .categoriesCountLabel: "カテゴリ",
        .sitesCountLabel: "サイト",
        .selectionSummaryFormat: "%dアプリ · %dカテゴリ · %dサイト",
        .pickerHeader: "BrainLockがシールドするアプリ、カテゴリ、またはWebサイトを選択してください。",
        .pickerFooter: "この選択はあとでいつでも変更できます。",
        .settingsTitle: "設定",
        .settingsDescription: "まずはアプリの言語を選べます。ログイン、サブスク、オンボーディングはあとから追加できます。",
        .appLanguage: "アプリの言語",
        .languageTitle: "言語",
        .languageSettingsDescription: "自動検出か固定のアプリ言語を選んでください。",
        .languageAutomatic: "システムに合わせる",
        .languageDetectedFormat: "検出された言語: %@",
        .characterArt: "キャラクター画像",
        .screenTimeControls: "Screen Time制御",
        .subscription: "サブスクリプション",
        .account: "アカウント",
        .placeholderReady: "差し替え準備済み",
        .liveOnDevice: "実機で利用可能",
        .comingLater: "後で追加",
        .statusAuthorized: "許可済み",
        .statusDenied: "拒否",
        .statusNotRequested: "未リクエスト",
        .statusUnknown: "不明",
        .msgCanManage: "BrainLockはこの端末でScreen Time制限を管理できます。",
        .msgSelectedAppsShielded: "選択したアプリにScreen Timeのシールドを適用しました。",
        .msgBlockingOffSavedSelection: "ブロックはオフです。選択内容は保存されたままです。",
        .msgClearedSelection: "選択したアプリと制限をクリアしました。",
        .msgAuthorizeFirst: "先にBrainLockを許可してください。",
        .msgChooseTargetFirst: "ブロックするアプリ、カテゴリ、またはWebサイトを少なくとも1つ選んでください。",
        .msgNotAuthorized: "BrainLockにはScreen Timeを管理する権限がありません。",
        .msgAuthorizeBeforeChoosing: "アプリを選ぶ前にBrainLockを許可してください。",
        .msgAuthorizationFailed: "BrainLockは権限リクエストに失敗しました。Family Controls capabilityを確認して再試行してください。",
        .offenderInstagramDuration: "1時間8分",
        .offenderXDuration: "1時間4分",
        .offenderYoutubeDuration: "34分",
        .previewBlockedFlow: "ブロック画面プレビュー",
        .previewBlockedFlowSubtitle: "ブロックアプリ → シールド画面 → とにかく入る → 通知をタップ → BrainLockで時間を選択。",
        .simulateBlockedApp: "ブロック画面を試す",
        .shieldEnoughFormat: "%@ はもう十分",
        .shieldDontYouThink: "そう思わない?",
        .shieldYoureRight: "わかった",
        .shieldLetMeInAnyway: "それでも入る",
        .unlockNotificationTitle: "このアプリはブロック中",
        .unlockNotificationSubtitle: "タップして脳に許可を聞く",
        .unlockNotificationNow: "今",
        .extraTimePrompt: "どれくらい?",
        .extraTimeSubtitle: "まだスクロールしたいならどうぞ。でも止めたとは言ったよ。",
        .unlockDurationFormat: "%d分",
        .temporaryUnlockActive: "追加スクロール時間が有効",
        .temporaryUnlockRemainingFormat: "%@ 後にScreen Timeブロックが戻ります",
        .resumeBlockingNow: "今すぐブロック再開",
        .extraTimeAffectsHealth: "追加時間を選ぶと脳の健康度が下がります",
        .msgBlockingRestored: "ブロックが再び有効になりました。",
        .msgTemporaryUnlockEnded: "追加スクロール時間が終了し、ブロックが再開されました。"
    ],
    .korean: [
        .tabHome: "홈",
        .tabStats: "기록",
        .tabBlocking: "차단",
        .tabSettings: "설정",
        .tabDetox: "디톡스",
        .endDetox: "디톡스 종료",
        .today: "오늘",
        .help: "도움말",
        .health: "건강도",
        .screenTimeLabel: "BrainLock 사용 시간",
        .screenTimeValue: "2시간 13분",
        .pickupsLabel: "집은 횟수",
        .pickupsValue: "29",
        .screenTimeReportTitle: "실제 Screen Time",
        .screenTimeReportSubtitle: "이 기기의 Apple Screen Time 리포트입니다.",
        .screenTimeReportMonthTitle: "월간 Screen Time",
        .screenTimeReportMonthSubtitle: "선택한 달의 Apple Screen Time 리포트입니다.",
        .topOffenders: "가장 오래 쓴 앱",
        .brainArtSlot: "뇌 이미지 자리",
        .brainMascotAccessibility: "뇌 캐릭터",
        .calendarTitle: "BrainLock 캘린더",
        .monthlyRotSummary: "월간 rot 요약",
        .totalRot: "총 rot",
        .totalRotValue: "2일 6시간 20분",
        .averageDailyRot: "일평균 rot",
        .averageDailyRotValue: "3시간 1분",
        .worstDay: "최악의 날",
        .worstDayValue: "4월 25일 · 5시간 35분",
        .biggestOffender: "가장 큰 원인",
        .biggestOffenderValue: "X · 1일 4시간 56분",
        .blockingRules: "차단 규칙",
        .brainlockApps: "BrainLock 대상 앱",
        .authorization: "권한",
        .authorize: "권한 허용",
        .authorized: "허용됨",
        .chooseAppsToBlock: "차단할 앱 선택",
        .allRules: "전체 규칙",
        .blockSelectedAppsNow: "선택한 앱 즉시 차단",
        .blockSelectedAppsSubtitle: "이 기기에서 Screen Time 차단을 적용합니다",
        .clearSelectedApps: "선택 초기화",
        .appsCountLabel: "앱",
        .categoriesCountLabel: "카테고리",
        .sitesCountLabel: "사이트",
        .selectionSummaryFormat: "%d개 앱 · %d개 카테고리 · %d개 사이트",
        .pickerHeader: "BrainLock이 차단할 앱, 카테고리 또는 웹사이트를 선택하세요.",
        .pickerFooter: "이 선택은 나중에 언제든지 바꿀 수 있습니다.",
        .settingsTitle: "설정",
        .settingsDescription: "앱 언어를 먼저 바꿀 수 있습니다. 로그인, 구독, 온보딩은 나중에 추가할 수 있습니다.",
        .appLanguage: "앱 언어",
        .languageTitle: "언어",
        .languageSettingsDescription: "자동 감지 또는 고정 앱 언어를 선택하세요.",
        .languageAutomatic: "시스템 언어 사용",
        .languageDetectedFormat: "감지된 언어: %@",
        .characterArt: "캐릭터 이미지",
        .screenTimeControls: "Screen Time 제어",
        .subscription: "구독",
        .account: "계정",
        .demoHealthyMode: "데모: 건강한 펫",
        .demoSteadyMode: "데모: 안정적인 펫",
        .demoDrainedMode: "데모: 지친 펫",
        .placeholderReady: "교체 준비됨",
        .liveOnDevice: "실기기에서 사용 가능",
        .comingLater: "추후 추가",
        .statusAuthorized: "허용됨",
        .statusDenied: "거부됨",
        .statusNotRequested: "요청 전",
        .statusUnknown: "알 수 없음",
        .msgCanManage: "BrainLock이 이 기기에서 Screen Time 제한을 관리할 수 있습니다.",
        .msgSelectedAppsShielded: "선택한 앱에 Screen Time 차단이 적용되었습니다.",
        .msgBlockingOffSavedSelection: "차단은 꺼져 있습니다. 선택 항목은 그대로 저장됩니다.",
        .msgClearedSelection: "선택한 앱과 활성 차단을 초기화했습니다.",
        .msgAuthorizeFirst: "먼저 BrainLock 권한을 허용하세요.",
        .msgChooseTargetFirst: "차단할 앱, 카테고리 또는 웹사이트를 하나 이상 선택하세요.",
        .msgNotAuthorized: "BrainLock에 Screen Time 관리 권한이 없습니다.",
        .msgAuthorizeBeforeChoosing: "앱을 선택하기 전에 BrainLock 권한을 허용하세요.",
        .msgAuthorizationFailed: "BrainLock이 권한 요청에 실패했습니다. Family Controls capability를 확인한 뒤 다시 시도하세요.",
        .offenderInstagramDuration: "1시간 8분",
        .offenderXDuration: "1시간 4분",
        .offenderYoutubeDuration: "34분",
        .previewBlockedFlow: "차단 진입 흐름",
        .previewBlockedFlowSubtitle: "차단 앱 → 실드 화면 → 그래도 들어갈래 누름 → 알림 탭 → BrainLock에서 시간 선택.",
        .simulateBlockedApp: "차단 앱 진입 보기",
        .shieldEnoughFormat: "%@ 이제 그만",
        .shieldDontYouThink: "그렇지?",
        .shieldYoureRight: "알겠어",
        .shieldLetMeInAnyway: "그래도 들어갈래",
        .unlockNotificationTitle: "이 앱은 차단되어 있어요",
        .unlockNotificationSubtitle: "탭해서 뇌에게 허락을 받아보세요",
        .unlockNotificationNow: "지금",
        .extraTimePrompt: "얼마나 더?",
        .extraTimeSubtitle: "그래, 더 스크롤해도 되는데 내가 말리긴 했다.",
        .unlockDurationFormat: "%d분",
        .temporaryUnlockActive: "추가 스크롤 시간 사용 중",
        .temporaryUnlockRemainingFormat: "%@ 후 Screen Time 차단이 다시 켜집니다",
        .resumeBlockingNow: "지금 차단 다시 켜기",
        .extraTimeAffectsHealth: "추가 시간을 누르면 뇌 건강 점수가 내려갑니다",
        .msgBlockingRestored: "차단이 다시 활성화되었습니다.",
        .msgTemporaryUnlockEnded: "추가 스크롤 시간이 끝나 차단이 다시 켜졌습니다.",
        .detoxSetupTitle: "Brain Detox",
        .detoxSetupSubtitle: "디톡스로 뇌 건강을 회복하세요",
        .detoxDuration: "지속 시간",
        .detoxAppsToBlock: "차단할 앱",
        .detoxAllApps: "모든 앱",
        .detoxSelectedApps: "선택한 앱",
        .detoxLegendaryMode: "레전더리 모드",
        .detoxLegendarySubtitle: "할 수 있는 만큼 오래 디톡스하세요",
        .detoxStartAction: "시작",
        .detoxRegenerating: "회복 중",
        .detoxTimeLeft: "남은 시간",
        .detoxBlocking: "차단",
        .detoxHealing: "브레인 케어 중이라 접근할 수 없어요",
        .detoxNeedsSelection: "선택한 앱 디톡스를 시작하려면 먼저 차단할 앱을 선택하세요.",
        .detoxNeedsAuthorization: "디톡스 모드를 시작하기 전에 BrainLock 권한을 허용하세요.",
        .quickSetup: "빠른 설정",
        .savedRules: "저장된 규칙",
        .ruleDetails: "규칙 상세",
        .startTimeLabel: "시작 시간",
        .endTimeLabel: "종료 시간",
        .activeDays: "반복 요일",
        .ruleScope: "규칙 범위",
        .deleteRule: "규칙 삭제",
        .noRulesYet: "아직 예약된 규칙이 없어요",
        .addFromQuickSetup: "빠른 설정에서 하나를 추가해 자동 차단 시간을 만들어보세요.",
        .legendaryActive: "레전더리 모드가 켜져 있어요",
        .endsAtFormat: "%@ 종료"
    ],
    .german: [
        .tabHome: "Home",
        .tabStats: "Statistik",
        .tabBlocking: "Blockieren",
        .tabSettings: "Einstellungen",
        .today: "Heute",
        .help: "Hilfe",
        .health: "Gesundheit",
        .screenTimeLabel: "BrainLock-Bildschirmzeit",
        .screenTimeValue: "2 Std. 13 Min.",
        .pickupsLabel: "Geräteaufnahmen",
        .pickupsValue: "29",
        .topOffenders: "größte Auslöser",
        .brainArtSlot: "Platz für Hirn-Grafik",
        .brainMascotAccessibility: "Gehirn-Maskottchen",
        .calendarTitle: "BrainLock-Kalender",
        .monthlyRotSummary: "monatliche rot-Übersicht",
        .totalRot: "gesamtes rot",
        .totalRotValue: "2 T. 6 Std. 20 Min.",
        .averageDailyRot: "durchschnittliches Tages-rot",
        .averageDailyRotValue: "3 Std. 1 Min.",
        .worstDay: "schlimmster Tag",
        .worstDayValue: "25. Apr. · 5 Std. 35 Min.",
        .biggestOffender: "größter Auslöser",
        .biggestOffenderValue: "X · 1 T. 4 Std. 56 Min.",
        .blockingRules: "Blockierregeln",
        .brainlockApps: "BrainLock-Apps",
        .authorization: "Autorisierung",
        .authorize: "autorisieren",
        .authorized: "autorisiert",
        .chooseAppsToBlock: "Apps zum Blockieren auswählen",
        .allRules: "alle Regeln",
        .blockSelectedAppsNow: "ausgewählte Apps jetzt blockieren",
        .blockSelectedAppsSubtitle: "verwendet Screen-Time-Shields auf diesem Gerät",
        .clearSelectedApps: "Auswahl löschen",
        .appsCountLabel: "Apps",
        .categoriesCountLabel: "Kategorien",
        .sitesCountLabel: "Websites",
        .selectionSummaryFormat: "%d Apps · %d Kategorien · %d Websites",
        .pickerHeader: "Wähle die Apps, Kategorien oder Websites aus, die BrainLock schützen soll.",
        .pickerFooter: "Diese Auswahl kannst du jederzeit ändern.",
        .settingsTitle: "Einstellungen",
        .settingsDescription: "Wähle jetzt die App-Sprache. Login, Abos und Onboarding können später ergänzt werden.",
        .appLanguage: "App-Sprache",
        .languageTitle: "Sprache",
        .languageSettingsDescription: "Wähle automatische Erkennung oder eine feste App-Sprache.",
        .languageAutomatic: "Systemsprache verwenden",
        .languageDetectedFormat: "Erkannte Sprache: %@",
        .characterArt: "Charaktergrafik",
        .screenTimeControls: "Screen-Time-Steuerung",
        .subscription: "Abonnement",
        .account: "Konto",
        .placeholderReady: "bereit für Austausch",
        .liveOnDevice: "auf dem Gerät aktiv",
        .comingLater: "später",
        .statusAuthorized: "Autorisiert",
        .statusDenied: "Abgelehnt",
        .statusNotRequested: "Nicht angefragt",
        .statusUnknown: "Unbekannt",
        .msgCanManage: "BrainLock kann nun Screen-Time-Beschränkungen auf diesem Gerät verwalten.",
        .msgSelectedAppsShielded: "Ausgewählte Apps werden jetzt durch Screen Time geschützt.",
        .msgBlockingOffSavedSelection: "Blockieren ist aus. Deine Auswahl bleibt gespeichert.",
        .msgClearedSelection: "Ausgewählte Apps und aktive Beschränkungen wurden gelöscht.",
        .msgAuthorizeFirst: "Autorisier BrainLock zuerst.",
        .msgChooseTargetFirst: "Wähle mindestens eine App, Kategorie oder Website zum Blockieren aus.",
        .msgNotAuthorized: "BrainLock ist nicht berechtigt, Screen Time zu verwalten.",
        .msgAuthorizeBeforeChoosing: "Autorisier BrainLock, bevor du Apps auswählst.",
        .msgAuthorizationFailed: "BrainLock konnte die Autorisierung nicht anfordern. Prüfe die Family-Controls-Capability und versuche es erneut.",
        .offenderInstagramDuration: "1 Std. 8 Min.",
        .offenderXDuration: "1 Std. 4 Min.",
        .offenderYoutubeDuration: "34 Min.",
        .previewBlockedFlow: "Blockierfluss-Vorschau",
        .previewBlockedFlowSubtitle: "Blockierte App → Shield → trotzdem öffnen → Benachrichtigung tippen → Zeit in BrainLock wählen.",
        .simulateBlockedApp: "Blockierten App-Start simulieren",
        .shieldEnoughFormat: "%@ reicht jetzt",
        .shieldDontYouThink: "findest du nicht?",
        .shieldYoureRight: "okay",
        .shieldLetMeInAnyway: "trotzdem rein",
        .unlockNotificationTitle: "diese App ist blockiert",
        .unlockNotificationSubtitle: "tippe hier, um dein Gehirn um Erlaubnis zu bitten",
        .unlockNotificationNow: "jetzt",
        .extraTimePrompt: "wie lange?",
        .extraTimeSubtitle: "okay, dann eben mehr scrollen. Aber ich habe es versucht.",
        .unlockDurationFormat: "%d Min.",
        .temporaryUnlockActive: "Extra-Scrollzeit aktiv",
        .temporaryUnlockRemainingFormat: "Screen-Time-Schutz kehrt in %@ zurück",
        .resumeBlockingNow: "Blockieren jetzt fortsetzen",
        .extraTimeAffectsHealth: "Jede zusätzliche Minute senkt die Gehirn-Gesundheit",
        .msgBlockingRestored: "Blockieren ist wieder aktiv.",
        .msgTemporaryUnlockEnded: "Die Extra-Scrollzeit ist abgelaufen. Blockieren ist wieder aktiv."
    ],
    .french: [
        .tabHome: "accueil",
        .tabStats: "stats",
        .tabBlocking: "blocage",
        .tabSettings: "réglages",
        .today: "aujourd'hui",
        .help: "aide",
        .health: "santé",
        .screenTimeLabel: "temps d'écran BrainLock",
        .screenTimeValue: "2 h 13 min",
        .pickupsLabel: "prises en main",
        .pickupsValue: "29",
        .topOffenders: "principaux coupables",
        .brainArtSlot: "emplacement du cerveau",
        .brainMascotAccessibility: "mascotte cerveau",
        .calendarTitle: "calendrier BrainLock",
        .monthlyRotSummary: "résumé mensuel du rot",
        .totalRot: "rot total",
        .totalRotValue: "2 j 6 h 20",
        .averageDailyRot: "rot quotidien moyen",
        .averageDailyRotValue: "3 h 1",
        .worstDay: "pire journée",
        .worstDayValue: "25 avr. · 5 h 35",
        .biggestOffender: "plus gros coupable",
        .biggestOffenderValue: "X · 1 j 4 h 56",
        .blockingRules: "règles de blocage",
        .brainlockApps: "apps BrainLock",
        .authorization: "autorisation",
        .authorize: "autoriser",
        .authorized: "autorisé",
        .chooseAppsToBlock: "choisir les apps à bloquer",
        .allRules: "toutes les règles",
        .blockSelectedAppsNow: "bloquer les apps sélectionnées maintenant",
        .blockSelectedAppsSubtitle: "utilise le bouclier Temps d'écran sur cet appareil",
        .clearSelectedApps: "effacer la sélection",
        .appsCountLabel: "apps",
        .categoriesCountLabel: "catégories",
        .sitesCountLabel: "sites",
        .selectionSummaryFormat: "%d apps · %d catégories · %d sites",
        .pickerHeader: "Choisis les apps, catégories ou sites que BrainLock doit protéger.",
        .pickerFooter: "Tu peux modifier cette sélection à tout moment.",
        .settingsTitle: "réglages",
        .settingsDescription: "Choisis la langue de l'app maintenant. Connexion, abonnement et onboarding pourront être ajoutés plus tard.",
        .appLanguage: "langue de l'app",
        .languageTitle: "langue",
        .languageSettingsDescription: "Choisis la détection automatique ou une langue fixe pour l'app.",
        .languageAutomatic: "utiliser la langue du système",
        .languageDetectedFormat: "Langue détectée : %@",
        .characterArt: "illustration du personnage",
        .screenTimeControls: "contrôle Temps d'écran",
        .subscription: "abonnement",
        .account: "compte",
        .placeholderReady: "prêt pour remplacement",
        .liveOnDevice: "actif sur l'appareil",
        .comingLater: "plus tard",
        .statusAuthorized: "Autorisé",
        .statusDenied: "Refusé",
        .statusNotRequested: "Non demandé",
        .statusUnknown: "Inconnu",
        .msgCanManage: "BrainLock peut désormais gérer les restrictions Temps d'écran sur cet appareil.",
        .msgSelectedAppsShielded: "Les apps sélectionnées sont maintenant protégées par Temps d'écran.",
        .msgBlockingOffSavedSelection: "Le blocage est désactivé. Ta sélection reste enregistrée.",
        .msgClearedSelection: "Les apps sélectionnées et les restrictions actives ont été effacées.",
        .msgAuthorizeFirst: "Autorise BrainLock d'abord.",
        .msgChooseTargetFirst: "Choisis au moins une app, catégorie ou un site à bloquer.",
        .msgNotAuthorized: "BrainLock n'est pas autorisé à gérer Temps d'écran.",
        .msgAuthorizeBeforeChoosing: "Autorise BrainLock avant de choisir des apps.",
        .msgAuthorizationFailed: "BrainLock n'a pas pu demander l'autorisation. Vérifie la capacité Family Controls et réessaie.",
        .offenderInstagramDuration: "1 h 8",
        .offenderXDuration: "1 h 4",
        .offenderYoutubeDuration: "34 min",
        .previewBlockedFlow: "aperçu du blocage",
        .previewBlockedFlowSubtitle: "App bloquée → bouclier → entrer quand même → toucher la notification → choisir le temps dans BrainLock.",
        .simulateBlockedApp: "simuler l'ouverture bloquée",
        .shieldEnoughFormat: "%@ ça suffit",
        .shieldDontYouThink: "tu ne trouves pas ?",
        .shieldYoureRight: "d'accord",
        .shieldLetMeInAnyway: "laisse-moi entrer quand même",
        .unlockNotificationTitle: "cette app est bloquée",
        .unlockNotificationSubtitle: "tape ici pour demander la permission à ton cerveau",
        .unlockNotificationNow: "maintenant",
        .extraTimePrompt: "combien de temps ?",
        .extraTimeSubtitle: "d'accord, tu peux encore scroller, mais j'aurai essayé.",
        .unlockDurationFormat: "%d min",
        .temporaryUnlockActive: "temps de scroll en plus actif",
        .temporaryUnlockRemainingFormat: "Le bouclier Temps d'écran revient dans %@",
        .resumeBlockingNow: "réactiver le blocage",
        .extraTimeAffectsHealth: "Chaque minute en plus baisse la santé du cerveau",
        .msgBlockingRestored: "Le blocage est de nouveau actif.",
        .msgTemporaryUnlockEnded: "Le temps de scroll en plus est terminé. Le blocage est de nouveau actif."
    ],
    .traditionalChinese: [
        .tabHome: "首頁",
        .tabStats: "統計",
        .tabBlocking: "封鎖",
        .tabSettings: "設定",
        .today: "今天",
        .help: "說明",
        .health: "健康度",
        .screenTimeLabel: "BrainLock 螢幕時間",
        .screenTimeValue: "2小時13分",
        .pickupsLabel: "拿起次數",
        .pickupsValue: "29",
        .topOffenders: "主要分心來源",
        .brainArtSlot: "腦部圖片位置",
        .brainMascotAccessibility: "腦部角色",
        .calendarTitle: "BrainLock 日曆",
        .monthlyRotSummary: "每月 rot 摘要",
        .totalRot: "總 rot",
        .totalRotValue: "2天6小時20分",
        .averageDailyRot: "每日平均 rot",
        .averageDailyRotValue: "3小時1分",
        .worstDay: "最糟的一天",
        .worstDayValue: "4月25日 · 5小時35分",
        .biggestOffender: "最大元凶",
        .biggestOffenderValue: "X · 1天4小時56分",
        .blockingRules: "封鎖規則",
        .brainlockApps: "BrainLock 目標 App",
        .authorization: "授權",
        .authorize: "允許",
        .authorized: "已授權",
        .chooseAppsToBlock: "選擇要封鎖的 App",
        .allRules: "全部規則",
        .blockSelectedAppsNow: "立即封鎖已選 App",
        .blockSelectedAppsSubtitle: "在此裝置上使用 Screen Time 保護",
        .clearSelectedApps: "清除已選項目",
        .appsCountLabel: "App",
        .categoriesCountLabel: "類別",
        .sitesCountLabel: "網站",
        .selectionSummaryFormat: "%d 個 App · %d 個類別 · %d 個網站",
        .pickerHeader: "選擇 BrainLock 要保護的 App、類別或網站。",
        .pickerFooter: "之後隨時都可以變更這個選擇。",
        .settingsTitle: "設定",
        .settingsDescription: "你現在可以先切換 App 語言。登入、訂閱和 onboarding 之後再加。",
        .appLanguage: "App 語言",
        .languageTitle: "語言",
        .languageSettingsDescription: "請選擇自動偵測或固定的 App 語言。",
        .languageAutomatic: "跟隨系統",
        .languageDetectedFormat: "偵測到的語言：%@",
        .characterArt: "角色圖片",
        .screenTimeControls: "Screen Time 控制",
        .subscription: "訂閱",
        .account: "帳號",
        .placeholderReady: "可隨時替換",
        .liveOnDevice: "可在裝置上使用",
        .comingLater: "稍後推出",
        .statusAuthorized: "已授權",
        .statusDenied: "已拒絕",
        .statusNotRequested: "尚未請求",
        .statusUnknown: "未知",
        .msgCanManage: "BrainLock 現在可以管理這台裝置上的 Screen Time 限制。",
        .msgSelectedAppsShielded: "已為選取的 App 套用 Screen Time 保護。",
        .msgBlockingOffSavedSelection: "封鎖已關閉，但選取內容仍會保留。",
        .msgClearedSelection: "已清除選取的 App 與目前限制。",
        .msgAuthorizeFirst: "請先授權 BrainLock。",
        .msgChooseTargetFirst: "請至少選擇一個要封鎖的 App、類別或網站。",
        .msgNotAuthorized: "BrainLock 尚未取得管理 Screen Time 的授權。",
        .msgAuthorizeBeforeChoosing: "請先授權 BrainLock，再選擇 App。",
        .msgAuthorizationFailed: "BrainLock 無法要求授權。請確認 Family Controls capability 後再試一次。",
        .offenderInstagramDuration: "1小時8分",
        .offenderXDuration: "1小時4分",
        .offenderYoutubeDuration: "34分",
        .previewBlockedFlow: "封鎖流程預覽",
        .previewBlockedFlowSubtitle: "被封鎖 App → Shield 畫面 → 還是要進去 → 點通知 → 在 BrainLock 選時間。",
        .simulateBlockedApp: "模擬進入被封鎖 App",
        .shieldEnoughFormat: "%@ 該停了",
        .shieldDontYouThink: "你不覺得嗎？",
        .shieldYoureRight: "好吧",
        .shieldLetMeInAnyway: "還是讓我進去",
        .unlockNotificationTitle: "這個 App 已被封鎖",
        .unlockNotificationSubtitle: "點這裡向你的大腦申請許可",
        .unlockNotificationNow: "現在",
        .extraTimePrompt: "還要多久？",
        .extraTimeSubtitle: "好吧，你可以再滑一下，但別說我沒勸過你。",
        .unlockDurationFormat: "%d 分",
        .temporaryUnlockActive: "額外滑動時間啟用中",
        .temporaryUnlockRemainingFormat: "%@ 後會恢復 Screen Time 封鎖",
        .resumeBlockingNow: "立即恢復封鎖",
        .extraTimeAffectsHealth: "每多給一點時間都會降低大腦健康分數",
        .msgBlockingRestored: "封鎖已重新啟用。",
        .msgTemporaryUnlockEnded: "額外滑動時間已結束，封鎖已重新啟用。"
    ],
    .spanish: [
        .tabHome: "inicio",
        .tabStats: "estadísticas",
        .tabBlocking: "bloqueo",
        .tabSettings: "ajustes",
        .today: "hoy",
        .help: "ayuda",
        .health: "salud",
        .screenTimeLabel: "tiempo en pantalla de BrainLock",
        .screenTimeValue: "2 h 13 min",
        .pickupsLabel: "levantadas",
        .pickupsValue: "29",
        .topOffenders: "principales culpables",
        .brainArtSlot: "espacio para imagen del cerebro",
        .brainMascotAccessibility: "mascota cerebro",
        .calendarTitle: "calendario BrainLock",
        .monthlyRotSummary: "resumen mensual de rot",
        .totalRot: "rot total",
        .totalRotValue: "2 d 6 h 20 min",
        .averageDailyRot: "rot diario promedio",
        .averageDailyRotValue: "3 h 1 min",
        .worstDay: "peor día",
        .worstDayValue: "25 abr. · 5 h 35 min",
        .biggestOffender: "mayor culpable",
        .biggestOffenderValue: "X · 1 d 4 h 56 min",
        .blockingRules: "reglas de bloqueo",
        .brainlockApps: "apps BrainLock",
        .authorization: "autorización",
        .authorize: "autorizar",
        .authorized: "autorizado",
        .chooseAppsToBlock: "elegir apps para bloquear",
        .allRules: "todas las reglas",
        .blockSelectedAppsNow: "bloquear apps seleccionadas ahora",
        .blockSelectedAppsSubtitle: "usa el escudo de Tiempo de uso en este dispositivo",
        .clearSelectedApps: "borrar apps seleccionadas",
        .appsCountLabel: "apps",
        .categoriesCountLabel: "categorías",
        .sitesCountLabel: "sitios",
        .selectionSummaryFormat: "%d apps · %d categorías · %d sitios",
        .pickerHeader: "Elige las apps, categorías o sitios que BrainLock debe proteger.",
        .pickerFooter: "Puedes cambiar esta selección en cualquier momento.",
        .settingsTitle: "ajustes",
        .settingsDescription: "Elige el idioma de la app ahora. Inicio de sesión, suscripciones y onboarding pueden añadirse después.",
        .appLanguage: "idioma de la app",
        .languageTitle: "idioma",
        .languageSettingsDescription: "Elige detección automática o un idioma fijo para la app.",
        .languageAutomatic: "usar idioma del sistema",
        .languageDetectedFormat: "Idioma detectado: %@",
        .characterArt: "arte del personaje",
        .screenTimeControls: "controles de Tiempo de uso",
        .subscription: "suscripción",
        .account: "cuenta",
        .placeholderReady: "listo para reemplazar",
        .liveOnDevice: "activo en el dispositivo",
        .comingLater: "próximamente",
        .statusAuthorized: "Autorizado",
        .statusDenied: "Denegado",
        .statusNotRequested: "No solicitado",
        .statusUnknown: "Desconocido",
        .msgCanManage: "BrainLock ahora puede gestionar las restricciones de Tiempo de uso en este dispositivo.",
        .msgSelectedAppsShielded: "Las apps seleccionadas ya están protegidas por Tiempo de uso.",
        .msgBlockingOffSavedSelection: "El bloqueo está apagado. Tu selección sigue guardada.",
        .msgClearedSelection: "Se borraron las apps seleccionadas y las restricciones activas.",
        .msgAuthorizeFirst: "Autoriza BrainLock primero.",
        .msgChooseTargetFirst: "Elige al menos una app, categoría o sitio para bloquear.",
        .msgNotAuthorized: "BrainLock no está autorizado para gestionar Tiempo de uso.",
        .msgAuthorizeBeforeChoosing: "Autoriza BrainLock antes de elegir apps.",
        .msgAuthorizationFailed: "BrainLock no pudo solicitar la autorización. Revisa la capability de Family Controls y vuelve a intentarlo.",
        .offenderInstagramDuration: "1 h 8 min",
        .offenderXDuration: "1 h 4 min",
        .offenderYoutubeDuration: "34 min",
        .previewBlockedFlow: "flujo de bloqueo",
        .previewBlockedFlowSubtitle: "App bloqueada → pantalla shield → déjame entrar igual → tocar la notificación → elegir tiempo en BrainLock.",
        .simulateBlockedApp: "simular app bloqueada",
        .shieldEnoughFormat: "%@ ya fue suficiente",
        .shieldDontYouThink: "¿no crees?",
        .shieldYoureRight: "está bien",
        .shieldLetMeInAnyway: "déjame entrar igual",
        .unlockNotificationTitle: "esta app está bloqueada",
        .unlockNotificationSubtitle: "toca aquí para pedir permiso a tu cerebro",
        .unlockNotificationNow: "ahora",
        .extraTimePrompt: "¿cuánto tiempo?",
        .extraTimeSubtitle: "vale, sigue desplazándote un poco más, pero que conste que lo intenté.",
        .unlockDurationFormat: "%d min",
        .temporaryUnlockActive: "tiempo extra de scroll activo",
        .temporaryUnlockRemainingFormat: "El bloqueo de Tiempo de uso vuelve en %@",
        .resumeBlockingNow: "reanudar bloqueo ahora",
        .extraTimeAffectsHealth: "Cada minuto extra baja la salud del cerebro",
        .msgBlockingRestored: "El bloqueo vuelve a estar activo.",
        .msgTemporaryUnlockEnded: "Se acabó el tiempo extra de scroll. El bloqueo vuelve a estar activo."
    ],
    .portugueseBrazil: [
        .tabHome: "início",
        .tabStats: "estatísticas",
        .tabBlocking: "bloqueio",
        .tabSettings: "ajustes",
        .today: "hoje",
        .help: "ajuda",
        .health: "saúde",
        .screenTimeLabel: "tempo de tela do BrainLock",
        .screenTimeValue: "2 h 13 min",
        .pickupsLabel: "pegadas",
        .pickupsValue: "29",
        .topOffenders: "principais culpados",
        .brainArtSlot: "espaço da imagem do cérebro",
        .brainMascotAccessibility: "mascote cérebro",
        .calendarTitle: "calendário BrainLock",
        .monthlyRotSummary: "resumo mensal de rot",
        .totalRot: "rot total",
        .totalRotValue: "2 d 6 h 20 min",
        .averageDailyRot: "rot diário médio",
        .averageDailyRotValue: "3 h 1 min",
        .worstDay: "pior dia",
        .worstDayValue: "25 abr. · 5 h 35 min",
        .biggestOffender: "maior culpado",
        .biggestOffenderValue: "X · 1 d 4 h 56 min",
        .blockingRules: "regras de bloqueio",
        .brainlockApps: "apps BrainLock",
        .authorization: "autorização",
        .authorize: "autorizar",
        .authorized: "autorizado",
        .chooseAppsToBlock: "escolher apps para bloquear",
        .allRules: "todas as regras",
        .blockSelectedAppsNow: "bloquear apps selecionados agora",
        .blockSelectedAppsSubtitle: "usa o escudo do Tempo de Uso neste dispositivo",
        .clearSelectedApps: "limpar apps selecionados",
        .appsCountLabel: "apps",
        .categoriesCountLabel: "categorias",
        .sitesCountLabel: "sites",
        .selectionSummaryFormat: "%d apps · %d categorias · %d sites",
        .pickerHeader: "Escolha os apps, categorias ou sites que o BrainLock deve proteger.",
        .pickerFooter: "Você pode mudar esta seleção a qualquer momento.",
        .settingsTitle: "ajustes",
        .settingsDescription: "Escolha o idioma do app agora. Login, assinatura e onboarding podem ser adicionados depois.",
        .appLanguage: "idioma do app",
        .languageTitle: "idioma",
        .languageSettingsDescription: "Escolha detecção automática ou um idioma fixo para o app.",
        .languageAutomatic: "usar idioma do sistema",
        .languageDetectedFormat: "Idioma detectado: %@",
        .characterArt: "arte do personagem",
        .screenTimeControls: "controles de Tempo de Uso",
        .subscription: "assinatura",
        .account: "conta",
        .placeholderReady: "pronto para troca",
        .liveOnDevice: "ativo no dispositivo",
        .comingLater: "em breve",
        .statusAuthorized: "Autorizado",
        .statusDenied: "Negado",
        .statusNotRequested: "Não solicitado",
        .statusUnknown: "Desconhecido",
        .msgCanManage: "O BrainLock agora pode gerenciar as restrições de Tempo de Uso neste dispositivo.",
        .msgSelectedAppsShielded: "Os apps selecionados agora estão protegidos pelo Tempo de Uso.",
        .msgBlockingOffSavedSelection: "O bloqueio está desligado. Sua seleção continua salva.",
        .msgClearedSelection: "Os apps selecionados e as restrições ativas foram limpos.",
        .msgAuthorizeFirst: "Autorize o BrainLock primeiro.",
        .msgChooseTargetFirst: "Escolha pelo menos um app, categoria ou site para bloquear.",
        .msgNotAuthorized: "O BrainLock não está autorizado a gerenciar o Tempo de Uso.",
        .msgAuthorizeBeforeChoosing: "Autorize o BrainLock antes de escolher apps.",
        .msgAuthorizationFailed: "O BrainLock não conseguiu solicitar autorização. Verifique a capability Family Controls e tente novamente.",
        .offenderInstagramDuration: "1 h 8 min",
        .offenderXDuration: "1 h 4 min",
        .offenderYoutubeDuration: "34 min",
        .previewBlockedFlow: "fluxo de bloqueio",
        .previewBlockedFlowSubtitle: "App bloqueado → shield → entrar mesmo assim → tocar na notificação → escolher o tempo no BrainLock.",
        .simulateBlockedApp: "simular app bloqueado",
        .shieldEnoughFormat: "%@ já deu",
        .shieldDontYouThink: "não acha?",
        .shieldYoureRight: "tá bom",
        .shieldLetMeInAnyway: "me deixa entrar mesmo assim",
        .unlockNotificationTitle: "este app está bloqueado",
        .unlockNotificationSubtitle: "toque aqui para pedir permissão ao seu cérebro",
        .unlockNotificationNow: "agora",
        .extraTimePrompt: "por quanto tempo?",
        .extraTimeSubtitle: "tá, pode rolar mais um pouco, mas eu tentei te avisar.",
        .unlockDurationFormat: "%d min",
        .temporaryUnlockActive: "tempo extra de rolagem ativo",
        .temporaryUnlockRemainingFormat: "O bloqueio do Tempo de Uso volta em %@",
        .resumeBlockingNow: "reativar bloqueio agora",
        .extraTimeAffectsHealth: "Cada minuto extra reduz a saúde do cérebro",
        .msgBlockingRestored: "O bloqueio está ativo novamente.",
        .msgTemporaryUnlockEnded: "O tempo extra de rolagem terminou. O bloqueio está ativo novamente."
    ]
    ]

    let featureTranslations: [AppLanguage: [AppTextKey: String]] = [
        .english: [
            .blockingNowTitle: "Blocking now",
            .brickModeTitle: "Brick Mode",
            .statusLive: "Live",
            .statusPaused: "Paused",
            .statusScheduled: "Scheduled",
            .saveRule: "Save Rule",
            .updateRule: "Update Rule",
            .customRule: "Custom Rule",
            .newBadge: "New",
            .quickWeekendDetoxTitle: "Weekend Detox",
            .quickWeekendDetoxSubtitle: "Blocks distracting apps all day on weekends",
            .quickEveningWindDownTitle: "Evening Wind Down",
            .quickEveningWindDownSubtitle: "Blocks distracting apps from 8 PM to 11 PM",
            .quickWorkFocusTitle: "Work Focus",
            .quickWorkFocusSubtitle: "Blocks distracting apps from 9 AM to 5 PM on weekdays",
            .quickMindfulMorningTitle: "Mindful Morning",
            .quickMindfulMorningSubtitle: "Blocks distracting apps from 6 AM to 9 AM",
            .scheduleNoDays: "No days",
            .scheduleEveryDay: "Every day",
            .scheduleWeekdays: "Mon-Fri",
            .scheduleWeekend: "Weekend"
        ],
        .japanese: [
            .tabDetox: "デトックス",
            .endDetox: "デトックス終了",
            .detoxSetupTitle: "Brain Detox",
            .detoxSetupSubtitle: "デトックスで脳の健康を回復",
            .detoxDuration: "時間",
            .detoxAppsToBlock: "ブロックするアプリ",
            .detoxAllApps: "すべてのアプリ",
            .detoxSelectedApps: "選択したアプリ",
            .detoxLegendaryMode: "レジェンダリーモード",
            .detoxLegendarySubtitle: "できる限り長くデトックス",
            .detoxStartAction: "開始",
            .detoxRegenerating: "回復中",
            .detoxTimeLeft: "残り時間",
            .detoxBlocking: "ブロック",
            .detoxHealing: "脳が回復しています",
            .detoxNeedsSelection: "選択アプリのデトックスを始める前に、ブロックするアプリを選んでください。",
            .detoxNeedsAuthorization: "デトックスモードを始める前にBrainLockを許可してください。",
            .quickSetup: "クイック設定",
            .savedRules: "保存したルール",
            .ruleDetails: "ルール詳細",
            .startTimeLabel: "開始時間",
            .endTimeLabel: "終了時間",
            .activeDays: "繰り返し曜日",
            .ruleScope: "ルール範囲",
            .deleteRule: "ルールを削除",
            .noRulesYet: "まだスケジュールされたルールはありません",
            .addFromQuickSetup: "クイック設定から追加して、自動ブロック時間を作成しましょう。",
            .legendaryActive: "レジェンダリーモードが有効です",
            .endsAtFormat: "%@に終了",
            .blockingNowTitle: "今すぐブロック",
            .brickModeTitle: "ブリックモード",
            .statusLive: "実行中",
            .statusPaused: "停止",
            .statusScheduled: "予定済み",
            .saveRule: "ルールを保存",
            .updateRule: "ルールを更新",
            .customRule: "カスタムルール",
            .newBadge: "新規",
            .quickWeekendDetoxTitle: "週末デトックス",
            .quickWeekendDetoxSubtitle: "週末は気が散るアプリを終日ブロック",
            .quickEveningWindDownTitle: "夜のクールダウン",
            .quickEveningWindDownSubtitle: "20時から23時まで気が散るアプリをブロック",
            .quickWorkFocusTitle: "仕事フォーカス",
            .quickWorkFocusSubtitle: "平日9時から17時まで気が散るアプリをブロック",
            .quickMindfulMorningTitle: "マインドフルな朝",
            .quickMindfulMorningSubtitle: "6時から9時まで気が散るアプリをブロック",
            .scheduleNoDays: "曜日なし",
            .scheduleEveryDay: "毎日",
            .scheduleWeekdays: "月-金",
            .scheduleWeekend: "週末"
        ],
        .korean: [
            .blockingNowTitle: "지금 차단 중",
            .brickModeTitle: "브릭 모드",
            .statusLive: "실행 중",
            .statusPaused: "일시정지",
            .statusScheduled: "예약됨",
            .saveRule: "규칙 저장",
            .updateRule: "규칙 업데이트",
            .customRule: "사용자 규칙",
            .newBadge: "신규",
            .quickWeekendDetoxTitle: "주말 디톡스",
            .quickWeekendDetoxSubtitle: "주말에는 방해되는 앱을 하루 종일 차단해요",
            .quickEveningWindDownTitle: "저녁 마무리",
            .quickEveningWindDownSubtitle: "오후 8시부터 11시까지 방해 앱을 차단해요",
            .quickWorkFocusTitle: "업무 집중",
            .quickWorkFocusSubtitle: "평일 오전 9시부터 오후 5시까지 방해 앱을 차단해요",
            .quickMindfulMorningTitle: "마음 챙김 아침",
            .quickMindfulMorningSubtitle: "오전 6시부터 9시까지 방해 앱을 차단해요",
            .scheduleNoDays: "요일 없음",
            .scheduleEveryDay: "매일",
            .scheduleWeekdays: "월-금",
            .scheduleWeekend: "주말"
        ],
        .german: [
            .tabDetox: "Detox",
            .endDetox: "Detox beenden",
            .detoxSetupTitle: "Brain Detox",
            .detoxSetupSubtitle: "Entgifte, um deine Gehirngesundheit zu heilen",
            .detoxDuration: "Dauer",
            .detoxAppsToBlock: "Zu blockierende Apps",
            .detoxAllApps: "Alle Apps",
            .detoxSelectedApps: "Ausgewählte Apps",
            .detoxLegendaryMode: "Legendary-Modus",
            .detoxLegendarySubtitle: "Entgifte so lange du kannst",
            .detoxStartAction: "Starten",
            .detoxRegenerating: "Regeneriert",
            .detoxTimeLeft: "VERBLEIBENDE ZEIT",
            .detoxBlocking: "Blockiert",
            .detoxHealing: "Dein Gehirn heilt sich",
            .detoxNeedsSelection: "Wähle zuerst Apps aus, bevor du einen Detox für ausgewählte Apps startest.",
            .detoxNeedsAuthorization: "Autorisier BrainLock, bevor du den Detox-Modus startest.",
            .quickSetup: "Schnellstart",
            .savedRules: "Gespeicherte Regeln",
            .ruleDetails: "Regeldetails",
            .startTimeLabel: "Startzeit",
            .endTimeLabel: "Endzeit",
            .activeDays: "Aktive Tage",
            .ruleScope: "Regelbereich",
            .deleteRule: "Regel löschen",
            .noRulesYet: "Noch keine geplanten Regeln",
            .addFromQuickSetup: "Füge eine Vorlage aus dem Schnellstart hinzu, um Blockierzeiten zu automatisieren.",
            .legendaryActive: "Legendary-Modus ist aktiv",
            .endsAtFormat: "Endet um %@",
            .blockingNowTitle: "Jetzt blockieren",
            .brickModeTitle: "Brick Mode",
            .statusLive: "Aktiv",
            .statusPaused: "Pausiert",
            .statusScheduled: "Geplant",
            .saveRule: "Regel speichern",
            .updateRule: "Regel aktualisieren",
            .customRule: "Eigene Regel",
            .newBadge: "Neu",
            .quickWeekendDetoxTitle: "Wochenend-Detox",
            .quickWeekendDetoxSubtitle: "Blockiert ablenkende Apps am Wochenende den ganzen Tag",
            .quickEveningWindDownTitle: "Abendruhe",
            .quickEveningWindDownSubtitle: "Blockiert ablenkende Apps von 20 bis 23 Uhr",
            .quickWorkFocusTitle: "Arbeitsfokus",
            .quickWorkFocusSubtitle: "Blockiert ablenkende Apps werktags von 9 bis 17 Uhr",
            .quickMindfulMorningTitle: "Achtsamer Morgen",
            .quickMindfulMorningSubtitle: "Blockiert ablenkende Apps von 6 bis 9 Uhr",
            .scheduleNoDays: "Keine Tage",
            .scheduleEveryDay: "Jeden Tag",
            .scheduleWeekdays: "Mo-Fr",
            .scheduleWeekend: "Wochenende"
        ],
        .french: [
            .tabDetox: "detox",
            .endDetox: "fin detox",
            .detoxSetupTitle: "Brain Detox",
            .detoxSetupSubtitle: "Détox pour réparer la santé de ton cerveau",
            .detoxDuration: "Durée",
            .detoxAppsToBlock: "Apps à bloquer",
            .detoxAllApps: "Toutes les apps",
            .detoxSelectedApps: "Apps sélectionnées",
            .detoxLegendaryMode: "Mode légendaire",
            .detoxLegendarySubtitle: "Détox aussi longtemps que possible",
            .detoxStartAction: "Démarrer",
            .detoxRegenerating: "Régénération",
            .detoxTimeLeft: "TEMPS RESTANT",
            .detoxBlocking: "Blocage",
            .detoxHealing: "Ton cerveau est en train de guérir",
            .detoxNeedsSelection: "Choisis des apps à bloquer avant de lancer une détox sur les apps sélectionnées.",
            .detoxNeedsAuthorization: "Autorise BrainLock avant de démarrer le mode detox.",
            .quickSetup: "Configuration rapide",
            .savedRules: "Règles enregistrées",
            .ruleDetails: "Détails de la règle",
            .startTimeLabel: "Heure de début",
            .endTimeLabel: "Heure de fin",
            .activeDays: "Jours actifs",
            .ruleScope: "Portée de la règle",
            .deleteRule: "Supprimer la règle",
            .noRulesYet: "Aucune règle planifiée pour le moment",
            .addFromQuickSetup: "Ajoute-en une depuis la configuration rapide pour automatiser les périodes de blocage.",
            .legendaryActive: "Le mode légendaire est actif",
            .endsAtFormat: "Se termine à %@",
            .blockingNowTitle: "Blocage en cours",
            .brickModeTitle: "Mode brique",
            .statusLive: "Actif",
            .statusPaused: "En pause",
            .statusScheduled: "Planifié",
            .saveRule: "Enregistrer la règle",
            .updateRule: "Mettre à jour la règle",
            .customRule: "Règle personnalisée",
            .newBadge: "Nouveau",
            .quickWeekendDetoxTitle: "Détox week-end",
            .quickWeekendDetoxSubtitle: "Bloque les apps distrayantes toute la journée le week-end",
            .quickEveningWindDownTitle: "Retour au calme",
            .quickEveningWindDownSubtitle: "Bloque les apps distrayantes de 20 h à 23 h",
            .quickWorkFocusTitle: "Focus travail",
            .quickWorkFocusSubtitle: "Bloque les apps distrayantes de 9 h à 17 h en semaine",
            .quickMindfulMorningTitle: "Matin attentif",
            .quickMindfulMorningSubtitle: "Bloque les apps distrayantes de 6 h à 9 h",
            .scheduleNoDays: "Aucun jour",
            .scheduleEveryDay: "Tous les jours",
            .scheduleWeekdays: "Lun-ven",
            .scheduleWeekend: "Week-end"
        ],
        .simplifiedChinese: [
            .tabHome: "首页",
            .tabStats: "记录",
            .tabBlocking: "屏蔽",
            .tabSettings: "设置",
            .tabDetox: "排毒",
            .endDetox: "结束排毒",
            .today: "今天",
            .help: "帮助",
            .health: "健康度",
            .screenTimeLabel: "BrainLock 屏幕时间",
            .screenTimeValue: "2小时13分",
            .pickupsLabel: "拿起次数",
            .pickupsValue: "29",
            .topOffenders: "最上头的应用",
            .brainArtSlot: "大脑图片位置",
            .brainMascotAccessibility: "大脑角色",
            .calendarTitle: "BrainLock 日历",
            .monthlyRotSummary: "月度 rot 汇总",
            .totalRot: "总 rot",
            .totalRotValue: "2天6小时20分",
            .averageDailyRot: "日均 rot",
            .averageDailyRotValue: "3小时1分",
            .worstDay: "最糟的一天",
            .worstDayValue: "4月25日 · 5小时35分",
            .biggestOffender: "最大元凶",
            .biggestOffenderValue: "X · 1天4小时56分",
            .blockingRules: "屏蔽规则",
            .brainlockApps: "BrainLock 目标应用",
            .authorization: "授权",
            .authorize: "允许",
            .authorized: "已授权",
            .chooseAppsToBlock: "选择要屏蔽的应用",
            .allRules: "全部规则",
            .blockSelectedAppsNow: "立即屏蔽已选应用",
            .blockSelectedAppsSubtitle: "在这台设备上使用 Screen Time 屏蔽",
            .clearSelectedApps: "清除已选项目",
            .appsCountLabel: "应用",
            .categoriesCountLabel: "分类",
            .sitesCountLabel: "网站",
            .selectionSummaryFormat: "%d 个应用 · %d 个分类 · %d 个网站",
            .pickerHeader: "选择 BrainLock 需要屏蔽的应用、分类或网站。",
            .pickerFooter: "你之后可以随时修改这个选择。",
            .settingsTitle: "设置",
            .settingsDescription: "现在可以先切换应用语言。登录、订阅和引导页之后再加。",
            .appLanguage: "应用语言",
            .languageTitle: "语言",
            .languageSettingsDescription: "请选择自动检测或固定应用语言。",
            .languageAutomatic: "跟随系统",
            .languageDetectedFormat: "检测到的语言：%@",
            .characterArt: "角色图片",
            .screenTimeControls: "Screen Time 控制",
            .subscription: "订阅",
            .account: "账号",
            .placeholderReady: "可随时替换",
            .liveOnDevice: "可在设备上使用",
            .comingLater: "稍后推出",
            .statusAuthorized: "已授权",
            .statusDenied: "已拒绝",
            .statusNotRequested: "尚未请求",
            .statusUnknown: "未知",
            .msgCanManage: "BrainLock 现在可以管理这台设备上的 Screen Time 限制。",
            .msgSelectedAppsShielded: "已为所选应用启用 Screen Time 屏蔽。",
            .msgBlockingOffSavedSelection: "屏蔽已关闭，但所选内容仍会保留。",
            .msgClearedSelection: "已清除所选应用和当前限制。",
            .msgAuthorizeFirst: "请先授权 BrainLock。",
            .msgChooseTargetFirst: "请至少选择一个要屏蔽的应用、分类或网站。",
            .msgNotAuthorized: "BrainLock 还没有管理 Screen Time 的权限。",
            .msgAuthorizeBeforeChoosing: "请先授权 BrainLock，再选择应用。",
            .msgAuthorizationFailed: "BrainLock 无法请求授权。请检查 Family Controls capability 后重试。",
            .offenderInstagramDuration: "1小时8分",
            .offenderXDuration: "1小时4分",
            .offenderYoutubeDuration: "34分",
            .previewBlockedFlow: "屏蔽流程预览",
            .previewBlockedFlowSubtitle: "被屏蔽应用 → Shield 画面 → 仍然进入 → 点通知 → 在 BrainLock 里选时间。",
            .simulateBlockedApp: "模拟进入被屏蔽应用",
            .shieldEnoughFormat: "%@ 差不多该停了",
            .shieldDontYouThink: "你不觉得吗？",
            .shieldYoureRight: "好吧",
            .shieldLetMeInAnyway: "还是让我进去",
            .unlockNotificationTitle: "这个应用已被屏蔽",
            .unlockNotificationSubtitle: "点这里向你的大脑申请许可",
            .unlockNotificationNow: "现在",
            .extraTimePrompt: "还要多久？",
            .extraTimeSubtitle: "好吧，你可以再刷一会儿，但别说我没提醒你。",
            .unlockDurationFormat: "%d 分钟",
            .temporaryUnlockActive: "额外刷屏时间已开启",
            .temporaryUnlockRemainingFormat: "%@ 后恢复 Screen Time 屏蔽",
            .resumeBlockingNow: "立即恢复屏蔽",
            .extraTimeAffectsHealth: "每多给一点时间都会降低大脑健康分数",
            .msgBlockingRestored: "屏蔽已重新启用。",
            .msgTemporaryUnlockEnded: "额外刷屏时间已结束，屏蔽已重新启用。",
            .detoxSetupTitle: "Brain Detox",
            .detoxSetupSubtitle: "排毒来修复你的大脑健康",
            .detoxDuration: "时长",
            .detoxAppsToBlock: "要屏蔽的应用",
            .detoxAllApps: "所有应用",
            .detoxSelectedApps: "已选应用",
            .detoxLegendaryMode: "传奇模式",
            .detoxLegendarySubtitle: "尽可能坚持更久的排毒",
            .detoxStartAction: "开始",
            .detoxRegenerating: "恢复中",
            .detoxTimeLeft: "剩余时间",
            .detoxBlocking: "屏蔽中",
            .detoxHealing: "处于大脑护航模式，暂时无法访问",
            .detoxNeedsSelection: "开始已选应用排毒前，请先选择要屏蔽的应用。",
            .detoxNeedsAuthorization: "开始排毒模式前，请先授权 BrainLock。",
            .quickSetup: "快速设置",
            .savedRules: "已保存规则",
            .ruleDetails: "规则详情",
            .startTimeLabel: "开始时间",
            .endTimeLabel: "结束时间",
            .activeDays: "生效日期",
            .ruleScope: "规则范围",
            .deleteRule: "删除规则",
            .noRulesYet: "还没有已安排的规则",
            .addFromQuickSetup: "从快速设置里加一个，自动安排屏蔽时间。",
            .legendaryActive: "传奇模式已开启",
            .endsAtFormat: "%@ 结束",
            .blockingNowTitle: "当前正在屏蔽",
            .brickModeTitle: "砖墙模式",
            .statusLive: "生效中",
            .statusPaused: "已暂停",
            .statusScheduled: "已计划",
            .saveRule: "保存规则",
            .updateRule: "更新规则",
            .customRule: "自定义规则",
            .newBadge: "新建",
            .quickWeekendDetoxTitle: "周末排毒",
            .quickWeekendDetoxSubtitle: "周末全天屏蔽分心应用",
            .quickEveningWindDownTitle: "夜间放松",
            .quickEveningWindDownSubtitle: "晚上 8 点到 11 点屏蔽分心应用",
            .quickWorkFocusTitle: "工作专注",
            .quickWorkFocusSubtitle: "工作日上午 9 点到下午 5 点屏蔽分心应用",
            .quickMindfulMorningTitle: "正念早晨",
            .quickMindfulMorningSubtitle: "上午 6 点到 9 点屏蔽分心应用",
            .scheduleNoDays: "无日期",
            .scheduleEveryDay: "每天",
            .scheduleWeekdays: "周一至周五",
            .scheduleWeekend: "周末"
        ],
        .traditionalChinese: [
            .tabDetox: "排毒",
            .endDetox: "結束排毒",
            .detoxSetupTitle: "Brain Detox",
            .detoxSetupSubtitle: "排毒來修復你的大腦健康",
            .detoxDuration: "時長",
            .detoxAppsToBlock: "要封鎖的 App",
            .detoxAllApps: "所有 App",
            .detoxSelectedApps: "已選 App",
            .detoxLegendaryMode: "傳奇模式",
            .detoxLegendarySubtitle: "盡可能撐更久的排毒",
            .detoxStartAction: "開始",
            .detoxRegenerating: "恢復中",
            .detoxTimeLeft: "剩餘時間",
            .detoxBlocking: "封鎖中",
            .detoxHealing: "你的大腦正在恢復",
            .detoxNeedsSelection: "開始已選 App 排毒前，請先選擇要封鎖的 App。",
            .detoxNeedsAuthorization: "開始排毒模式前，請先授權 BrainLock。",
            .quickSetup: "快速設定",
            .savedRules: "已儲存規則",
            .ruleDetails: "規則詳情",
            .startTimeLabel: "開始時間",
            .endTimeLabel: "結束時間",
            .activeDays: "生效日",
            .ruleScope: "規則範圍",
            .deleteRule: "刪除規則",
            .noRulesYet: "還沒有排程規則",
            .addFromQuickSetup: "從快速設定新增一個，自動安排封鎖時段。",
            .legendaryActive: "傳奇模式已開啟",
            .endsAtFormat: "%@ 結束",
            .blockingNowTitle: "目前正在封鎖",
            .brickModeTitle: "磚牆模式",
            .statusLive: "生效中",
            .statusPaused: "已暫停",
            .statusScheduled: "已排程",
            .saveRule: "儲存規則",
            .updateRule: "更新規則",
            .customRule: "自訂規則",
            .newBadge: "新增",
            .quickWeekendDetoxTitle: "週末排毒",
            .quickWeekendDetoxSubtitle: "週末全天封鎖分心 App",
            .quickEveningWindDownTitle: "夜間放鬆",
            .quickEveningWindDownSubtitle: "晚上 8 點到 11 點封鎖分心 App",
            .quickWorkFocusTitle: "工作專注",
            .quickWorkFocusSubtitle: "平日上午 9 點到下午 5 點封鎖分心 App",
            .quickMindfulMorningTitle: "正念早晨",
            .quickMindfulMorningSubtitle: "上午 6 點到 9 點封鎖分心 App",
            .scheduleNoDays: "沒有日期",
            .scheduleEveryDay: "每天",
            .scheduleWeekdays: "週一至週五",
            .scheduleWeekend: "週末"
        ],
        .spanish: [
            .tabDetox: "detox",
            .endDetox: "terminar detox",
            .detoxSetupTitle: "Brain Detox",
            .detoxSetupSubtitle: "Haz detox para curar la salud de tu cerebro",
            .detoxDuration: "Duración",
            .detoxAppsToBlock: "Apps a bloquear",
            .detoxAllApps: "Todas las apps",
            .detoxSelectedApps: "Apps seleccionadas",
            .detoxLegendaryMode: "Modo legendario",
            .detoxLegendarySubtitle: "Haz detox todo lo que puedas",
            .detoxStartAction: "Empezar",
            .detoxRegenerating: "Regenerando",
            .detoxTimeLeft: "TIEMPO RESTANTE",
            .detoxBlocking: "Bloqueo",
            .detoxHealing: "Tu cerebro se está curando",
            .detoxNeedsSelection: "Elige apps para bloquear antes de iniciar un detox de apps seleccionadas.",
            .detoxNeedsAuthorization: "Autoriza BrainLock antes de iniciar el modo detox.",
            .quickSetup: "Configuración rápida",
            .savedRules: "Reglas guardadas",
            .ruleDetails: "Detalles de la regla",
            .startTimeLabel: "Hora de inicio",
            .endTimeLabel: "Hora de fin",
            .activeDays: "Días activos",
            .ruleScope: "Alcance de la regla",
            .deleteRule: "Eliminar regla",
            .noRulesYet: "Todavía no hay reglas programadas",
            .addFromQuickSetup: "Añade una desde Configuración rápida para automatizar los bloqueos.",
            .legendaryActive: "El modo legendario está activo",
            .endsAtFormat: "Termina a las %@",
            .blockingNowTitle: "Bloqueando ahora",
            .brickModeTitle: "Modo ladrillo",
            .statusLive: "Activo",
            .statusPaused: "Pausado",
            .statusScheduled: "Programado",
            .saveRule: "Guardar regla",
            .updateRule: "Actualizar regla",
            .customRule: "Regla personalizada",
            .newBadge: "Nuevo",
            .quickWeekendDetoxTitle: "Detox de fin de semana",
            .quickWeekendDetoxSubtitle: "Bloquea apps distractoras todo el día durante el fin de semana",
            .quickEveningWindDownTitle: "Desconexión nocturna",
            .quickEveningWindDownSubtitle: "Bloquea apps distractoras de 8 p. m. a 11 p. m.",
            .quickWorkFocusTitle: "Enfoque de trabajo",
            .quickWorkFocusSubtitle: "Bloquea apps distractoras de 9 a. m. a 5 p. m. entre semana",
            .quickMindfulMorningTitle: "Mañana consciente",
            .quickMindfulMorningSubtitle: "Bloquea apps distractoras de 6 a. m. a 9 a. m.",
            .scheduleNoDays: "Sin días",
            .scheduleEveryDay: "Todos los días",
            .scheduleWeekdays: "Lun-vie",
            .scheduleWeekend: "Fin de semana"
        ],
        .portugueseBrazil: [
            .tabDetox: "detox",
            .endDetox: "encerrar detox",
            .detoxSetupTitle: "Brain Detox",
            .detoxSetupSubtitle: "Faça detox para recuperar a saúde do seu cérebro",
            .detoxDuration: "Duração",
            .detoxAppsToBlock: "Apps para bloquear",
            .detoxAllApps: "Todos os apps",
            .detoxSelectedApps: "Apps selecionados",
            .detoxLegendaryMode: "Modo lendário",
            .detoxLegendarySubtitle: "Faça detox pelo maior tempo que conseguir",
            .detoxStartAction: "Começar",
            .detoxRegenerating: "Regenerando",
            .detoxTimeLeft: "TEMPO RESTANTE",
            .detoxBlocking: "Bloqueio",
            .detoxHealing: "Seu cérebro está se recuperando",
            .detoxNeedsSelection: "Escolha apps para bloquear antes de iniciar um detox de apps selecionados.",
            .detoxNeedsAuthorization: "Autorize o BrainLock antes de iniciar o modo detox.",
            .quickSetup: "Configuração rápida",
            .savedRules: "Regras salvas",
            .ruleDetails: "Detalhes da regra",
            .startTimeLabel: "Hora de início",
            .endTimeLabel: "Hora de fim",
            .activeDays: "Dias ativos",
            .ruleScope: "Escopo da regra",
            .deleteRule: "Excluir regra",
            .noRulesYet: "Ainda não há regras agendadas",
            .addFromQuickSetup: "Adicione uma da Configuração rápida para automatizar os períodos de bloqueio.",
            .legendaryActive: "O modo lendário está ativo",
            .endsAtFormat: "Termina às %@",
            .blockingNowTitle: "Bloqueando agora",
            .brickModeTitle: "Modo tijolo",
            .statusLive: "Ativo",
            .statusPaused: "Pausado",
            .statusScheduled: "Agendado",
            .saveRule: "Salvar regra",
            .updateRule: "Atualizar regra",
            .customRule: "Regra personalizada",
            .newBadge: "Novo",
            .quickWeekendDetoxTitle: "Detox de fim de semana",
            .quickWeekendDetoxSubtitle: "Bloqueia apps que distraem o dia todo nos fins de semana",
            .quickEveningWindDownTitle: "Desacelerar à noite",
            .quickEveningWindDownSubtitle: "Bloqueia apps que distraem das 20h às 23h",
            .quickWorkFocusTitle: "Foco no trabalho",
            .quickWorkFocusSubtitle: "Bloqueia apps que distraem das 9h às 17h em dias úteis",
            .quickMindfulMorningTitle: "Manhã consciente",
            .quickMindfulMorningSubtitle: "Bloqueia apps que distraem das 6h às 9h",
            .scheduleNoDays: "Sem dias",
            .scheduleEveryDay: "Todos os dias",
            .scheduleWeekdays: "Seg-sex",
            .scheduleWeekend: "Fim de semana"
        ]
    ]

    let petPivotTranslations: [AppLanguage: [AppTextKey: String]] = [
        .english: [
            .tabDetox: "care",
            .endDetox: "end care",
            .homeHelpTitle: "How BrainPet works",
            .homeHelpIntro: "Your brain energy changes when you ask for extra time, finish care sessions, or have a quiet day.",
            .homeHelpEnergyTitle: "Brain energy",
            .homeHelpEnergyBody: "Higher energy means your brain pet is in better shape. The small number shows the change from the previous day.",
            .homeHelpRecoveryTitle: "Energy Recovery",
            .homeHelpRecoveryBody: "Your Brain Pet recovers energy when you actively use Brain Care or patiently resist the urge to open blocked apps. A perfect day without unlocking blocked apps yields the highest recovery!",
            .homeHelpUsageTitle: "Free-roam time",
            .homeHelpUsageBody: "This counts the extra minutes you chose after a guarded app asked for permission.",
            .homeHelpGuardTitle: "Guarded taps",
            .homeHelpGuardBody: "Each blocked attempt is counted so you can see how often BrainPet protected you.",
            .scoreHelpTitle: "Score guide",
            .scoreHelpIntro: "Brain energy rises when BrainPet gets protected time, and drops when extra time spends that energy.",
            .scoreHelpUpCareTitle: "Finish care",
            .scoreHelpUpCareBody: "Care sessions give BrainPet recovery points. Longer focused care usually helps more.",
            .scoreHelpUpQuietTitle: "Keep a quiet day",
            .scoreHelpUpQuietBody: "A day with guarded apps left unopened can add a quiet-day bonus.",
            .scoreHelpDownExtraTitle: "Ask for extra time",
            .scoreHelpDownExtraBody: "Opening a guarded app for extra minutes spends brain energy right away.",
            .scoreHelpDownRepeatedTitle: "Repeat small unlocks",
            .scoreHelpDownRepeatedBody: "Many quick unlocks in one day can drain more than one intentional check.",
            .brainEnergy: "brain energy",
            .health: "brain energy",
            .petEnergy: "brain energy",
            .screenTimeLabel: "free-roam time",
            .pickupsLabel: "guarded taps",
            .topOffenders: "Top Offenders",
            .brainMascotAccessibility: "BrainPet character",
            .calendarTitle: "BrainPet calendar",
            .petDiaryTitle: "pet diary",
            .monthlyRotSummary: "monthly care notes",
            .monthlyPetDiarySummary: "monthly care notes",
            .totalRot: "free-roam time",
            .totalFreeRoamTime: "free-roam time",
            .averageDailyRot: "daily free-roam",
            .averageDailyFreeRoam: "daily free-roam",
            .worstDay: "hardest pet day",
            .hardestPetDay: "hardest pet day",
            .biggestOffender: "biggest temptation",
            .biggestTemptation: "biggest temptation",
            .blockingRules: "protection rules",
            .brainlockApps: "apps your pet guards",
            .chooseAppsToBlock: "choose apps to guard",
            .allRules: "all guard rules",
            .blockSelectedAppsNow: "guard selected apps now",
            .blockSelectedAppsSubtitle: "uses Screen Time to protect your pet on this device",
            .pickerHeader: "Choose the apps, categories, or websites that drain your BrainPet.",
            .msgCanManage: "BrainPet can now manage Screen Time protection on this device.",
            .msgSelectedAppsShielded: "Your pet is now guarding the selected apps.",
            .msgBlockingOffSavedSelection: "Guarding is off. Your pet still remembers the selection.",
            .msgClearedSelection: "Cleared guarded apps and active restrictions.",
            .msgAuthorizeFirst: "Authorize BrainPet first.",
            .msgNotAuthorized: "BrainPet is not authorized to manage Screen Time.",
            .msgAuthorizeBeforeChoosing: "Authorize BrainPet before choosing apps.",
            .msgAuthorizationFailed: "BrainPet couldn't request authorization. Check Family Controls capability and try again.",
            .previewBlockedFlowSubtitle: "Blocked app -> shield screen -> ask for extra time -> tap the alert -> choose time in BrainPet.",
            .shieldEnoughFormat: "your BrainPet says enough %@",
            .shieldDontYouThink: "give it a breather?",
            .shieldYoureRight: "protect my pet",
            .shieldLetMeInAnyway: "ask for extra time",
            .unlockNotificationTitle: "your BrainPet is guarding this app",
            .unlockNotificationSubtitle: "tap to ask your pet for extra time",
            .extraTimeSubtitle: "Your pet can let you in, but it will spend energy.",
            .temporaryUnlockActive: "extra time active",
            .temporaryUnlockRemainingFormat: "your pet starts guarding again in %@",
            .resumeBlockingNow: "guard again now",
            .extraTimeAffectsHealth: "extra time spends brain energy",
            .msgBlockingRestored: "Your pet is guarding again.",
            .msgTemporaryUnlockEnded: "Extra time ended. Your pet is guarding again.",
            .detoxSetupTitle: "Pet Recovery",
            .detoxSetupSubtitle: "Help your BrainPet recover energy",
            .detoxAppsToBlock: "Apps to Guard",
            .detoxAllApps: "All Apps",
            .detoxSelectedApps: "Selected Apps",
            .detoxLegendaryMode: "Deep Care Mode",
            .detoxLegendarySubtitle: "Keep caring for as long as you can",
            .detoxStartAction: "Start Care",
            .detoxRegenerating: "Recovering",
            .detoxTimeLeft: "CARE TIME LEFT",
            .detoxBlocking: "Guarding",
            .detoxHealing: "Your pet is recovering",
            .detoxNeedsSelection: "Choose apps to guard before starting selected-app care.",
            .detoxNeedsAuthorization: "Authorize BrainPet before starting care mode.",
            .quickSetup: "Quick Guard Setup",
            .savedRules: "Saved Guard Rules",
            .schedules: "Schedules",
            .brickModeTitle: "Guard Mode",
            .blockingNowTitle: "Guarding now",
            .quickWeekendDetoxTitle: "Weekend Care",
            .quickWeekendDetoxSubtitle: "Guards draining apps all day on weekends",
            .quickEveningWindDownTitle: "Evening Calm",
            .quickEveningWindDownSubtitle: "Guards draining apps from 8 PM to 11 PM",
            .quickWorkFocusTitle: "Work Focus",
            .quickWorkFocusSubtitle: "Guards draining apps from 9 AM to 5 PM on weekdays",
            .quickMindfulMorningTitle: "Gentle Morning",
            .quickMindfulMorningSubtitle: "Guards draining apps from 6 AM to 9 AM",
            .homePetStatusFormat: "%@",
            .scoreBandGlowing: "Brain Flex",
            .scoreBandContent: "Sharp Brain",
            .scoreBandSleepy: "Pickled Brain",
            .scoreBandRestless: "Stale Brain",
            .scoreBandWilted: "Brain Crash",
            .scoreBandFragile: "Brain Wreck",
            .scoreBandHibernating: "Brain Dead",
            .temporaryUnlockPenaltyFeedbackFormat: "Your pet lost %d energy for %d min of extra time.",
            .detoxRewardFeedbackFormat: "Care complete. Your pet recovered %d energy.",
            .dailyRecoveryRewardFeedbackFormat: "Quiet day bonus: your pet recovered %d energy.",
            .dailyUsedApps: "Used Apps"
        ],
        .japanese: [
            .tabDetox: "ケア",
            .endDetox: "ケア終了",
            .homeHelpTitle: "BrainPetのしくみ",
            .homeHelpIntro: "追加時間を使う、ケアを終える、静かな一日を過ごすことでブレインエネルギーが変わります。",
            .homeHelpEnergyTitle: "ブレインエネルギー",
            .homeHelpEnergyBody: "数値が高いほど脳ペットは元気です。横の小さな数字は前日との差です。",
            .homeHelpRecoveryTitle: "エネルギー回復",
            .homeHelpRecoveryBody: "ブレインケアを積極的に使用するか、ブロックされたアプリの誘惑に耐えることでエネルギーが回復します。誘惑のアプリを一度も開かない完璧な一日には最大の報酬が与えられます！",
            .homeHelpUsageTitle: "自由時間",
            .homeHelpUsageBody: "守られたアプリで追加時間を選んだ分だけ記録されます。",
            .homeHelpGuardTitle: "守ったタップ",
            .homeHelpGuardBody: "ブロックされた試行を数えて、BrainPetが守った回数を見られます。",
            .scoreHelpTitle: "スコアガイド",
            .scoreHelpIntro: "BrainPetが守られる時間が増えるとブレインエネルギーは回復し、追加時間を使うと下がります。",
            .scoreHelpUpCareTitle: "ケアを終える",
            .scoreHelpUpCareBody: "ケアセッションを終えるとBrainPetが回復ポイントを得ます。集中して長くケアするほど助けになります。",
            .scoreHelpUpQuietTitle: "静かな一日を作る",
            .scoreHelpUpQuietBody: "守られたアプリを開かずに過ごした日は、静かな日ボーナスが入ることがあります。",
            .scoreHelpDownExtraTitle: "追加時間を使う",
            .scoreHelpDownExtraBody: "守られたアプリを追加で開くと、その場でブレインエネルギーを使います。",
            .scoreHelpDownRepeatedTitle: "短い解除を繰り返す",
            .scoreHelpDownRepeatedBody: "一日に何度も短く解除すると、一度だけ確認するより疲れやすくなります。",
            .brainEnergy: "ブレインエネルギー",
            .health: "ブレインエネルギー",
            .petEnergy: "ブレインエネルギー",
            .screenTimeLabel: "自由時間",
            .pickupsLabel: "守った回数",
            .topOffenders: "主な誘惑元",
            .brainMascotAccessibility: "BrainPetキャラクター",
            .calendarTitle: "BrainPet日記",
            .petDiaryTitle: "ペット日記",
            .monthlyRotSummary: "月間ケアメモ",
            .monthlyPetDiarySummary: "月間ケアメモ",
            .totalRot: "自由時間",
            .totalFreeRoamTime: "自由時間",
            .averageDailyRot: "1日平均の自由時間",
            .averageDailyFreeRoam: "1日平均の自由時間",
            .worstDay: "ペットがつらかった日",
            .hardestPetDay: "ペットがつらかった日",
            .biggestOffender: "最大の誘惑",
            .biggestTemptation: "最大の誘惑",
            .blockingRules: "保護ルール",
            .brainlockApps: "ペットが守るアプリ",
            .chooseAppsToBlock: "守るアプリを選ぶ",
            .allRules: "すべての保護ルール",
            .blockSelectedAppsNow: "選択したアプリを今すぐ守る",
            .blockSelectedAppsSubtitle: "この端末のScreen Timeでペットを守ります",
            .pickerHeader: "BrainPetを疲れさせるアプリ、カテゴリ、Webサイトを選んでください。",
            .msgCanManage: "BrainPetはこの端末でScreen Time保護を管理できます。",
            .msgSelectedAppsShielded: "選択したアプリをペットが守っています。",
            .msgBlockingOffSavedSelection: "保護はオフです。選択内容は保存されています。",
            .msgClearedSelection: "守るアプリと現在の制限をクリアしました。",
            .msgAuthorizeFirst: "先にBrainPetを許可してください。",
            .msgNotAuthorized: "BrainPetにはScreen Timeを管理する権限がありません。",
            .msgAuthorizeBeforeChoosing: "アプリを選ぶ前にBrainPetを許可してください。",
            .msgAuthorizationFailed: "BrainPetは権限リクエストに失敗しました。Family Controls capabilityを確認して再試行してください。",
            .previewBlockedFlowSubtitle: "ブロックアプリ → シールド画面 → 追加時間を頼む → 通知をタップ → BrainPetで時間を選択。",
            .shieldEnoughFormat: "BrainPetは%@をもう十分だと言っています",
            .shieldDontYouThink: "少し休ませませんか？",
            .shieldYoureRight: "ペットを守る",
            .shieldLetMeInAnyway: "追加時間を頼む",
            .unlockNotificationTitle: "BrainPetがこのアプリを守っています",
            .unlockNotificationSubtitle: "タップしてペットに追加時間を頼む",
            .extraTimeSubtitle: "ペットは入れてくれますが、元気を使います。",
            .temporaryUnlockActive: "追加時間が有効です",
            .temporaryUnlockRemainingFormat: "%@でペットの保護が戻ります",
            .resumeBlockingNow: "今すぐ保護に戻す",
            .extraTimeAffectsHealth: "追加時間はペットの元気を使います",
            .msgBlockingRestored: "ペットの保護が戻りました。",
            .msgTemporaryUnlockEnded: "追加時間が終わりました。ペットの保護が戻りました。",
            .detoxSetupTitle: "ペット回復",
            .detoxSetupSubtitle: "BrainPetの元気を回復させましょう",
            .detoxAppsToBlock: "守るアプリ",
            .detoxLegendaryMode: "集中ケアモード",
            .detoxLegendarySubtitle: "できる限り長くケアを続ける",
            .detoxStartAction: "ケア開始",
            .detoxRegenerating: "回復中",
            .detoxTimeLeft: "ケア残り時間",
            .detoxBlocking: "保護中",
            .detoxHealing: "ペットが回復しています",
            .detoxNeedsSelection: "選択アプリのケアを始める前に、守るアプリを選んでください。",
            .detoxNeedsAuthorization: "ケアモードを始める前にBrainPetを許可してください。",
            .quickSetup: "クイック保護設定",
            .savedRules: "保存した保護ルール",
            .schedules: "スケジュール",
            .brickModeTitle: "保護モード",
            .blockingNowTitle: "保護中",
            .quickWeekendDetoxTitle: "週末ケア",
            .quickWeekendDetoxSubtitle: "週末は疲れさせるアプリを終日保護",
            .quickEveningWindDownTitle: "夜の落ち着き",
            .quickEveningWindDownSubtitle: "20時から23時まで疲れさせるアプリを保護",
            .quickWorkFocusSubtitle: "平日9時から17時まで疲れさせるアプリを保護",
            .quickMindfulMorningTitle: "やさしい朝",
            .quickMindfulMorningSubtitle: "6時から9時まで疲れさせるアプリを保護",
            .homePetStatusFormat: "%@",
            .scoreBandGlowing: "ブレインフレックス",
            .scoreBandContent: "すっきりブレイン",
            .scoreBandSleepy: "漬けブレイン",
            .scoreBandRestless: "ヨレヨレブレイン",
            .scoreBandWilted: "暴落ブレイン",
            .scoreBandFragile: "ポンコツブレイン",
            .scoreBandHibernating: "ブレイン死亡",
            .temporaryUnlockPenaltyFeedbackFormat: "ペットの元気が%d下がりました。追加時間は%d分です。",
            .detoxRewardFeedbackFormat: "ケア完了。ペットの元気が%d回復しました。",
            .dailyRecoveryRewardFeedbackFormat: "静かな日のボーナス：ペットの元気が%d回復しました。",
            .dailyUsedApps: "使用したアプリ"
        ],
        .korean: [
            .tabDetox: "케어",
            .endDetox: "케어 종료",
            .homeHelpTitle: "BrainPet 작동 방식",
            .homeHelpIntro: "추가 시간을 쓰거나, 케어를 끝내거나, 조용한 하루를 보내면 브레인 에너지가 바뀝니다.",
            .homeHelpEnergyTitle: "브레인 에너지",
            .homeHelpEnergyBody: "점수가 높을수록 뇌 펫 상태가 좋습니다. 오른쪽 작은 숫자는 전날 대비 변화량입니다.",
            .homeHelpRecoveryTitle: "에너지 회복",
            .homeHelpRecoveryBody: "브레인 케어를 적극적으로 사용하거나 차단된 앱의 유혹을 잘 참아내면 에너지가 회복됩니다. 유혹의 앱을 한 번도 열지 않은 완벽한 하루에는 가장 큰 보상이 주어집니다!",
            .homeHelpUsageTitle: "자유 이용 시간",
            .homeHelpUsageBody: "보호된 앱에서 추가 시간을 선택해 사용한 시간을 기록합니다.",
            .homeHelpGuardTitle: "막아낸 횟수",
            .homeHelpGuardBody: "차단 화면이 뜬 횟수를 세어 BrainPet이 얼마나 막아줬는지 보여줍니다.",
            .scoreHelpTitle: "점수 가이드",
            .scoreHelpIntro: "브레인 에너지는 BrainPet이 보호받으면 오르고, 추가 시간을 쓰면 바로 줄어듭니다.",
            .scoreHelpUpCareTitle: "케어 완료",
            .scoreHelpUpCareBody: "케어를 끝내면 BrainPet이 회복 점수를 얻어요. 집중해서 오래 돌볼수록 더 도움이 됩니다.",
            .scoreHelpUpQuietTitle: "조용한 하루",
            .scoreHelpUpQuietBody: "차단 앱을 열지 않고 잘 넘긴 날에는 조용한 하루 보너스가 붙어요.",
            .scoreHelpDownExtraTitle: "추가 시간",
            .scoreHelpDownExtraBody: "보호된 앱을 추가로 열면 그 순간 브레인 에너지를 씁니다.",
            .scoreHelpDownRepeatedTitle: "반복 해제",
            .scoreHelpDownRepeatedBody: "짧게 여러 번 여는 행동은 한 번 확인하는 것보다 더 많이 지치게 할 수 있어요.",
            .brainEnergy: "브레인 에너지",
            .health: "브레인 에너지",
            .petEnergy: "브레인 에너지",
            .screenTimeLabel: "자유 이용 시간",
            .pickupsLabel: "막아낸 횟수",
            .topOffenders: "주요 방해 앱",
            .brainMascotAccessibility: "BrainPet 캐릭터",
            .calendarTitle: "BrainPet 캘린더",
            .petDiaryTitle: "펫 일기",
            .monthlyRotSummary: "월간 돌봄 메모",
            .monthlyPetDiarySummary: "월간 돌봄 메모",
            .totalRot: "자유 이용 시간",
            .totalFreeRoamTime: "자유 이용 시간",
            .averageDailyRot: "일평균 자유 이용",
            .averageDailyFreeRoam: "일평균 자유 이용",
            .worstDay: "펫이 힘들었던 날",
            .hardestPetDay: "펫이 힘들었던 날",
            .biggestOffender: "가장 큰 유혹",
            .biggestTemptation: "가장 큰 유혹",
            .blockingRules: "보호 규칙",
            .brainlockApps: "펫이 지켜줄 앱",
            .chooseAppsToBlock: "지켜줄 앱 선택",
            .allRules: "전체 보호 규칙",
            .blockSelectedAppsNow: "선택한 앱 지금 보호",
            .blockSelectedAppsSubtitle: "이 기기에서 Screen Time으로 펫을 보호합니다",
            .pickerHeader: "BrainPet을 지치게 하는 앱, 카테고리 또는 웹사이트를 선택하세요.",
            .msgCanManage: "BrainPet이 이 기기에서 Screen Time 보호를 관리할 수 있습니다.",
            .msgSelectedAppsShielded: "선택한 앱을 펫이 지키고 있어요.",
            .msgBlockingOffSavedSelection: "보호는 꺼져 있지만 선택한 앱은 저장되어 있어요.",
            .msgClearedSelection: "보호 앱과 현재 제한을 지웠어요.",
            .msgAuthorizeFirst: "먼저 BrainPet 권한을 허용하세요.",
            .msgNotAuthorized: "BrainPet에 Screen Time 관리 권한이 없습니다.",
            .msgAuthorizeBeforeChoosing: "앱을 선택하기 전에 BrainPet 권한을 허용하세요.",
            .msgAuthorizationFailed: "BrainPet이 권한 요청에 실패했습니다. Family Controls capability를 확인한 뒤 다시 시도하세요.",
            .previewBlockedFlowSubtitle: "차단 앱 → 실드 화면 → 추가 시간 요청 → 알림 탭 → BrainPet에서 시간 선택.",
            .shieldEnoughFormat: "BrainPet이 %@은 이제 충분하대요",
            .shieldDontYouThink: "잠깐 쉬게 해줄까요?",
            .shieldYoureRight: "펫 지키기",
            .shieldLetMeInAnyway: "추가 시간 요청",
            .unlockNotificationTitle: "BrainPet이 이 앱을 지키고 있어요",
            .unlockNotificationSubtitle: "탭해서 펫에게 추가 시간을 부탁하세요",
            .extraTimeSubtitle: "펫이 들여보내줄 수는 있지만 에너지를 씁니다.",
            .temporaryUnlockActive: "추가 시간이 켜져 있어요",
            .temporaryUnlockRemainingFormat: "%@ 뒤 펫이 다시 지켜요",
            .resumeBlockingNow: "지금 다시 보호",
            .extraTimeAffectsHealth: "추가 시간은 브레인 에너지를 씁니다",
            .msgBlockingRestored: "펫이 다시 지키고 있어요.",
            .msgTemporaryUnlockEnded: "추가 시간이 끝났어요. 펫이 다시 지키고 있어요.",
            .detoxSetupTitle: "펫 회복",
            .detoxSetupSubtitle: "BrainPet 에너지를 회복시켜요",
            .detoxAppsToBlock: "지켜줄 앱",
            .detoxAllApps: "모든 앱",
            .detoxSelectedApps: "선택한 앱",
            .detoxLegendaryMode: "집중 케어 모드",
            .detoxLegendarySubtitle: "할 수 있는 만큼 오래 돌봐주세요",
            .detoxStartAction: "케어 시작",
            .detoxRegenerating: "회복 중",
            .detoxTimeLeft: "남은 케어 시간",
            .detoxBlocking: "보호 중",
            .detoxHealing: "펫이 회복되고 있어요",
            .detoxNeedsSelection: "선택한 앱 케어를 시작하려면 먼저 지켜줄 앱을 선택하세요.",
            .detoxNeedsAuthorization: "케어 모드를 시작하기 전에 BrainPet 권한을 허용하세요.",
            .quickSetup: "빠른 보호 설정",
            .savedRules: "저장된 보호 규칙",
            .schedules: "예약 규칙",
            .brickModeTitle: "보호 모드",
            .blockingNowTitle: "지금 보호 중",
            .quickWeekendDetoxTitle: "주말 케어",
            .quickWeekendDetoxSubtitle: "주말에는 펫을 지치게 하는 앱을 하루 종일 보호해요",
            .quickEveningWindDownTitle: "저녁 진정 시간",
            .quickEveningWindDownSubtitle: "오후 8시부터 11시까지 지치게 하는 앱을 보호해요",
            .quickWorkFocusSubtitle: "평일 오전 9시부터 오후 5시까지 지치게 하는 앱을 보호해요",
            .quickMindfulMorningTitle: "가벼운 아침",
            .quickMindfulMorningSubtitle: "오전 6시부터 9시까지 지치게 하는 앱을 보호해요",
            .homePetStatusFormat: "%@",
            .scoreBandGlowing: "브레인 플렉스",
            .scoreBandContent: "말짱 브레인",
            .scoreBandSleepy: "브레인 절임",
            .scoreBandRestless: "브레인 찌듦",
            .scoreBandWilted: "브레인 떡락",
            .scoreBandFragile: "브레인 폐급",
            .scoreBandHibernating: "브레인 사망",
            .temporaryUnlockPenaltyFeedbackFormat: "브레인 에너지가 %d 줄었어요. 추가 시간은 %d분이에요.",
            .detoxRewardFeedbackFormat: "케어 완료. 브레인 에너지가 %d 회복됐어요.",
            .dailyRecoveryRewardFeedbackFormat: "조용한 하루 보너스: 브레인 에너지가 %d 회복됐어요.",
            .dailyUsedApps: "사용한 앱"
        ],
        .german: [
            .tabDetox: "Pflege",
            .endDetox: "Pflege beenden",
            .homeHelpTitle: "So funktioniert BrainPet",
            .homeHelpIntro: "Deine Hirnenergie verändert sich, wenn du Extrazeit nutzt, Pflege abschließt oder einen ruhigen Tag hast.",
            .homeHelpEnergyTitle: "Hirnenergie",
            .homeHelpEnergyBody: "Je höher der Wert, desto besser geht es deinem BrainPet. Die kleine Zahl zeigt die Veränderung zum Vortag.",
            .homeHelpRecoveryTitle: "Energieerholung",
            .homeHelpRecoveryBody: "Dein Haustier erholt Energie, wenn du Brain Care nutzt oder der Versuchung widerstehst, blockierte Apps zu öffnen. Ein perfekter Tag ohne blockierte Apps bringt die höchste Belohnung!",
            .homeHelpUsageTitle: "Freilaufzeit",
            .homeHelpUsageBody: "Das sind die Extraminuten, die du nach einer geschützten App-Anfrage genutzt hast.",
            .homeHelpGuardTitle: "Abgewehrte Versuche",
            .homeHelpGuardBody: "Jeder blockierte Versuch wird gezählt, damit du siehst, wie oft BrainPet dich geschützt hat.",
            .scoreHelpTitle: "Score-Leitfaden",
            .scoreHelpIntro: "Hirnenergie steigt, wenn BrainPet geschützte Zeit bekommt, und sinkt, wenn Extrazeit diese Energie verbraucht.",
            .scoreHelpUpCareTitle: "Pflege abschließen",
            .scoreHelpUpCareBody: "Pflegesitzungen geben BrainPet Erholungspunkte. Längere konzentrierte Pflege hilft meist mehr.",
            .scoreHelpUpQuietTitle: "Ruhigen Tag halten",
            .scoreHelpUpQuietBody: "Ein Tag ohne Öffnen geschützter Apps kann einen Ruhiger-Tag-Bonus geben.",
            .scoreHelpDownExtraTitle: "Extrazeit anfragen",
            .scoreHelpDownExtraBody: "Wenn du eine geschützte App für Extraminuten öffnest, kostet das sofort Hirnenergie.",
            .scoreHelpDownRepeatedTitle: "Kurze Freigaben wiederholen",
            .scoreHelpDownRepeatedBody: "Viele schnelle Freigaben an einem Tag können stärker auslaugen als ein bewusstes Nachsehen.",
            .brainEnergy: "Hirnenergie",
            .health: "Hirnenergie",
            .petEnergy: "Hirnenergie",
            .screenTimeLabel: "freie Streifzeit",
            .pickupsLabel: "abgewehrte Versuche",
            .topOffenders: "Top-Ablenker",
            .brainMascotAccessibility: "BrainPet-Charakter",
            .calendarTitle: "BrainPet-Tagebuch",
            .petDiaryTitle: "Pet-Tagebuch",
            .monthlyRotSummary: "monatliche Pflege-Notizen",
            .monthlyPetDiarySummary: "monatliche Pflege-Notizen",
            .totalRot: "freie Streifzeit",
            .totalFreeRoamTime: "freie Streifzeit",
            .averageDailyRot: "tägliche freie Streifzeit",
            .averageDailyFreeRoam: "tägliche freie Streifzeit",
            .worstDay: "schwerster Pet-Tag",
            .hardestPetDay: "schwerster Pet-Tag",
            .biggestOffender: "größte Versuchung",
            .biggestTemptation: "größte Versuchung",
            .blockingRules: "Schutzregeln",
            .brainlockApps: "Apps, die dein Pet bewacht",
            .chooseAppsToBlock: "Apps zum Bewachen wählen",
            .allRules: "alle Schutzregeln",
            .blockSelectedAppsNow: "ausgewählte Apps jetzt bewachen",
            .blockSelectedAppsSubtitle: "schützt dein Pet auf diesem Gerät mit Screen Time",
            .pickerHeader: "Wähle Apps, Kategorien oder Websites, die dein BrainPet auslaugen.",
            .msgCanManage: "BrainPet kann nun den Screen-Time-Schutz auf diesem Gerät verwalten.",
            .msgSelectedAppsShielded: "Dein Pet bewacht jetzt die ausgewählten Apps.",
            .msgBlockingOffSavedSelection: "Der Schutz ist aus. Dein Pet merkt sich die Auswahl.",
            .msgClearedSelection: "Bewachte Apps und aktive Einschränkungen wurden gelöscht.",
            .msgAuthorizeFirst: "Autorisier BrainPet zuerst.",
            .msgNotAuthorized: "BrainPet ist nicht berechtigt, Screen Time zu verwalten.",
            .msgAuthorizeBeforeChoosing: "Autorisier BrainPet, bevor du Apps auswählst.",
            .msgAuthorizationFailed: "BrainPet konnte die Autorisierung nicht anfordern. Prüfe die Family-Controls-Capability und versuche es erneut.",
            .shieldEnoughFormat: "dein BrainPet sagt: genug %@",
            .shieldDontYouThink: "gönnst du ihm eine Pause?",
            .shieldYoureRight: "mein Pet schützen",
            .shieldLetMeInAnyway: "Extrazeit anfragen",
            .unlockNotificationTitle: "dein BrainPet bewacht diese App",
            .unlockNotificationSubtitle: "tippe, um dein Pet um Extrazeit zu bitten",
            .extraTimeSubtitle: "Dein Pet kann dich reinlassen, aber das kostet Energie.",
            .temporaryUnlockActive: "Extrazeit aktiv",
            .temporaryUnlockRemainingFormat: "dein Pet bewacht wieder in %@",
            .resumeBlockingNow: "jetzt wieder bewachen",
            .extraTimeAffectsHealth: "Extrazeit kostet Hirnenergie",
            .msgBlockingRestored: "Dein Pet bewacht wieder.",
            .msgTemporaryUnlockEnded: "Extrazeit beendet. Dein Pet bewacht wieder.",
            .detoxSetupTitle: "Pet-Erholung",
            .detoxSetupSubtitle: "Hilf deinem BrainPet, Energie zurückzugewinnen",
            .detoxAppsToBlock: "Apps zum Bewachen",
            .detoxLegendaryMode: "Tiefpflege-Modus",
            .detoxLegendarySubtitle: "Pflege so lange du kannst",
            .detoxStartAction: "Pflege starten",
            .detoxRegenerating: "Erholt sich",
            .detoxTimeLeft: "PFLEGEZEIT ÜBRIG",
            .detoxBlocking: "Bewacht",
            .detoxHealing: "Dein Pet erholt sich",
            .detoxNeedsSelection: "Wähle Apps zum Bewachen, bevor du eine Pflege für ausgewählte Apps startest.",
            .detoxNeedsAuthorization: "Autorisier BrainPet, bevor du den Pflegemodus startest.",
            .quickSetup: "Schneller Schutz",
            .savedRules: "Gespeicherte Schutzregeln",
            .schedules: "Zeitpläne",
            .brickModeTitle: "Schutzmodus",
            .blockingNowTitle: "Bewacht jetzt",
            .quickWeekendDetoxTitle: "Wochenend-Pflege",
            .quickWeekendDetoxSubtitle: "Bewacht auslaugende Apps am Wochenende den ganzen Tag",
            .quickEveningWindDownTitle: "Abendruhe",
            .quickEveningWindDownSubtitle: "Bewacht auslaugende Apps von 20 bis 23 Uhr",
            .quickWorkFocusSubtitle: "Bewacht auslaugende Apps werktags von 9 bis 17 Uhr",
            .quickMindfulMorningTitle: "Sanfter Morgen",
            .quickMindfulMorningSubtitle: "Bewacht auslaugende Apps von 6 bis 9 Uhr",
            .homePetStatusFormat: "%@",
            .scoreBandGlowing: "Hirn-Flex",
            .scoreBandContent: "Klares Hirn",
            .scoreBandSleepy: "Eingelegtes Hirn",
            .scoreBandRestless: "Abgeranztes Hirn",
            .scoreBandWilted: "Hirn-Absturz",
            .scoreBandFragile: "Schrott-Hirn",
            .scoreBandHibernating: "Hirntot",
            .temporaryUnlockPenaltyFeedbackFormat: "Dein Pet verlor %d Energie für %d Min. Extrazeit.",
            .detoxRewardFeedbackFormat: "Pflege fertig. Dein Pet gewann %d Energie zurück.",
            .dailyRecoveryRewardFeedbackFormat: "Ruhiger-Tag-Bonus: Dein Pet gewann %d Energie zurück.",
            .dailyUsedApps: "Verwendete Apps"
        ],
        .french: [
            .tabDetox: "soin",
            .endDetox: "fin soin",
            .homeHelpTitle: "Comment fonctionne BrainPet",
            .homeHelpIntro: "L’énergie cérébrale change quand tu demandes du temps en plus, termines un soin ou passes une journée calme.",
            .homeHelpEnergyTitle: "Énergie cérébrale",
            .homeHelpEnergyBody: "Plus elle est haute, mieux va ton BrainPet. Le petit nombre montre l’écart avec la veille.",
            .homeHelpRecoveryTitle: "Récupération d'Énergie",
            .homeHelpRecoveryBody: "Votre animal récupère de l'énergie lorsque vous utilisez le Soin Cérébral ou résistez à la tentation d'ouvrir des applications bloquées. Une journée parfaite sans applications bloquées offre la plus grande récompense !",
            .homeHelpUsageTitle: "Temps en liberté",
            .homeHelpUsageBody: "Ce sont les minutes en plus choisies après une demande sur une app protégée.",
            .homeHelpGuardTitle: "Tentatives gardées",
            .homeHelpGuardBody: "Chaque tentative bloquée est comptée pour voir quand BrainPet t’a protégé.",
            .scoreHelpTitle: "Guide du score",
            .scoreHelpIntro: "L’énergie cérébrale monte quand BrainPet reste protégé, et baisse quand le temps en plus la dépense.",
            .scoreHelpUpCareTitle: "Terminer un soin",
            .scoreHelpUpCareBody: "Les séances de soin donnent des points de récupération. Un soin plus long et concentré aide souvent davantage.",
            .scoreHelpUpQuietTitle: "Garder une journée calme",
            .scoreHelpUpQuietBody: "Une journée sans ouvrir les apps gardées peut ajouter un bonus de journée calme.",
            .scoreHelpDownExtraTitle: "Demander du temps",
            .scoreHelpDownExtraBody: "Ouvrir une app gardée pour quelques minutes dépense immédiatement de l’énergie cérébrale.",
            .scoreHelpDownRepeatedTitle: "Répéter les déblocages",
            .scoreHelpDownRepeatedBody: "Plusieurs petits déblocages dans la journée peuvent fatiguer plus qu’une vérification assumée.",
            .brainEnergy: "énergie cérébrale",
            .health: "énergie cérébrale",
            .petEnergy: "énergie cérébrale",
            .screenTimeLabel: "temps en liberté",
            .pickupsLabel: "tentatives gardées",
            .topOffenders: "principales tentations",
            .brainMascotAccessibility: "personnage BrainPet",
            .calendarTitle: "journal BrainPet",
            .petDiaryTitle: "journal du pet",
            .monthlyRotSummary: "notes de soin mensuelles",
            .monthlyPetDiarySummary: "notes de soin mensuelles",
            .totalRot: "temps en liberté",
            .totalFreeRoamTime: "temps en liberté",
            .averageDailyRot: "liberté quotidienne moyenne",
            .averageDailyFreeRoam: "liberté quotidienne moyenne",
            .worstDay: "journée la plus dure",
            .hardestPetDay: "journée la plus dure",
            .biggestOffender: "plus grande tentation",
            .biggestTemptation: "plus grande tentation",
            .blockingRules: "règles de protection",
            .brainlockApps: "apps gardées par ton pet",
            .chooseAppsToBlock: "choisir les apps à garder",
            .allRules: "toutes les règles de protection",
            .blockSelectedAppsNow: "garder les apps sélectionnées",
            .blockSelectedAppsSubtitle: "utilise Temps d'écran pour protéger ton pet sur cet appareil",
            .pickerHeader: "Choisis les apps, catégories ou sites qui épuisent ton BrainPet.",
            .msgCanManage: "BrainPet peut gérer la protection Temps d'écran sur cet appareil.",
            .msgSelectedAppsShielded: "Ton pet garde maintenant les apps sélectionnées.",
            .msgBlockingOffSavedSelection: "La protection est désactivée. Ton pet garde la sélection en mémoire.",
            .msgClearedSelection: "Apps gardées et restrictions actives effacées.",
            .msgAuthorizeFirst: "Autorise BrainPet d'abord.",
            .msgNotAuthorized: "BrainPet n'est pas autorisé à gérer Temps d'écran.",
            .msgAuthorizeBeforeChoosing: "Autorise BrainPet avant de choisir des apps.",
            .msgAuthorizationFailed: "BrainPet n'a pas pu demander l'autorisation. Vérifie la capacité Family Controls et réessaie.",
            .shieldEnoughFormat: "ton BrainPet dit stop à %@",
            .shieldDontYouThink: "on le laisse respirer ?",
            .shieldYoureRight: "protéger mon pet",
            .shieldLetMeInAnyway: "demander du temps",
            .unlockNotificationTitle: "ton BrainPet garde cette app",
            .unlockNotificationSubtitle: "touche pour demander du temps en plus",
            .extraTimeSubtitle: "Ton pet peut te laisser entrer, mais ça lui coûte de l'énergie.",
            .temporaryUnlockActive: "temps en plus actif",
            .temporaryUnlockRemainingFormat: "ton pet reprend la garde dans %@",
            .resumeBlockingNow: "reprendre la garde",
            .extraTimeAffectsHealth: "le temps en plus coûte de l'énergie au pet",
            .msgBlockingRestored: "Ton pet garde à nouveau.",
            .msgTemporaryUnlockEnded: "Temps en plus terminé. Ton pet garde à nouveau.",
            .detoxSetupTitle: "Récupération du pet",
            .detoxSetupSubtitle: "Aide ton BrainPet à récupérer de l'énergie",
            .detoxAppsToBlock: "Apps à garder",
            .detoxLegendaryMode: "Mode soin profond",
            .detoxLegendarySubtitle: "Continue le soin aussi longtemps que possible",
            .detoxStartAction: "Démarrer le soin",
            .detoxRegenerating: "Récupération",
            .detoxTimeLeft: "TEMPS DE SOIN RESTANT",
            .detoxBlocking: "Garde",
            .detoxHealing: "Ton pet récupère",
            .detoxNeedsSelection: "Choisis des apps à garder avant de lancer le soin sur les apps sélectionnées.",
            .detoxNeedsAuthorization: "Autorise BrainPet avant de démarrer le mode soin.",
            .quickSetup: "Protection rapide",
            .savedRules: "Règles de protection",
            .schedules: "Horaires",
            .brickModeTitle: "Mode protection",
            .blockingNowTitle: "Garde en cours",
            .quickWeekendDetoxTitle: "Soin week-end",
            .quickWeekendDetoxSubtitle: "Garde les apps épuisantes toute la journée le week-end",
            .quickEveningWindDownTitle: "Retour au calme",
            .quickEveningWindDownSubtitle: "Garde les apps épuisantes de 20 h à 23 h",
            .quickWorkFocusSubtitle: "Garde les apps épuisantes de 9 h à 17 h en semaine",
            .quickMindfulMorningTitle: "Matin doux",
            .quickMindfulMorningSubtitle: "Garde les apps épuisantes de 6 h à 9 h",
            .homePetStatusFormat: "%@",
            .scoreBandGlowing: "Cerveau flex",
            .scoreBandContent: "Cerveau net",
            .scoreBandSleepy: "Cerveau mariné",
            .scoreBandRestless: "Cerveau rincé",
            .scoreBandWilted: "Cerveau en chute",
            .scoreBandFragile: "Cerveau épave",
            .scoreBandHibernating: "Cerveau mort",
            .temporaryUnlockPenaltyFeedbackFormat: "Ton pet a perdu %d d'énergie pour %d min en plus.",
            .detoxRewardFeedbackFormat: "Soin terminé. Ton pet a récupéré %d d'énergie.",
            .dailyRecoveryRewardFeedbackFormat: "Bonus journée calme : ton pet a récupéré %d d'énergie.",
            .dailyUsedApps: "Apps utilisées"
        ],
        .simplifiedChinese: [
            .tabDetox: "照护",
            .endDetox: "结束照护",
            .homeHelpTitle: "BrainPet 如何运作",
            .homeHelpIntro: "当你请求额外时间、完成照护或度过安静的一天时，大脑能量会变化。",
            .homeHelpEnergyTitle: "大脑能量",
            .homeHelpEnergyBody: "能量越高，BrainPet 状态越好。旁边的小数字表示和前一天相比的变化。",
            .homeHelpRecoveryTitle: "能量恢复",
            .homeHelpRecoveryBody: "积极使用大脑护理或抵制打开受限应用的诱惑可恢复能量。完全不打开诱惑应用的完美一天将获得最高奖励！",
            .homeHelpUsageTitle: "自由活动时间",
            .homeHelpUsageBody: "这是你在受保护应用里请求并使用的额外分钟数。",
            .homeHelpGuardTitle: "守住次数",
            .homeHelpGuardBody: "每次被拦下的尝试都会记录，让你看到 BrainPet 帮你守住了多少次。",
            .scoreHelpTitle: "分数指南",
            .scoreHelpIntro: "BrainPet 得到保护时间时，大脑能量会上升；使用额外时间时会立刻下降。",
            .scoreHelpUpCareTitle: "完成照护",
            .scoreHelpUpCareBody: "完成照护会给 BrainPet 恢复点数。越专注、越久的照护通常帮助越大。",
            .scoreHelpUpQuietTitle: "保持安静日",
            .scoreHelpUpQuietBody: "一天都不打开受保护应用时，可能获得安静日奖励。",
            .scoreHelpDownExtraTitle: "请求额外时间",
            .scoreHelpDownExtraBody: "额外打开受保护应用时，会立即消耗大脑能量。",
            .scoreHelpDownRepeatedTitle: "反复短暂解锁",
            .scoreHelpDownRepeatedBody: "一天内多次快速解锁，可能比一次有目的查看更消耗能量。",
            .brainEnergy: "大脑能量",
            .health: "大脑能量",
            .petEnergy: "大脑能量",
            .screenTimeLabel: "自由活动时间",
            .pickupsLabel: "守住次数",
            .topOffenders: "主要分心来源",
            .brainMascotAccessibility: "BrainPet 角色",
            .calendarTitle: "BrainPet 日记",
            .petDiaryTitle: "宠物日记",
            .monthlyRotSummary: "月度照护记录",
            .monthlyPetDiarySummary: "月度照护记录",
            .totalRot: "自由活动时间",
            .totalFreeRoamTime: "自由活动时间",
            .averageDailyRot: "日均自由活动",
            .averageDailyFreeRoam: "日均自由活动",
            .worstDay: "宠物最难熬的一天",
            .hardestPetDay: "宠物最难熬的一天",
            .biggestOffender: "最大诱惑",
            .biggestTemptation: "最大诱惑",
            .blockingRules: "守护规则",
            .brainlockApps: "宠物守护的应用",
            .chooseAppsToBlock: "选择要守护的应用",
            .allRules: "全部守护规则",
            .blockSelectedAppsNow: "立即守护已选应用",
            .blockSelectedAppsSubtitle: "使用这台设备的 Screen Time 保护你的宠物",
            .pickerHeader: "选择会消耗 BrainPet 的应用、分类或网站。",
            .msgCanManage: "BrainPet 现在可以管理这台设备上的 Screen Time 守护。",
            .msgSelectedAppsShielded: "你的宠物正在守护已选应用。",
            .msgBlockingOffSavedSelection: "守护已关闭，但宠物还记得你的选择。",
            .msgClearedSelection: "已清除守护应用和当前限制。",
            .msgAuthorizeFirst: "请先授权 BrainPet。",
            .msgNotAuthorized: "BrainPet 还没有管理 Screen Time 的权限。",
            .msgAuthorizeBeforeChoosing: "请先授权 BrainPet，再选择应用。",
            .msgAuthorizationFailed: "BrainPet 无法请求授权。请检查 Family Controls capability 后重试。",
            .shieldEnoughFormat: "BrainPet 觉得 %@ 该停了",
            .shieldDontYouThink: "让它休息一下吧？",
            .shieldYoureRight: "保护我的宠物",
            .shieldLetMeInAnyway: "请求额外时间",
            .unlockNotificationTitle: "BrainPet 正在守护这个应用",
            .unlockNotificationSubtitle: "点这里向宠物请求额外时间",
            .extraTimeSubtitle: "宠物可以放你进去，但会消耗能量。",
            .temporaryUnlockActive: "额外时间已开启",
            .temporaryUnlockRemainingFormat: "%@ 后宠物会重新守护",
            .resumeBlockingNow: "立即重新守护",
            .extraTimeAffectsHealth: "额外时间会消耗大脑能量",
            .msgBlockingRestored: "宠物已重新开始守护。",
            .msgTemporaryUnlockEnded: "额外时间已结束。宠物已重新守护。",
            .detoxSetupTitle: "宠物恢复",
            .detoxSetupSubtitle: "帮助 BrainPet 恢复能量",
            .detoxAppsToBlock: "要守护的应用",
            .detoxLegendaryMode: "深度照护模式",
            .detoxLegendarySubtitle: "尽可能照护更久",
            .detoxStartAction: "开始照护",
            .detoxRegenerating: "恢复中",
            .detoxTimeLeft: "剩余照护时间",
            .detoxBlocking: "守护中",
            .detoxHealing: "宠物正在恢复",
            .detoxNeedsSelection: "开始已选应用照护前，请先选择要守护的应用。",
            .detoxNeedsAuthorization: "开始照护模式前，请先授权 BrainPet。",
            .quickSetup: "快速守护设置",
            .savedRules: "已保存守护规则",
            .schedules: "日程",
            .brickModeTitle: "守护模式",
            .blockingNowTitle: "正在守护",
            .quickWeekendDetoxTitle: "周末照护",
            .quickWeekendDetoxSubtitle: "周末全天守护消耗能量的应用",
            .quickEveningWindDownTitle: "夜间平静",
            .quickEveningWindDownSubtitle: "晚上 8 点到 11 点守护消耗能量的应用",
            .quickWorkFocusSubtitle: "工作日上午 9 点到下午 5 点守护消耗能量的应用",
            .quickMindfulMorningTitle: "轻松早晨",
            .quickMindfulMorningSubtitle: "上午 6 点到 9 点守护消耗能量的应用",
            .homePetStatusFormat: "%@",
            .scoreBandGlowing: "大脑炫富",
            .scoreBandContent: "清醒大脑",
            .scoreBandSleepy: "腌渍大脑",
            .scoreBandRestless: "发蔫大脑",
            .scoreBandWilted: "大脑暴跌",
            .scoreBandFragile: "废柴大脑",
            .scoreBandHibernating: "大脑阵亡",
            .temporaryUnlockPenaltyFeedbackFormat: "宠物失去了 %d 点能量。额外时间为 %d 分钟。",
            .detoxRewardFeedbackFormat: "照护完成。宠物恢复了 %d 点能量。",
            .dailyRecoveryRewardFeedbackFormat: "安静日奖励：宠物恢复了 %d 点能量。",
            .dailyUsedApps: "使用的应用"
        ],
        .traditionalChinese: [
            .tabDetox: "照護",
            .endDetox: "結束照護",
            .homeHelpTitle: "BrainPet 如何運作",
            .homeHelpIntro: "當你要求額外時間、完成照護或度過安靜的一天時，大腦能量會變化。",
            .homeHelpEnergyTitle: "大腦能量",
            .homeHelpEnergyBody: "能量越高，BrainPet 狀態越好。旁邊的小數字代表和前一天相比的變化。",
            .homeHelpRecoveryTitle: "能量恢復",
            .homeHelpRecoveryBody: "積極使用大腦護理或抵制打開受限應用的誘惑可恢復能量。完全不打開誘惑應用的完美一天將獲得最高獎勵！",
            .homeHelpUsageTitle: "自由活動時間",
            .homeHelpUsageBody: "這是你在受保護 App 裡要求並使用的額外分鐘數。",
            .homeHelpGuardTitle: "守住次數",
            .homeHelpGuardBody: "每次被擋下的嘗試都會記錄，讓你看到 BrainPet 幫你守住了幾次。",
            .scoreHelpTitle: "分數指南",
            .scoreHelpIntro: "BrainPet 得到保護時間時，大腦能量會上升；使用額外時間時會立刻下降。",
            .scoreHelpUpCareTitle: "完成照護",
            .scoreHelpUpCareBody: "完成照護會給 BrainPet 恢復點數。越專注、越久的照護通常幫助越大。",
            .scoreHelpUpQuietTitle: "保持安靜日",
            .scoreHelpUpQuietBody: "一天都不開啟受保護 App 時，可能獲得安靜日獎勵。",
            .scoreHelpDownExtraTitle: "要求額外時間",
            .scoreHelpDownExtraBody: "額外開啟受保護 App 時，會立即消耗大腦能量。",
            .scoreHelpDownRepeatedTitle: "反覆短暫解鎖",
            .scoreHelpDownRepeatedBody: "一天內多次快速解鎖，可能比一次有目的查看更消耗能量。",
            .brainEnergy: "大腦能量",
            .health: "大腦能量",
            .petEnergy: "大腦能量",
            .screenTimeLabel: "自由活動時間",
            .pickupsLabel: "守住次數",
            .topOffenders: "主要分心來源",
            .brainMascotAccessibility: "BrainPet 角色",
            .calendarTitle: "BrainPet 日記",
            .petDiaryTitle: "寵物日記",
            .monthlyRotSummary: "每月照護紀錄",
            .monthlyPetDiarySummary: "每月照護紀錄",
            .totalRot: "自由活動時間",
            .totalFreeRoamTime: "自由活動時間",
            .averageDailyRot: "每日平均自由活動",
            .averageDailyFreeRoam: "每日平均自由活動",
            .worstDay: "寵物最難熬的一天",
            .hardestPetDay: "寵物最難熬的一天",
            .biggestOffender: "最大誘惑",
            .biggestTemptation: "最大誘惑",
            .blockingRules: "守護規則",
            .brainlockApps: "寵物守護的 App",
            .chooseAppsToBlock: "選擇要守護的 App",
            .allRules: "全部守護規則",
            .blockSelectedAppsNow: "立即守護已選 App",
            .blockSelectedAppsSubtitle: "使用這台裝置的 Screen Time 保護你的寵物",
            .pickerHeader: "選擇會消耗 BrainPet 的 App、類別或網站。",
            .msgCanManage: "BrainPet 現在可以管理這台裝置上的 Screen Time 守護。",
            .msgSelectedAppsShielded: "你的寵物正在守護已選 App。",
            .msgBlockingOffSavedSelection: "守護已關閉，但寵物還記得你的選擇。",
            .msgClearedSelection: "已清除守護 App 和目前限制。",
            .msgAuthorizeFirst: "請先授權 BrainPet。",
            .msgNotAuthorized: "BrainPet 尚未取得管理 Screen Time 的授權。",
            .msgAuthorizeBeforeChoosing: "請先授權 BrainPet，再選擇 App。",
            .msgAuthorizationFailed: "BrainPet 無法要求授權。請確認 Family Controls capability 後再試一次。",
            .shieldEnoughFormat: "BrainPet 覺得 %@ 該停了",
            .shieldDontYouThink: "讓牠休息一下吧？",
            .shieldYoureRight: "保護我的寵物",
            .shieldLetMeInAnyway: "要求額外時間",
            .unlockNotificationTitle: "BrainPet 正在守護這個 App",
            .unlockNotificationSubtitle: "點這裡向寵物要求額外時間",
            .extraTimeSubtitle: "寵物可以放你進去，但會消耗能量。",
            .temporaryUnlockActive: "額外時間已開啟",
            .temporaryUnlockRemainingFormat: "%@ 後寵物會重新守護",
            .resumeBlockingNow: "立即重新守護",
            .extraTimeAffectsHealth: "額外時間會消耗大腦能量",
            .msgBlockingRestored: "寵物已重新開始守護。",
            .msgTemporaryUnlockEnded: "額外時間已結束。寵物已重新守護。",
            .detoxSetupTitle: "寵物恢復",
            .detoxSetupSubtitle: "幫助 BrainPet 恢復能量",
            .detoxAppsToBlock: "要守護的 App",
            .detoxLegendaryMode: "深度照護模式",
            .detoxLegendarySubtitle: "盡可能照護更久",
            .detoxStartAction: "開始照護",
            .detoxRegenerating: "恢復中",
            .detoxTimeLeft: "剩餘照護時間",
            .detoxBlocking: "守護中",
            .detoxHealing: "寵物正在恢復",
            .detoxNeedsSelection: "開始已選 App 照護前，請先選擇要守護的 App。",
            .detoxNeedsAuthorization: "開始照護模式前，請先授權 BrainPet。",
            .quickSetup: "快速守護設定",
            .savedRules: "已儲存守護規則",
            .schedules: "排程",
            .brickModeTitle: "守護模式",
            .blockingNowTitle: "正在守護",
            .quickWeekendDetoxTitle: "週末照護",
            .quickWeekendDetoxSubtitle: "週末全天守護消耗能量的 App",
            .quickEveningWindDownTitle: "夜間平靜",
            .quickEveningWindDownSubtitle: "晚上 8 點到 11 點守護消耗能量的 App",
            .quickWorkFocusSubtitle: "平日上午 9 點到下午 5 點守護消耗能量的 App",
            .quickMindfulMorningTitle: "輕鬆早晨",
            .quickMindfulMorningSubtitle: "上午 6 點到 9 點守護消耗能量的 App",
            .homePetStatusFormat: "%@",
            .scoreBandGlowing: "大腦炫富",
            .scoreBandContent: "清醒大腦",
            .scoreBandSleepy: "醃漬大腦",
            .scoreBandRestless: "發蔫大腦",
            .scoreBandWilted: "大腦暴跌",
            .scoreBandFragile: "廢柴大腦",
            .scoreBandHibernating: "大腦陣亡",
            .temporaryUnlockPenaltyFeedbackFormat: "寵物失去了 %d 點能量。額外時間為 %d 分鐘。",
            .detoxRewardFeedbackFormat: "照護完成。寵物恢復了 %d 點能量。",
            .dailyRecoveryRewardFeedbackFormat: "安靜日獎勵：寵物恢復了 %d 點能量。",
            .dailyUsedApps: "使用的應用"
        ],
        .spanish: [
            .tabDetox: "cuidado",
            .endDetox: "terminar cuidado",
            .homeHelpTitle: "Cómo funciona BrainPet",
            .homeHelpIntro: "La energía cerebral cambia cuando pides tiempo extra, terminas cuidados o tienes un día tranquilo.",
            .homeHelpEnergyTitle: "Energía cerebral",
            .homeHelpEnergyBody: "Cuanto más alta, mejor está tu BrainPet. El número pequeño muestra el cambio frente al día anterior.",
            .homeHelpRecoveryTitle: "Recuperación de Energía",
            .homeHelpRecoveryBody: "Tu mascota recupera energía al usar el Cuidado Cerebral o resistir la tentación de abrir apps bloqueadas. ¡Un día perfecto sin abrir apps tentadoras otorga la mayor recompensa!",
            .homeHelpUsageTitle: "Tiempo libre",
            .homeHelpUsageBody: "Son los minutos extra que elegiste después de pedir permiso en una app protegida.",
            .homeHelpGuardTitle: "Intentos protegidos",
            .homeHelpGuardBody: "Cada intento bloqueado se cuenta para ver cuántas veces BrainPet te protegió.",
            .scoreHelpTitle: "Guía del puntaje",
            .scoreHelpIntro: "La energía cerebral sube cuando BrainPet tiene tiempo protegido y baja cuando el tiempo extra la gasta.",
            .scoreHelpUpCareTitle: "Terminar cuidado",
            .scoreHelpUpCareBody: "Las sesiones de cuidado dan puntos de recuperación. Cuidar con calma durante más tiempo suele ayudar más.",
            .scoreHelpUpQuietTitle: "Mantener un día tranquilo",
            .scoreHelpUpQuietBody: "Un día sin abrir apps protegidas puede sumar un bono de día tranquilo.",
            .scoreHelpDownExtraTitle: "Pedir tiempo extra",
            .scoreHelpDownExtraBody: "Abrir una app protegida por minutos extra gasta energía cerebral al instante.",
            .scoreHelpDownRepeatedTitle: "Repetir desbloqueos",
            .scoreHelpDownRepeatedBody: "Muchos desbloqueos rápidos en un día pueden drenar más que una revisión intencional.",
            .brainEnergy: "energía cerebral",
            .health: "energía cerebral",
            .petEnergy: "energía cerebral",
            .screenTimeLabel: "tiempo libre",
            .pickupsLabel: "intentos protegidos",
            .topOffenders: "principales distracciones",
            .brainMascotAccessibility: "personaje BrainPet",
            .calendarTitle: "diario BrainPet",
            .petDiaryTitle: "diario de la mascota",
            .monthlyRotSummary: "notas mensuales de cuidado",
            .monthlyPetDiarySummary: "notas mensuales de cuidado",
            .totalRot: "tiempo libre",
            .totalFreeRoamTime: "tiempo libre",
            .averageDailyRot: "tiempo libre diario",
            .averageDailyFreeRoam: "tiempo libre diario",
            .worstDay: "día más difícil",
            .hardestPetDay: "día más difícil",
            .biggestOffender: "mayor tentación",
            .biggestTemptation: "mayor tentación",
            .blockingRules: "reglas de protección",
            .brainlockApps: "apps que cuida tu mascota",
            .chooseAppsToBlock: "elige apps para cuidar",
            .allRules: "todas las reglas de protección",
            .blockSelectedAppsNow: "cuidar apps seleccionadas",
            .blockSelectedAppsSubtitle: "usa Tiempo de uso para proteger a tu mascota en este dispositivo",
            .pickerHeader: "Elige las apps, categorías o sitios que agotan a tu BrainPet.",
            .msgCanManage: "BrainPet ahora puede gestionar la protección de Tiempo de uso en este dispositivo.",
            .msgSelectedAppsShielded: "Tu mascota ya cuida las apps seleccionadas.",
            .msgBlockingOffSavedSelection: "La protección está apagada. Tu mascota recuerda la selección.",
            .msgClearedSelection: "Se borraron las apps cuidadas y las restricciones activas.",
            .msgAuthorizeFirst: "Autoriza BrainPet primero.",
            .msgNotAuthorized: "BrainPet no está autorizado para gestionar Tiempo de uso.",
            .msgAuthorizeBeforeChoosing: "Autoriza BrainPet antes de elegir apps.",
            .msgAuthorizationFailed: "BrainPet no pudo solicitar la autorización. Revisa la capability de Family Controls y vuelve a intentarlo.",
            .shieldEnoughFormat: "tu BrainPet dice basta de %@",
            .shieldDontYouThink: "¿le damos un respiro?",
            .shieldYoureRight: "proteger mi mascota",
            .shieldLetMeInAnyway: "pedir tiempo extra",
            .unlockNotificationTitle: "tu BrainPet cuida esta app",
            .unlockNotificationSubtitle: "toca para pedir tiempo extra",
            .extraTimeSubtitle: "Tu mascota puede dejarte entrar, pero gastará energía.",
            .temporaryUnlockActive: "tiempo extra activo",
            .temporaryUnlockRemainingFormat: "tu mascota vuelve a cuidar en %@",
            .resumeBlockingNow: "volver a cuidar ahora",
            .extraTimeAffectsHealth: "el tiempo extra gasta energía cerebral",
            .msgBlockingRestored: "Tu mascota vuelve a cuidar.",
            .msgTemporaryUnlockEnded: "Terminó el tiempo extra. Tu mascota vuelve a cuidar.",
            .detoxSetupTitle: "Recuperación de mascota",
            .detoxSetupSubtitle: "Ayuda a tu BrainPet a recuperar energía",
            .detoxAppsToBlock: "Apps a cuidar",
            .detoxLegendaryMode: "Modo cuidado profundo",
            .detoxLegendarySubtitle: "Cuida todo lo que puedas",
            .detoxStartAction: "Empezar cuidado",
            .detoxRegenerating: "Recuperando",
            .detoxTimeLeft: "TIEMPO DE CUIDADO",
            .detoxBlocking: "Cuidando",
            .detoxHealing: "Tu mascota se está recuperando",
            .detoxNeedsSelection: "Elige apps para cuidar antes de iniciar cuidado de apps seleccionadas.",
            .detoxNeedsAuthorization: "Autoriza BrainPet antes de iniciar el modo cuidado.",
            .quickSetup: "Protección rápida",
            .savedRules: "Reglas de protección",
            .schedules: "Horarios",
            .brickModeTitle: "Modo protección",
            .blockingNowTitle: "Cuidando ahora",
            .quickWeekendDetoxTitle: "Cuidado de fin de semana",
            .quickWeekendDetoxSubtitle: "Cuida apps agotadoras todo el día durante el fin de semana",
            .quickEveningWindDownTitle: "Calma nocturna",
            .quickEveningWindDownSubtitle: "Cuida apps agotadoras de 8 p. m. a 11 p. m.",
            .quickWorkFocusSubtitle: "Cuida apps agotadoras de 9 a. m. a 5 p. m. entre semana",
            .quickMindfulMorningTitle: "Mañana suave",
            .quickMindfulMorningSubtitle: "Cuida apps agotadoras de 6 a. m. a 9 a. m.",
            .homePetStatusFormat: "%@",
            .scoreBandGlowing: "Cerebro flex",
            .scoreBandContent: "Cerebro lúcido",
            .scoreBandSleepy: "Cerebro encurtido",
            .scoreBandRestless: "Cerebro desgastado",
            .scoreBandWilted: "Cerebro en caída",
            .scoreBandFragile: "Cerebro hecho polvo",
            .scoreBandHibernating: "Cerebro muerto",
            .temporaryUnlockPenaltyFeedbackFormat: "Tu mascota perdió %d de energía por %d min extra.",
            .detoxRewardFeedbackFormat: "Cuidado completo. Tu mascota recuperó %d de energía.",
            .dailyRecoveryRewardFeedbackFormat: "Bono de día tranquilo: tu mascota recuperó %d de energía.",
            .dailyUsedApps: "Apps usadas"
        ],
        .portugueseBrazil: [
            .tabDetox: "cuidado",
            .endDetox: "encerrar cuidado",
            .homeHelpTitle: "Como o BrainPet funciona",
            .homeHelpIntro: "A energia cerebral muda quando você pede tempo extra, conclui cuidados ou passa um dia tranquilo.",
            .homeHelpEnergyTitle: "Energia cerebral",
            .homeHelpEnergyBody: "Quanto maior, melhor está seu BrainPet. O número pequeno mostra a diferença em relação ao dia anterior.",
            .homeHelpRecoveryTitle: "Recuperação de Energia",
            .homeHelpRecoveryBody: "Seu pet recupera energia ao usar o Cuidado Cerebral ou resistir à tentação de abrir apps bloqueados. Um dia perfeito sem abrir apps tentadores concede a maior recompensa!",
            .homeHelpUsageTitle: "Tempo livre",
            .homeHelpUsageBody: "São os minutos extras que você escolheu depois de pedir permissão em um app protegido.",
            .homeHelpGuardTitle: "Tentativas protegidas",
            .homeHelpGuardBody: "Cada tentativa bloqueada é contada para mostrar quantas vezes o BrainPet protegeu você.",
            .scoreHelpTitle: "Guia da pontuação",
            .scoreHelpIntro: "A energia cerebral sobe quando o BrainPet fica protegido e cai quando o tempo extra gasta essa energia.",
            .scoreHelpUpCareTitle: "Concluir cuidado",
            .scoreHelpUpCareBody: "Sessões de cuidado dão pontos de recuperação. Cuidar por mais tempo, com foco, costuma ajudar mais.",
            .scoreHelpUpQuietTitle: "Manter um dia tranquilo",
            .scoreHelpUpQuietBody: "Um dia sem abrir apps protegidos pode somar um bônus de dia tranquilo.",
            .scoreHelpDownExtraTitle: "Pedir tempo extra",
            .scoreHelpDownExtraBody: "Abrir um app protegido por minutos extras gasta energia cerebral na hora.",
            .scoreHelpDownRepeatedTitle: "Repetir desbloqueios",
            .scoreHelpDownRepeatedBody: "Muitos desbloqueios rápidos no mesmo dia podem drenar mais que uma checagem intencional.",
            .brainEnergy: "energia cerebral",
            .health: "energia cerebral",
            .petEnergy: "energia cerebral",
            .screenTimeLabel: "tempo livre",
            .pickupsLabel: "tentativas protegidas",
            .topOffenders: "principais distrações",
            .brainMascotAccessibility: "personagem BrainPet",
            .calendarTitle: "diário BrainPet",
            .petDiaryTitle: "diário do pet",
            .monthlyRotSummary: "notas mensais de cuidado",
            .monthlyPetDiarySummary: "notas mensais de cuidado",
            .totalRot: "tempo livre",
            .totalFreeRoamTime: "tempo livre",
            .averageDailyRot: "tempo livre diário",
            .averageDailyFreeRoam: "tempo livre diário",
            .worstDay: "dia mais difícil do pet",
            .hardestPetDay: "dia mais difícil do pet",
            .biggestOffender: "maior tentação",
            .biggestTemptation: "maior tentação",
            .blockingRules: "regras de proteção",
            .brainlockApps: "apps que seu pet protege",
            .chooseAppsToBlock: "escolher apps para proteger",
            .allRules: "todas as regras de proteção",
            .blockSelectedAppsNow: "proteger apps selecionados",
            .blockSelectedAppsSubtitle: "usa Tempo de Uso para proteger seu pet neste dispositivo",
            .pickerHeader: "Escolha os apps, categorias ou sites que desgastam seu BrainPet.",
            .msgCanManage: "O BrainPet agora pode gerenciar a proteção de Tempo de Uso neste dispositivo.",
            .msgSelectedAppsShielded: "Seu pet agora protege os apps selecionados.",
            .msgBlockingOffSavedSelection: "A proteção está desligada. Seu pet lembra da seleção.",
            .msgClearedSelection: "Apps protegidos e restrições ativas foram removidos.",
            .msgAuthorizeFirst: "Autorize o BrainPet primeiro.",
            .msgNotAuthorized: "O BrainPet não está autorizado a gerenciar o Tempo de Uso.",
            .msgAuthorizeBeforeChoosing: "Autorize o BrainPet antes de escolher apps.",
            .msgAuthorizationFailed: "O BrainPet não conseguiu solicitar autorização. Verifique a capability Family Controls e tente novamente.",
            .shieldEnoughFormat: "seu BrainPet diz que já deu de %@",
            .shieldDontYouThink: "vamos dar um descanso?",
            .shieldYoureRight: "proteger meu pet",
            .shieldLetMeInAnyway: "pedir tempo extra",
            .unlockNotificationTitle: "seu BrainPet está protegendo este app",
            .unlockNotificationSubtitle: "toque para pedir tempo extra ao pet",
            .extraTimeSubtitle: "Seu pet pode deixar você entrar, mas vai gastar energia.",
            .temporaryUnlockActive: "tempo extra ativo",
            .temporaryUnlockRemainingFormat: "seu pet volta a proteger em %@",
            .resumeBlockingNow: "proteger de novo agora",
            .extraTimeAffectsHealth: "tempo extra gasta energia cerebral",
            .msgBlockingRestored: "Seu pet voltou a proteger.",
            .msgTemporaryUnlockEnded: "O tempo extra acabou. Seu pet voltou a proteger.",
            .detoxSetupTitle: "Recuperação do pet",
            .detoxSetupSubtitle: "Ajude seu BrainPet a recuperar energia",
            .detoxAppsToBlock: "Apps para proteger",
            .detoxLegendaryMode: "Modo cuidado profundo",
            .detoxLegendarySubtitle: "Cuide pelo maior tempo que conseguir",
            .detoxStartAction: "Começar cuidado",
            .detoxRegenerating: "Recuperando",
            .detoxTimeLeft: "TEMPO DE CUIDADO",
            .detoxBlocking: "Protegendo",
            .detoxHealing: "Seu pet está se recuperando",
            .detoxNeedsSelection: "Escolha apps para proteger antes de iniciar cuidado de apps selecionados.",
            .detoxNeedsAuthorization: "Autorize o BrainPet antes de iniciar o modo cuidado.",
            .quickSetup: "Proteção rápida",
            .savedRules: "Regras de proteção",
            .schedules: "Horários",
            .brickModeTitle: "Modo proteção",
            .blockingNowTitle: "Protegendo agora",
            .quickWeekendDetoxTitle: "Cuidado de fim de semana",
            .quickWeekendDetoxSubtitle: "Protege apps desgastantes o dia todo nos fins de semana",
            .quickEveningWindDownTitle: "Calma da noite",
            .quickEveningWindDownSubtitle: "Protege apps desgastantes das 20h às 23h",
            .quickWorkFocusSubtitle: "Protege apps desgastantes das 9h às 17h em dias úteis",
            .quickMindfulMorningTitle: "Manhã leve",
            .quickMindfulMorningSubtitle: "Protege apps desgastantes das 6h às 9h",
            .homePetStatusFormat: "%@",
            .scoreBandGlowing: "Cérebro ostentação",
            .scoreBandContent: "Cérebro limpo",
            .scoreBandSleepy: "Cérebro em conserva",
            .scoreBandRestless: "Cérebro acabado",
            .scoreBandWilted: "Cérebro despencando",
            .scoreBandFragile: "Cérebro destruído",
            .scoreBandHibernating: "Cérebro morto",
            .temporaryUnlockPenaltyFeedbackFormat: "Seu pet perdeu %d de energia por %d min extras.",
            .detoxRewardFeedbackFormat: "Cuidado concluído. Seu pet recuperou %d de energia.",
            .dailyRecoveryRewardFeedbackFormat: "Bônus de dia tranquilo: seu pet recuperou %d de energia.",
            .dailyUsedApps: "Apps usados"
        ]
    ]

    let reportSettingsTranslations: [AppLanguage: [AppTextKey: String]] = [
        .english: [
            .weeklyReportTitle: "BrainPet report",
            .calendarTitle: "BrainPet calendar",
            .lastSevenDays: "last 7 days",
            .reportTotal: "total",
            .reportDailyAverage: "daily avg",
            .reportPeakDay: "peak day",
            .reportPickups: "guarded taps",
            .reportPickupsPerDayFormat: "%d/day",
            .weeklyCarePerDay: "daily requested time",
            .weeklyTemptations: "weekly temptations",
            .reportOpenCalendar: "Open BrainPet calendar",
            .settingsDescription: "Manage language, Screen Time access, subscription, account, and legal information.",
            .settingsAppSection: "app",
            .settingsSubscriptionSection: "subscription",
            .settingsAccountSection: "account",
            .settingsLegalSection: "legal",
            .subscriptionStatus: "subscription status",
            .subscriptionActive: "Pro active",
            .subscriptionInactive: "Free plan",
            .manageSubscription: "manage subscription",
            .manageAccount: "manage account",
            .restorePurchases: "restore purchases",
            .restorePurchasesLoading: "restoring",
            .privacyPolicy: "privacy policy",
            .termsOfService: "terms of service",
            .openLegalDocument: "open document",
            .signOut: "sign out",
            .signOutConfirmationTitle: "sign out?",
            .signOutConfirmationMessage: "You’ll return to onboarding and can sign in again anytime.",
            .deleteAccount: "delete account",
            .deleteAccountTitle: "delete account",
            .deleteAccountDescription: "Tell us why you’re leaving. We’ll save this reason with your account deletion request.",
            .deleteAccountReasonTitle: "reason",
            .deleteAccountReasonPlaceholder: "Reason for leaving",
            .submitDeletionRequest: "submit deletion request",
            .deletionRequestSubmitting: "submitting",
            .demoHealthyMode: "demo: healthy pet",
            .demoSteadyMode: "demo: steady pet",
            .demoDrainedMode: "demo: drained pet",
            .notSignedIn: "not signed in",
            .petNameSetting: "pet name",
            .petNameEditTitle: "edit pet name",
            .petNameEditDescription: "This name appears on the home screen and in BrainPet nudges.",
            .petNamePlaceholder: "Brainy",
            .save: "save",
            .cancel: "close",
            .blockingHelpTitle: "protection guide",
            .blockingHelpIntro: "BrainPet uses Screen Time to protect selected apps without deleting them.",
            .blockingHelpManualTitle: "protection mode",
            .blockingHelpManualBody: "Turn it on to protect selected apps immediately on this device.",
            .blockingHelpScheduleTitle: "scheduled rules",
            .blockingHelpScheduleBody: "Saved rules switch on automatically when their day and time window starts.",
            .blockingHelpTemporaryTitle: "extra time",
            .blockingHelpTemporaryBody: "Extra time briefly opens a protected app, then BrainPet re-applies the shield."
        ],
        .japanese: [
            .weeklyReportTitle: "BrainPetレポート",
            .calendarTitle: "BrainPetカレンダー",
            .lastSevenDays: "直近7日",
            .reportTotal: "合計",
            .reportDailyAverage: "1日平均",
            .reportPeakDay: "ピーク日",
            .reportPickups: "守った回数",
            .reportPickupsPerDayFormat: "%d/日",
            .weeklyCarePerDay: "日別リクエスト時間",
            .weeklyTemptations: "週間の誘惑",
            .reportOpenCalendar: "BrainPetカレンダーを開く",
            .settingsDescription: "言語、Screen Time権限、サブスク、アカウント、法的情報を管理します。",
            .settingsAppSection: "アプリ",
            .settingsSubscriptionSection: "サブスク",
            .settingsAccountSection: "アカウント",
            .settingsLegalSection: "法的情報",
            .subscriptionStatus: "サブスク状態",
            .subscriptionActive: "Pro有効",
            .subscriptionInactive: "無料プラン",
            .manageSubscription: "サブスクを管理",
            .manageAccount: "アカウント管理",
            .restorePurchases: "購入を復元",
            .restorePurchasesLoading: "復元中",
            .privacyPolicy: "プライバシーポリシー",
            .termsOfService: "利用規約",
            .openLegalDocument: "文書を開く",
            .signOut: "ログアウト",
            .signOutConfirmationTitle: "ログアウトしますか？",
            .signOutConfirmationMessage: "オンボーディングの最初に戻ります。いつでも再ログインできます。",
            .deleteAccount: "アカウントを削除",
            .deleteAccountTitle: "アカウント削除",
            .deleteAccountDescription: "退会理由を教えてください。アカウント削除リクエストと一緒に保存します。",
            .deleteAccountReasonTitle: "理由",
            .deleteAccountReasonPlaceholder: "退会理由",
            .submitDeletionRequest: "削除リクエストを送信",
            .deletionRequestSubmitting: "送信中",
            .demoHealthyMode: "デモ: 元気なペット",
            .demoSteadyMode: "デモ: 安定したペット",
            .demoDrainedMode: "デモ: 弱ったペット",
            .notSignedIn: "未ログイン",
            .petNameSetting: "ペット名",
            .petNameEditTitle: "ペット名を編集",
            .petNameEditDescription: "ホーム画面とBrainPetの通知に表示されます。",
            .petNamePlaceholder: "ブレイニー",
            .save: "保存",
            .cancel: "閉じる",
            .blockingHelpTitle: "保護ルールガイド",
            .blockingHelpIntro: "BrainPetはアプリを削除せず、Screen Timeで選択したアプリを保護します。",
            .blockingHelpManualTitle: "保護モード",
            .blockingHelpManualBody: "オンにすると、このデバイスで選択したアプリをすぐ保護します。",
            .blockingHelpScheduleTitle: "予約ルール",
            .blockingHelpScheduleBody: "保存した曜日と時間になると自動で有効になります。",
            .blockingHelpTemporaryTitle: "追加時間",
            .blockingHelpTemporaryBody: "追加時間で少しだけ開き、終了後に再び保護します。"
        ],
        .korean: [
            .weeklyReportTitle: "BrainPet 리포트",
            .calendarTitle: "BrainPet 캘린더",
            .lastSevenDays: "최근 7일",
            .reportTotal: "총합",
            .reportDailyAverage: "일평균",
            .reportPeakDay: "가장 힘든 날",
            .reportPickups: "막아낸 횟수",
            .reportPickupsPerDayFormat: "일 %d회",
            .weeklyCarePerDay: "일별 요청시간",
            .weeklyTemptations: "주간 유혹",
            .reportOpenCalendar: "BrainPet 캘린더 열기",
            .settingsDescription: "언어, Screen Time 권한, 구독, 계정, 약관 정보를 관리합니다.",
            .settingsAppSection: "앱",
            .settingsSubscriptionSection: "구독",
            .settingsAccountSection: "계정",
            .settingsLegalSection: "법적 정보",
            .subscriptionStatus: "구독 상태",
            .subscriptionActive: "Pro 활성화",
            .subscriptionInactive: "무료 플랜",
            .manageSubscription: "구독 관리",
            .manageAccount: "내 계정 관리",
            .restorePurchases: "구매 복원",
            .restorePurchasesLoading: "복원 중",
            .privacyPolicy: "개인정보 처리방침",
            .termsOfService: "이용 약관",
            .openLegalDocument: "문서 보기",
            .signOut: "로그아웃",
            .signOutConfirmationTitle: "로그아웃할까요?",
            .signOutConfirmationMessage: "온보딩 첫 화면으로 돌아가며 언제든 다시 로그인할 수 있어요.",
            .deleteAccount: "탈퇴하기",
            .deleteAccountTitle: "계정 탈퇴",
            .deleteAccountDescription: "떠나는 이유를 알려주세요. 이 사유는 계정 탈퇴 요청과 함께 저장돼요.",
            .deleteAccountReasonTitle: "탈퇴 사유",
            .deleteAccountReasonPlaceholder: "탈퇴 이유를 입력해주세요",
            .submitDeletionRequest: "탈퇴 요청 보내기",
            .deletionRequestSubmitting: "전송 중",
            .demoHealthyMode: "데모: 건강한 펫",
            .demoSteadyMode: "데모: 안정적인 펫",
            .demoDrainedMode: "데모: 지친 펫",
            .notSignedIn: "로그인 안 됨",
            .petNameSetting: "펫 이름",
            .petNameEditTitle: "펫 이름 수정",
            .petNameEditDescription: "홈 화면과 BrainPet 알림에서 보일 이름이에요.",
            .petNamePlaceholder: "브레이니",
            .save: "저장",
            .cancel: "닫기",
            .blockingHelpTitle: "보호 규칙 안내",
            .blockingHelpIntro: "BrainPet은 앱을 지우지 않고 Screen Time으로 선택한 앱을 보호합니다.",
            .blockingHelpManualTitle: "보호 모드",
            .blockingHelpManualBody: "켜면 이 기기에서 선택한 앱을 즉시 보호합니다. 끄면 직접 켠 보호만 일시정지됩니다.",
            .blockingHelpScheduleTitle: "예약 규칙",
            .blockingHelpScheduleBody: "저장한 요일과 시간이 되면 자동으로 실행 중 상태가 됩니다.",
            .blockingHelpTemporaryTitle: "추가 시간",
            .blockingHelpTemporaryBody: "추가 시간을 선택하면 잠깐 열어주고, 시간이 끝나면 다시 보호합니다."
        ],
        .german: [
            .weeklyReportTitle: "BrainPet-Bericht",
            .calendarTitle: "BrainPet-Kalender",
            .lastSevenDays: "letzte 7 Tage",
            .reportTotal: "gesamt",
            .reportDailyAverage: "Tagesdurchschnitt",
            .reportPeakDay: "Spitzentag",
            .reportPickups: "geschützte Taps",
            .reportPickupsPerDayFormat: "%d/Tag",
            .weeklyCarePerDay: "Tägliche Anforderungszeit",
            .weeklyTemptations: "wöchentliche Versuchungen",
            .reportOpenCalendar: "BrainPet-Kalender öffnen",
            .settingsDescription: "Verwalte Sprache, Screen-Time-Zugriff, Abo, Konto und rechtliche Informationen.",
            .settingsAppSection: "App",
            .settingsSubscriptionSection: "Abo",
            .settingsAccountSection: "Konto",
            .settingsLegalSection: "Rechtliches",
            .subscriptionStatus: "Abo-Status",
            .subscriptionActive: "Pro aktiv",
            .subscriptionInactive: "Gratisplan",
            .manageSubscription: "Abo verwalten",
            .manageAccount: "Konto verwalten",
            .restorePurchases: "Käufe wiederherstellen",
            .restorePurchasesLoading: "Wiederherstellen",
            .privacyPolicy: "Datenschutz",
            .termsOfService: "Nutzungsbedingungen",
            .openLegalDocument: "Dokument öffnen",
            .signOut: "abmelden",
            .signOutConfirmationTitle: "abmelden?",
            .signOutConfirmationMessage: "Du kehrst zum Onboarding zurück und kannst dich jederzeit wieder anmelden.",
            .deleteAccount: "Konto löschen",
            .deleteAccountTitle: "Konto löschen",
            .deleteAccountDescription: "Sag uns, warum du gehst. Wir speichern den Grund mit deiner Löschanfrage.",
            .deleteAccountReasonTitle: "Grund",
            .deleteAccountReasonPlaceholder: "Grund für das Verlassen",
            .submitDeletionRequest: "Löschanfrage senden",
            .deletionRequestSubmitting: "senden",
            .demoHealthyMode: "Demo: gesundes Pet",
            .demoSteadyMode: "Demo: stabiles Pet",
            .demoDrainedMode: "Demo: erschöpftes Pet",
            .notSignedIn: "nicht angemeldet",
            .petNameSetting: "Pet-Name",
            .petNameEditTitle: "Pet-Namen bearbeiten",
            .petNameEditDescription: "Dieser Name erscheint auf dem Startbildschirm und in BrainPet-Hinweisen.",
            .petNamePlaceholder: "Brainy",
            .save: "speichern",
            .cancel: "schließen",
            .blockingHelpTitle: "Schutzregeln",
            .blockingHelpIntro: "BrainPet schützt ausgewählte Apps mit Screen Time, ohne sie zu löschen.",
            .blockingHelpManualTitle: "Schutzmodus",
            .blockingHelpManualBody: "Aktiviere ihn, um ausgewählte Apps sofort auf diesem Gerät zu schützen.",
            .blockingHelpScheduleTitle: "Zeitpläne",
            .blockingHelpScheduleBody: "Gespeicherte Regeln starten automatisch am festgelegten Tag und Zeitraum.",
            .blockingHelpTemporaryTitle: "Extra-Zeit",
            .blockingHelpTemporaryBody: "Extra-Zeit öffnet eine geschützte App kurz und aktiviert danach den Schutz erneut."
        ],
        .french: [
            .weeklyReportTitle: "rapport BrainPet",
            .calendarTitle: "calendrier BrainPet",
            .lastSevenDays: "7 derniers jours",
            .reportTotal: "total",
            .reportDailyAverage: "moyenne/jour",
            .reportPeakDay: "pic",
            .reportPickups: "taps protégés",
            .reportPickupsPerDayFormat: "%d/jour",
            .weeklyCarePerDay: "temps demandé par jour",
            .weeklyTemptations: "tentations de la semaine",
            .reportOpenCalendar: "ouvrir le calendrier BrainPet",
            .settingsDescription: "Gère la langue, l'accès Screen Time, l'abonnement, le compte et les informations légales.",
            .settingsAppSection: "app",
            .settingsSubscriptionSection: "abonnement",
            .settingsAccountSection: "compte",
            .settingsLegalSection: "légal",
            .subscriptionStatus: "statut de l'abonnement",
            .subscriptionActive: "Pro actif",
            .subscriptionInactive: "offre gratuite",
            .manageSubscription: "gérer l'abonnement",
            .manageAccount: "gérer le compte",
            .restorePurchases: "restaurer les achats",
            .restorePurchasesLoading: "restauration",
            .privacyPolicy: "politique de confidentialité",
            .termsOfService: "conditions d'utilisation",
            .openLegalDocument: "ouvrir le document",
            .signOut: "se déconnecter",
            .signOutConfirmationTitle: "se déconnecter ?",
            .signOutConfirmationMessage: "Tu reviendras au début de l’onboarding et pourras te reconnecter à tout moment.",
            .deleteAccount: "supprimer le compte",
            .deleteAccountTitle: "supprimer le compte",
            .deleteAccountDescription: "Dis-nous pourquoi tu pars. Nous enregistrerons ce motif avec ta demande de suppression.",
            .deleteAccountReasonTitle: "motif",
            .deleteAccountReasonPlaceholder: "Motif du départ",
            .submitDeletionRequest: "envoyer la demande",
            .deletionRequestSubmitting: "envoi",
            .demoHealthyMode: "démo : pet en forme",
            .demoSteadyMode: "démo : pet stable",
            .demoDrainedMode: "démo : pet épuisé",
            .notSignedIn: "non connecté",
            .petNameSetting: "nom du pet",
            .petNameEditTitle: "modifier le nom du pet",
            .petNameEditDescription: "Ce nom apparaît sur l'accueil et dans les rappels BrainPet.",
            .petNamePlaceholder: "Brainy",
            .save: "enregistrer",
            .cancel: "fermer",
            .blockingHelpTitle: "guide de protection",
            .blockingHelpIntro: "BrainPet protège les apps choisies avec Screen Time sans les supprimer.",
            .blockingHelpManualTitle: "mode protection",
            .blockingHelpManualBody: "Active-le pour protéger immédiatement les apps choisies sur cet appareil.",
            .blockingHelpScheduleTitle: "règles planifiées",
            .blockingHelpScheduleBody: "Les règles enregistrées s'activent automatiquement au jour et créneau choisis.",
            .blockingHelpTemporaryTitle: "temps en plus",
            .blockingHelpTemporaryBody: "Le temps en plus ouvre brièvement une app protégée, puis BrainPet remet le bouclier."
        ],
        .simplifiedChinese: [
            .weeklyReportTitle: "BrainPet 报告",
            .calendarTitle: "BrainPet 日历",
            .lastSevenDays: "最近 7 天",
            .reportTotal: "总计",
            .reportDailyAverage: "日均",
            .reportPeakDay: "高峰日",
            .reportPickups: "守护次数",
            .reportPickupsPerDayFormat: "%d/天",
            .weeklyCarePerDay: "每日请求时间",
            .weeklyTemptations: "本周诱惑",
            .reportOpenCalendar: "打开 BrainPet 日历",
            .settingsDescription: "管理语言、Screen Time 权限、订阅、账号和法律信息。",
            .settingsAppSection: "应用",
            .settingsSubscriptionSection: "订阅",
            .settingsAccountSection: "账号",
            .settingsLegalSection: "法律信息",
            .subscriptionStatus: "订阅状态",
            .subscriptionActive: "Pro 已启用",
            .subscriptionInactive: "免费方案",
            .manageSubscription: "管理订阅",
            .manageAccount: "管理账号",
            .restorePurchases: "恢复购买",
            .restorePurchasesLoading: "正在恢复",
            .privacyPolicy: "隐私政策",
            .termsOfService: "服务条款",
            .openLegalDocument: "打开文档",
            .signOut: "退出登录",
            .signOutConfirmationTitle: "退出登录？",
            .signOutConfirmationMessage: "你会回到引导页开头，之后可随时重新登录。",
            .deleteAccount: "删除账号",
            .deleteAccountTitle: "删除账号",
            .deleteAccountDescription: "请告诉我们你离开的原因。我们会把它和账号删除请求一起保存。",
            .deleteAccountReasonTitle: "原因",
            .deleteAccountReasonPlaceholder: "离开原因",
            .submitDeletionRequest: "提交删除请求",
            .deletionRequestSubmitting: "提交中",
            .demoHealthyMode: "演示：健康宠物",
            .demoSteadyMode: "演示：稳定宠物",
            .demoDrainedMode: "演示：低能量宠物",
            .notSignedIn: "未登录",
            .petNameSetting: "宠物名字",
            .petNameEditTitle: "编辑宠物名字",
            .petNameEditDescription: "这个名字会显示在首页和 BrainPet 提醒中。",
            .petNamePlaceholder: "小脑袋",
            .save: "保存",
            .cancel: "关闭",
            .blockingHelpTitle: "保护规则指南",
            .blockingHelpIntro: "BrainPet 使用 Screen Time 保护所选 App，不需要删除它们。",
            .blockingHelpManualTitle: "保护模式",
            .blockingHelpManualBody: "开启后会立即在这台设备上保护所选 App。",
            .blockingHelpScheduleTitle: "定时规则",
            .blockingHelpScheduleBody: "到了保存的日期和时间段，规则会自动启用。",
            .blockingHelpTemporaryTitle: "额外时间",
            .blockingHelpTemporaryBody: "额外时间会短暂打开受保护 App，结束后 BrainPet 会重新加上保护。"
        ],
        .traditionalChinese: [
            .weeklyReportTitle: "BrainPet 報告",
            .calendarTitle: "BrainPet 月曆",
            .lastSevenDays: "最近 7 天",
            .reportTotal: "總計",
            .reportDailyAverage: "日均",
            .reportPeakDay: "高峰日",
            .reportPickups: "守護次數",
            .reportPickupsPerDayFormat: "%d/天",
            .weeklyCarePerDay: "每日請求時間",
            .weeklyTemptations: "本週誘惑",
            .reportOpenCalendar: "開啟 BrainPet 月曆",
            .settingsDescription: "管理語言、Screen Time 權限、訂閱、帳號和法律資訊。",
            .settingsAppSection: "App",
            .settingsSubscriptionSection: "訂閱",
            .settingsAccountSection: "帳號",
            .settingsLegalSection: "法律資訊",
            .subscriptionStatus: "訂閱狀態",
            .subscriptionActive: "Pro 已啟用",
            .subscriptionInactive: "免費方案",
            .manageSubscription: "管理訂閱",
            .manageAccount: "管理帳號",
            .restorePurchases: "恢復購買",
            .restorePurchasesLoading: "正在恢復",
            .privacyPolicy: "隱私權政策",
            .termsOfService: "服務條款",
            .openLegalDocument: "開啟文件",
            .signOut: "登出",
            .signOutConfirmationTitle: "登出？",
            .signOutConfirmationMessage: "你會回到引導頁開頭，之後可隨時重新登入。",
            .deleteAccount: "刪除帳號",
            .deleteAccountTitle: "刪除帳號",
            .deleteAccountDescription: "請告訴我們你離開的原因。我們會把它和帳號刪除請求一起儲存。",
            .deleteAccountReasonTitle: "原因",
            .deleteAccountReasonPlaceholder: "離開原因",
            .submitDeletionRequest: "提交刪除請求",
            .deletionRequestSubmitting: "提交中",
            .demoHealthyMode: "示範：健康寵物",
            .demoSteadyMode: "示範：穩定寵物",
            .demoDrainedMode: "示範：低能量寵物",
            .notSignedIn: "未登入",
            .petNameSetting: "寵物名字",
            .petNameEditTitle: "編輯寵物名字",
            .petNameEditDescription: "這個名字會顯示在首頁和 BrainPet 提醒中。",
            .petNamePlaceholder: "小腦袋",
            .save: "儲存",
            .cancel: "關閉",
            .blockingHelpTitle: "保護規則指南",
            .blockingHelpIntro: "BrainPet 會用 Screen Time 保護選定的 App，不需要刪除它們。",
            .blockingHelpManualTitle: "保護模式",
            .blockingHelpManualBody: "開啟後會立即在這台裝置上保護選定的 App。",
            .blockingHelpScheduleTitle: "排程規則",
            .blockingHelpScheduleBody: "到了儲存的日期與時間區間，規則會自動啟用。",
            .blockingHelpTemporaryTitle: "額外時間",
            .blockingHelpTemporaryBody: "額外時間會短暫開啟受保護 App，結束後 BrainPet 會重新保護。"
        ],
        .spanish: [
            .weeklyReportTitle: "informe BrainPet",
            .calendarTitle: "calendario BrainPet",
            .lastSevenDays: "últimos 7 días",
            .reportTotal: "total",
            .reportDailyAverage: "media diaria",
            .reportPeakDay: "día pico",
            .reportPickups: "toques protegidos",
            .reportPickupsPerDayFormat: "%d/día",
            .weeklyCarePerDay: "tiempo solicitado por día",
            .weeklyTemptations: "tentaciones semanales",
            .reportOpenCalendar: "abrir calendario BrainPet",
            .settingsDescription: "Gestiona idioma, acceso a Tiempo de uso, suscripción, cuenta e información legal.",
            .settingsAppSection: "app",
            .settingsSubscriptionSection: "suscripción",
            .settingsAccountSection: "cuenta",
            .settingsLegalSection: "legal",
            .subscriptionStatus: "estado de suscripción",
            .subscriptionActive: "Pro activo",
            .subscriptionInactive: "plan gratis",
            .manageSubscription: "gestionar suscripción",
            .manageAccount: "gestionar cuenta",
            .restorePurchases: "restaurar compras",
            .restorePurchasesLoading: "restaurando",
            .privacyPolicy: "política de privacidad",
            .termsOfService: "términos de servicio",
            .openLegalDocument: "abrir documento",
            .signOut: "cerrar sesión",
            .signOutConfirmationTitle: "¿cerrar sesión?",
            .signOutConfirmationMessage: "Volverás al inicio del onboarding y podrás iniciar sesión de nuevo cuando quieras.",
            .deleteAccount: "eliminar cuenta",
            .deleteAccountTitle: "eliminar cuenta",
            .deleteAccountDescription: "Cuéntanos por qué te vas. Guardaremos el motivo con tu solicitud de eliminación.",
            .deleteAccountReasonTitle: "motivo",
            .deleteAccountReasonPlaceholder: "Motivo para irte",
            .submitDeletionRequest: "enviar solicitud",
            .deletionRequestSubmitting: "enviando",
            .demoHealthyMode: "demo: mascota sana",
            .demoSteadyMode: "demo: mascota estable",
            .demoDrainedMode: "demo: mascota agotada",
            .notSignedIn: "sin sesión",
            .petNameSetting: "nombre de la mascota",
            .petNameEditTitle: "editar nombre",
            .petNameEditDescription: "Este nombre aparece en inicio y en los avisos de BrainPet.",
            .petNamePlaceholder: "Brainy",
            .save: "guardar",
            .cancel: "cerrar",
            .blockingHelpTitle: "guía de protección",
            .blockingHelpIntro: "BrainPet protege las apps elegidas con Tiempo de uso sin borrarlas.",
            .blockingHelpManualTitle: "modo protección",
            .blockingHelpManualBody: "Actívalo para proteger al instante las apps elegidas en este dispositivo.",
            .blockingHelpScheduleTitle: "reglas programadas",
            .blockingHelpScheduleBody: "Las reglas guardadas se activan automáticamente en el día y horario definidos.",
            .blockingHelpTemporaryTitle: "tiempo extra",
            .blockingHelpTemporaryBody: "El tiempo extra abre brevemente una app protegida y luego BrainPet vuelve a bloquearla."
        ],
        .portugueseBrazil: [
            .weeklyReportTitle: "relatório BrainPet",
            .calendarTitle: "calendário BrainPet",
            .lastSevenDays: "últimos 7 dias",
            .reportTotal: "total",
            .reportDailyAverage: "média diária",
            .reportPeakDay: "dia de pico",
            .reportPickups: "toques protegidos",
            .reportPickupsPerDayFormat: "%d/dia",
            .weeklyCarePerDay: "tempo solicitado por dia",
            .weeklyTemptations: "tentações da semana",
            .reportOpenCalendar: "abrir calendário BrainPet",
            .settingsDescription: "Gerencie idioma, acesso ao Tempo de Uso, assinatura, conta e informações legais.",
            .settingsAppSection: "app",
            .settingsSubscriptionSection: "assinatura",
            .settingsAccountSection: "conta",
            .settingsLegalSection: "legal",
            .subscriptionStatus: "status da assinatura",
            .subscriptionActive: "Pro ativo",
            .subscriptionInactive: "plano grátis",
            .manageSubscription: "gerenciar assinatura",
            .manageAccount: "gerenciar conta",
            .restorePurchases: "restaurar compras",
            .restorePurchasesLoading: "restaurando",
            .privacyPolicy: "política de privacidade",
            .termsOfService: "termos de serviço",
            .openLegalDocument: "abrir documento",
            .signOut: "sair",
            .signOutConfirmationTitle: "sair?",
            .signOutConfirmationMessage: "Você voltará ao início do onboarding e poderá entrar de novo quando quiser.",
            .deleteAccount: "excluir conta",
            .deleteAccountTitle: "excluir conta",
            .deleteAccountDescription: "Conte por que você está saindo. Vamos salvar o motivo com sua solicitação de exclusão.",
            .deleteAccountReasonTitle: "motivo",
            .deleteAccountReasonPlaceholder: "Motivo para sair",
            .submitDeletionRequest: "enviar solicitação",
            .deletionRequestSubmitting: "enviando",
            .demoHealthyMode: "demo: pet saudável",
            .demoSteadyMode: "demo: pet estável",
            .demoDrainedMode: "demo: pet esgotado",
            .notSignedIn: "não conectado",
            .petNameSetting: "nome do pet",
            .petNameEditTitle: "editar nome do pet",
            .petNameEditDescription: "Esse nome aparece na tela inicial e nos avisos do BrainPet.",
            .petNamePlaceholder: "Brainy",
            .save: "salvar",
            .cancel: "fechar",
            .blockingHelpTitle: "guia de proteção",
            .blockingHelpIntro: "O BrainPet protege apps escolhidos com Tempo de Uso sem apagá-los.",
            .blockingHelpManualTitle: "modo de proteção",
            .blockingHelpManualBody: "Ative para proteger imediatamente os apps escolhidos neste dispositivo.",
            .blockingHelpScheduleTitle: "regras agendadas",
            .blockingHelpScheduleBody: "As regras salvas ligam automaticamente no dia e horário definidos.",
            .blockingHelpTemporaryTitle: "tempo extra",
            .blockingHelpTemporaryBody: "O tempo extra abre um app protegido por alguns minutos e depois o BrainPet reaplica a proteção."
        ]
    ]

    let firstRunAndPetMoodTranslations: [AppLanguage: [AppTextKey: String]] = {
        var result: [AppLanguage: [AppTextKey: String]] = [
            .english: [
                .blockingSetupPromptTitle: "Set up your first guard?",
                .blockingSetupPromptBody: "Create a blocked app group and a rule for the situations where BrainPet should step in.",
                .blockingSetupPromptGroupTitle: "Create an app group",
                .blockingSetupPromptGroupBody: "Save the apps and websites that usually drain you as one guarded group.",
                .blockingSetupPromptRuleTitle: "Make a situation rule",
                .blockingSetupPromptRuleBody: "Use work, study, nights, or weekends so protection starts when you need it.",
                .blockingSetupPromptConfirm: "OK",
                .blockingSetupPromptCancel: "Cancel"
            ],
            .japanese: [
                .blockingSetupPromptTitle: "最初の保護を設定しますか？",
                .blockingSetupPromptBody: "保護するアプリグループと、BrainPetが助けに入る場面のルールを作りましょう。",
                .blockingSetupPromptGroupTitle: "アプリグループを作成",
                .blockingSetupPromptGroupBody: "疲れやすいアプリやWebサイトを、ひとつの保護グループとして保存します。",
                .blockingSetupPromptRuleTitle: "場面別ルールを作成",
                .blockingSetupPromptRuleBody: "仕事、勉強、夜、週末など、必要な時間に保護が始まるようにします。",
                .blockingSetupPromptConfirm: "確認",
                .blockingSetupPromptCancel: "キャンセル"
            ],
            .korean: [
                .blockingSetupPromptTitle: "먼저 보호 대상을 정해볼까요?",
                .blockingSetupPromptBody: "차단할 앱 그룹을 만들고 상황에 맞는 보호 규칙을 저장하면 BrainPet이 필요한 시간에 자동으로 막아줘요.",
                .blockingSetupPromptGroupTitle: "앱 그룹 만들기",
                .blockingSetupPromptGroupBody: "자주 무너지는 앱과 웹사이트를 한 묶음으로 저장해요.",
                .blockingSetupPromptRuleTitle: "상황별 규칙 만들기",
                .blockingSetupPromptRuleBody: "공부, 업무, 밤 시간처럼 필요한 상황에 맞춰 자동 보호 시간을 정해요.",
                .blockingSetupPromptConfirm: "확인",
                .blockingSetupPromptCancel: "취소"
            ],
            .german: [
                .blockingSetupPromptTitle: "Ersten Schutz einrichten?",
                .blockingSetupPromptBody: "Erstelle eine blockierte App-Gruppe und passende Regeln, damit BrainPet im richtigen Moment eingreift.",
                .blockingSetupPromptGroupTitle: "App-Gruppe erstellen",
                .blockingSetupPromptGroupBody: "Speichere Apps und Websites, die dich oft auslaugen, als eine geschützte Gruppe.",
                .blockingSetupPromptRuleTitle: "Situationsregel erstellen",
                .blockingSetupPromptRuleBody: "Nutze Arbeit, Lernen, Abend oder Wochenende, damit Schutz startet, wenn du ihn brauchst.",
                .blockingSetupPromptConfirm: "OK",
                .blockingSetupPromptCancel: "Abbrechen"
            ],
            .french: [
                .blockingSetupPromptTitle: "Configurer une première protection ?",
                .blockingSetupPromptBody: "Créez un groupe d'apps à bloquer et une règle pour les moments où BrainPet doit intervenir.",
                .blockingSetupPromptGroupTitle: "Créer un groupe d'apps",
                .blockingSetupPromptGroupBody: "Regroupez les apps et sites qui vous épuisent souvent dans une protection.",
                .blockingSetupPromptRuleTitle: "Créer une règle de situation",
                .blockingSetupPromptRuleBody: "Travail, études, soir ou week-end : lancez la protection au bon moment.",
                .blockingSetupPromptConfirm: "OK",
                .blockingSetupPromptCancel: "Annuler"
            ],
            .simplifiedChinese: [
                .blockingSetupPromptTitle: "先设置第一个守护吗？",
                .blockingSetupPromptBody: "创建要屏蔽的应用组，并按场景设置规则，让 BrainPet 在需要时自动介入。",
                .blockingSetupPromptGroupTitle: "创建应用组",
                .blockingSetupPromptGroupBody: "把容易消耗你的应用和网站保存成一个守护组。",
                .blockingSetupPromptRuleTitle: "创建场景规则",
                .blockingSetupPromptRuleBody: "按学习、工作、夜晚或周末设置，让守护在合适的时间开启。",
                .blockingSetupPromptConfirm: "确认",
                .blockingSetupPromptCancel: "取消"
            ],
            .traditionalChinese: [
                .blockingSetupPromptTitle: "先設定第一個守護嗎？",
                .blockingSetupPromptBody: "建立要封鎖的 App 群組，並依情境設定規則，讓 BrainPet 在需要時自動介入。",
                .blockingSetupPromptGroupTitle: "建立 App 群組",
                .blockingSetupPromptGroupBody: "把容易消耗你的 App 和網站存成一個守護群組。",
                .blockingSetupPromptRuleTitle: "建立情境規則",
                .blockingSetupPromptRuleBody: "依學習、工作、夜晚或週末設定，讓守護在合適的時間開始。",
                .blockingSetupPromptConfirm: "確認",
                .blockingSetupPromptCancel: "取消"
            ],
            .spanish: [
                .blockingSetupPromptTitle: "¿Configurar tu primera protección?",
                .blockingSetupPromptBody: "Crea un grupo de apps bloqueadas y una regla para las situaciones en las que BrainPet debe intervenir.",
                .blockingSetupPromptGroupTitle: "Crear grupo de apps",
                .blockingSetupPromptGroupBody: "Guarda las apps y sitios que suelen agotarte como un grupo protegido.",
                .blockingSetupPromptRuleTitle: "Crear regla por situación",
                .blockingSetupPromptRuleBody: "Usa trabajo, estudio, noche o fin de semana para activar la protección cuando la necesites.",
                .blockingSetupPromptConfirm: "Aceptar",
                .blockingSetupPromptCancel: "Cancelar"
            ],
            .portugueseBrazil: [
                .blockingSetupPromptTitle: "Configurar sua primeira proteção?",
                .blockingSetupPromptBody: "Crie um grupo de apps bloqueados e uma regra para as situações em que o BrainPet deve agir.",
                .blockingSetupPromptGroupTitle: "Criar grupo de apps",
                .blockingSetupPromptGroupBody: "Salve os apps e sites que mais drenam você como um grupo protegido.",
                .blockingSetupPromptRuleTitle: "Criar regra por situação",
                .blockingSetupPromptRuleBody: "Use trabalho, estudo, noite ou fim de semana para ativar a proteção na hora certa.",
                .blockingSetupPromptConfirm: "OK",
                .blockingSetupPromptCancel: "Cancelar"
            ]
        ]

        let keyGroups: [[AppTextKey]] = [
            [.petMoodGlowing1, .petMoodGlowing2, .petMoodGlowing3, .petMoodGlowing4, .petMoodGlowing5, .petMoodGlowing6, .petMoodGlowing7, .petMoodGlowing8, .petMoodGlowing9, .petMoodGlowing10],
            [.petMoodContent1, .petMoodContent2, .petMoodContent3, .petMoodContent4, .petMoodContent5, .petMoodContent6, .petMoodContent7, .petMoodContent8, .petMoodContent9, .petMoodContent10],
            [.petMoodSleepy1, .petMoodSleepy2, .petMoodSleepy3, .petMoodSleepy4, .petMoodSleepy5, .petMoodSleepy6, .petMoodSleepy7, .petMoodSleepy8, .petMoodSleepy9, .petMoodSleepy10],
            [.petMoodRestless1, .petMoodRestless2, .petMoodRestless3, .petMoodRestless4, .petMoodRestless5, .petMoodRestless6, .petMoodRestless7, .petMoodRestless8, .petMoodRestless9, .petMoodRestless10],
            [.petMoodWilted1, .petMoodWilted2, .petMoodWilted3, .petMoodWilted4, .petMoodWilted5, .petMoodWilted6, .petMoodWilted7, .petMoodWilted8, .petMoodWilted9, .petMoodWilted10],
            [.petMoodFragile1, .petMoodFragile2, .petMoodFragile3, .petMoodFragile4, .petMoodFragile5, .petMoodFragile6, .petMoodFragile7, .petMoodFragile8, .petMoodFragile9, .petMoodFragile10],
            [.petMoodHibernating1, .petMoodHibernating2, .petMoodHibernating3, .petMoodHibernating4, .petMoodHibernating5, .petMoodHibernating6, .petMoodHibernating7, .petMoodHibernating8, .petMoodHibernating9, .petMoodHibernating10]
        ]

        func addMoodMessages(_ language: AppLanguage, _ groups: [[String]]) {
            for (keys, messages) in zip(keyGroups, groups) {
                for (key, message) in zip(keys, messages) {
                    result[language, default: [:]][key] = message
                }
            }
        }

        addMoodMessages(.english, [
            [
                "My brain feels bright today. Let's keep this rhythm.",
                "I'm in good shape. You can start with the hard thing.",
                "Focus feels easier than scrolling right now.",
                "I feel light and steady. Keep going like this.",
                "I feel strong because of your good choices.",
                "You passed the tempting parts, so my energy is filling up.",
                "BrainPet feels confident today.",
                "With this state, tonight can stay much easier.",
                "A good routine is stacking up. This feels stable.",
                "Right now I can hold up pretty well even without extra help."
            ],
            [
                "I'm still clear. A little caution will keep me well.",
                "This is a good flow. Keep tempting apps a bit farther away.",
                "I still have focus left. This is a good moment.",
                "If you stop here, the rest of today gets easier.",
                "BrainPet is still sharp. Please protect this state.",
                "A small break would be enough to recover.",
                "You have not shaken me much today. Let's keep going.",
                "Take one breath before opening that app.",
                "Your good choices are keeping my condition steady.",
                "One small rule can help a lot right now."
            ],
            [
                "I'm a little tired. If we keep going, it may get harder.",
                "My brain feels a bit pickled. A short pause would help.",
                "A short walk or a glass of water would help now.",
                "More scrolling could make recovery slower.",
                "It's not too late. If you stop here, I'll be okay.",
                "BrainPet feels a little foggy. Closing the app would help.",
                "I'm tired, but I can still come back.",
                "This is where temptation grows. Trust the guard rule.",
                "My eyes and brain want a rest. Pause for five minutes.",
                "This choice can change how tonight feels."
            ],
            [
                "I'm very tired. Stopping now is the safer choice.",
                "BrainPet is drooping. Please don't push harder.",
                "Scrolling may feel easy, but it can make this worse.",
                "Without a break, recovery may take longer.",
                "This looks like a moment for automatic protection.",
                "I'm worn down. Please bring me back to quiet time.",
                "Closing the app will feel much better than continuing.",
                "Today, it is okay to lean on your rules.",
                "If you keep watching, my head may feel heavier.",
                "Stopping starts recovery. This is the moment."
            ],
            [
                "My condition dropped hard. I need rest now.",
                "BrainPet is sending a strong signal. Please stop.",
                "This is a moment for protection, not willpower.",
                "More time could borrow energy from tomorrow.",
                "I'm having a hard time. Please put the screen down.",
                "Even a little extra time can feel heavy now.",
                "Cutting it off now will reduce the damage.",
                "Today needs recovery mode first.",
                "In this state, small temptations hit much harder.",
                "If you guard it now, tomorrow will feel lighter."
            ],
            [
                "I'm almost drained. Protection needs to come first.",
                "I can't hold this alone. Please turn on a guard rule.",
                "If we keep going, I may fall apart completely.",
                "Today looks like it needs a strong shield.",
                "I'm more tired than it seems. Step away from the screen.",
                "Extra time needs real caution right now.",
                "If you stop now, we can avoid the worst.",
                "BrainPet is asking for help. Please rest for a moment.",
                "Less stimulation will help me come back slowly.",
                "In this state, blocking the app group is a good idea."
            ],
            [
                "I'm fully drained. Recovery is the only goal now.",
                "BrainPet feels like it may shut down. Please put the screen down.",
                "This level needs a forced break.",
                "Today, stopping is a bigger win than enduring.",
                "I'm really struggling. Please give me quiet time.",
                "More scrolling makes tomorrow harder.",
                "Turn on a guard rule and rest now.",
                "I need the stimulation cut off to come back.",
                "Stopping now brings back the strength to restart.",
                "It's okay. We can move back into recovery mode now."
            ]
        ])

        addMoodMessages(.japanese, [
            [
                "今日は頭がきらきらしています。このリズムを守りましょう。",
                "調子がいいです。難しいことから始めても大丈夫そうです。",
                "今はスクロールより集中のほうが楽に感じます。",
                "体も心も軽いです。このままいきましょう。",
                "良い選択のおかげで、かなり頼もしい状態です。",
                "誘惑をうまく越えたので、エネルギーが満ちています。",
                "今日のBrainPetは自信があります。",
                "この状態なら、夜も崩れにくくなりそうです。",
                "良いルーティンが積み上がっています。とても安定しています。",
                "今なら保護なしでもかなり踏ん張れそうです。"
            ],
            [
                "まだ澄んでいます。少し気をつければ大丈夫です。",
                "いい流れです。誘惑アプリは少し遠ざけましょう。",
                "集中する力が残っています。いいタイミングです。",
                "ここで止められると、今日がもっと楽になります。",
                "BrainPetはまだはっきりしています。この状態を大事にしてください。",
                "軽い休憩だけで十分回復できそうです。",
                "今日は大きく揺れていません。このまま続けましょう。",
                "アプリを開く前に、一度だけ深呼吸しましょう。",
                "良い選択がコンディションを守っています。",
                "今は小さなルールひとつが大きな助けになります。"
            ],
            [
                "少し疲れています。ここから続けるともっとつらくなりそうです。",
                "頭が少し漬かった感じです。少し止まると戻れます。",
                "今は短い散歩か水一杯が必要です。",
                "さらにスクロールすると、回復が遅くなるかもしれません。",
                "まだ遅くありません。ここで切れば大丈夫です。",
                "BrainPetが少しぼんやりしています。アプリを閉じると楽になります。",
                "少し疲れたけれど、まだ戻れます。",
                "誘惑が強くなる区間です。保護ルールを信じてみましょう。",
                "目と頭が休みたいと言っています。5分だけ止まりましょう。",
                "今の選択で、今夜のコンディションが変わります。"
            ],
            [
                "かなり疲れています。今は止めるほうが安全です。",
                "BrainPetがぐったりしています。これ以上押さないでください。",
                "スクロールは楽に見えても、今はもっとつらくなります。",
                "少し休まないと、回復に時間がかかりそうです。",
                "この場面は自動保護が必要そうです。",
                "かなりくたびれています。静かな時間に戻してください。",
                "アプリを閉じると、今よりずっと楽になります。",
                "今日は無理せず、ルールに頼っても大丈夫です。",
                "見続けると、頭がさらに重くなるかもしれません。",
                "止めると回復が始まります。今がそのタイミングです。"
            ],
            [
                "コンディションが大きく落ちました。すぐ休む必要があります。",
                "BrainPetが強いサインを出しています。止まってください。",
                "今は意志より保護ルールが必要な瞬間です。",
                "もっと開くと、明日のエネルギーまで借りるかもしれません。",
                "今かなりつらいです。画面を置いてください。",
                "短い追加時間でも、今は大きく感じられます。",
                "ここで切れば、ダメージを減らせます。",
                "今日は回復優先モードが必要です。",
                "この状態では小さな誘惑でも大きく揺れます。",
                "今守っておくと、明日ずっと軽くなります。"
            ],
            [
                "ほとんど空っぽです。今は保護が先です。",
                "ひとりでは耐えにくいです。保護ルールをオンにしてください。",
                "これ以上続けると、完全に崩れるかもしれません。",
                "今日は強い保護が必要そうです。",
                "思ったより疲れています。画面の外へ出ましょう。",
                "追加時間は本当に慎重にしましょう。",
                "今止まれば、最悪は避けられます。",
                "BrainPetが助けを求めています。少し休みましょう。",
                "刺激を減らすと、少しずつ戻れます。",
                "この状態ではアプリグループを保護しておくのがよさそうです。"
            ],
            [
                "完全に空っぽです。今は回復だけ考えましょう。",
                "BrainPetが消えそうです。画面を置いてください。",
                "このくらいなら強制休憩が必要です。",
                "今日は耐えるより止めるほうが勝ちです。",
                "本当にしんどいです。静かな時間をください。",
                "追加スクロールは明日の自分をもっとつらくします。",
                "すぐ保護ルールをオンにして休むのがよさそうです。",
                "刺激を切らないと、戻ってこられません。",
                "今止まれば、また始める力が戻ります。",
                "大丈夫です。ここから回復モードに戻りましょう。"
            ]
        ])

        addMoodMessages(.korean, [
            [
                "오늘은 머리가 반짝반짝해요. 이 리듬 지켜봐요!",
                "지금 컨디션 좋아요. 어려운 일부터 해도 괜찮겠어요.",
                "스크롤보다 집중이 더 쉬운 날이에요.",
                "몸도 마음도 가벼워요. 계속 이렇게 가요.",
                "저 지금 꽤 든든해요. 좋은 선택 덕분이에요.",
                "유혹을 잘 넘겨서 에너지가 차올랐어요.",
                "오늘은 브레인이 자신감 있어요.",
                "이 상태면 밤에도 덜 무너질 수 있어요.",
                "좋은 루틴이 쌓이고 있어요. 아주 안정적이에요.",
                "지금은 보호막 없이도 꽤 잘 버틸 수 있어요."
            ],
            [
                "아직 맑아요. 조금만 더 조심하면 좋아요.",
                "괜찮은 흐름이에요. 유혹 앱은 살짝 멀리해요.",
                "집중할 힘이 남아 있어요. 좋은 타이밍이에요.",
                "지금 멈출 수 있으면 오늘이 더 쉬워져요.",
                "브레인이 아직 또렷해요. 이 상태를 아껴줘요.",
                "가벼운 휴식이면 충분히 회복될 수 있어요.",
                "오늘은 크게 흔들리지 않았어요. 계속 가봐요.",
                "앱을 열기 전에 한 번만 숨 쉬어봐요.",
                "좋은 선택이 컨디션을 지켜주고 있어요.",
                "지금은 작은 규칙 하나가 큰 도움이 돼요."
            ],
            [
                "약간 힘들어요.. 여기서 더 하면 더 힘들어질 거 같아요..",
                "머리가 조금 절여졌어요. 잠깐 멈춰주면 살아나요.",
                "지금은 짧은 산책이나 물 한 잔이 필요해요.",
                "더 스크롤하면 회복이 느려질 수 있어요.",
                "아직 늦지 않았어요. 여기서 끊으면 괜찮아요.",
                "브레인이 살짝 흐릿해요. 앱을 닫아주면 좋아요.",
                "조금 지쳤지만 다시 돌아올 수 있어요.",
                "유혹이 커지는 구간이에요. 보호 규칙을 믿어봐요.",
                "눈과 머리가 쉬고 싶대요. 5분만 멈춰요.",
                "지금 선택이 오늘 밤 컨디션을 바꿀 수 있어요."
            ],
            [
                "많이 지쳤어요. 지금은 멈추는 쪽이 안전해요.",
                "브레인이 축 처졌어요. 더 밀어붙이지 말아요.",
                "스크롤이 쉬워 보여도 지금은 더 힘들어질 수 있어요.",
                "잠깐 휴식하지 않으면 회복이 오래 걸릴 것 같아요.",
                "이 구간은 자동 보호가 꼭 필요해 보여요.",
                "저 조금 찌들었어요. 조용한 시간으로 돌려주세요.",
                "앱을 닫으면 지금보다 훨씬 편해질 거예요.",
                "오늘은 무리하지 말고 규칙에 기대도 돼요.",
                "계속 보면 머리가 더 무거워질 수 있어요.",
                "멈추면 회복이 시작돼요. 지금이 그 타이밍이에요."
            ],
            [
                "컨디션이 크게 떨어졌어요. 바로 쉬어야 해요.",
                "브레인이 급하게 신호를 보내고 있어요. 멈춰주세요.",
                "이제는 의지보다 보호 규칙이 필요한 순간이에요.",
                "더 열면 내일의 에너지까지 빌려 쓰게 될 수 있어요.",
                "저 지금 많이 힘들어요. 화면을 내려놓아줘요.",
                "짧은 추가 시간도 크게 느껴질 수 있어요.",
                "잠깐 끊어내면 손상이 덜해져요.",
                "오늘은 회복 우선 모드가 필요해요.",
                "이 상태에선 작은 유혹도 크게 흔들려요.",
                "지금 막아두면 내일 훨씬 가벼워질 거예요."
            ],
            [
                "거의 방전이에요. 지금은 보호가 먼저예요.",
                "저 혼자 버티기 어려워요. 차단 규칙을 켜줘요.",
                "더 하면 완전히 무너질 수 있어요.",
                "오늘은 강한 보호막이 필요해 보여요.",
                "생각보다 많이 지쳤어요. 화면 밖으로 나가요.",
                "추가 시간은 정말 조심해야 해요.",
                "지금 멈추면 최악은 피할 수 있어요.",
                "브레인이 구조 요청 중이에요. 잠깐 쉬어요.",
                "자극을 줄이면 조금씩 돌아올 수 있어요.",
                "이 상태에서는 앱 그룹을 막아두는 게 좋아요."
            ],
            [
                "완전 방전이에요. 지금은 회복만 생각해요.",
                "브레인이 꺼질 것 같아요. 화면을 내려놓아주세요.",
                "이 정도면 강제 휴식이 필요해요.",
                "오늘은 더 버티는 것보다 멈추는 게 이기는 거예요.",
                "저 지금 정말 힘들어요. 조용한 시간을 주세요.",
                "추가 스크롤은 내일의 나를 더 힘들게 해요.",
                "바로 보호 규칙을 켜고 쉬는 게 좋아요.",
                "자극을 끊어야 다시 살아날 수 있어요.",
                "지금 멈추면 다시 시작할 힘이 돌아와요.",
                "괜찮아요. 이제 회복 모드로 돌아가면 돼요."
            ]
        ])

        addMoodMessages(.simplifiedChinese, [
            [
                "今天脑袋亮亮的。我们保持这个节奏吧。",
                "我状态很好。可以先做最难的事。",
                "现在专注比刷屏更轻松。",
                "身心都很轻快。继续这样走。",
                "我现在很稳，是你的好选择带来的。",
                "你避开了诱惑，我的能量正在充满。",
                "今天 BrainPet 很有信心。",
                "保持这个状态，晚上也不容易崩。",
                "好习惯正在累积，很稳定。",
                "现在就算没有额外保护，我也能撑得不错。"
            ],
            [
                "我还很清醒。再小心一点就很好。",
                "节奏不错。把诱惑应用稍微放远一点。",
                "还有专注力。现在是好时机。",
                "如果现在停下，今天会轻松很多。",
                "BrainPet 还很清楚。请珍惜这个状态。",
                "轻轻休息一下就能恢复。",
                "今天没有太大波动。继续保持。",
                "打开应用前，先深呼吸一次。",
                "你的好选择正在守住状态。",
                "现在一个小规则就能帮很多。"
            ],
            [
                "我有点累了。再继续可能会更难受。",
                "脑袋有点腌住了。暂停一下就会好。",
                "现在需要短走一会儿，或喝一杯水。",
                "继续刷屏可能会让恢复变慢。",
                "还不晚。现在停下就没事。",
                "BrainPet 有点发雾。关掉应用会好些。",
                "有点累，但还能回来。",
                "这是诱惑变强的地方。相信守护规则。",
                "眼睛和脑袋想休息。暂停五分钟吧。",
                "现在的选择会改变今晚的状态。"
            ],
            [
                "我很累了。现在停下更安全。",
                "BrainPet 垂下来了。别再硬撑。",
                "刷屏看起来轻松，但现在会更糟。",
                "不休息的话，恢复会更久。",
                "这个阶段很需要自动守护。",
                "我有点疲惫。请带我回到安静时间。",
                "关掉应用会比继续看舒服很多。",
                "今天不用硬撑，可以依靠规则。",
                "继续看，脑袋可能会更沉。",
                "停下就开始恢复。就是现在。"
            ],
            [
                "状态掉得很厉害。现在必须休息。",
                "BrainPet 在发出强烈信号。请停下。",
                "这一刻需要守护规则，不是意志力。",
                "再打开，可能会借走明天的能量。",
                "我现在很难受。请放下屏幕。",
                "哪怕一点额外时间，现在也会很重。",
                "现在切断，伤害会少一些。",
                "今天需要先进入恢复模式。",
                "这种状态下，小诱惑也会很强。",
                "现在守住，明天会轻松很多。"
            ],
            [
                "快没电了。现在保护要优先。",
                "我一个人很难撑住。请打开守护规则。",
                "再继续，可能会彻底崩掉。",
                "今天看起来需要强一点的保护罩。",
                "我比看起来更累。离开屏幕吧。",
                "现在真的要小心额外时间。",
                "现在停下，就能避开最糟的情况。",
                "BrainPet 正在求救。休息一下吧。",
                "减少刺激，我会慢慢回来。",
                "这种状态下，先屏蔽应用组会更好。"
            ],
            [
                "完全没电了。现在只想着恢复就好。",
                "BrainPet 像要关机了。请放下屏幕。",
                "到这个程度，需要强制休息。",
                "今天停下比硬撑更算赢。",
                "我真的很难受。给我一点安静时间。",
                "继续刷会让明天的自己更累。",
                "马上打开守护规则，然后休息吧。",
                "切断刺激，我才能重新活过来。",
                "现在停下，会找回重新开始的力气。",
                "没关系。现在回到恢复模式就好。"
            ]
        ])

        addMoodMessages(.traditionalChinese, [
            [
                "今天腦袋亮亮的。我們保持這個節奏吧。",
                "我狀態很好。可以先做最難的事。",
                "現在專注比滑螢幕更輕鬆。",
                "身心都很輕快。繼續這樣走。",
                "我現在很穩，是你的好選擇帶來的。",
                "你避開了誘惑，我的能量正在充滿。",
                "今天 BrainPet 很有信心。",
                "保持這個狀態，晚上也不容易崩。",
                "好習慣正在累積，很穩定。",
                "現在就算沒有額外保護，我也能撐得不錯。"
            ],
            [
                "我還很清醒。再小心一點就很好。",
                "節奏不錯。把誘惑 App 稍微放遠一點。",
                "還有專注力。現在是好時機。",
                "如果現在停下，今天會輕鬆很多。",
                "BrainPet 還很清楚。請珍惜這個狀態。",
                "輕輕休息一下就能恢復。",
                "今天沒有太大波動。繼續保持。",
                "打開 App 前，先深呼吸一次。",
                "你的好選擇正在守住狀態。",
                "現在一個小規則就能幫很多。"
            ],
            [
                "我有點累了。再繼續可能會更難受。",
                "腦袋有點醃住了。暫停一下就會好。",
                "現在需要短走一會兒，或喝一杯水。",
                "繼續滑螢幕可能會讓恢復變慢。",
                "還不晚。現在停下就沒事。",
                "BrainPet 有點發霧。關掉 App 會好些。",
                "有點累，但還能回來。",
                "這是誘惑變強的地方。相信守護規則。",
                "眼睛和腦袋想休息。暫停五分鐘吧。",
                "現在的選擇會改變今晚的狀態。"
            ],
            [
                "我很累了。現在停下更安全。",
                "BrainPet 垂下來了。別再硬撐。",
                "滑螢幕看起來輕鬆，但現在會更糟。",
                "不休息的話，恢復會更久。",
                "這個階段很需要自動守護。",
                "我有點疲憊。請帶我回到安靜時間。",
                "關掉 App 會比繼續看舒服很多。",
                "今天不用硬撐，可以依靠規則。",
                "繼續看，腦袋可能會更沉。",
                "停下就開始恢復。就是現在。"
            ],
            [
                "狀態掉得很厲害。現在必須休息。",
                "BrainPet 在發出強烈訊號。請停下。",
                "這一刻需要守護規則，不是意志力。",
                "再打開，可能會借走明天的能量。",
                "我現在很難受。請放下螢幕。",
                "哪怕一點額外時間，現在也會很重。",
                "現在切斷，傷害會少一些。",
                "今天需要先進入恢復模式。",
                "這種狀態下，小誘惑也會很強。",
                "現在守住，明天會輕鬆很多。"
            ],
            [
                "快沒電了。現在保護要優先。",
                "我一個人很難撐住。請打開守護規則。",
                "再繼續，可能會徹底崩掉。",
                "今天看起來需要強一點的保護罩。",
                "我比看起來更累。離開螢幕吧。",
                "現在真的要小心額外時間。",
                "現在停下，就能避開最糟的情況。",
                "BrainPet 正在求救。休息一下吧。",
                "減少刺激，我會慢慢回來。",
                "這種狀態下，先封鎖 App 群組會更好。"
            ],
            [
                "完全沒電了。現在只想著恢復就好。",
                "BrainPet 像要關機了。請放下螢幕。",
                "到這個程度，需要強制休息。",
                "今天停下比硬撐更算贏。",
                "我真的很難受。給我一點安靜時間。",
                "繼續滑會讓明天的自己更累。",
                "馬上打開守護規則，然後休息吧。",
                "切斷刺激，我才能重新活過來。",
                "現在停下，會找回重新開始的力氣。",
                "沒關係。現在回到恢復模式就好。"
            ]
        ])

        addMoodMessages(.german, [
            [
                "Mein Kopf leuchtet heute. Lass uns diesen Rhythmus halten.",
                "Ich bin gut drauf. Fang ruhig mit der schweren Aufgabe an.",
                "Fokus fällt gerade leichter als Scrollen.",
                "Ich fühle mich leicht und stabil. Weiter so.",
                "Ich fühle mich stark, dank deiner guten Entscheidungen.",
                "Du hast Versuchungen gut überstanden, meine Energie steigt.",
                "BrainPet hat heute Vertrauen.",
                "Mit diesem Zustand wird auch der Abend leichter.",
                "Eine gute Routine baut sich auf. Das ist sehr stabil.",
                "Gerade halte ich auch ohne Extraschutz gut durch."
            ],
            [
                "Ich bin noch klar. Ein wenig Vorsicht hält mich gut.",
                "Der Lauf ist gut. Halte verlockende Apps etwas weiter weg.",
                "Es ist noch Fokus da. Ein guter Moment.",
                "Wenn du hier stoppst, wird der Tag leichter.",
                "BrainPet ist noch wach. Bitte schütze diesen Zustand.",
                "Eine kurze Pause reicht wohl zur Erholung.",
                "Heute hast du mich kaum ins Wanken gebracht. Weiter so.",
                "Atme einmal durch, bevor du die App öffnest.",
                "Deine guten Entscheidungen halten mich stabil.",
                "Eine kleine Regel hilft jetzt viel."
            ],
            [
                "Ich bin etwas müde. Wenn wir weitermachen, wird es schwerer.",
                "Mein Kopf fühlt sich eingelegt an. Eine kurze Pause hilft.",
                "Ein kurzer Spaziergang oder ein Glas Wasser wäre jetzt gut.",
                "Mehr Scrollen könnte die Erholung verlangsamen.",
                "Es ist noch nicht zu spät. Wenn du jetzt stoppst, geht es.",
                "BrainPet ist etwas benebelt. App schließen würde helfen.",
                "Ich bin müde, kann aber noch zurückkommen.",
                "Hier wächst die Versuchung. Vertraue der Schutzregel.",
                "Augen und Kopf möchten ruhen. Pausiere fünf Minuten.",
                "Diese Wahl kann deinen Abend verändern."
            ],
            [
                "Ich bin sehr erschöpft. Jetzt zu stoppen ist sicherer.",
                "BrainPet hängt durch. Bitte drück nicht weiter.",
                "Scrollen wirkt leicht, kann es aber schlimmer machen.",
                "Ohne Pause dauert die Erholung länger.",
                "Das sieht nach einem Moment für automatischen Schutz aus.",
                "Ich bin abgenutzt. Bring mich bitte in ruhige Zeit zurück.",
                "Die App zu schließen wird sich viel besser anfühlen.",
                "Heute darfst du dich auf deine Regeln stützen.",
                "Wenn du weiter schaust, wird mein Kopf schwerer.",
                "Stoppen startet Erholung. Jetzt ist der Moment."
            ],
            [
                "Mein Zustand ist stark gefallen. Ich brauche sofort Ruhe.",
                "BrainPet sendet ein starkes Signal. Bitte stoppe.",
                "Jetzt braucht es Schutz, nicht Willenskraft.",
                "Mehr Zeit könnte Energie von morgen leihen.",
                "Ich habe es gerade schwer. Bitte leg den Bildschirm weg.",
                "Selbst kurze Extrazeit kann jetzt schwer wirken.",
                "Jetzt abzubrechen verringert den Schaden.",
                "Heute braucht zuerst den Erholungsmodus.",
                "In diesem Zustand treffen kleine Versuchungen stärker.",
                "Wenn du jetzt schützt, fühlt sich morgen leichter an."
            ],
            [
                "Ich bin fast leer. Schutz kommt jetzt zuerst.",
                "Allein halte ich das kaum. Bitte aktiviere eine Schutzregel.",
                "Wenn wir weitermachen, kann ich ganz zusammenfallen.",
                "Heute braucht wohl einen starken Schutzschild.",
                "Ich bin müder als es scheint. Geh weg vom Bildschirm.",
                "Extrazeit braucht jetzt echte Vorsicht.",
                "Wenn du jetzt stoppst, vermeiden wir das Schlimmste.",
                "BrainPet bittet um Hilfe. Ruh dich kurz aus.",
                "Weniger Reize helfen mir langsam zurück.",
                "In diesem Zustand ist es gut, die App-Gruppe zu blockieren."
            ],
            [
                "Ich bin völlig leer. Erholung ist jetzt das einzige Ziel.",
                "BrainPet fühlt sich kurz vor dem Abschalten. Bitte leg den Bildschirm weg.",
                "Dieses Level braucht eine erzwungene Pause.",
                "Heute ist Stoppen ein größerer Gewinn als Durchhalten.",
                "Ich kämpfe wirklich. Bitte gib mir Ruhe.",
                "Mehr Scrollen macht morgen schwerer.",
                "Schalte eine Schutzregel ein und ruh dich jetzt aus.",
                "Ich brauche weniger Reize, um zurückzukommen.",
                "Jetzt stoppen bringt die Kraft zum Neustart zurück.",
                "Schon gut. Wir gehen jetzt zurück in den Erholungsmodus."
            ]
        ])

        addMoodMessages(.french, [
            [
                "Mon cerveau brille aujourd'hui. Gardons ce rythme.",
                "Je suis en forme. Tu peux commencer par le plus difficile.",
                "Se concentrer semble plus simple que scroller.",
                "Je me sens léger et stable. Continuons comme ça.",
                "Je me sens solide grâce à tes bons choix.",
                "Tu as passé les tentations, mon énergie remonte.",
                "BrainPet se sent confiant aujourd'hui.",
                "Avec cet état, la soirée sera plus facile.",
                "Une bonne routine s'accumule. C'est très stable.",
                "Là, je peux tenir assez bien même sans aide."
            ],
            [
                "Je suis encore clair. Un peu de prudence suffit.",
                "Le rythme est bon. Garde les apps tentantes à distance.",
                "Il reste de la concentration. C'est le bon moment.",
                "Si tu t'arrêtes ici, la journée sera plus facile.",
                "BrainPet est encore net. Protège cet état.",
                "Une petite pause devrait suffire pour récupérer.",
                "Tu ne m'as pas trop secoué aujourd'hui. Continuons.",
                "Respire une fois avant d'ouvrir cette app.",
                "Tes bons choix gardent mon état stable.",
                "Une petite règle peut beaucoup aider maintenant."
            ],
            [
                "Je suis un peu fatigué. Si on continue, ce sera plus dur.",
                "Mon cerveau est un peu mariné. Une pause courte aidera.",
                "Une petite marche ou un verre d'eau aiderait maintenant.",
                "Plus de scroll pourrait ralentir la récupération.",
                "Il n'est pas trop tard. Si tu coupes ici, ça ira.",
                "BrainPet est un peu flou. Fermer l'app ferait du bien.",
                "Je suis fatigué, mais je peux encore revenir.",
                "La tentation grandit ici. Fais confiance à la règle.",
                "Mes yeux et ma tête veulent du repos. Pause cinq minutes.",
                "Ce choix peut changer l'état de ce soir."
            ],
            [
                "Je suis très fatigué. S'arrêter maintenant est plus sûr.",
                "BrainPet s'affaisse. Ne pousse pas plus loin.",
                "Scroller semble facile, mais ça peut empirer.",
                "Sans pause, récupérer prendra plus longtemps.",
                "C'est un bon moment pour une protection automatique.",
                "Je suis usé. Ramène-moi vers un moment calme.",
                "Fermer l'app fera beaucoup plus de bien.",
                "Aujourd'hui, tu peux t'appuyer sur tes règles.",
                "Si tu continues, ma tête risque de devenir plus lourde.",
                "S'arrêter lance la récupération. C'est le moment."
            ],
            [
                "Mon état a beaucoup chuté. J'ai besoin de repos.",
                "BrainPet envoie un signal fort. Arrête-toi.",
                "C'est le moment d'une protection, pas de volonté pure.",
                "Plus de temps pourrait emprunter l'énergie de demain.",
                "Là, c'est dur. Pose l'écran, s'il te plaît.",
                "Même un peu de temps en plus peut peser lourd.",
                "Couper maintenant réduira les dégâts.",
                "Aujourd'hui doit passer en mode récupération.",
                "Dans cet état, une petite tentation frappe fort.",
                "Si tu protèges maintenant, demain sera plus léger."
            ],
            [
                "Je suis presque vide. La protection passe d'abord.",
                "Je ne tiens pas seul. Active une règle de protection.",
                "Si on continue, je peux vraiment craquer.",
                "Aujourd'hui demande un bouclier solide.",
                "Je suis plus fatigué qu'il n'y paraît. Éloigne-toi de l'écran.",
                "Le temps en plus demande beaucoup de prudence.",
                "Si tu t'arrêtes maintenant, on évite le pire.",
                "BrainPet demande de l'aide. Repose-toi un moment.",
                "Moins de stimulation m'aidera à revenir doucement.",
                "Dans cet état, bloquer le groupe d'apps est une bonne idée."
            ],
            [
                "Je suis complètement vide. Seule la récupération compte.",
                "BrainPet a l'impression de s'éteindre. Pose l'écran.",
                "À ce niveau, une pause forcée est nécessaire.",
                "Aujourd'hui, s'arrêter vaut mieux que tenir.",
                "Je lutte vraiment. Donne-moi du calme.",
                "Plus de scroll rendra demain plus difficile.",
                "Active une règle de protection et repose-toi.",
                "Il faut couper la stimulation pour revenir.",
                "S'arrêter maintenant ramène la force de recommencer.",
                "Ça va. On peut repasser en mode récupération."
            ]
        ])

        addMoodMessages(.spanish, [
            [
                "Mi cerebro brilla hoy. Mantengamos este ritmo.",
                "Estoy en buena forma. Puedes empezar por lo difícil.",
                "Ahora concentrarse se siente más fácil que scrollear.",
                "Me siento ligero y estable. Sigamos así.",
                "Me siento fuerte gracias a tus buenas decisiones.",
                "Superaste las tentaciones y mi energía sube.",
                "BrainPet se siente con confianza hoy.",
                "Con este estado, la noche puede ser más fácil.",
                "Una buena rutina se está acumulando. Se siente estable.",
                "Ahora puedo aguantar bastante bien incluso sin ayuda."
            ],
            [
                "Sigo claro. Un poco de cuidado me mantiene bien.",
                "El flujo va bien. Aleja un poco las apps tentadoras.",
                "Todavía queda concentración. Es buen momento.",
                "Si paras aquí, el resto del día será más fácil.",
                "BrainPet sigue lúcido. Protege este estado.",
                "Un descanso pequeño bastaría para recuperarme.",
                "Hoy no me has sacudido mucho. Sigamos.",
                "Respira una vez antes de abrir esa app.",
                "Tus buenas decisiones mantienen mi estado estable.",
                "Una regla pequeña puede ayudar mucho ahora."
            ],
            [
                "Estoy algo cansado. Si seguimos, puede ponerse más difícil.",
                "Mi cerebro se siente un poco encurtido. Una pausa ayudaría.",
                "Ahora ayudaría caminar un poco o tomar agua.",
                "Más scroll podría hacer más lenta la recuperación.",
                "Aún no es tarde. Si paras aquí, estaré bien.",
                "BrainPet se siente algo nublado. Cerrar la app ayudaría.",
                "Estoy cansado, pero todavía puedo volver.",
                "Aquí crece la tentación. Confía en la regla de protección.",
                "Mis ojos y mi cabeza quieren descansar. Para cinco minutos.",
                "Esta decisión puede cambiar cómo se siente la noche."
            ],
            [
                "Estoy muy cansado. Parar ahora es más seguro.",
                "BrainPet está decaído. No empujes más.",
                "Scrollear parece fácil, pero ahora puede empeorar.",
                "Sin pausa, recuperarme tomará más tiempo.",
                "Este parece un momento para protección automática.",
                "Estoy desgastado. Devuélveme a un rato tranquilo.",
                "Cerrar la app se sentirá mucho mejor que seguir.",
                "Hoy está bien apoyarte en tus reglas.",
                "Si sigues mirando, mi cabeza puede sentirse más pesada.",
                "Parar empieza la recuperación. Este es el momento."
            ],
            [
                "Mi estado cayó mucho. Necesito descansar ya.",
                "BrainPet está enviando una señal fuerte. Para, por favor.",
                "Este es un momento para protección, no para fuerza de voluntad.",
                "Más tiempo podría pedir energía prestada a mañana.",
                "Me está costando mucho. Deja la pantalla, por favor.",
                "Incluso un poco de tiempo extra puede pesar ahora.",
                "Cortarlo ahora reducirá el daño.",
                "Hoy necesita primero modo recuperación.",
                "En este estado, las pequeñas tentaciones golpean más fuerte.",
                "Si lo proteges ahora, mañana se sentirá más ligero."
            ],
            [
                "Estoy casi sin batería. La protección va primero.",
                "No puedo sostener esto solo. Activa una regla de protección.",
                "Si seguimos, puedo venirme abajo por completo.",
                "Hoy parece necesitar un escudo fuerte.",
                "Estoy más cansado de lo que parece. Aléjate de la pantalla.",
                "El tiempo extra requiere mucha cautela ahora.",
                "Si paras ahora, evitamos lo peor.",
                "BrainPet está pidiendo ayuda. Descansa un momento.",
                "Menos estímulo me ayudará a volver poco a poco.",
                "En este estado, bloquear el grupo de apps es buena idea."
            ],
            [
                "Estoy totalmente agotado. Ahora solo importa recuperarme.",
                "BrainPet siente que se apaga. Deja la pantalla.",
                "Este nivel necesita una pausa forzada.",
                "Hoy parar gana más que resistir.",
                "Realmente estoy luchando. Dame un rato tranquilo.",
                "Más scroll hará más difícil mañana.",
                "Activa una regla de protección y descansa ahora.",
                "Necesito cortar el estímulo para volver.",
                "Parar ahora devuelve fuerza para empezar de nuevo.",
                "Está bien. Volvamos al modo recuperación."
            ]
        ])

        addMoodMessages(.portugueseBrazil, [
            [
                "Meu cérebro está brilhando hoje. Vamos manter esse ritmo.",
                "Estou em boa forma. Dá para começar pelo mais difícil.",
                "Agora focar parece mais fácil do que rolar a tela.",
                "Estou leve e estável. Vamos continuar assim.",
                "Estou forte por causa das suas boas escolhas.",
                "Você passou pelas tentações e minha energia subiu.",
                "O BrainPet está confiante hoje.",
                "Com esse estado, a noite pode ficar mais fácil.",
                "Uma boa rotina está se acumulando. Isso é bem estável.",
                "Agora consigo aguentar bem mesmo sem ajuda extra."
            ],
            [
                "Ainda estou claro. Um pouco de cuidado me mantém bem.",
                "O fluxo está bom. Deixe os apps tentadores um pouco longe.",
                "Ainda tenho foco sobrando. É um bom momento.",
                "Se você parar aqui, o resto do dia fica mais fácil.",
                "O BrainPet ainda está nítido. Proteja esse estado.",
                "Uma pausa pequena deve bastar para recuperar.",
                "Hoje você não me abalou muito. Vamos continuar.",
                "Respire uma vez antes de abrir esse app.",
                "Suas boas escolhas estão mantendo meu estado estável.",
                "Uma regra pequena pode ajudar muito agora."
            ],
            [
                "Estou um pouco cansado. Se continuarmos, pode ficar mais difícil.",
                "Meu cérebro parece meio em conserva. Uma pausa curta ajuda.",
                "Uma caminhada curta ou um copo d'água ajudaria agora.",
                "Mais rolagem pode atrasar a recuperação.",
                "Ainda não é tarde. Se parar aqui, eu fico bem.",
                "O BrainPet está meio nebuloso. Fechar o app ajudaria.",
                "Estou cansado, mas ainda consigo voltar.",
                "Aqui a tentação cresce. Confie na regra de proteção.",
                "Meus olhos e minha cabeça querem descanso. Pause por cinco minutos.",
                "Essa escolha pode mudar como a noite vai se sentir."
            ],
            [
                "Estou bem cansado. Parar agora é mais seguro.",
                "O BrainPet está caindo. Não force mais.",
                "Rolar a tela parece fácil, mas agora pode piorar.",
                "Sem pausa, a recuperação pode demorar mais.",
                "Este parece um momento para proteção automática.",
                "Estou desgastado. Me leve de volta a um tempo quieto.",
                "Fechar o app vai ser muito melhor do que continuar.",
                "Hoje tudo bem se apoiar nas suas regras.",
                "Se continuar olhando, minha cabeça pode pesar mais.",
                "Parar começa a recuperação. Agora é o momento."
            ],
            [
                "Meu estado caiu muito. Preciso descansar agora.",
                "O BrainPet está mandando um sinal forte. Pare, por favor.",
                "Este é um momento para proteção, não força de vontade.",
                "Mais tempo pode pegar energia emprestada de amanhã.",
                "Estou com muita dificuldade. Deixe a tela de lado.",
                "Mesmo um pouco de tempo extra pode pesar agora.",
                "Cortar agora reduz o estrago.",
                "Hoje precisa primeiro do modo recuperação.",
                "Nesse estado, pequenas tentações batem mais forte.",
                "Se proteger agora, amanhã vai ficar mais leve."
            ],
            [
                "Estou quase sem bateria. A proteção vem primeiro.",
                "Não consigo segurar isso sozinho. Ligue uma regra de proteção.",
                "Se continuarmos, posso desmoronar de vez.",
                "Hoje parece precisar de um escudo forte.",
                "Estou mais cansado do que parece. Afaste-se da tela.",
                "Tempo extra exige muito cuidado agora.",
                "Se você parar agora, evitamos o pior.",
                "O BrainPet está pedindo ajuda. Descanse um pouco.",
                "Menos estímulo vai me ajudar a voltar aos poucos.",
                "Nesse estado, bloquear o grupo de apps é uma boa ideia."
            ],
            [
                "Estou totalmente drenado. Agora só importa recuperar.",
                "O BrainPet sente que vai desligar. Deixe a tela de lado.",
                "Nesse nível, uma pausa forçada é necessária.",
                "Hoje parar vence mais do que aguentar.",
                "Estou realmente sofrendo. Me dê um tempo quieto.",
                "Mais rolagem vai deixar o amanhã mais difícil.",
                "Ative uma regra de proteção e descanse agora.",
                "Preciso cortar o estímulo para voltar.",
                "Parar agora devolve força para recomeçar.",
                "Tudo bem. Vamos voltar ao modo recuperação."
            ]
        ])

        return result
    }()

    for (language, additions) in featureTranslations {
        translations[language, default: [:]].merge(additions) { _, newValue in newValue }
    }

    for (language, additions) in petPivotTranslations {
        translations[language, default: [:]].merge(additions) { _, newValue in newValue }
    }

    for (language, additions) in firstRunAndPetMoodTranslations {
        translations[language, default: [:]].merge(additions) { _, newValue in newValue }
    }

    for (language, additions) in reportSettingsTranslations {
        translations[language, default: [:]].merge(additions) { _, newValue in newValue }
    }

    return translations
}()
