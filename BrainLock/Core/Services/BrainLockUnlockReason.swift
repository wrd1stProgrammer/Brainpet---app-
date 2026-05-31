import Foundation

enum BrainLockUnlockReason: String, Codable, CaseIterable, Identifiable {
    case urgentMessage
    case workOrSchool
    case quickInfo
    case navigation
    case habit
    case boredom
    case emotionalBreak
    case reward
    case other

    var id: String { rawValue }

    var systemImage: String {
        switch self {
        case .urgentMessage:
            return "message.fill"
        case .workOrSchool:
            return "briefcase.fill"
        case .quickInfo:
            return "magnifyingglass"
        case .navigation:
            return "location.fill"
        case .habit:
            return "hand.tap.fill"
        case .boredom:
            return "sparkles"
        case .emotionalBreak:
            return "heart.fill"
        case .reward:
            return "gift.fill"
        case .other:
            return "square.and.pencil"
        }
    }
}

enum BrainLockUnlockReasonTextKey {
    case prompt
    case subtitle
    case selectedFormat
    case change
    case customPlaceholder
    case urgentMessage
    case workOrSchool
    case quickInfo
    case navigation
    case habit
    case boredom
    case emotionalBreak
    case reward
    case other
}

struct BrainLockUnlockReasonLocalizer {
    let language: AppLanguage

    func text(_ key: BrainLockUnlockReasonTextKey) -> String {
        Self.translations[language]?[key]
        ?? Self.translations[.english]?[key]
        ?? ""
    }

    func selectedText(for reason: BrainLockUnlockReason) -> String {
        String(format: text(.selectedFormat), title(for: reason))
    }

    func title(for reason: BrainLockUnlockReason) -> String {
        switch reason {
        case .urgentMessage:
            return text(.urgentMessage)
        case .workOrSchool:
            return text(.workOrSchool)
        case .quickInfo:
            return text(.quickInfo)
        case .navigation:
            return text(.navigation)
        case .habit:
            return text(.habit)
        case .boredom:
            return text(.boredom)
        case .emotionalBreak:
            return text(.emotionalBreak)
        case .reward:
            return text(.reward)
        case .other:
            return text(.other)
        }
    }

    private static let translations: [AppLanguage: [BrainLockUnlockReasonTextKey: String]] = [
        .english: [
            .prompt: "why do you need to open it?",
            .subtitle: "Choose honestly so BrainPet can learn your weak spots.",
            .selectedFormat: "reason: %@",
            .change: "change",
            .customPlaceholder: "Write the reason briefly",
            .urgentMessage: "Message",
            .workOrSchool: "Work/School",
            .quickInfo: "Quick info",
            .navigation: "Navigation",
            .habit: "Habit tap",
            .boredom: "Bored",
            .emotionalBreak: "Stress break",
            .reward: "Reward scroll",
            .other: "Write my own"
        ],
        .japanese: [
            .prompt: "開く理由は？",
            .subtitle: "正直に選ぶほど、BrainPetが弱い時間を覚えます。",
            .selectedFormat: "理由: %@",
            .change: "変更",
            .customPlaceholder: "理由を短く入力",
            .urgentMessage: "連絡",
            .workOrSchool: "仕事/学校",
            .quickInfo: "情報確認",
            .navigation: "道案内",
            .habit: "無意識タップ",
            .boredom: "退屈",
            .emotionalBreak: "気分転換",
            .reward: "ごほうび",
            .other: "自分で入力"
        ],
        .korean: [
            .prompt: "왜 열어야 하나요?",
            .subtitle: "솔직하게 고를수록 BrainPet이 약한 순간을 더 잘 배워요.",
            .selectedFormat: "사유: %@",
            .change: "변경",
            .customPlaceholder: "사유를 짧게 적어주세요",
            .urgentMessage: "연락",
            .workOrSchool: "업무/학교",
            .quickInfo: "정보 확인",
            .navigation: "길찾기",
            .habit: "습관 탭",
            .boredom: "심심해서",
            .emotionalBreak: "기분 전환",
            .reward: "보상 스크롤",
            .other: "직접 입력"
        ],
        .german: [
            .prompt: "Warum musst du es öffnen?",
            .subtitle: "Je ehrlicher du wählst, desto besser erkennt BrainPet deine Schwachstellen.",
            .selectedFormat: "Grund: %@",
            .change: "ändern",
            .customPlaceholder: "Grund kurz eingeben",
            .urgentMessage: "Nachricht",
            .workOrSchool: "Arbeit/Schule",
            .quickInfo: "Kurzinfo",
            .navigation: "Navigation",
            .habit: "Gewohnheit",
            .boredom: "Langeweile",
            .emotionalBreak: "Stresspause",
            .reward: "Belohnung",
            .other: "Selbst eingeben"
        ],
        .french: [
            .prompt: "Pourquoi l’ouvrir ?",
            .subtitle: "Plus tu réponds franchement, mieux BrainPet repère tes moments fragiles.",
            .selectedFormat: "raison : %@",
            .change: "modifier",
            .customPlaceholder: "Écris la raison en bref",
            .urgentMessage: "Message",
            .workOrSchool: "Travail/école",
            .quickInfo: "Info rapide",
            .navigation: "Navigation",
            .habit: "Geste réflexe",
            .boredom: "Ennui",
            .emotionalBreak: "Pause stress",
            .reward: "Récompense",
            .other: "Écrire"
        ],
        .simplifiedChinese: [
            .prompt: "为什么要打开？",
            .subtitle: "越诚实选择，BrainPet 越能学会你的薄弱时刻。",
            .selectedFormat: "原因：%@",
            .change: "更改",
            .customPlaceholder: "简单写下原因",
            .urgentMessage: "联系",
            .workOrSchool: "工作/学习",
            .quickInfo: "查信息",
            .navigation: "导航",
            .habit: "习惯点开",
            .boredom: "无聊",
            .emotionalBreak: "缓解压力",
            .reward: "奖励刷一下",
            .other: "自己填写"
        ],
        .traditionalChinese: [
            .prompt: "為什麼要開啟？",
            .subtitle: "越誠實選擇，BrainPet 越能學會你的薄弱時刻。",
            .selectedFormat: "原因：%@",
            .change: "更改",
            .customPlaceholder: "簡單寫下原因",
            .urgentMessage: "聯絡",
            .workOrSchool: "工作/學校",
            .quickInfo: "查資訊",
            .navigation: "導航",
            .habit: "習慣點開",
            .boredom: "無聊",
            .emotionalBreak: "紓壓",
            .reward: "獎勵滑一下",
            .other: "自己填寫"
        ],
        .spanish: [
            .prompt: "¿Por qué necesitas abrirlo?",
            .subtitle: "Cuanto más honesto seas, mejor detecta BrainPet tus momentos débiles.",
            .selectedFormat: "motivo: %@",
            .change: "cambiar",
            .customPlaceholder: "Escribe el motivo en breve",
            .urgentMessage: "Mensaje",
            .workOrSchool: "Trabajo/estudio",
            .quickInfo: "Dato rápido",
            .navigation: "Navegación",
            .habit: "Toque por hábito",
            .boredom: "Aburrimiento",
            .emotionalBreak: "Pausa por estrés",
            .reward: "Recompensa",
            .other: "Escribir"
        ],
        .portugueseBrazil: [
            .prompt: "Por que precisa abrir?",
            .subtitle: "Quanto mais sincero você for, melhor o BrainPet entende seus pontos fracos.",
            .selectedFormat: "motivo: %@",
            .change: "alterar",
            .customPlaceholder: "Escreva o motivo em poucas palavras",
            .urgentMessage: "Mensagem",
            .workOrSchool: "Trabalho/escola",
            .quickInfo: "Info rápida",
            .navigation: "Navegação",
            .habit: "Toque por hábito",
            .boredom: "Tédio",
            .emotionalBreak: "Pausa por estresse",
            .reward: "Rolagem prêmio",
            .other: "Escrever"
        ]
    ]
}
