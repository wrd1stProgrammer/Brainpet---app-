import Foundation
import ManagedSettingsUI
import UIKit

private enum BrainLockShieldLanguage: String {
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

private enum BrainLockShieldTextKey {
    case titleFormat
    case titleGeneric
    case subtitle
    case primaryButton
    case secondaryButton
    case detoxTitle
    case detoxSubtitle
    case detoxPrimaryButton
    case detoxSecondaryButton
}

private enum BrainLockShieldSharedValues {
    static let appGroupIdentifier = "group.com.brainlock.app.shared"
    static let selectedLanguageKey = "selected_app_language"
    static let healthScoreKey = "brain_health_score"
    static let detoxActiveSessionKey = "detox_mode_active_session"
    static let detoxLegacySessionKey = "detox_mode_session"
    static let onboardingPetNameKey = "brainpet.onboarding.petName"
    static let defaultHealthScore = 88

    static var defaults: UserDefaults {
        UserDefaults(suiteName: appGroupIdentifier) ?? .standard
    }
}

private struct BrainLockShieldDetoxSession: Decodable {
    let endsAt: Date?

    var isActive: Bool {
        guard let endsAt else { return true }
        return endsAt > Date()
    }
}

private struct BrainLockShieldRestMessage {
    let titleFormat: String
    let titleGeneric: String
    let subtitle: String
}

private func brainLockShieldBrainStage(for score: Int) -> Int {
    switch score {
    case 90...:
        return 1
    case 75...89:
        return 2
    case 60...74:
        return 3
    case 45...59:
        return 4
    case 30...44:
        return 5
    case 15...29:
        return 6
    default:
        return 7
    }
}

private func brainLockShieldBrainStageAssetName() -> String {
    let storedScore = BrainLockShieldSharedValues.defaults.object(
        forKey: BrainLockShieldSharedValues.healthScoreKey
    ) as? Int
    let score = min(max(storedScore ?? BrainLockShieldSharedValues.defaultHealthScore, 0), 100)
    return "BrainStage\(brainLockShieldBrainStage(for: score))"
}

private func brainLockShieldBrainStageIconAssetName(_ stageAssetName: String) -> String {
    "Shield\(stageAssetName)Icon"
}

private func brainLockShieldPetName() -> String {
    let rawName = BrainLockShieldSharedValues.defaults.string(
        forKey: BrainLockShieldSharedValues.onboardingPetNameKey
    ) ?? ""
    let normalizedName = rawName
        .components(separatedBy: .newlines)
        .joined(separator: " ")
        .replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression)
        .trimmingCharacters(in: .whitespacesAndNewlines)

    return normalizedName.isEmpty ? "BrainPet" : String(normalizedName.prefix(18))
}

private func brainLockShieldIconImage(primaryAssetName: String, fallbackAssetNames: [String]) -> UIImage? {
    let candidateAssetNames = [primaryAssetName] + fallbackAssetNames + [
        "ShieldBrainStage3Icon",
        "ShieldFallbackBrainIcon",
        "brain3"
    ]

    for assetName in candidateAssetNames {
        if let image = UIImage(named: assetName) {
            return image.withRenderingMode(.alwaysOriginal)
        }
    }

    return UIImage(systemName: "brain.head.profile")?.withRenderingMode(.alwaysOriginal)
}

private func brainLockShieldIsDetoxActive() -> Bool {
    let defaults = BrainLockShieldSharedValues.defaults
    let data = defaults.data(forKey: BrainLockShieldSharedValues.detoxActiveSessionKey)
        ?? defaults.data(forKey: BrainLockShieldSharedValues.detoxLegacySessionKey)

    guard
        let data,
        let session = try? JSONDecoder().decode(BrainLockShieldDetoxSession.self, from: data)
    else {
        return false
    }

    return session.isActive
}

private struct BrainLockShieldLocalizer {
    let language: BrainLockShieldLanguage

    var locale: Locale {
        switch language {
        case .system:
            return Locale(identifier: "en")
        case .english:
            return Locale(identifier: "en")
        case .japanese:
            return Locale(identifier: "ja")
        case .korean:
            return Locale(identifier: "ko")
        case .german:
            return Locale(identifier: "de")
        case .french:
            return Locale(identifier: "fr")
        case .simplifiedChinese:
            return Locale(identifier: "zh-Hans")
        case .traditionalChinese:
            return Locale(identifier: "zh-Hant")
        case .spanish:
            return Locale(identifier: "es")
        case .portugueseBrazil:
            return Locale(identifier: "pt-BR")
        }
    }

    static func current() -> BrainLockShieldLocalizer {
        let rawLanguage = BrainLockShieldSharedValues.defaults.string(forKey: BrainLockShieldSharedValues.selectedLanguageKey) ?? BrainLockShieldLanguage.system.rawValue
        let selectedLanguage = BrainLockShieldLanguage(rawValue: rawLanguage) ?? .system
        let resolvedLanguage = selectedLanguage == .system ? detectedSystemLanguage() : selectedLanguage
        return BrainLockShieldLocalizer(language: resolvedLanguage)
    }

    static func detectedSystemLanguage() -> BrainLockShieldLanguage {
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

    func text(_ key: BrainLockShieldTextKey) -> String {
        BrainLockShieldTranslations.table[language]?[key]
        ?? BrainLockShieldTranslations.table[.english]?[key]
        ?? ""
    }

    func text(_ key: BrainLockShieldTextKey, petName: String) -> String {
        text(key).replacingOccurrences(of: "BrainPet", with: petName)
    }

    func format(_ key: BrainLockShieldTextKey, petName: String, _ arguments: CVarArg...) -> String {
        String(format: text(key), locale: locale, arguments: arguments)
            .replacingOccurrences(of: "BrainPet", with: petName)
    }

    func randomRestMessage(petName: String, titleSubject: String?) -> (title: String, subtitle: String) {
        let variants = BrainLockShieldTranslations.restMessages[language] ?? []
        guard let variant = variants.randomElement() else {
            let fallbackTitle = titleSubject.map {
                format(.titleFormat, petName: petName, $0)
            } ?? text(.titleGeneric, petName: petName)
            return (fallbackTitle, text(.subtitle, petName: petName))
        }

        let titleTemplate = titleSubject == nil ? variant.titleGeneric : variant.titleFormat
        let title = titleSubject.map {
            String(format: titleTemplate, locale: locale, $0)
        } ?? titleTemplate

        return (
            title.replacingOccurrences(of: "BrainPet", with: petName),
            variant.subtitle.replacingOccurrences(of: "BrainPet", with: petName)
        )
    }
}

private enum BrainLockShieldTranslations {
    static let table: [BrainLockShieldLanguage: [BrainLockShieldTextKey: String]] = [
        .english: [
            .titleFormat: "Whew, BrainPet: enough %@ for now",
            .titleGeneric: "BrainPet needs a quick breather",
            .subtitle: "Shall we recharge our brain energy together?",
            .primaryButton: "Rest and recharge",
            .secondaryButton: "Ask for a tiny break",
            .detoxTitle: "In Brain Care mode. App is blocked.",
            .detoxSubtitle: "Staying away now helps %@ recover much faster!",
            .detoxPrimaryButton: "Keep healing",
            .detoxSecondaryButton: "Ask for an emergency break"
        ],
        .japanese: [
            .titleFormat: "ふぅ、BrainPet: %@はもう十分みたい",
            .titleGeneric: "今は少し休む時間だよ",
            .subtitle: "BrainPetと一緒にエネルギーをチャージしませんか？",
            .primaryButton: "休んでリチャージする",
            .secondaryButton: "もう少しだけお願いする",
            .detoxTitle: "今はブレインケアモード中だよ",
            .detoxSubtitle: "離れている時間が長いほど、%@が元気になるよ！",
            .detoxPrimaryButton: "回復を続ける",
            .detoxSecondaryButton: "緊急リクエスト"
        ],
        .korean: [
            .titleFormat: "BrainPet: %@은 이제 충분하대요",
            .titleGeneric: "이제 충분히 본 것 같아요",
            .subtitle: "BrainPet을 잠깐 쉬게 해줄까요?",
            .primaryButton: "앱 닫고 브레인 회복하기",
            .secondaryButton: "조금만 더 부탁하기",
            .detoxTitle: "지금은 브레인 케어 중이에요",
            .detoxSubtitle: "지금 참을수록 BrainPet이 훨씬 빨리 건강해져요!",
            .detoxPrimaryButton: "회복 계속하기",
            .detoxSecondaryButton: "긴급 휴식 요청"
        ],
        .german: [
            .titleFormat: "Puh, BrainPet: genug %@ für heute",
            .titleGeneric: "Zeit für eine kleine Verschnaufpause",
            .subtitle: "Wollen wir zusammen neue Energie tanken?",
            .primaryButton: "Ausruhen & aufladen",
            .secondaryButton: "Nur noch kurz fragen",
            .detoxTitle: "Im Brain-Care-Modus aktiv",
            .detoxSubtitle: "Je länger du wegbleibst, desto schneller heilt %@!",
            .detoxPrimaryButton: "Weiter erholen",
            .detoxSecondaryButton: "Notpause anfragen"
        ],
        .french: [
            .titleFormat: "Ouf, BrainPet: assez de %@ pour le moment",
            .titleGeneric: "C'est l'heure de souffler un peu",
            .subtitle: "Et si on rechargeait nos batteries ensemble ?",
            .primaryButton: "Se reposer et recharger",
            .secondaryButton: "Demander juste un peu plus",
            .detoxTitle: "En mode Brain Care",
            .detoxSubtitle: "Plus tu restes loin, plus %@ guérit vite !",
            .detoxPrimaryButton: "Continuer la guérison",
            .detoxSecondaryButton: "Pause d’urgence"
        ],
        .simplifiedChinese: [
            .titleFormat: "哎呀，BrainPet: %@ 该休息了",
            .titleGeneric: "现在是充电时间哦",
            .subtitle: "要和 BrainPet 一起恢复能量吗？",
            .primaryButton: "休息并充电",
            .secondaryButton: "再请求一点时间",
            .detoxTitle: "正处于大脑护航模式",
            .detoxSubtitle: "现在保持距离，%@ 会恢复得更快哦！",
            .detoxPrimaryButton: "继续恢复",
            .detoxSecondaryButton: "紧急休息请求"
        ],
        .traditionalChinese: [
            .titleFormat: "哎呀，BrainPet: %@ 該休息了",
            .titleGeneric: "現在是充電時間喔",
            .subtitle: "要和 BrainPet 一起恢復能量嗎？",
            .primaryButton: "休息並充電",
            .secondaryButton: "再要求一點時間",
            .detoxTitle: "正處於大腦護航模式",
            .detoxSubtitle: "現在保持距離，%@ 會恢復得更快喔！",
            .detoxPrimaryButton: "繼續恢復",
            .detoxSecondaryButton: "緊急休息要求"
        ],
        .spanish: [
            .titleFormat: "Uf, BrainPet: basta de %@ por ahora",
            .titleGeneric: "Es hora de un pequeño respiro",
            .subtitle: "¿Recargamos energía juntos?",
            .primaryButton: "Descansar y recargar",
            .secondaryButton: "Pedir un poquito más",
            .detoxTitle: "En modo Brain Care",
            .detoxSubtitle: "¡Estar lejos ayuda a %@ a sanar mucho más rápido!",
            .detoxPrimaryButton: "Seguir curando",
            .detoxSecondaryButton: "Pedir pausa urgente"
        ],
        .portugueseBrazil: [
            .titleFormat: "Ufa, BrainPet: já deu de %@ por enquanto",
            .titleGeneric: "Hora de um descanso rápido",
            .subtitle: "Vamos recarregar as energias juntos?",
            .primaryButton: "Descansar e recarregar",
            .secondaryButton: "Pedir mais um pouco",
            .detoxTitle: "No modo Brain Care",
            .detoxSubtitle: "Ficar longe agora ajuda o %@ a curar bem mais rápido!",
            .detoxPrimaryButton: "Continuar curando",
            .detoxSecondaryButton: "Pedir pausa urgente"
        ]
    ]

    static let restMessages: [BrainLockShieldLanguage: [BrainLockShieldRestMessage]] = [
        .english: [
            BrainLockShieldRestMessage(
                titleFormat: "%@ is tiring BrainPet out",
                titleGeneric: "BrainPet wants a real rest",
                subtitle: "it needs a quiet minute to recharge."
            ),
            BrainLockShieldRestMessage(
                titleFormat: "BrainPet wants a nap away from %@",
                titleGeneric: "BrainPet wants a nap",
                subtitle: "let it recover before going back."
            ),
            BrainLockShieldRestMessage(
                titleFormat: "BrainPet says %@ can wait",
                titleGeneric: "BrainPet says this can wait",
                subtitle: "your pet is asking for a breather."
            ),
            BrainLockShieldRestMessage(
                titleFormat: "BrainPet is worn out by %@",
                titleGeneric: "BrainPet is worn out",
                subtitle: "give it room to feel better."
            )
        ],
        .korean: [
            BrainLockShieldRestMessage(
                titleFormat: "휴, %@ 보느라 BrainPet이 지쳤어요!",
                titleGeneric: "브레인펫이 지쳐서 쉬고 싶대요",
                subtitle: "회복할 수 있게 잠깐만 조용히 해줄까요?"
            ),
            BrainLockShieldRestMessage(
                titleFormat: "%@에서 잠깐만 멀어지면 어떨까요?",
                titleGeneric: "잠깐 멀어지면 에너지가 금방 차요",
                subtitle: "조금만 쉬면 BrainPet이 다시 건강해져요."
            ),
            BrainLockShieldRestMessage(
                titleFormat: "지금 %@을 보면 BrainPet이 아파요..",
                titleGeneric: "펫의 건강을 위해 조금만 참아봐요",
                subtitle: "당신의 뇌 에너지를 아껴줄 시간이에요."
            ),
            BrainLockShieldRestMessage(
                titleFormat: "%@은 잠시 뒤에 봐도 괜찮대요",
                titleGeneric: "브레인펫이 숨 돌릴 시간을 부탁해요",
                subtitle: "지금 쉬면 내일은 더 맑은 정신이 될 거예요."
            )
        ]
    ]
}

func brainLockShieldConfiguration(titleSubject: String?) -> ShieldConfiguration {
    let localizer = BrainLockShieldLocalizer.current()
    let isDetoxActive = brainLockShieldIsDetoxActive()
    let stageAssetName = brainLockShieldBrainStageAssetName()
    let stageIconAssetName = brainLockShieldBrainStageIconAssetName(stageAssetName)
    let primaryAssetName = isDetoxActive ? "ShieldDetoxIcon" : stageIconAssetName
    let icon = brainLockShieldIconImage(
        primaryAssetName: primaryAssetName,
        fallbackAssetNames: isDetoxActive ? ["detox", stageIconAssetName, stageAssetName] : [stageAssetName]
    )
    let petName = brainLockShieldPetName()

    let restMessage = localizer.randomRestMessage(petName: petName, titleSubject: titleSubject)
    let titleText = isDetoxActive ? localizer.text(.detoxTitle, petName: petName) : restMessage.title
    let subtitleText = isDetoxActive ? localizer.format(.detoxSubtitle, petName: petName, petName) : restMessage.subtitle
    let primaryButtonText = isDetoxActive ? localizer.text(.detoxPrimaryButton) : localizer.text(.primaryButton)
    let secondaryButtonText = isDetoxActive ? nil : localizer.text(.secondaryButton)

    return ShieldConfiguration(
        backgroundBlurStyle: .systemUltraThinMaterialLight,
        backgroundColor: UIColor(red: 0.987, green: 0.967, blue: 0.924, alpha: 1),
        icon: icon,
        title: ShieldConfiguration.Label(
            text: titleText,
            color: UIColor(red: 0.12, green: 0.12, blue: 0.12, alpha: 1)
        ),
        subtitle: ShieldConfiguration.Label(
            text: subtitleText,
            color: UIColor(red: 0.38, green: 0.35, blue: 0.31, alpha: 1)
        ),
        primaryButtonLabel: ShieldConfiguration.Label(
            text: primaryButtonText,
            color: .white
        ),
        primaryButtonBackgroundColor: UIColor(red: 0.31, green: 0.66, blue: 0.96, alpha: 1),
        secondaryButtonLabel: secondaryButtonText.map {
            ShieldConfiguration.Label(
                text: $0,
                color: UIColor(red: 0.18, green: 0.18, blue: 0.18, alpha: 1)
            )
        }
    )
}
