import Foundation
import ManagedSettings
import UserNotifications

private struct BrainLockPendingUnlockRequest: Codable, Equatable {
    var applicationTokens: Set<ApplicationToken>
    var categoryTokens: Set<ActivityCategoryToken>
    var webDomainTokens: Set<WebDomainToken>
    var createdAt: Date
}

private enum BrainLockAnalyticsEventType: String, Codable {
    case blockedAttempt
    case grantedUnlock
    case detoxCompleted
    case dailyRecovery
}

private struct BrainLockAnalyticsEvent: Codable, Equatable {
    var id: UUID
    var type: BrainLockAnalyticsEventType
    var occurredAt: Date
    var grantedMinutes: Int
    var detoxMinutes: Int
    var healthScoreBefore: Int?
    var resultingHealthScore: Int?
    var detoxSessionID: UUID?
    var detoxIsLegendaryMode: Bool?
    var detoxBlockScopeRawValue: String?
    var unlockReasonRawValue: String?
    var unlockReasonNote: String?
    var applicationTokens: Set<ApplicationToken>
    var categoryTokens: Set<ActivityCategoryToken>
    var webDomainTokens: Set<WebDomainToken>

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

private enum BrainLockShieldActionLanguage: String {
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
}

private enum BrainLockShieldActionTextKey {
    case notificationTitle
    case notificationBody
}

private enum BrainLockShieldActionSharedValues {
    static let appGroupIdentifier = "group.com.brainlock.app.shared"
    static let blockingEnabledKey = "screen_time_blocking_enabled"
    static let pendingUnlockRequestKey = "screen_time_pending_unlock_request"
    static let selectedLanguageKey = "selected_app_language"
    static let analyticsEventsKey = "brainlock.analytics.events"
    static let notificationIdentifier = "brainlock.pending-unlock"
    static let notificationThreadIdentifier = "brainlock.pending-unlock-thread"

    static var defaults: UserDefaults {
        UserDefaults(suiteName: appGroupIdentifier) ?? .standard
    }
}

private struct BrainLockShieldNotificationCopy {
    let title: String
    let body: String
}

private struct BrainLockShieldActionLocalizer {
    let language: BrainLockShieldActionLanguage

    static func current() -> BrainLockShieldActionLocalizer {
        let rawLanguage = BrainLockShieldActionSharedValues.defaults.string(forKey: BrainLockShieldActionSharedValues.selectedLanguageKey)
            ?? BrainLockShieldActionLanguage.system.rawValue
        let selectedLanguage = BrainLockShieldActionLanguage(rawValue: rawLanguage) ?? .system
        let resolvedLanguage = selectedLanguage == .system ? detectedSystemLanguage() : selectedLanguage
        return BrainLockShieldActionLocalizer(language: resolvedLanguage)
    }

    static func detectedSystemLanguage() -> BrainLockShieldActionLanguage {
        for identifier in Locale.preferredLanguages {
            let normalized = identifier.lowercased()

            if normalized.hasPrefix("ja") { return .japanese }
            if normalized.hasPrefix("ko") { return .korean }
            if normalized.hasPrefix("de") { return .german }
            if normalized.hasPrefix("fr") { return .french }
            if normalized.hasPrefix("es") { return .spanish }
            if normalized.hasPrefix("pt") { return .portugueseBrazil }
            if normalized.hasPrefix("zh-hans") || normalized.contains("zh-cn") || normalized.contains("zh-sg") {
                return .simplifiedChinese
            }
            if normalized.hasPrefix("zh-hant") || normalized.contains("zh-tw") || normalized.contains("zh-hk") || normalized.contains("zh-mo") {
                return .traditionalChinese
            }
            if normalized.hasPrefix("en") { return .english }
        }

        return .english
    }

    func text(_ key: BrainLockShieldActionTextKey) -> String {
        BrainLockShieldActionTranslations.table[language]?[key]
        ?? BrainLockShieldActionTranslations.table[.english]?[key]
        ?? ""
    }

    func randomNotificationCopy() -> BrainLockShieldNotificationCopy {
        let variants = BrainLockShieldActionTranslations.notificationVariants[language]
            ?? BrainLockShieldActionTranslations.notificationVariants[.english]
            ?? []
        return variants.randomElement()
            ?? BrainLockShieldNotificationCopy(
                title: text(.notificationTitle),
                body: text(.notificationBody)
            )
    }
}

private enum BrainLockShieldActionTranslations {
    static let table: [BrainLockShieldActionLanguage: [BrainLockShieldActionTextKey: String]] = [
        .english: [
            .notificationTitle: "your BrainPet is guarding this app",
            .notificationBody: "tap to ask your pet for extra time"
        ],
        .japanese: [
            .notificationTitle: "BrainPetがこのアプリを守っています",
            .notificationBody: "タップしてペットに追加時間を頼む"
        ],
        .korean: [
            .notificationTitle: "BrainPet이 이 앱을 지키고 있어요",
            .notificationBody: "탭해서 펫에게 추가 시간을 부탁하세요"
        ],
        .german: [
            .notificationTitle: "dein BrainPet bewacht diese App",
            .notificationBody: "tippe, um dein Pet um Extrazeit zu bitten"
        ],
        .french: [
            .notificationTitle: "ton BrainPet garde cette app",
            .notificationBody: "touche pour demander du temps en plus"
        ],
        .simplifiedChinese: [
            .notificationTitle: "BrainPet 正在守护这个应用",
            .notificationBody: "点这里向宠物请求额外时间"
        ],
        .traditionalChinese: [
            .notificationTitle: "BrainPet 正在守護這個 App",
            .notificationBody: "點這裡向寵物要求額外時間"
        ],
        .spanish: [
            .notificationTitle: "tu BrainPet cuida esta app",
            .notificationBody: "toca para pedir tiempo extra"
        ],
        .portugueseBrazil: [
            .notificationTitle: "seu BrainPet está protegendo este app",
            .notificationBody: "toque para pedir tempo extra ao pet"
        ]
    ]

    static let notificationVariants: [BrainLockShieldActionLanguage: [BrainLockShieldNotificationCopy]] = [
        .english: [
            BrainLockShieldNotificationCopy(title: "BrainPet is guarding the door", body: "Tap to ask whether a few more minutes are worth it."),
            BrainLockShieldNotificationCopy(title: "Your brain wants a quick vote", body: "Open BrainPet to choose how much time to borrow."),
            BrainLockShieldNotificationCopy(title: "Tiny detour requested", body: "Tap before your BrainPet changes its mind."),
            BrainLockShieldNotificationCopy(title: "Recovery pause detected", body: "Need more time? Ask BrainPet first.")
        ],
        .japanese: [
            BrainLockShieldNotificationCopy(title: "BrainPetが入口で見張っています", body: "あと数分使う価値があるか聞いてみましょう。"),
            BrainLockShieldNotificationCopy(title: "脳が確認したがっています", body: "BrainPetを開いて借りる時間を選びましょう。"),
            BrainLockShieldNotificationCopy(title: "小さな寄り道の申請です", body: "BrainPetの気が変わる前にタップ。"),
            BrainLockShieldNotificationCopy(title: "回復を一時停止しますか？", body: "追加時間が必要なら、まずBrainPetに相談。")
        ],
        .korean: [
            BrainLockShieldNotificationCopy(title: "BrainPet이 문 앞에서 지키는 중", body: "몇 분 더 쓸 가치가 있는지 탭해서 물어보세요."),
            BrainLockShieldNotificationCopy(title: "브레인이 허락서를 들고 왔어요", body: "BrainPet을 열고 몇 분 빌릴지 정해요."),
            BrainLockShieldNotificationCopy(title: "작은 샛길 요청이 도착했어요", body: "BrainPet 마음이 바뀌기 전에 탭하세요."),
            BrainLockShieldNotificationCopy(title: "회복을 잠깐 멈출까요?", body: "더 쓰고 싶다면 먼저 BrainPet에게 물어보세요.")
        ],
        .german: [
            BrainLockShieldNotificationCopy(title: "BrainPet bewacht die Tür", body: "Tippe, um ein paar Minuten mehr anzufragen."),
            BrainLockShieldNotificationCopy(title: "Dein Gehirn will abstimmen", body: "Öffne BrainPet und wähle die geliehene Zeit."),
            BrainLockShieldNotificationCopy(title: "Kleiner Umweg beantragt", body: "Tippe, bevor BrainPet es sich anders überlegt."),
            BrainLockShieldNotificationCopy(title: "Erholung kurz pausieren?", body: "Wenn du mehr Zeit brauchst, frag BrainPet zuerst.")
        ],
        .french: [
            BrainLockShieldNotificationCopy(title: "BrainPet garde la porte", body: "Touche pour demander si quelques minutes valent le coup."),
            BrainLockShieldNotificationCopy(title: "Ton cerveau veut voter", body: "Ouvre BrainPet et choisis le temps à emprunter."),
            BrainLockShieldNotificationCopy(title: "Petit détour demandé", body: "Touche avant que BrainPet change d’avis."),
            BrainLockShieldNotificationCopy(title: "On met la récupération en pause ?", body: "Besoin de plus de temps ? Demande d’abord à BrainPet.")
        ],
        .simplifiedChinese: [
            BrainLockShieldNotificationCopy(title: "BrainPet 正在守门", body: "点一下，问问多用几分钟值不值。"),
            BrainLockShieldNotificationCopy(title: "你的大脑想先确认", body: "打开 BrainPet，选择要借多少时间。"),
            BrainLockShieldNotificationCopy(title: "收到一个小绕路请求", body: "趁 BrainPet 还没改变主意，点这里。"),
            BrainLockShieldNotificationCopy(title: "要暂停恢复一下吗？", body: "想继续用，先问问 BrainPet。")
        ],
        .traditionalChinese: [
            BrainLockShieldNotificationCopy(title: "BrainPet 正在守門", body: "點一下，問問多用幾分鐘值不值。"),
            BrainLockShieldNotificationCopy(title: "你的大腦想先確認", body: "打開 BrainPet，選擇要借多少時間。"),
            BrainLockShieldNotificationCopy(title: "收到一個小繞路要求", body: "趁 BrainPet 還沒改變主意，點這裡。"),
            BrainLockShieldNotificationCopy(title: "要暫停恢復一下嗎？", body: "想繼續用，先問問 BrainPet。")
        ],
        .spanish: [
            BrainLockShieldNotificationCopy(title: "BrainPet cuida la puerta", body: "Toca para preguntar si unos minutos más valen la pena."),
            BrainLockShieldNotificationCopy(title: "Tu cerebro quiere votar", body: "Abre BrainPet y elige cuánto tiempo pedir."),
            BrainLockShieldNotificationCopy(title: "Pequeño desvío solicitado", body: "Toca antes de que BrainPet cambie de opinión."),
            BrainLockShieldNotificationCopy(title: "¿Pausamos la recuperación?", body: "Si quieres más tiempo, pregúntale primero a BrainPet.")
        ],
        .portugueseBrazil: [
            BrainLockShieldNotificationCopy(title: "BrainPet está guardando a porta", body: "Toque para perguntar se mais alguns minutos valem a pena."),
            BrainLockShieldNotificationCopy(title: "Seu cérebro quer votar", body: "Abra o BrainPet e escolha quanto tempo pegar emprestado."),
            BrainLockShieldNotificationCopy(title: "Pequeno desvio solicitado", body: "Toque antes que o BrainPet mude de ideia."),
            BrainLockShieldNotificationCopy(title: "Pausar a recuperação?", body: "Se precisar de mais tempo, pergunte ao BrainPet primeiro.")
        ]
    ]
}

enum BrainLockShieldActionCoordinator {
    static func recordBlockedAttempt(
        applications: Set<ApplicationToken> = [],
        categories: Set<ActivityCategoryToken> = [],
        webDomains: Set<WebDomainToken> = []
    ) {
        appendBlockedAttemptEvent(
            applications: applications,
            categories: categories,
            webDomains: webDomains
        )
    }

    static func savePendingUnlockRequest(
        applications: Set<ApplicationToken> = [],
        categories: Set<ActivityCategoryToken> = [],
        webDomains: Set<WebDomainToken> = []
    ) {
        guard !applications.isEmpty || !categories.isEmpty || !webDomains.isEmpty else { return }

        let request = BrainLockPendingUnlockRequest(
            applicationTokens: applications,
            categoryTokens: categories,
            webDomainTokens: webDomains,
            createdAt: .now
        )

        guard let encoded = try? JSONEncoder().encode(request) else { return }
        BrainLockShieldActionSharedValues.defaults.set(encoded, forKey: BrainLockShieldActionSharedValues.pendingUnlockRequestKey)
        appendBlockedAttemptEvent(
            applications: applications,
            categories: categories,
            webDomains: webDomains
        )
        schedulePendingUnlockNotification()
    }

    private static func appendBlockedAttemptEvent(
        applications: Set<ApplicationToken>,
        categories: Set<ActivityCategoryToken>,
        webDomains: Set<WebDomainToken>
    ) {
        let defaults = BrainLockShieldActionSharedValues.defaults
        var events = loadEvents(from: defaults)
        events.append(
            BrainLockAnalyticsEvent(
                type: .blockedAttempt,
                applicationTokens: applications,
                categoryTokens: categories,
                webDomainTokens: webDomains
            )
        )

        if events.count > 1_200 {
            events.removeFirst(events.count - 1_200)
        }

        guard let encoded = try? JSONEncoder().encode(events) else { return }
        defaults.set(encoded, forKey: BrainLockShieldActionSharedValues.analyticsEventsKey)
    }

    private static func loadEvents(from defaults: UserDefaults) -> [BrainLockAnalyticsEvent] {
        guard
            let data = defaults.data(forKey: BrainLockShieldActionSharedValues.analyticsEventsKey),
            let events = try? JSONDecoder().decode([BrainLockAnalyticsEvent].self, from: data)
        else {
            return []
        }

        return events
    }

    private static func schedulePendingUnlockNotification() {
        let center = UNUserNotificationCenter.current()
        let localizer = BrainLockShieldActionLocalizer.current()
        let notificationCopy = localizer.randomNotificationCopy()
        let content = UNMutableNotificationContent()
        content.title = notificationCopy.title
        content.body = notificationCopy.body
        content.sound = .default
        content.threadIdentifier = BrainLockShieldActionSharedValues.notificationThreadIdentifier
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 0.1, repeats: false)

        let request = UNNotificationRequest(
            identifier: BrainLockShieldActionSharedValues.notificationIdentifier,
            content: content,
            trigger: trigger
        )

        center.removePendingNotificationRequests(withIdentifiers: [BrainLockShieldActionSharedValues.notificationIdentifier])
        center.removeDeliveredNotifications(withIdentifiers: [BrainLockShieldActionSharedValues.notificationIdentifier])
        center.add(request)
    }
}
