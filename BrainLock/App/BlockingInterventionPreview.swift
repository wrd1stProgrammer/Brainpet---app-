import SwiftUI
import UIKit
import StoreKit

func brainHealthTint(for score: Int) -> Color {
    brainStageAccentColor(forStage: brainStage(for: score))
}

func brainStageAccentColor(forStage stage: Int) -> Color {
    switch stage {
    case 1:
        return Color(red: 0.44, green: 0.77, blue: 0.48)
    case 2:
        return Color(red: 0.38, green: 0.72, blue: 0.58)
    case 3:
        return Color(red: 0.94, green: 0.78, blue: 0.28)
    case 4:
        return Color(red: 0.97, green: 0.61, blue: 0.30)
    case 5:
        return Color(red: 0.93, green: 0.43, blue: 0.38)
    case 6:
        return Color(red: 0.86, green: 0.33, blue: 0.50)
    default:
        return Color(red: 0.68, green: 0.19, blue: 0.32)
    }
}

func brainStage(for score: Int) -> Int {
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

func petScoreBandKey(for score: Int) -> AppTextKey {
    switch score {
    case 90...:
        return .scoreBandGlowing
    case 75...89:
        return .scoreBandContent
    case 60...74:
        return .scoreBandSleepy
    case 45...59:
        return .scoreBandRestless
    case 30...44:
        return .scoreBandWilted
    case 15...29:
        return .scoreBandFragile
    default:
        return .scoreBandHibernating
    }
}

func brainStage(for day: BrainLockDayMetrics) -> Int {
    if let healthScore = day.healthScore {
        return brainStage(for: healthScore)
    }

    if day.detoxMinutes > day.unlockedMinutes, day.detoxMinutes >= 15 {
        return 1
    }

    if day.unlockedMinutes == 0 {
        return day.blockedAttempts > 0 || day.detoxMinutes > 0 ? 1 : 2
    }

    switch day.netRotMinutes {
    case ...15:
        return 2
    case 16...45:
        return 3
    case 46...90:
        return 4
    case 91...180:
        return 5
    case 181...360:
        return 6
    default:
        return 7
    }
}

func hasBrainCalendarRecord(for day: BrainLockDayMetrics) -> Bool {
    day.blockedAttempts > 0 ||
        day.grantedUnlockCount > 0 ||
        day.unlockedMinutes > 0 ||
        day.detoxMinutes > 0 ||
        day.healthScore != nil
}

func brainCalendarFillColor(for day: BrainLockDayMetrics) -> Color {
    guard hasBrainCalendarRecord(for: day) else {
        return Color.white.opacity(0.18)
    }

    if day.healthScore == nil, day.detoxMinutes > day.unlockedMinutes, day.detoxMinutes >= 15 {
        return Color(red: 0.88, green: 0.95, blue: 0.80)
    }

    return brainCalendarFillColor(forStage: brainStage(for: day))
}

func brainCalendarFillColor(forStage stage: Int) -> Color {
    switch stage {
    case 1:
        return Color(red: 0.88, green: 0.95, blue: 0.80)
    case 2:
        return Color(red: 0.84, green: 0.94, blue: 0.84)
    case 3:
        return Color(red: 0.99, green: 0.94, blue: 0.74)
    case 4:
        return Color(red: 0.99, green: 0.88, blue: 0.74)
    case 5:
        return Color(red: 0.98, green: 0.84, blue: 0.81)
    case 6:
        return Color(red: 0.96, green: 0.78, blue: 0.82)
    default:
        return Color(red: 0.92, green: 0.72, blue: 0.78)
    }
}

struct BrainHeroArtView: View {
    let size: CGFloat
    var stage: Int = 2
    var placeholderTitle: String? = nil

    var body: some View {
        if let uiImage = UIImage(named: imageName) ?? UIImage(named: "BrainHero") {
            Image(uiImage: uiImage)
                .resizable()
                .scaledToFit()
                .frame(width: size, height: size)
                .shadow(color: Color.black.opacity(0.06), radius: 8, y: 3)
        } else {
            VStack(spacing: 10) {
                Image(systemName: "brain.head.profile")
                    .font(.system(size: size * 0.34, weight: .regular))
                    .foregroundStyle(Color(red: 0.95, green: 0.58, blue: 0.62))

                if let placeholderTitle {
                    Text(placeholderTitle)
                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                        .foregroundStyle(secondaryLabelColor)
                }
            }
            .frame(width: size, height: size)
            .background(
                RoundedRectangle(cornerRadius: size * 0.18, style: .continuous)
                    .fill(Color.white.opacity(0.45))
            )
        }
    }

    private var imageName: String {
        "BrainStage\(min(max(stage, 1), 7))"
    }
}

struct TemporaryUnlockStatusCard: View {
    @EnvironmentObject private var blocker: ScreenTimeBlocker
    @EnvironmentObject private var localizer: AppLocalizer

    var body: some View {
        if let unlockUntil = blocker.temporaryUnlockUntil, unlockUntil > .now {
            TimelineView(.periodic(from: .now, by: 1)) { timeline in
                VStack(alignment: .leading, spacing: 12) {
                    HStack(spacing: 10) {
                        Circle()
                            .fill(Color(red: 0.31, green: 0.66, blue: 0.96))
                            .frame(width: 10, height: 10)

                        Text(localizer.text(.temporaryUnlockActive))
                            .font(.system(size: 18, weight: .black, design: .rounded))
                            .foregroundStyle(.black)
                    }

                    Text(
                        localizer.format(
                            .temporaryUnlockRemainingFormat,
                            countdownString(now: timeline.date, until: unlockUntil)
                        )
                    )
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundStyle(secondaryLabelColor)

                    Button {
                        blocker.resumeBlockingNow()
                    } label: {
                        Text(localizer.text(.resumeBlockingNow))
                            .font(.system(size: 14, weight: .bold, design: .rounded))
                            .foregroundStyle(.black)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 10)
                            .brainLockGlassCapsule(
                                isInteractive: true,
                                fallbackFill: Color.white.opacity(0.72),
                                shadowOpacity: 0.02
                            )
                    }
                    .buttonStyle(.plain)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(16)
                .brainLockGlassSurface(
                    in: RoundedRectangle(cornerRadius: 20, style: .continuous),
                    tint: Color(red: 0.31, green: 0.66, blue: 0.96),
                    fallbackFill: surfaceColor,
                    fallbackMaterialOpacity: 0.58,
                    strokeOpacity: 0.48,
                    shadowOpacity: 0.04,
                    shadowRadius: 12,
                    shadowY: 5
                )
            }
        }
    }

    private func countdownString(now: Date, until: Date) -> String {
        let remaining = max(Int(until.timeIntervalSince(now)), 0)
        let minutes = remaining / 60
        let seconds = remaining % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}

struct PendingUnlockChooserScreen: View {
    @EnvironmentObject private var blocker: ScreenTimeBlocker
    @EnvironmentObject private var localizer: AppLocalizer
    @EnvironmentObject private var brainSession: BrainSessionStore
    @Environment(\.requestReview) private var requestReview
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @AppStorage("brainlock.has_rated_after_unlock", store: BrainLockSharedValues.defaults) private var hasRatedAfterUnlock = false
    @AppStorage(BrainLockSharedValues.lastCustomUnlockReasonNoteKey, store: BrainLockSharedValues.defaults) private var lastCustomReasonNote = ""
    @FocusState private var isCustomReasonFocused: Bool
    @State private var selectedReason: BrainLockUnlockReason?
    @State private var customReasonNote = ""
    @State private var lastCustomReasonFieldTap = Date.distantPast
    @State private var selectedMinutes: Int?
    @State private var scoreChange: BrainScoreChange?
    @State private var displayedScore = BrainScorePolicy.initialScore
    @State private var displayedProgress = Double(BrainScorePolicy.initialScore) / 100.0
    @State private var typedPrompt = ""
    @State private var fullPrompt = ""
    @State private var hasShownIntro = false
    @State private var showPromptText = false
    @State private var showReasonOptions = false
    @State private var showDurationOptions = false
    @State private var isResolvingUnlock = false
    @State private var damageImpulse: CGFloat = 0
    @State private var introTask: Task<Void, Never>?
    @State private var reasonTransitionTask: Task<Void, Never>?
    @State private var selectionTask: Task<Void, Never>?

    private let reasonOptions = BrainLockUnlockReason.allCases
    private let durationOptions = [1, 2, 5, 15]

    var body: some View {
        GeometryReader { proxy in
            let compactHeight = proxy.size.height < 780

            ZStack(alignment: .topTrailing) {
                appBackground
                    .ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 0) {
                        BrainHeroArtView(size: heroSize(for: proxy.size.height), stage: brainStage(for: displayedScore))
                            .scaleEffect(isResolvingUnlock ? 0.98 : (hasShownIntro ? 1 : 0.72))
                            .modifier(DamageShakeEffect(amount: reduceMotion ? 0 : 12, shakes: 3, animatableData: damageImpulse))
                            .opacity(hasShownIntro ? 1 : 0)
                            .padding(.top, compactHeight ? 0 : 4)
                            .offset(y: hasShownIntro ? 10 : 0)
                            .animation(.spring(response: 0.48, dampingFraction: 0.74), value: hasShownIntro)
                            .animation(.spring(response: 0.25, dampingFraction: 0.58), value: isResolvingUnlock)

                        HStack(alignment: .lastTextBaseline, spacing: 6) {
                            Text("\(displayedScore)")
                                .font(.system(size: compactHeight ? 44 : 50, weight: .black, design: .rounded))
                                .foregroundStyle(isResolvingUnlock ? Color(red: 0.86, green: 0.28, blue: 0.25) : .black)
                                .monospacedDigit()
                                .contentTransition(.numericText())

                            Text("/100")
                                .font(.system(size: compactHeight ? 16 : 18, weight: .bold, design: .rounded))
                                .foregroundStyle(secondaryLabelColor)
                        }
                        .padding(.top, compactHeight ? 0 : 4)

                        GeometryReader { proxy in
                            ZStack(alignment: .leading) {
                                Capsule(style: .continuous)
                                    .fill(Color.black.opacity(0.20))
                                    .frame(height: 4)

                                Capsule(style: .continuous)
                                    .fill(isResolvingUnlock ? Color(red: 0.86, green: 0.28, blue: 0.25) : brainHealthTint(for: displayedScore))
                                    .frame(
                                        width: safeBarWidth(
                                            containerWidth: proxy.size.width,
                                            progress: displayedProgress,
                                            minimumWidth: 18
                                        ),
                                        height: 4
                                    )
                            }
                        }
                        .frame(height: 4)
                        .padding(.horizontal, 54)
                        .padding(.top, compactHeight ? 8 : 12)

                        Text(typedPrompt)
                            .font(.system(size: compactHeight ? 18 : 20, weight: .bold, design: .rounded))
                            .foregroundStyle(.black.opacity(0.82))
                            .multilineTextAlignment(.center)
                            .lineLimit(2)
                            .minimumScaleFactor(0.72)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.horizontal, 28)
                            .padding(.top, compactHeight ? 18 : 24)
                            .frame(minHeight: compactHeight ? 48 : 56)
                            .opacity(showPromptText ? 1 : 0)
                            .animation(.easeOut(duration: 0.2), value: showPromptText)

                        if selectedReason != nil {
                            Text(feedbackText)
                                .font(.system(size: 14, weight: .semibold, design: .rounded))
                                .foregroundStyle(secondaryLabelColor)
                                .multilineTextAlignment(.center)
                                .lineLimit(2)
                                .minimumScaleFactor(0.76)
                                .fixedSize(horizontal: false, vertical: true)
                                .padding(.horizontal, 34)
                                .padding(.top, compactHeight ? 6 : 9)
                                .opacity(showDurationOptions || selectedMinutes != nil ? 1 : 0)
                                .transition(.move(edge: .top).combined(with: .opacity))
                        }

                        unlockReasonStep
                            .padding(.top, compactHeight ? 16 : 20)

                        unlockDurationStep
                            .padding(.top, selectedReason == nil ? 0 : (compactHeight ? 12 : 16))
                    }
                    .padding(.horizontal, 18)
                    .frame(maxWidth: 430)
                    .frame(maxWidth: .infinity)
                    .padding(.top, max(proxy.safeAreaInsets.top - 38, compactHeight ? 14 : 18))
                    .padding(.bottom, max(proxy.safeAreaInsets.bottom + 26, 42))
                }
                .scrollBounceBehavior(.basedOnSize)
                .scrollDismissesKeyboard(.interactively)
                .background {
                    Color.clear
                        .contentShape(Rectangle())
                        .onTapGesture {
                            dismissCustomReasonKeyboardFromScreenTap()
                        }
                }

                Button {
                    blocker.dismissPendingUnlockRequest()
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(.black.opacity(0.72))
                        .frame(width: 32, height: 32)
                        .brainLockGlassSurface(
                            in: Circle(),
                            isInteractive: true,
                            fallbackFill: Color.white.opacity(0.72),
                            fallbackMaterialOpacity: 0.52,
                            strokeOpacity: 0.44,
                            shadowOpacity: 0.03,
                            shadowRadius: 8,
                            shadowY: 4
                        )
                }
                .buttonStyle(.plain)
                .padding(.top, max(proxy.safeAreaInsets.top - 12, 8))
                .padding(.trailing, 16)
                .disabled(isResolvingUnlock)
                .opacity(isResolvingUnlock ? 0 : 1)
            }
            .simultaneousGesture(
                TapGesture().onEnded {
                    dismissCustomReasonKeyboardFromScreenTap()
                }
            )
        }
        .interactiveDismissDisabled()
        .onAppear(perform: prepareIntro)
        .onDisappear {
            introTask?.cancel()
            reasonTransitionTask?.cancel()
            selectionTask?.cancel()
            dismissCustomReasonKeyboard()
        }
    }

    private func dismissCustomReasonKeyboard() {
        guard isCustomReasonFocused else { return }
        isCustomReasonFocused = false
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }

    private func dismissCustomReasonKeyboardFromScreenTap() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.03) {
            guard Date().timeIntervalSince(lastCustomReasonFieldTap) > 0.12 else { return }
            dismissCustomReasonKeyboard()
        }
    }

    private func heroSize(for height: CGFloat) -> CGFloat {
        let preferredSize = height * (selectedReason == nil ? 0.30 : 0.27)
        let minimumSize: CGFloat = selectedReason == nil ? 216 : 204
        let maximumSize: CGFloat = selectedReason == nil ? 248 : 232
        return min(max(preferredSize, minimumSize), maximumSize)
    }

    @ViewBuilder
    private var unlockReasonStep: some View {
        if let selectedReason {
            UnlockSelectedReasonPill(
                title: unlockReasonLocalizer.selectedText(for: selectedReason),
                changeTitle: unlockReasonLocalizer.text(.change),
                systemImage: selectedReason.systemImage,
                action: resetReasonSelection
            )
            .padding(.horizontal, 28)
            .opacity(showPromptText ? 1 : 0)
            .transition(.move(edge: .top).combined(with: .opacity))

            if selectedReason == .other {
                customReasonField
                    .padding(.horizontal, 30)
                    .padding(.top, 10)
                    .disabled(isResolvingUnlock)
                    .transition(.move(edge: .top).combined(with: .opacity))
            }
        } else {
            VStack(spacing: 8) {
                Text(unlockReasonLocalizer.text(.prompt))
                    .font(.system(size: 15, weight: .black, design: .rounded))
                    .foregroundStyle(.black.opacity(0.72))

                Text(unlockReasonLocalizer.text(.subtitle))
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                    .foregroundStyle(secondaryLabelColor)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .minimumScaleFactor(0.76)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, 30)
            .opacity(showReasonOptions ? 1 : 0)

            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 9), count: 3), spacing: 9) {
                ForEach(reasonOptions) { reason in
                    Button {
                        selectReason(reason)
                    } label: {
                        UnlockReasonOptionButton(
                            title: unlockReasonLocalizer.title(for: reason),
                            systemImage: reason.systemImage
                        )
                    }
                    .buttonStyle(.plain)
                    .disabled(isResolvingUnlock)
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
            .opacity(showReasonOptions ? 1 : 0)
            .offset(y: showReasonOptions ? 0 : 18)
            .animation(.spring(response: 0.42, dampingFraction: 0.82), value: showReasonOptions)
        }
    }

    @ViewBuilder
    private var unlockDurationStep: some View {
        if selectedReason != nil {
            Text(localizer.text(.extraTimePrompt))
                .font(.system(size: 15, weight: .bold, design: .rounded))
                .foregroundStyle(secondaryLabelColor)
                .opacity(showDurationOptions ? 1 : 0)

            LazyVGrid(columns: [GridItem(.flexible(), spacing: 14), GridItem(.flexible(), spacing: 14)], spacing: 14) {
                ForEach(durationOptions, id: \.self) { minutes in
                    Button {
                        resolveUnlock(minutes: minutes)
                    } label: {
                        UnlockDurationOptionButton(
                            title: localizer.unlockDurationLabel(minutes: minutes),
                            penalty: BrainScorePolicy.temporaryUnlockPenalty(for: minutes),
                            penaltyLabel: localizedEnergyLabel(penalty: BrainScorePolicy.temporaryUnlockPenalty(for: minutes)),
                            isSelected: selectedMinutes == minutes,
                            isDimmed: (selectedMinutes != nil && selectedMinutes != minutes) || !canSelectDuration
                        )
                    }
                    .buttonStyle(.plain)
                    .disabled(selectedMinutes != nil || !showDurationOptions || !canSelectDuration)
                }
            }
            .padding(.horizontal, 22)
            .padding(.top, 18)
            .opacity(showDurationOptions ? 1 : 0)
            .offset(y: showDurationOptions ? 0 : 18)
            .animation(.spring(response: 0.42, dampingFraction: 0.82), value: showDurationOptions)
            .transition(.move(edge: .bottom).combined(with: .opacity))
        }
    }

    private var customReasonField: some View {
        HStack(spacing: 8) {
            TextField(unlockReasonLocalizer.text(.customPlaceholder), text: $customReasonNote, axis: .vertical)
                .focused($isCustomReasonFocused)
                .font(.system(size: 14, weight: .semibold, design: .rounded))
                .foregroundStyle(.black)
                .lineLimit(1...2)
                .textInputAutocapitalization(.sentences)
                .submitLabel(.done)
                .onSubmit {
                    isCustomReasonFocused = false
                }

            if !customReasonNote.isEmpty {
                Button {
                    customReasonNote = ""
                    lastCustomReasonNote = ""
                    isCustomReasonFocused = true
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(Color.black.opacity(0.26))
                        .frame(width: 24, height: 24)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(clearCustomReasonAccessibilityLabel)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color.white.opacity(0.78))
        )
        .overlay {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(Color.black.opacity(0.07), lineWidth: 1)
        }
        .simultaneousGesture(
            TapGesture().onEnded {
                lastCustomReasonFieldTap = Date()
            }
        )
    }

    private var feedbackText: String {
        if let selectedMinutes, let scoreChange {
            return localizer.format(
                .temporaryUnlockPenaltyFeedbackFormat,
                abs(scoreChange.delta),
                selectedMinutes
            )
        }

        return localizer.text(.extraTimeAffectsHealth)
    }

    private func localizedEnergyLabel(penalty: Int) -> String {
        let lang = localizer.resolvedLanguage
        switch lang {
        case .korean: return "-\(penalty) 에너지"
        case .japanese: return "-\(penalty) エネルギー"
        case .german: return "-\(penalty) Energie"
        case .french: return "-\(penalty) énergie"
        case .simplifiedChinese: return "-\(penalty) 能量"
        case .traditionalChinese: return "-\(penalty) 能量"
        case .spanish: return "-\(penalty) de energía"
        case .portugueseBrazil: return "-\(penalty) de energia"
        default: return "-\(penalty) energy"
        }
    }

    private var unlockReasonLocalizer: BrainLockUnlockReasonLocalizer {
        BrainLockUnlockReasonLocalizer(language: localizer.resolvedLanguage)
    }

    private var trimmedCustomReasonNote: String {
        customReasonNote
            .components(separatedBy: .newlines)
            .joined(separator: " ")
            .replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression)
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var canSelectDuration: Bool {
        guard selectedReason == .other else { return selectedReason != nil }
        return !trimmedCustomReasonNote.isEmpty
    }

    private var clearCustomReasonAccessibilityLabel: String {
        switch localizer.resolvedLanguage {
        case .korean:
            return "직접 입력 사유 지우기"
        case .japanese:
            return "入力した理由を消去"
        case .german:
            return "Eigenen Grund löschen"
        case .french:
            return "Effacer la raison saisie"
        case .simplifiedChinese:
            return "清除自定义原因"
        case .traditionalChinese:
            return "清除自訂原因"
        case .spanish:
            return "Borrar motivo escrito"
        case .portugueseBrazil:
            return "Limpar motivo escrito"
        default:
            return "Clear written reason"
        }
    }

    private func prepareIntro() {
        displayedScore = brainSession.healthScore
        displayedProgress = brainSession.healthProgress
        fullPrompt = randomPrompt()
        typedPrompt = reduceMotion ? fullPrompt : ""
        selectedReason = nil
        selectedMinutes = nil
        scoreChange = nil
        customReasonNote = lastCustomReasonNote
        isCustomReasonFocused = false
        showPromptText = false
        showReasonOptions = false
        showDurationOptions = false
        hasShownIntro = false

        introTask?.cancel()
        introTask = Task { @MainActor in
            withAnimation(.spring(response: 0.50, dampingFraction: 0.76)) {
                hasShownIntro = true
            }

            try? await Task.sleep(nanoseconds: reduceMotion ? 120_000_000 : 420_000_000)
            guard !Task.isCancelled else { return }

            showPromptText = true
            if reduceMotion {
                typedPrompt = fullPrompt
            } else {
                typedPrompt = ""
                for character in fullPrompt {
                    guard !Task.isCancelled else { return }
                    typedPrompt.append(character)
                    try? await Task.sleep(nanoseconds: 38_000_000)
                }
            }

            guard !Task.isCancelled else { return }
            withAnimation(.spring(response: 0.42, dampingFraction: 0.82)) {
                showReasonOptions = true
            }
        }
    }

    private func selectReason(_ reason: BrainLockUnlockReason) {
        guard selectedReason == nil, !isResolvingUnlock else { return }
        selectedReason = reason
        customReasonNote = reason == .other ? lastCustomReasonNote : customReasonNote
        isCustomReasonFocused = false
        UIImpactFeedbackGenerator(style: .light).impactOccurred()

        reasonTransitionTask?.cancel()
        reasonTransitionTask = Task { @MainActor in
            withAnimation(.easeInOut(duration: 0.20)) {
                showReasonOptions = false
            }

            if reason == .other {
                try? await Task.sleep(nanoseconds: reduceMotion ? 20_000_000 : 100_000_000)
                guard !Task.isCancelled else { return }
                isCustomReasonFocused = true
            }

            try? await Task.sleep(nanoseconds: reduceMotion ? 40_000_000 : 80_000_000)
            guard !Task.isCancelled else { return }

            withAnimation(.spring(response: 0.42, dampingFraction: 0.82)) {
                showDurationOptions = true
            }
        }
    }

    private func resetReasonSelection() {
        guard !isResolvingUnlock else { return }
        reasonTransitionTask?.cancel()
        withAnimation(.easeInOut(duration: 0.18)) {
            selectedReason = nil
            selectedMinutes = nil
            customReasonNote = lastCustomReasonNote
            isCustomReasonFocused = false
            showDurationOptions = false
        }

        withAnimation(.spring(response: 0.42, dampingFraction: 0.82).delay(reduceMotion ? 0 : 0.08)) {
            showReasonOptions = true
        }
    }

    private func resolveUnlock(minutes: Int) {
        guard
            selectedMinutes == nil,
            !isResolvingUnlock,
            let selectedReason,
            canSelectDuration
        else {
            return
        }
        selectedMinutes = minutes
        isResolvingUnlock = true
        isCustomReasonFocused = false
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()

        let scoreBefore = brainSession.healthScore
        let penalty = BrainScorePolicy.temporaryUnlockPenalty(for: minutes)
        let previewScoreAfter = max(scoreBefore - penalty, 0)
        let customReasonNoteToStore = selectedReason == .other ? trimmedCustomReasonNote : nil

        selectionTask?.cancel()
        selectionTask = Task { @MainActor in
            withAnimation(.easeInOut(duration: 0.22)) {
                showDurationOptions = false
                showReasonOptions = false
                showPromptText = false
            }

            try? await Task.sleep(nanoseconds: reduceMotion ? 80_000_000 : 260_000_000)
            guard !Task.isCancelled else { return }

            withAnimation(reduceMotion ? .linear(duration: 0.01) : .spring(response: 0.26, dampingFraction: 0.34)) {
                damageImpulse += 1
            }

            withAnimation(reduceMotion ? .linear(duration: 0.01) : .easeInOut(duration: 0.72)) {
                displayedScore = previewScoreAfter
                displayedProgress = Double(previewScoreAfter) / 100.0
            }

            try? await Task.sleep(nanoseconds: reduceMotion ? 120_000_000 : 900_000_000)
            guard !Task.isCancelled else { return }

            if let request = blocker.grantPendingUnlock(minutes: minutes) {
                let scoreChange = brainSession.applyHealthPenalty(for: minutes)
                self.scoreChange = scoreChange
                if let customReasonNoteToStore {
                    lastCustomReasonNote = customReasonNoteToStore
                }
                BrainLockAnalyticsStore.shared.recordGrantedUnlock(
                    minutes: minutes,
                    request: request,
                    unlockReason: selectedReason,
                    unlockReasonNote: customReasonNoteToStore,
                    healthScoreBefore: scoreChange.scoreBefore,
                    resultingHealthScore: scoreChange.scoreAfter
                )

                if !hasRatedAfterUnlock {
                    requestReview()
                    hasRatedAfterUnlock = true
                }
            } else {
                selectedMinutes = nil
                isResolvingUnlock = false
                withAnimation(.easeOut(duration: 0.18)) {
                    showPromptText = true
                    showDurationOptions = true
                    displayedScore = brainSession.healthScore
                    displayedProgress = brainSession.healthProgress
                }
            }
        }
    }

    private func randomPrompt() -> String {
        let prompts: [String]
        switch localizer.resolvedLanguage {
        case .korean:
            prompts = [
                "BrainPet이 문은 열어줄 수 있지만 먼저 쉬고 싶대요.",
                "펫이 많이 지쳤어요. 추가 시간은 남은 에너지를 써요.",
                "BrainPet이 들여보내줄 수는 있지만 잠깐 쉬고 싶대요.",
                "조금 더 쓰면 펫의 회복 에너지가 줄어들어요."
            ]
        case .japanese:
            prompts = [
                "BrainPetはドアを開けられますが、まず休みたいみたいです。",
                "ペットは疲れています。追加時間は残りのエネルギーを使います。",
                "BrainPetは入れてくれますが、少し休憩したいと言っています。",
                "もう少し使うとペットの回復エネルギーが減ってしまいます。"
            ]
        case .german:
            prompts = [
                "BrainPet kann die Tür öffnen, möchte sich aber erst ausruhen.",
                "Dein Pet ist müde. Extrazeit kostet die wenige Energie, die es noch hat.",
                "BrainPet lässt dich rein, bittet aber um eine kurze Pause.",
                "Noch ein paar Minuten verbrauchen die Erholungsenergie deines Pets."
            ]
        case .french:
            prompts = [
                "BrainPet peut ouvrir la porte, mais il aimerait d'abord se reposer.",
                "Ton pet est fatigué. Le temps en plus coûte le peu d'énergie qu'il reste.",
                "BrainPet peut te laisser entrer, mais il demande une petite pause.",
                "Quelques minutes de plus consommeront l'énergie de récupération de ton pet."
            ]
        case .simplifiedChinese:
            prompts = [
                "BrainPet 可以打开门，但它想先休息一下。",
                "宠物很累了。额外时间会消耗它仅剩的能量。",
                "BrainPet 可以放你进去，但它希望能先歇一歇。",
                "再多用几分钟会消耗宠物的恢复能量。"
            ]
        case .traditionalChinese:
            prompts = [
                "BrainPet 可以打開門，但牠想先休息一下。",
                "寵物很累了。額外時間會消耗牠僅剩的能量。",
                "BrainPet 可以放你進去，但牠希望能先歇一歇。",
                "再多用幾分鐘會消耗寵物的恢復能量。"
            ]
        case .spanish:
            prompts = [
                "BrainPet puede abrir la puerta, pero primero quiere descansar.",
                "Tu mascota está cansada. El tiempo extra gasta la poca energía que le queda.",
                "BrainPet puede dejarte pasar, pero pide un pequeño descanso.",
                "Unos minutos más consumirán la energía de recuperación de tu mascota."
            ]
        case .portugueseBrazil:
            prompts = [
                "O BrainPet pode abrir a porta, mas quer descansar primeiro.",
                "Seu pet está cansado. O tempo extra gasta a pouca energia que restou.",
                "O BrainPet pode deixar você entrar, mas pede uma pausa rápida.",
                "Mais alguns minutos vão gastar a energia de recuperação do seu pet."
            ]
        default:
            prompts = [
                "BrainPet can open the door, but it really wants to rest first.",
                "Your pet is tired. Extra time costs the little energy it has left.",
                "BrainPet can let you in, but it is asking for a short break.",
                "A few more minutes will spend your pet's recovery energy."
            ]
        }
        return prompts.randomElement() ?? localizer.text(.extraTimeSubtitle)
    }
}

private struct UnlockReasonOptionButton: View {
    let title: String
    let systemImage: String

    var body: some View {
        VStack(spacing: 7) {
            Image(systemName: systemImage)
                .font(.system(size: 17, weight: .bold))
                .foregroundStyle(Color(red: 0.24, green: 0.52, blue: 0.95))
                .frame(width: 30, height: 30)

            Text(title)
                .font(.system(size: 11, weight: .black, design: .rounded))
                .foregroundStyle(.black.opacity(0.76))
                .lineLimit(2)
                .multilineTextAlignment(.center)
                .minimumScaleFactor(0.70)
                .fixedSize(horizontal: false, vertical: true)
                .frame(minHeight: 26)
        }
        .frame(maxWidth: .infinity)
        .frame(minHeight: 78)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color.white.opacity(0.72))
        )
        .overlay {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(Color.white.opacity(0.62), lineWidth: 1)
        }
        .shadow(color: Color.black.opacity(0.04), radius: 10, y: 5)
        .contentShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
}

private struct UnlockSelectedReasonPill: View {
    let title: String
    let changeTitle: String
    let systemImage: String
    let action: () -> Void

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: systemImage)
                .font(.system(size: 13, weight: .black))
                .foregroundStyle(Color(red: 0.24, green: 0.52, blue: 0.95))
                .frame(width: 26, height: 26)
                .background(
                    Circle()
                        .fill(Color(red: 0.24, green: 0.52, blue: 0.95).opacity(0.10))
                )

            Text(title)
                .font(.system(size: 13, weight: .black, design: .rounded))
                .foregroundStyle(.black.opacity(0.76))
                .lineLimit(1)
                .minimumScaleFactor(0.74)

            Spacer(minLength: 8)

            Button(changeTitle, action: action)
                .buttonStyle(.plain)
                .font(.system(size: 12, weight: .black, design: .rounded))
                .foregroundStyle(Color(red: 0.24, green: 0.52, blue: 0.95))
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 9)
        .background(
            Capsule(style: .continuous)
                .fill(Color.white.opacity(0.74))
        )
        .overlay {
            Capsule(style: .continuous)
                .stroke(Color.white.opacity(0.62), lineWidth: 1)
        }
    }
}

private struct UnlockDurationOptionButton: View {
    let title: String
    let penalty: Int
    let penaltyLabel: String
    let isSelected: Bool
    let isDimmed: Bool

    var body: some View {
        VStack(spacing: 5) {
            Text(title)
                .font(.system(size: 20, weight: .black, design: .rounded))
                .foregroundStyle(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.76)

            Text(penaltyLabel)
                .font(.system(size: 12, weight: .black, design: .rounded))
                .foregroundStyle(penalty > 0 ? Color(red: 1.0, green: 0.95, blue: 0.85) : .white.opacity(0.72))
                .lineLimit(2)
                .multilineTextAlignment(.center)
                .minimumScaleFactor(0.66)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 13)
        .frame(minHeight: 76)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            Color(red: 0.29, green: 0.67, blue: 0.97),
                            Color(red: 0.20, green: 0.52, blue: 0.96)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(Color.white.opacity(isSelected ? 0.75 : 0.26), lineWidth: isSelected ? 2 : 1)
        )
        .shadow(color: Color(red: 0.20, green: 0.52, blue: 0.96).opacity(isDimmed ? 0.04 : 0.20), radius: 14, y: 8)
        .scaleEffect(isSelected ? 0.96 : 1)
        .opacity(isDimmed ? 0.42 : 1)
    }
}

private struct DamageShakeEffect: GeometryEffect {
    var amount: CGFloat = 10
    var shakes: CGFloat = 3
    var animatableData: CGFloat

    func effectValue(size: CGSize) -> ProjectionTransform {
        ProjectionTransform(
            CGAffineTransform(translationX: amount * sin(animatableData * .pi * shakes), y: 0)
        )
    }
}

struct UnlockFlowCard: View {
    @EnvironmentObject private var localizer: AppLocalizer

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text(localizer.text(.previewBlockedFlow))
                    .font(.system(size: 20, weight: .black, design: .rounded))
                    .foregroundStyle(.black)

                Spacer()

                Text(localizer.text(.liveOnDevice))
                    .font(.system(size: 11, weight: .bold, design: .rounded))
                    .foregroundStyle(Color(red: 0.31, green: 0.66, blue: 0.96))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(
                        Capsule(style: .continuous)
                            .fill(Color.white.opacity(0.72))
                    )
            }

            Text(localizer.text(.previewBlockedFlowSubtitle))
                .font(.system(size: 14, weight: .medium, design: .rounded))
                .foregroundStyle(secondaryLabelColor)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(16)
        .brainLockGlassSurface(
            in: RoundedRectangle(cornerRadius: 20, style: .continuous),
            fallbackFill: surfaceColor,
            fallbackMaterialOpacity: 0.58,
            strokeOpacity: 0.48,
            shadowOpacity: 0.04,
            shadowRadius: 12,
            shadowY: 5
        )
    }
}
