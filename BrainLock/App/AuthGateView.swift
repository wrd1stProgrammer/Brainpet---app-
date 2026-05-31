import AuthenticationServices
import SwiftUI
import UIKit
import FamilyControls
import StoreKit
import AVFoundation

private var isBrainPetIPadCompatibilityLayout: Bool {
    UIDevice.current.userInterfaceIdiom == .pad || UIDevice.current.model.localizedCaseInsensitiveContains("iPad")
}

private func brainPetOnboardingBottomPadding(_ defaultPadding: CGFloat) -> CGFloat {
    isBrainPetIPadCompatibilityLayout ? 72 : defaultPadding
}

private func normalizedOnboardingPetName(_ value: String, maxLength: Int = 18) -> String {
    let singleLine = value
        .components(separatedBy: .newlines)
        .joined(separator: " ")
        .replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression)
        .trimmingCharacters(in: .whitespacesAndNewlines)

    return String(singleLine.prefix(maxLength))
}

private enum AuthenticationMode: String, CaseIterable, Identifiable {
    case signIn
    case signUp

    var id: String { rawValue }

    func title(for language: AppLanguage) -> String {
        switch (self, language) {
        case (.signIn, .korean): return "로그인"
        case (.signUp, .korean): return "계정 만들기"
        case (.signIn, .japanese): return "ログイン"
        case (.signUp, .japanese): return "アカウント作成"
        case (.signIn, .german): return "Anmelden"
        case (.signUp, .german): return "Konto erstellen"
        case (.signIn, .french): return "Se connecter"
        case (.signUp, .french): return "Créer un compte"
        case (.signIn, .simplifiedChinese): return "登录"
        case (.signUp, .simplifiedChinese): return "创建账号"
        case (.signIn, .traditionalChinese): return "登入"
        case (.signUp, .traditionalChinese): return "建立帳號"
        case (.signIn, .spanish): return "Iniciar sesión"
        case (.signUp, .spanish): return "Crear cuenta"
        case (.signIn, .portugueseBrazil): return "Entrar"
        case (.signUp, .portugueseBrazil): return "Criar conta"
        case (.signIn, _): return "Sign In"
        case (.signUp, _): return "Create Account"
        }
    }

    func actionTitle(for language: AppLanguage) -> String {
        switch (self, language) {
        case (.signIn, .korean): return "로그인"
        case (.signUp, .korean): return "계정 만들기"
        case (.signIn, .japanese): return "ログイン"
        case (.signUp, .japanese): return "アカウント作成"
        case (.signIn, .german): return "Anmelden"
        case (.signUp, .german): return "Konto erstellen"
        case (.signIn, .french): return "Se connecter"
        case (.signUp, .french): return "Créer un compte"
        case (.signIn, .simplifiedChinese): return "登录"
        case (.signUp, .simplifiedChinese): return "创建账号"
        case (.signIn, .traditionalChinese): return "登入"
        case (.signUp, .traditionalChinese): return "建立帳號"
        case (.signIn, .spanish): return "Iniciar sesión"
        case (.signUp, .spanish): return "Crear cuenta"
        case (.signIn, .portugueseBrazil): return "Entrar"
        case (.signUp, .portugueseBrazil): return "Criar conta"
        case (.signIn, _): return "Sign in"
        case (.signUp, _): return "Create Account"
        }
    }

    func footnote(for language: AppLanguage) -> String {
        switch (self, language) {
        case (.signIn, .korean): return "BrainPet 계정 이메일과 비밀번호를 사용하세요."
        case (.signUp, .korean): return "계정을 만들어 펫과 보호 설정을 동기화하세요."
        case (.signIn, .japanese): return "BrainPetアカウントのメールアドレスとパスワードを使ってください。"
        case (.signUp, .japanese): return "アカウントを作成してペットや保護設定を同期しましょう。"
        case (.signIn, .german): return "Verwende die E-Mail und das Passwort deines BrainPet-Kontos."
        case (.signUp, .german): return "Erstelle ein Konto, um dein Pet und deine Schutzregeln zu synchronisieren."
        case (.signIn, .french): return "Utilise l'e-mail et le mot de passe de ton compte BrainPet."
        case (.signUp, .french): return "Crée un compte pour synchroniser ton pet et tes règles de protection."
        case (.signIn, .simplifiedChinese): return "请使用你的 BrainPet 账号邮箱和密码。"
        case (.signUp, .simplifiedChinese): return "创建账号以同步你的宠物和守护设置。"
        case (.signIn, .traditionalChinese): return "請使用你的 BrainPet 帳號信箱和密碼。"
        case (.signUp, .traditionalChinese): return "建立帳號以同步你的寵物和守護設定。"
        case (.signIn, .spanish): return "Usa el correo y la contraseña de tu cuenta BrainPet."
        case (.signUp, .spanish): return "Crea una cuenta para sincronizar tu mascota y tus reglas de protección."
        case (.signIn, .portugueseBrazil): return "Use o e-mail e a senha da sua conta BrainPet."
        case (.signUp, .portugueseBrazil): return "Crie uma conta para sincronizar seu pet e suas regras de proteção."
        case (.signIn, _): return "Use your BrainPet account email and password."
        case (.signUp, _): return "Create an account to keep your pet and guard settings synced."
        }
    }
}

struct AuthGateView: View {
    @EnvironmentObject private var authStore: AuthStore
    @EnvironmentObject private var subscriptionStore: RevenueCatSubscriptionStore
    @AppStorage("brainpet.onboarding.completedPhase") private var completedOnboardingPhase = 0
    @AppStorage("brainpet.installation.hasLaunched") private var hasLaunchedCurrentInstall = false
    @AppStorage("brainlock.reviewer.bypass", store: BrainLockSharedValues.defaults) private var isReviewerBypassActive = false
    @State private var onboardingSessionID = UUID()
    @State private var isShowingStartupSplash = true
    @State private var isShowingReviewerBypass = false
    @State private var reviewerPasscode = ""
    @State private var didStartStartupTask = false

    private let requiredOnboardingPhase = 4

    private let alwaysStartWithOnboardingForDesign = false

    var body: some View {
        ZStack {
            Group {
                if isShowingStartupSplash {
                    AppStartupSplashScreen()
                } else if alwaysStartWithOnboardingForDesign || completedOnboardingPhase < requiredOnboardingPhase {
                    BrainPetOnboardingView(
                        onTriggerReviewerBypass: {
                            isShowingReviewerBypass = true
                        },
                        onComplete: {
                            completedOnboardingPhase = requiredOnboardingPhase
                        }
                    )
                    .id(onboardingSessionID)
                } else if isReviewerBypassActive {
                    AppRootView()
                } else if !authStore.isAuthenticated {
                    AuthenticationScreen()
                } else if !subscriptionStore.hasInitialStatusBeenFetched || authStore.isRestoringSession {
                    AuthLoadingScreen()
                } else if subscriptionStore.hasProAccess {
                    AppRootView()
                } else {
                    TemporaryRevenueCatPaywallView {
                        // Handled by state changes in subscriptionStore
                    }
                    .environmentObject(subscriptionStore)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(appBackground.ignoresSafeArea())
        .onChange(of: completedOnboardingPhase) { _, newPhase in
            if newPhase == 0 {
                onboardingSessionID = UUID()
            }
        }
        .alert("Reviewer Bypass", isPresented: $isShowingReviewerBypass) {
            SecureField("Passcode", text: $reviewerPasscode)
            Button("Cancel", role: .cancel) { reviewerPasscode = "" }
            Button("Verify") {
                if reviewerPasscode == "brainpet5101" {
                    isReviewerBypassActive = true
                    completedOnboardingPhase = requiredOnboardingPhase
                }
                reviewerPasscode = ""
            }
        } message: {
            Text("Enter the secret passcode to skip onboarding.")
        }
        .task {
            guard !didStartStartupTask else { return }
            didStartStartupTask = true

            let minimumSplashTask = Task {
                try? await Task.sleep(for: .milliseconds(700))
            }

            if !hasLaunchedCurrentInstall, completedOnboardingPhase < requiredOnboardingPhase {
                authStore.clearPersistedSessionForFreshInstall()
            }
            hasLaunchedCurrentInstall = true

            await authStore.startSessionRestoreIfNeeded()
            await minimumSplashTask.value

            guard !Task.isCancelled else { return }
            withAnimation(.easeOut(duration: 0.18)) {
                isShowingStartupSplash = false
            }
        }
    }
}

private struct BrainPetOnboardingView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @ObservedObject private var localizer = AppLocalizer.shared
    @ObservedObject private var blocker = ScreenTimeBlocker.shared
    @Namespace private var studyBrainNamespace
    @State private var pageIndex = 0
    @State private var selectedBrainStage = 3
    @AppStorage(BrainLockSharedValues.onboardingPetNameKey, store: BrainLockSharedValues.defaults) private var petName = ""
    @AppStorage(BrainLockSharedValues.onboardingDiscoverySourceKey, store: BrainLockSharedValues.defaults) private var selectedDiscoverySource = ""
    @AppStorage("brainpet.onboarding.goal") private var selectedGoal = ""
    @AppStorage("brainpet.onboarding.impact") private var selectedImpact = ""
    @AppStorage("brainpet.onboarding.persona") private var selectedPersona = ""
    @AppStorage("brainpet.onboarding.vulnerableTime") private var selectedVulnerableTime = ""
    @AppStorage("brainpet.onboarding.triedBefore") private var selectedTriedBefore = ""
    @AppStorage("brainpet.onboarding.ageRange") private var selectedAgeRange = ""
    @AppStorage("brainpet.onboarding.dailyScreenHours") private var dailyScreenHours = 8.0

    let onTriggerReviewerBypass: () -> Void
    let onComplete: () -> Void

    init(
        onTriggerReviewerBypass: @escaping () -> Void = {},
        onComplete: @escaping () -> Void
    ) {
        self.onTriggerReviewerBypass = onTriggerReviewerBypass
        self.onComplete = onComplete
    }

    private let pageCount = 30

    private var topBarHeight: CGFloat {
        if isBrainPetIPadCompatibilityLayout {
            if pageIndex == 25 {
                return 52
            }

            if pageIndex >= 23 {
                return 48
            }

            return pageIndex >= 7 && pageIndex < 16 ? 72 : 54
        }

        if pageIndex == 25 {
            return 70
        }

        return pageIndex >= 23 ? 58 : 86
    }

    private var topBarTopPadding: CGFloat {
        if isBrainPetIPadCompatibilityLayout {
            return pageIndex >= 23 ? -8 : 0
        }

        if pageIndex == 25 {
            return 4
        }

        return pageIndex >= 23 ? -4 : 16
    }

    var body: some View {
        let copy = BrainPetOnboardingCopy(language: localizer.resolvedLanguage)

        ZStack {
            appBackground
                .ignoresSafeArea()

            VStack(spacing: 0) {
                if (pageIndex > 0 && pageIndex < 16) || (pageIndex >= 23 && pageIndex != 27) {
                    OnboardingTopBar(
                        pageIndex: pageIndex,
                        pageCount: pageCount,
                        canGoBack: pageIndex > 0,
                        showsStudyBrain: pageIndex >= 7 && pageIndex < 16,
                        height: topBarHeight,
                        namespace: studyBrainNamespace
                    ) {
                        withAnimation(reduceMotion ? .easeInOut(duration: 0.16) : .spring(response: 0.34, dampingFraction: 0.9)) {
                            pageIndex = max(pageIndex - 1, 0)
                        }
                    }
                    .padding(.top, topBarTopPadding)
                }

                ZStack {
                    currentPage(copy: copy)
                        .id(pageIndex)
                        .transition(
                            reduceMotion
                            ? .opacity
                            : .asymmetric(
                                insertion: .move(edge: .trailing).combined(with: .opacity),
                                removal: .move(edge: .leading).combined(with: .opacity)
                            )
                        )
                }
                .animation(reduceMotion ? .easeInOut(duration: 0.16) : .spring(response: 0.38, dampingFraction: 0.88), value: pageIndex)
                .frame(maxWidth: .infinity, maxHeight: .infinity)

                VStack(spacing: 14) {
                    if !usesInlineActionPage {
                        Button {
                            advance()
                        } label: {
                            Text(buttonTitle(copy: copy))
                                .font(.system(size: 18, weight: .black, design: .rounded))
                                .foregroundStyle(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 18)
                                .background(
                                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                                        .fill(Color(red: 0.95, green: 0.62, blue: 0.42))
                                        .shadow(color: Color(red: 0.72, green: 0.38, blue: 0.20).opacity(0.18), radius: 12, y: 6)
                                )
                        }
                        .buttonStyle(.plain)
                        .disabled(!canAdvance)
                        .opacity(canAdvance ? 1 : 0.42)
                        .padding(.horizontal, 24)
                        .simultaneousGesture(
                            LongPressGesture(minimumDuration: 3.0)
                                .onEnded { _ in
                                    if pageIndex == 0 {
                                        onTriggerReviewerBypass()
                                    }
                                }
                        )
                    }

                    if pageIndex == 0 {
                        OnboardingTermsText(copy: copy)
                            .font(.system(size: 12, weight: .semibold, design: .rounded))
                            .multilineTextAlignment(.center)
                            .lineSpacing(3)
                            .frame(maxWidth: .infinity, alignment: .center)
                            .padding(.horizontal, 38)
                            .transition(.opacity)
                    }
                }
                .padding(.bottom, usesInlineActionPage ? 0 : brainPetOnboardingBottomPadding(34))
            }
            .frame(maxWidth: 430, maxHeight: .infinity)
            .frame(maxWidth: .infinity)

            if pageIndex == 0 {
                VStack {
                    HStack {
                        Spacer()

                        Menu {
                            ForEach(AppLanguage.selectableCases) { language in
                                Button {
                                    localizer.selectedLanguage = language
                                } label: {
                                    HStack {
                                        Text(localizer.languageTitle(for: language))
                                        if localizer.selectedLanguage == language {
                                            Image(systemName: "checkmark")
                                        }
                                    }
                                }
                            }
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: "globe")
                                    .font(.system(size: 14, weight: .bold))

                                Text(localizer.selectedLanguageDisplayName)
                                    .font(.system(size: 14, weight: .bold, design: .rounded))
                            }
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(
                                Capsule()
                                    .fill(Color.white.opacity(0.82))
                                    .shadow(color: .black.opacity(0.06), radius: 8, y: 4)
                            )
                            .foregroundStyle(.black)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 16)

                    Spacer()
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(appBackground.ignoresSafeArea())
        .environment(\.locale, localizer.locale)
    }

    @ViewBuilder
    private func currentPage(copy: BrainPetOnboardingCopy) -> some View {
        switch pageIndex {
        case 0:
            OnboardingVideoIntroPage(copy: copy)
        case 1:
            OnboardingTypewriterBrainPage(
                brainStage: 2,
                title: copy.welcomeTitle,
                subtitle: copy.welcomeSubtitle,
                resetToken: pageIndex
            )
        case 2:
            OnboardingTypewriterBrainPage(
                brainStage: 2,
                title: copy.meetTitle,
                subtitle: copy.meetSubtitle,
                resetToken: pageIndex
            )
        case 3:
            OnboardingPetNamePage(
                copy: copy,
                petName: $petName
            )
        case 4:
            OnboardingBrainSliderPage(
                copy: copy,
                selectedStage: $selectedBrainStage
            )
        case 5:
            OnboardingAttentionTrapPage(copy: copy)
        case 6:
            OnboardingPersonalizeIntroPage(
                copy: copy,
                namespace: studyBrainNamespace
            )
        case 7:
            OnboardingQuestionPage(
                title: copy.discoverySourceQuestionTitle,
                choices: OnboardingChoice.discoverySourceChoices,
                selectedChoiceID: $selectedDiscoverySource,
                copy: copy,
                allowsMultipleSelection: false,
                isScrollable: true
            )
        case 8:
            OnboardingQuestionPage(
                title: copy.goalQuestionTitle,
                choices: OnboardingChoice.goalChoices,
                selectedChoiceID: $selectedGoal,
                copy: copy
            )
        case 9:
            OnboardingQuestionPage(
                title: copy.impactQuestionTitle,
                choices: OnboardingChoice.impactChoices,
                selectedChoiceID: $selectedImpact,
                copy: copy
            )
        case 10:
            OnboardingQuestionPage(
                title: copy.personaQuestionTitle,
                choices: OnboardingChoice.personaChoices,
                selectedChoiceID: $selectedPersona,
                copy: copy
            )
        case 11:
            OnboardingQuestionPage(
                title: copy.vulnerableTimeQuestionTitle,
                choices: OnboardingChoice.vulnerableTimeChoices,
                selectedChoiceID: $selectedVulnerableTime,
                copy: copy
            )
        case 12:
            OnboardingQuestionPage(
                title: copy.triedBeforeQuestionTitle,
                choices: OnboardingChoice.triedBeforeChoices,
                selectedChoiceID: $selectedTriedBefore,
                copy: copy,
                allowsMultipleSelection: false
            )
        case 13:
            OnboardingFactsPage(copy: copy)
        case 14:
            OnboardingQuestionPage(
                title: copy.ageQuestionTitle,
                choices: OnboardingChoice.ageChoices,
                selectedChoiceID: $selectedAgeRange,
                copy: copy,
                allowsMultipleSelection: false
            )
        case 15:
            OnboardingDailyScreenTimePage(
                copy: copy,
                dailyScreenHours: $dailyScreenHours
            )
        case 16:
            OnboardingAnalysisLoadingPage(copy: copy) {
                guard pageIndex == 16 else { return }

                withAnimation(reduceMotion ? .easeInOut(duration: 0.16) : .spring(response: 0.42, dampingFraction: 0.9)) {
                    pageIndex = 17
                }
            }
        case 17:
            OnboardingAttentionProfilePage(
                copy: copy,
                profile: attentionProfile
            )
        case 18:
            OnboardingOofStoryPage(copy: copy) {
                advanceInline()
            }
        case 19:
            OnboardingYearDaysStoryPage(copy: copy, projection: lifeProjection) {
                advanceInline()
            }
        case 20:
            OnboardingRotProjectionPage(copy: copy, projection: lifeProjection) {
                advanceInline()
            }
        case 21:
            OnboardingMeaningPage(copy: copy, projection: lifeProjection) {
                advanceInline()
            }
        case 22:
            OnboardingLifeMapPage(
                copy: copy,
                projection: lifeProjection,
                onNext: advanceInline
            )
        case 23:
            OnboardingDopamineLoopsPage(copy: copy) {
                advanceInline()
            }
        case 24:
            OnboardingBehaviorSciencePage(copy: copy) {
                advanceInline()
            }
        case 25:
            OnboardingResearchProofPage(copy: copy) {
                advanceInline()
            }
        case 26:
            OnboardingSocialProofPage(copy: copy) {
                advanceInline()
            }
        case 27:
            OnboardingBeforeAfterResultsPage(
                copy: copy,
                projection: lifeProjection,
                dailyScreenHours: dailyScreenHours
            ) {
                advanceInline()
            }
        case 28:
            OnboardingScreenTimeConnectPage(copy: copy) {
                advanceInline()
            }
        default:
            OnboardingScreenTimePermissionPage(
                copy: copy,
                onRequestPermission: requestScreenTimeAuthorization,
                onFinish: {
                    BrainSessionStore.shared.setInitialScore(forBrainStage: selectedBrainStage)
                    onComplete()
                }
            )
        }
    }

    private func advance() {
        guard canAdvance else { return }

        guard pageIndex < pageCount - 1 else {
            BrainSessionStore.shared.setInitialScore(forBrainStage: selectedBrainStage)
            onComplete()
            return
        }

        withAnimation(reduceMotion ? .easeInOut(duration: 0.16) : .spring(response: 0.34, dampingFraction: 0.9)) {
            pageIndex += 1
        }
    }

    private func buttonTitle(copy: BrainPetOnboardingCopy) -> String {
        switch pageIndex {
        case 0:
            return copy.getStarted
        case 5:
            return copy.goodToKnow
        case 6:
            return copy.personalizeButton
        case 15:
            return copy.analyzeButton
        case 17:
            return copy.makesSense
        case 18...29:
            return copy.nextTitle
        default:
            return copy.continueTitle
        }
    }

    private var canAdvance: Bool {
        switch pageIndex {
        case 3:
            return !petName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        case 7:
            return !selectedDiscoverySource.isEmpty
        case 8:
            return !selectedGoal.isEmpty
        case 9:
            return !selectedImpact.isEmpty
        case 10:
            return !selectedPersona.isEmpty
        case 11:
            return !selectedVulnerableTime.isEmpty
        case 12:
            return !selectedTriedBefore.isEmpty
        case 14:
            return !selectedAgeRange.isEmpty
        case 16:
            return false
        case 29:
            return blocker.authorizationStatus == .approved
        default:
            return true
        }
    }

    private var usesInlineActionPage: Bool {
        if pageIndex == 16 {
            return true
        }

        if isBrainPetIPadCompatibilityLayout {
            return false
        }

        return pageIndex >= 18
    }

    private var attentionProfile: BrainPetAttentionProfile {
        BrainPetAttentionProfile(
            goalIDs: selectedIDs(from: selectedGoal),
            impactIDs: selectedIDs(from: selectedImpact),
            personaIDs: selectedIDs(from: selectedPersona),
            vulnerableTimeIDs: selectedIDs(from: selectedVulnerableTime),
            triedBeforeIDs: selectedIDs(from: selectedTriedBefore),
            dailyScreenHours: dailyScreenHours
        )
    }

    private var lifeProjection: BrainPetLifeProjection {
        BrainPetLifeProjection(
            ageRangeID: selectedAgeRangeID,
            dailyScreenHours: dailyScreenHours,
            profileKind: attentionProfile.kind
        )
    }

    private var selectedAgeRangeID: String {
        selectedAgeRange.split(separator: ",").map(String.init).first ?? selectedAgeRange
    }

    private func selectedIDs(from storedValue: String) -> Set<String> {
        Set(storedValue.split(separator: ",").map(String.init))
    }

    private func advanceInline() {
        withAnimation(reduceMotion ? .easeInOut(duration: 0.16) : .spring(response: 0.34, dampingFraction: 0.9)) {
            pageIndex = min(pageIndex + 1, pageCount - 1)
        }
    }

    private func requestScreenTimeAuthorization() {
        ScreenTimeBlocker.shared.requestAuthorization()
    }
}

private struct OnboardingTopBar: View {
    let pageIndex: Int
    let pageCount: Int
    let canGoBack: Bool
    let showsStudyBrain: Bool
    let height: CGFloat
    let namespace: Namespace.ID
    let onBack: () -> Void

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                HStack {
                    Button(action: onBack) {
                        Label("Back", systemImage: "chevron.left")
                            .labelStyle(.iconOnly)
                            .font(.system(size: 25, weight: .bold))
                            .foregroundStyle(canGoBack ? Color(red: 0.95, green: 0.62, blue: 0.42) : Color.clear)
                            .frame(width: 42, height: 42)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .disabled(!canGoBack)

                    Spacer()

                    ZStack {
                        if showsStudyBrain {
                            StudyBrainArtView(size: studyBrainSize)
                                .matchedGeometryEffect(id: "study-brain", in: namespace)
                        }
                    }
                    .frame(width: studyBrainFrameSize, height: studyBrainFrameSize)
                    .opacity(showsStudyBrain ? 1 : 0)
                }

                progressBar(width: progressWidth(containerWidth: proxy.size.width))
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .frame(height: height)
        .padding(.horizontal, 18)
    }

    private func progressBar(width: CGFloat) -> some View {
        ZStack(alignment: .leading) {
            Capsule(style: .continuous)
                .fill(Color(red: 0.55, green: 0.42, blue: 0.34).opacity(0.18))
                .frame(height: 7)

            Capsule(style: .continuous)
                .fill(Color(red: 0.95, green: 0.62, blue: 0.42))
                .frame(
                    width: safeBarWidth(
                        containerWidth: width,
                        progress: Double(pageIndex + 1) / Double(max(pageCount, 1)),
                        minimumWidth: 18
                    ),
                    height: 7
                )
        }
        .frame(width: width, height: 7)
    }

    private func progressWidth(containerWidth: CGFloat) -> CGFloat {
        if showsStudyBrain {
            return max(150, min(244, containerWidth - 154))
        }

        return max(210, min(292, containerWidth - 96))
    }

    private var studyBrainSize: CGFloat {
        height < 80 ? 62 : 82
    }

    private var studyBrainFrameSize: CGFloat {
        height < 80 ? 66 : 86
    }
}

private struct OnboardingVideoIntroPage: View {
    let copy: BrainPetOnboardingCopy

    var body: some View {
        VStack(spacing: isBrainPetIPadCompatibilityLayout ? 18 : 32) {
            Spacer(minLength: isBrainPetIPadCompatibilityLayout ? 2 : 18)

            ZStack {
                // iPhone Frame Shadow & Outline
                RoundedRectangle(cornerRadius: 44, style: .continuous)
                    .fill(Color(white: 0.08))
                    .overlay(
                        RoundedRectangle(cornerRadius: 44, style: .continuous)
                            .stroke(Color(white: 0.8), lineWidth: 3)
                    )
                    .shadow(color: Color.black.opacity(0.12), radius: 24, y: 12)

                // Video Screen
                OnboardingLoopingVideoView(videoName: "brainpet_onboarding1")
                    .clipShape(RoundedRectangle(cornerRadius: 38, style: .continuous))
                    .padding(8)

                // Dynamic Island
                VStack {
                    Capsule()
                        .fill(Color.black)
                        .frame(width: 70, height: 20)
                        .padding(.top, 10)
                    Spacer()
                }
            }
            .frame(
                width: isBrainPetIPadCompatibilityLayout ? 186 : 220,
                height: isBrainPetIPadCompatibilityLayout ? 402 : 476
            ) // ~19.5:9 scaled
            .padding(.top, isBrainPetIPadCompatibilityLayout ? 0 : 10)

            VStack(spacing: 14) {
                Text(copy.introTitle)
                    .font(.system(size: isBrainPetIPadCompatibilityLayout ? 30 : 33, weight: .black, design: .rounded))
                    .foregroundStyle(.black)
                    .multilineTextAlignment(.center)
                    .lineLimit(3)
                    .minimumScaleFactor(0.72)

                if !copy.introSubtitle.isEmpty {
                    Text(copy.introSubtitle)
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundStyle(secondaryLabelColor)
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                }
            }
            .padding(.horizontal, 28)

            Spacer(minLength: isBrainPetIPadCompatibilityLayout ? 6 : 16)
        }
    }
}

private struct OnboardingLoopingVideoView: UIViewRepresentable {
    let videoName: String

    func makeUIView(context: Context) -> UIView {
        return OnboardingLoopingPlayerUIView(videoName: videoName)
    }

    func updateUIView(_ uiView: UIView, context: Context) {}
}

private class OnboardingLoopingPlayerUIView: UIView {
    private var playerLayer = AVPlayerLayer()
    private var playerLooper: AVPlayerLooper?
    private var queuePlayer: AVQueuePlayer?

    init(videoName: String) {
        super.init(frame: .zero)
        setupPlayer(videoName: videoName)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupPlayer(videoName: String) {
        guard let url = Bundle.main.url(forResource: videoName, withExtension: "mp4") else { return }
        let playerItem = AVPlayerItem(url: url)

        let player = AVQueuePlayer(playerItem: playerItem)
        player.isMuted = true
        self.queuePlayer = player

        self.playerLooper = AVPlayerLooper(player: player, templateItem: playerItem)

        playerLayer.player = player
        playerLayer.videoGravity = .resizeAspectFill
        layer.addSublayer(playerLayer)

        player.play()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        playerLayer.frame = bounds
    }
}

private struct OnboardingIntroSignalIcon: View {
    let systemName: String

    var body: some View {
        Image(systemName: systemName)
            .font(.system(size: 19, weight: .black, design: .rounded))
            .foregroundStyle(Color(red: 0.95, green: 0.62, blue: 0.42))
            .frame(width: 48, height: 48)
            .background(
                Circle()
                    .fill(Color.white.opacity(0.82))
                    .shadow(color: Color.black.opacity(0.035), radius: 8, y: 4)
            )
    }
}

private struct OnboardingTypewriterBrainPage: View {
    let brainStage: Int
    let title: String
    let subtitle: String
    let resetToken: Int

    var body: some View {
        VStack(spacing: 24) {
            Spacer(minLength: 22)

            BrainHeroArtView(size: 330, stage: brainStage)
                .padding(.top, 4)

            VStack(spacing: 18) {
                TypewriterText(
                    text: title,
                    resetToken: "title-\(resetToken)-\(title)",
                    characterDelayNanoseconds: 50_000_000
                )
                .font(.system(size: 34, weight: .black, design: .rounded))
                .foregroundStyle(.black)
                .multilineTextAlignment(.center)
                .lineLimit(3)
                .minimumScaleFactor(0.68)
                .fixedSize(horizontal: false, vertical: true)

                TypewriterText(
                    text: subtitle,
                    resetToken: "subtitle-\(resetToken)-\(subtitle)",
                    startDelayNanoseconds: 760_000_000,
                    characterDelayNanoseconds: 37_000_000
                )
                .font(.system(size: 24, weight: .bold, design: .rounded))
                .foregroundStyle(secondaryLabelColor)
                .multilineTextAlignment(.center)
                .lineLimit(4)
                .minimumScaleFactor(0.7)
                .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, 28)

            Spacer(minLength: 12)
        }
    }
}

private struct OnboardingPetNamePage: View {
    let copy: BrainPetOnboardingCopy
    @Binding var petName: String
    @FocusState private var isFocused: Bool

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView(showsIndicators: false) {
                VStack(spacing: 22) {
                    Spacer(minLength: isFocused ? 0 : 8)

                    BrainHeroArtView(size: isFocused ? 188 : 256, stage: 2)
                        .accessibilityHidden(true)
                        .animation(.spring(response: 0.32, dampingFraction: 0.88), value: isFocused)

                    VStack(spacing: 12) {
                        Text(copy.petNameTitle)
                            .font(.system(size: isFocused ? 29 : 34, weight: .black, design: .rounded))
                            .foregroundStyle(.black)
                            .multilineTextAlignment(.center)
                            .lineLimit(2)
                            .minimumScaleFactor(0.74)

                        Text(copy.petNameSubtitle)
                            .font(.system(size: isFocused ? 16 : 19, weight: .bold, design: .rounded))
                            .foregroundStyle(secondaryLabelColor)
                            .multilineTextAlignment(.center)
                            .lineLimit(3)
                            .minimumScaleFactor(0.76)
                    }
                    .padding(.horizontal, 28)

                    VStack(alignment: .leading, spacing: 10) {
                        TextField(copy.petNamePlaceholder, text: $petName)
                            .id("petNameField")
                            .focused($isFocused)
                            .submitLabel(.done)
                            .textInputAutocapitalization(.words)
                            .autocorrectionDisabled()
                            .font(.system(size: 25, weight: .black, design: .rounded))
                            .foregroundStyle(.black)
                            .padding(.horizontal, 20)
                            .padding(.vertical, 18)
                            .background(Color.white.opacity(0.88), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 22, style: .continuous)
                                    .stroke(Color(red: 0.95, green: 0.62, blue: 0.42).opacity(isFocused ? 0.9 : 0.18), lineWidth: isFocused ? 2 : 1)
                            )
                            .shadow(color: Color.black.opacity(0.05), radius: 16, y: 8)
                            .onSubmit {
                                petName = normalizedOnboardingPetName(petName)
                                isFocused = false
                            }
                            .onChange(of: petName) { _, newValue in
                                let normalized = normalizedOnboardingPetName(newValue)
                                if normalized != newValue {
                                    petName = normalized
                                }
                            }

                        Text(copy.petNameHint)
                            .font(.system(size: 14, weight: .bold, design: .rounded))
                            .foregroundStyle(secondaryLabelColor)
                            .padding(.horizontal, 4)
                    }
                    .padding(.horizontal, 30)
                    .id("petNameInput")

                    Spacer(minLength: isFocused ? 90 : 4)
                }
                .frame(maxWidth: .infinity)
            }
            .scrollDismissesKeyboard(.interactively)
            .onChange(of: isFocused) { _, focused in
                guard focused else { return }
                withAnimation(.spring(response: 0.32, dampingFraction: 0.9)) {
                    proxy.scrollTo("petNameInput", anchor: .center)
                }
            }
        }
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) {
                isFocused = true
            }
        }
    }
}

private struct OnboardingBrainSliderPage: View {
    let copy: BrainPetOnboardingCopy
    @Binding var selectedStage: Int

    var body: some View {
        VStack(spacing: 16) {
            Spacer(minLength: 2)

            ZStack {
                ForEach(1...7, id: \.self) { stage in
                    BrainHeroArtView(size: 286, stage: stage)
                        .opacity(stage == selectedStage ? 1 : 0)
                        .scaleEffect(stage == selectedStage ? 1 : 0.92)
                        .animation(.spring(response: 0.32, dampingFraction: 0.82), value: selectedStage)
                }
            }
            .frame(width: 296, height: 296)

            Text(copy.sliderTitle)
                .font(.system(size: 35, weight: .black, design: .rounded))
                .foregroundStyle(.black)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(0.76)
                .padding(.horizontal, 24)

            VStack(spacing: 14) {
                Text(stageName)
                    .font(.system(size: 18, weight: .black, design: .rounded))
                    .foregroundStyle(stageTint)
                    .frame(height: 22)

                Slider(
                    value: Binding(
                        get: { Double(selectedStage) },
                        set: { newValue in
                            withAnimation(.spring(response: 0.28, dampingFraction: 0.84)) {
                                selectedStage = min(max(Int(newValue.rounded()), 1), 7)
                            }
                        }
                    ),
                    in: 1...7,
                    step: 1
                )
                .tint(stageTint)

                HStack {
                    Text(copy.sliderHealthy)
                        .foregroundStyle(Color(red: 0.36, green: 0.72, blue: 0.39))

                    Spacer()

                    Text(copy.sliderFullRot)
                        .foregroundStyle(Color(red: 0.91, green: 0.31, blue: 0.31))
                }
                .font(.system(size: 15, weight: .black, design: .rounded))
            }
            .padding(.horizontal, 22)
            .padding(.vertical, 16)
            .brainLockGlassSurface(
                in: RoundedRectangle(cornerRadius: 24, style: .continuous),
                tint: stageTint,
                fallbackFill: Color.white.opacity(0.74),
                fallbackMaterialOpacity: 0.52,
                strokeOpacity: 0.52,
                shadowOpacity: 0.045,
                shadowRadius: 14,
                shadowY: 7
            )
            .padding(.horizontal, 30)

            Spacer(minLength: 2)
        }
    }

    private var stageName: String {
        switch selectedStage {
        case 1:
            return copy.stage1Name
        case 2:
            return copy.stage2Name
        case 3:
            return copy.stage3Name
        case 4:
            return copy.stage4Name
        case 5:
            return copy.stage5Name
        case 6:
            return copy.stage6Name
        default:
            return copy.stage7Name
        }
    }

    private var stageTint: Color {
        switch selectedStage {
        case 1, 2:
            return Color(red: 0.42, green: 0.76, blue: 0.46)
        case 3:
            return Color(red: 0.95, green: 0.78, blue: 0.23)
        case 4:
            return Color(red: 0.96, green: 0.60, blue: 0.30)
        default:
            return Color(red: 0.88, green: 0.36, blue: 0.34)
        }
    }
}

private struct OnboardingPersonalizeIntroPage: View {
    let copy: BrainPetOnboardingCopy
    let namespace: Namespace.ID

    var body: some View {
        VStack(spacing: 26) {
            Spacer(minLength: 36)

            StudyBrainArtView(size: 292)
                .matchedGeometryEffect(id: "study-brain", in: namespace)
                .padding(.top, 10)

            VStack(spacing: 14) {
                Text(copy.personalizeTitle)
                    .font(.system(size: 38, weight: .black, design: .rounded))
                    .foregroundStyle(.black)
                    .multilineTextAlignment(.center)
                    .lineLimit(3)
                    .minimumScaleFactor(0.72)

                Text(copy.personalizeSubtitle)
                    .font(.system(size: 25, weight: .bold, design: .rounded))
                    .foregroundStyle(secondaryLabelColor)
                    .multilineTextAlignment(.center)
                    .lineLimit(3)
                    .minimumScaleFactor(0.72)
            }
            .padding(.horizontal, 28)

            Spacer(minLength: 18)
        }
    }
}

private struct OnboardingQuestionPage: View {
    let title: String
    let choices: [OnboardingChoice]
    @Binding var selectedChoiceID: String
    let copy: BrainPetOnboardingCopy
    var allowsMultipleSelection: Bool = true
    var isScrollable: Bool = false

    var body: some View {
        Group {
            if isScrollable {
                ScrollView(showsIndicators: false) {
                    questionContent
                        .padding(.bottom, 34)
                }
            } else {
                questionContent
            }
        }
        .onAppear(perform: normalizeSelectionIfNeeded)
    }

    private var questionContent: some View {
        VStack(spacing: 14) {
            Color.clear
                .frame(height: isScrollable ? 16 : 30)

            Text(title)
                .font(.system(size: 27, weight: .black, design: .rounded))
                .foregroundStyle(.black)
                .multilineTextAlignment(.center)
                .lineLimit(3)
                .minimumScaleFactor(0.7)
                .padding(.horizontal, 22)
                .padding(.bottom, 8)

            OnboardingChoiceList(
                choices: choices,
                selectedChoiceID: $selectedChoiceID,
                copy: copy,
                allowsMultipleSelection: allowsMultipleSelection
            )
            .padding(.horizontal, 24)

            Spacer(minLength: isScrollable ? 22 : 8)
        }
        .padding(.top, 4)
    }

    private func normalizeSelectionIfNeeded() {
        guard !allowsMultipleSelection else { return }

        let validIDs = Set(choices.map(\.id))
        let selectedIDs = selectedChoiceID
            .split(separator: ",")
            .map(String.init)

        if let firstValidID = selectedIDs.first(where: { validIDs.contains($0) }) {
            selectedChoiceID = firstValidID
        } else if !selectedChoiceID.isEmpty {
            selectedChoiceID = ""
        }
    }
}

private struct StudyBrainArtView: View {
    let size: CGFloat

    var body: some View {
        if let uiImage = UIImage(named: "StudyBrain") ?? UIImage(named: "BrainStage2") {
            Image(uiImage: uiImage)
                .resizable()
                .scaledToFit()
                .frame(width: size, height: size)
                .shadow(color: Color.black.opacity(0.07), radius: 9, y: 4)
                .accessibilityHidden(true)
        } else {
            BrainHeroArtView(size: size, stage: 2)
                .accessibilityHidden(true)
        }
    }
}

private struct OnboardingChoice: Identifiable {
    let id: String
    let emoji: String
    let title: KeyPath<BrainPetOnboardingCopy, String>

    static let discoverySourceChoices = [
        OnboardingChoice(id: "app_store", emoji: "🛍️", title: \.sourceAppStore),
        OnboardingChoice(id: "instagram", emoji: "📷", title: \.sourceInstagram),
        OnboardingChoice(id: "tiktok", emoji: "🎵", title: \.sourceTikTok),
        OnboardingChoice(id: "youtube", emoji: "▶️", title: \.sourceYouTube),
        OnboardingChoice(id: "threads", emoji: "🧵", title: \.sourceThreads),
        OnboardingChoice(id: "google", emoji: "🔎", title: \.sourceGoogle),
        OnboardingChoice(id: "x", emoji: "𝕏", title: \.sourceX),
        OnboardingChoice(id: "other", emoji: "✨", title: \.sourceOther)
    ]

    static let goalChoices = [
        OnboardingChoice(id: "focus", emoji: "🧘", title: \.goalImproveFocus),
        OnboardingChoice(id: "scrolling", emoji: "😵‍💫", title: \.goalReduceScrolling),
        OnboardingChoice(id: "sleep", emoji: "🌙", title: \.goalSleepBetter),
        OnboardingChoice(id: "present", emoji: "✨", title: \.goalBePresent),
        OnboardingChoice(id: "productive", emoji: "💪", title: \.goalBeProductive),
        OnboardingChoice(id: "curious", emoji: "👀", title: \.goalJustCurious)
    ]

    static let impactChoices = [
        OnboardingChoice(id: "focus_loss", emoji: "🤯", title: \.impactFocusLoss),
        OnboardingChoice(id: "overstimulated", emoji: "😮‍💨", title: \.impactOverstimulated),
        OnboardingChoice(id: "bad_sleep", emoji: "😴", title: \.impactBadSleep),
        OnboardingChoice(id: "productivity_loss", emoji: "📉", title: \.impactProductivityLoss),
        OnboardingChoice(id: "fried", emoji: "🔍", title: \.impactFried),
        OnboardingChoice(id: "relationships", emoji: "👥", title: \.impactRelationships)
    ]

    static let personaChoices = [
        OnboardingChoice(id: "creator", emoji: "🤠", title: \.personaCreator),
        OnboardingChoice(id: "knowledge", emoji: "🤓", title: \.personaKnowledgeWorker),
        OnboardingChoice(id: "founder", emoji: "🤑", title: \.personaFounder),
        OnboardingChoice(id: "athlete", emoji: "🏃", title: \.personaAthlete),
        OnboardingChoice(id: "student", emoji: "🔍", title: \.personaStudent),
        OnboardingChoice(id: "better_life", emoji: "👥", title: \.personaBetterLife)
    ]

    static let vulnerableTimeChoices = [
        OnboardingChoice(id: "morning", emoji: "🌅", title: \.timeMorning),
        OnboardingChoice(id: "daytime", emoji: "☁️", title: \.timeDaytime),
        OnboardingChoice(id: "evening", emoji: "🌆", title: \.timeEvening),
        OnboardingChoice(id: "all_day", emoji: "🌚", title: \.timeAllDay),
        OnboardingChoice(id: "not_sure", emoji: "❓", title: \.timeNotSure)
    ]

    static let triedBeforeChoices = [
        OnboardingChoice(id: "yes_did_not_stick", emoji: "👍", title: \.triedDidNotStick),
        OnboardingChoice(id: "yes_briefly_worked", emoji: "👍", title: \.triedBrieflyWorked),
        OnboardingChoice(id: "first_time", emoji: "🙏", title: \.triedFirstTime)
    ]

    static let ageChoices = [
        OnboardingChoice(id: "under_18", emoji: "", title: \.ageUnder18),
        OnboardingChoice(id: "18_24", emoji: "", title: \.age18To24),
        OnboardingChoice(id: "25_34", emoji: "", title: \.age25To34),
        OnboardingChoice(id: "35_44", emoji: "", title: \.age35To44),
        OnboardingChoice(id: "45_54", emoji: "", title: \.age45To54),
        OnboardingChoice(id: "55_plus", emoji: "", title: \.age55Plus)
    ]
}

private struct OnboardingChoiceList: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let choices: [OnboardingChoice]
    @Binding var selectedChoiceID: String
    let copy: BrainPetOnboardingCopy
    let allowsMultipleSelection: Bool
    @State private var visibleChoiceIDs: Set<String> = []

    var body: some View {
        VStack(spacing: 13) {
            ForEach(choices) { choice in
                Button {
                    select(choice)
                } label: {
                    OnboardingChoiceRow(
                        emoji: choice.emoji,
                        title: copy[keyPath: choice.title],
                        isSelected: selectedChoiceIDs.contains(choice.id)
                    )
                }
                .buttonStyle(.plain)
                .opacity(visibleChoiceIDs.contains(choice.id) ? 1 : 0)
                .offset(y: visibleChoiceIDs.contains(choice.id) ? 0 : 12)
                .accessibilityAddTraits(selectedChoiceIDs.contains(choice.id) ? .isSelected : [])
            }
        }
        .task(id: choices.map(\.id).joined(separator: "-")) {
            await revealChoices()
        }
    }

    private func select(_ choice: OnboardingChoice) {
        withAnimation(reduceMotion ? .easeInOut(duration: 0.12) : .spring(response: 0.24, dampingFraction: 0.82)) {
            guard allowsMultipleSelection else {
                selectedChoiceID = choice.id
                return
            }

            var selectedIDs = selectedChoiceIDs

            if selectedIDs.contains(choice.id) {
                selectedIDs.remove(choice.id)
            } else {
                selectedIDs.insert(choice.id)
            }

            selectedChoiceID = selectedIDs.sorted().joined(separator: ",")
        }
    }

    private var selectedChoiceIDs: Set<String> {
        let ids = selectedChoiceID
            .split(separator: ",")
            .map(String.init)

        guard allowsMultipleSelection else {
            return Set(ids.prefix(1))
        }

        return Set(ids)
    }

    private func revealChoices() async {
        await MainActor.run {
            visibleChoiceIDs = []
        }

        if reduceMotion {
            await MainActor.run {
                visibleChoiceIDs = Set(choices.map(\.id))
            }
            return
        }

        for choice in choices {
            try? await Task.sleep(nanoseconds: 92_000_000)
            guard !Task.isCancelled else { return }

            await MainActor.run {
                withAnimation(.spring(response: 0.28, dampingFraction: 0.82)) {
                    _ = visibleChoiceIDs.insert(choice.id)
                }
            }
        }
    }
}

private struct OnboardingChoiceRow: View {
    let emoji: String
    let title: String
    let isSelected: Bool

    var body: some View {
        HStack(spacing: 18) {
            if !emoji.isEmpty {
                Text(emoji)
                    .font(.system(size: 23))
                    .frame(width: 36)
            }

            Text(title)
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundStyle(.black)
                .lineLimit(2)
                .minimumScaleFactor(0.74)

            Spacer(minLength: 8)
        }
        .padding(.horizontal, emoji.isEmpty ? 26 : 18)
        .frame(minHeight: 56)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(isSelected ? Color(red: 0.96, green: 0.62, blue: 0.42).opacity(0.16) : Color.white.opacity(0.24))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(
                    isSelected ? Color(red: 0.95, green: 0.62, blue: 0.42) : Color.black.opacity(0.14),
                    lineWidth: isSelected ? 2.5 : 2
                )
        )
        .contentShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}

private struct OnboardingFactsPage: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let copy: BrainPetOnboardingCopy
    @State private var visibleFactIDs: Set<Int> = []

    private let facts = [
        OnboardingFact(id: 1, emoji: "⏰", text: \.factMinutesBecomeHours),
        OnboardingFact(id: 2, emoji: "📱", text: \.factPhoneChecksLoop),
        OnboardingFact(id: 3, emoji: "🧠", text: \.factScrollingDrains),
        OnboardingFact(id: 4, emoji: "👁️", text: \.factFrictionHelps)
    ]

    var body: some View {
        VStack(spacing: 14) {
            Spacer(minLength: 16)

            Text(copy.factsTitle)
                .font(.system(size: 31, weight: .black, design: .rounded))
                .foregroundStyle(.black)
                .multilineTextAlignment(.center)
                .padding(.bottom, 4)

            VStack(spacing: 10) {
                ForEach(facts) { fact in
                    OnboardingFactRow(
                        emoji: fact.emoji,
                        text: copy[keyPath: fact.text],
                        tint: fact.tint
                    )
                    .opacity(visibleFactIDs.contains(fact.id) ? 1 : 0)
                    .offset(y: visibleFactIDs.contains(fact.id) ? 0 : 12)
                }
            }
            .padding(.horizontal, 28)

            Spacer(minLength: 20)
        }
        .task {
            await revealFacts()
        }
    }

    private func revealFacts() async {
        await MainActor.run {
            visibleFactIDs = []
        }

        if reduceMotion {
            await MainActor.run {
                visibleFactIDs = Set(facts.map(\.id))
            }
            return
        }

        for fact in facts {
            try? await Task.sleep(nanoseconds: 140_000_000)
            guard !Task.isCancelled else { return }

            await MainActor.run {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.84)) {
                    _ = visibleFactIDs.insert(fact.id)
                }
            }
        }
    }
}

private struct OnboardingFact: Identifiable {
    let id: Int
    let emoji: String
    let text: KeyPath<BrainPetOnboardingCopy, String>

    var tint: Color {
        switch id {
        case 1:
            return Color(red: 0.98, green: 0.46, blue: 0.30)
        case 2:
            return Color(red: 0.35, green: 0.56, blue: 0.95)
        case 3:
            return Color(red: 0.86, green: 0.40, blue: 0.78)
        default:
            return Color(red: 0.95, green: 0.67, blue: 0.25)
        }
    }
}

private struct OnboardingFactRow: View {
    let emoji: String
    let text: String
    let tint: Color

    var body: some View {
        HStack(spacing: 13) {
            ZStack {
                Circle()
                    .fill(tint.opacity(0.14))

                Text(emoji)
                    .font(.system(size: 27))
            }
            .frame(width: 52, height: 52)

            Text(text)
                .font(.system(size: 17, weight: .black, design: .rounded))
                .foregroundStyle(.black.opacity(0.86))
                .lineLimit(3)
                .minimumScaleFactor(0.74)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, 15)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(0.86),
                            tint.opacity(0.10)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        )
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(0.92),
                            tint.opacity(0.18)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        )
        .shadow(color: tint.opacity(0.10), radius: 16, y: 8)
        .shadow(color: Color.black.opacity(0.035), radius: 12, y: 4)
    }
}

private struct OnboardingDailyScreenTimePage: View {
    let copy: BrainPetOnboardingCopy
    @Binding var dailyScreenHours: Double

    var body: some View {
        VStack(spacing: 22) {
            Spacer(minLength: 18)

            VStack(spacing: 18) {
                Text(copy.dailyScreenTimeTitle)
                    .font(.system(size: 29, weight: .black, design: .rounded))
                    .foregroundStyle(.black)
                    .multilineTextAlignment(.center)
                    .lineLimit(3)
                    .minimumScaleFactor(0.68)

                Text(copy.dailyScreenTimeSubtitle)
                    .font(.system(size: 19, weight: .bold, design: .rounded))
                    .foregroundStyle(secondaryLabelColor)
                    .multilineTextAlignment(.center)

                Text(copy.dailyHoursValue(dailyScreenHours))
                    .font(.system(size: 54, weight: .black, design: .rounded))
                    .foregroundStyle(.black)
                    .contentTransition(.numericText())
            }
            .padding(.horizontal, 28)

            VStack(spacing: 14) {
                Slider(value: $dailyScreenHours, in: 0...12, step: 0.5)
                    .tint(Color(red: 1.0, green: 0.52, blue: 0.16))

                HStack {
                    Text(copy.dailyMinimumLabel)
                    Spacer()
                    Text(copy.dailyMaximumLabel)
                }
                .font(.system(size: 16, weight: .bold, design: .rounded))
                .foregroundStyle(secondaryLabelColor)
            }
            .padding(.horizontal, 34)

            Text(copy.dailyScreenTimeWarning)
                .font(.system(size: 21, weight: .black, design: .rounded))
                .foregroundStyle(Color(red: 1.0, green: 0.52, blue: 0.16))
                .multilineTextAlignment(.center)
                .lineLimit(3)
                .minimumScaleFactor(0.72)
                .padding(.horizontal, 34)
                .padding(.top, 10)

            Spacer(minLength: 20)
        }
    }
}

private struct OnboardingAnalysisLoadingPage: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let copy: BrainPetOnboardingCopy
    let onComplete: () -> Void

    @State private var visibleStepCount = 0
    @State private var completedStepCount = 0
    @State private var stepProgress = [0.0, 0.0, 0.0]

    private var steps: [KeyPath<BrainPetOnboardingCopy, String>] {
        [
            \.analysisHabits,
            \.analysisProfile,
            \.analysisInsights
        ]
    }

    var body: some View {
        VStack(spacing: 34) {
            Spacer(minLength: 86)

            ZStack {
                Circle()
                    .fill(Color(red: 0.95, green: 0.62, blue: 0.42).opacity(0.10))
                    .frame(width: 186, height: 186)

                Image("BrainHero")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 138, height: 138)
                    .scaleEffect(completedStepCount == steps.count ? 1.04 : 0.96)
                    .animation(reduceMotion ? nil : .easeInOut(duration: 0.55).repeatForever(autoreverses: true), value: completedStepCount)
            }
            .accessibilityHidden(true)

            VStack(spacing: 26) {
                ForEach(steps.indices, id: \.self) { index in
                    if visibleStepCount > index {
                        OnboardingAnalysisStepRow(
                            title: copy[keyPath: steps[index]],
                            isComplete: completedStepCount > index,
                            index: index,
                            progress: stepProgress[index]
                        )
                        .transition(reduceMotion ? .opacity : .move(edge: .bottom).combined(with: .opacity))
                    }
                }
            }
            .padding(.horizontal, 38)

            Spacer(minLength: 40)
        }
        .task {
            await runAnalysisSequence()
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(copy.analysisAccessibilityLabel)
    }

    private func runAnalysisSequence() async {
        await MainActor.run {
            visibleStepCount = 0
            completedStepCount = 0
            stepProgress = Array(repeating: 0, count: steps.count)
        }

        if reduceMotion {
            await MainActor.run {
                visibleStepCount = steps.count
                completedStepCount = steps.count
                stepProgress = Array(repeating: 1, count: steps.count)
            }

            try? await Task.sleep(nanoseconds: 650_000_000)
            guard !Task.isCancelled else { return }

            await MainActor.run {
                onComplete()
            }
            return
        }

        for index in steps.indices {
            try? await Task.sleep(nanoseconds: index == 0 ? 180_000_000 : 420_000_000)
            guard !Task.isCancelled else { return }

            await MainActor.run {
                withAnimation(.spring(response: 0.34, dampingFraction: 0.82)) {
                    visibleStepCount = index + 1
                }
            }

            try? await Task.sleep(nanoseconds: 90_000_000)
            guard !Task.isCancelled else { return }

            await MainActor.run {
                withAnimation(.linear(duration: 0.95)) {
                    var nextProgress = stepProgress
                    nextProgress[index] = 1
                    stepProgress = nextProgress
                }
            }

            try? await Task.sleep(nanoseconds: 990_000_000)
            guard !Task.isCancelled else { return }

            await MainActor.run {
                withAnimation(.easeInOut(duration: 0.34)) {
                    completedStepCount = index + 1
                }
            }
        }

        try? await Task.sleep(nanoseconds: 420_000_000)
        guard !Task.isCancelled else { return }

        await MainActor.run {
            onComplete()
        }
    }
}

private struct OnboardingAnalysisStepRow: View {
    let title: String
    let isComplete: Bool
    let index: Int
    let progress: Double

    var body: some View {
        VStack(alignment: .leading, spacing: 11) {
            HStack(spacing: 10) {
                ZStack {
                    Circle()
                        .fill(isComplete ? Color(red: 0.45, green: 0.74, blue: 0.41) : Color(red: 0.95, green: 0.62, blue: 0.42))
                        .frame(width: 22, height: 22)

                    Image(systemName: isComplete ? "checkmark" : "\(index + 1).circle.fill")
                        .font(.system(size: isComplete ? 11 : 15, weight: .black))
                        .foregroundStyle(.white)
                }

                Text(title)
                    .font(.system(size: 20, weight: .black, design: .rounded))
                    .foregroundStyle(.black.opacity(0.88))
                    .lineLimit(2)
                    .minimumScaleFactor(0.76)
            }

            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule(style: .continuous)
                        .fill(Color.black.opacity(0.07))

                    Capsule(style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color(red: 0.95, green: 0.62, blue: 0.42),
                                    Color(red: 0.98, green: 0.42, blue: 0.30)
                                ],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: proxy.size.width * max(0, min(progress, 1)))
                        .animation(.linear(duration: 0.95), value: progress)
                }
            }
            .frame(height: 10)
        }
        .padding(.vertical, 4)
    }
}

private struct OnboardingAttentionProfilePage: View {
    let copy: BrainPetOnboardingCopy
    let profile: BrainPetAttentionProfile

    @State private var animateBars = false

    var body: some View {
        VStack(spacing: 28) {
            Spacer(minLength: 72)

            VStack(spacing: 16) {
                Text(copy.profilePrefix)
                    .font(.system(size: 24, weight: .black, design: .rounded))
                    .foregroundStyle(secondaryLabelColor)
                    .multilineTextAlignment(.center)

                Text(copy.profileTitle(for: profile.kind))
                    .font(.system(size: 34, weight: .black, design: .rounded))
                    .foregroundStyle(.black)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .minimumScaleFactor(0.66)
            }
            .padding(.horizontal, 24)

            HStack(spacing: 18) {
                OnboardingProfileBrainCard(stage: profile.brainStage)
                    .accessibilityHidden(true)

                Text(copy.profileDescription(for: profile.kind))
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundStyle(.black.opacity(0.64))
                    .multilineTextAlignment(.leading)
                    .lineLimit(5)
                    .minimumScaleFactor(0.72)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.horizontal, 24)

            VStack(spacing: 28) {
                OnboardingProfileMeter(
                    title: copy.profileCheckFrequency,
                    valueText: copy.profilePercent(profile.checkFrequency),
                    leadingLabel: copy.profileLow,
                    trailingLabel: copy.profileHigh,
                    progress: animateBars ? profile.checkFrequency : 0,
                    colors: [
                        Color(red: 0.98, green: 0.56, blue: 0.22),
                        Color(red: 0.94, green: 0.25, blue: 0.26)
                    ]
                )

                OnboardingProfileMeter(
                    title: copy.profileVulnerability,
                    valueText: copy.profilePercent(profile.vulnerability),
                    leadingLabel: copy.profileMornings,
                    trailingLabel: copy.profileEvenings,
                    progress: animateBars ? profile.vulnerability : 0,
                    colors: [
                        Color(red: 0.48, green: 0.76, blue: 0.45),
                        Color(red: 0.98, green: 0.78, blue: 0.22)
                    ]
                )
            }
            .padding(.horizontal, 30)
            .padding(.top, 8)

            Spacer(minLength: 22)
        }
        .task {
            animateBars = false

            try? await Task.sleep(nanoseconds: 260_000_000)
            guard !Task.isCancelled else { return }

            withAnimation(.spring(response: 0.55, dampingFraction: 0.86)) {
                animateBars = true
            }
        }
    }
}

private struct OnboardingProfileBrainCard: View {
    let stage: Int

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 34, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(0.96),
                            Color(red: 1.0, green: 0.93, blue: 0.84).opacity(0.74)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .shadow(color: Color(red: 0.72, green: 0.42, blue: 0.20).opacity(0.16), radius: 20, y: 10)

            RoundedRectangle(cornerRadius: 34, style: .continuous)
                .stroke(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(0.95),
                            Color(red: 0.95, green: 0.62, blue: 0.42).opacity(0.42)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 2
                )

            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            Color(red: 1.0, green: 0.78, blue: 0.46).opacity(0.26),
                            Color(red: 0.95, green: 0.62, blue: 0.42).opacity(0.04)
                        ],
                        center: .center,
                        startRadius: 20,
                        endRadius: 88
                    )
                )
                .frame(width: 142, height: 142)
                .blur(radius: 2)

            BrainHeroArtView(size: 150, stage: stage)
                .shadow(color: Color.black.opacity(0.10), radius: 12, y: 7)

            Circle()
                .stroke(Color.white.opacity(0.80), lineWidth: 1.5)
                .frame(width: 138, height: 138)
        }
        .frame(width: 166, height: 166)
        .rotationEffect(.degrees(-7))
    }
}

private struct OnboardingProfileMeter: View {
    let title: String
    let valueText: String
    let leadingLabel: String
    let trailingLabel: String
    let progress: Double
    let colors: [Color]

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(title)
                    .font(.system(size: 18, weight: .black, design: .rounded))
                    .foregroundStyle(.black)

                Spacer()

                Text(valueText)
                    .font(.system(size: 15, weight: .black, design: .rounded))
                    .foregroundStyle(secondaryLabelColor)
            }

            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule(style: .continuous)
                        .fill(Color.black.opacity(0.07))

                    Capsule(style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: colors,
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: proxy.size.width * max(0, min(progress, 1)))
                }
            }
            .frame(height: 26)

            HStack {
                Text(leadingLabel)
                Spacer()
                Text(trailingLabel)
            }
            .font(.system(size: 16, weight: .bold, design: .rounded))
            .foregroundStyle(secondaryLabelColor)
        }
    }
}

private struct BrainPetLifeProjection {
    let assumedAge: Int
    let lifeExpectancy: Int
    let yearlyPhoneDays: Int
    let projectedPhoneYears: Int
    let regainedYears: Int

    init(ageRangeID: String, dailyScreenHours: Double, profileKind: BrainPetAttentionProfileKind) {
        let assumedAge = Self.assumedAge(for: ageRangeID)
        let lifeExpectancy = 80
        let remainingYears = max(lifeExpectancy - assumedAge, 1)
        let boundedHours = min(max(dailyScreenHours, 0), 16)
        let yearlyPhoneDays = max(1, Int(((boundedHours * 365) / 24).rounded()))
        let projectedPhoneYears = min(
            max(1, Int(((boundedHours / 16) * Double(remainingYears)).rounded())),
            max(remainingYears - 1, 1)
        )
        let recoveryRate = Self.recoveryRate(for: profileKind)
        let regainedYears = min(
            max(1, Int((Double(projectedPhoneYears) * recoveryRate).rounded())),
            max(projectedPhoneYears - 1, 1)
        )

        self.assumedAge = assumedAge
        self.lifeExpectancy = lifeExpectancy
        self.yearlyPhoneDays = yearlyPhoneDays
        self.projectedPhoneYears = projectedPhoneYears
        self.regainedYears = regainedYears
    }

    private static func assumedAge(for ageRangeID: String) -> Int {
        switch ageRangeID {
        case "under_18":
            return 16
        case "18_24":
            return 21
        case "35_44":
            return 40
        case "45_54":
            return 50
        case "55_plus":
            return 58
        default:
            return 30
        }
    }

    private static func recoveryRate(for kind: BrainPetAttentionProfileKind) -> Double {
        switch kind {
        case .compulsiveChecker:
            return 0.16
        case .nightDrifter:
            return 0.14
        case .focusLeaker:
            return 0.18
        case .overstimulatedBrain:
            return 0.20
        }
    }
}

private struct OnboardingOofStoryPage: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let copy: BrainPetOnboardingCopy
    let onNext: () -> Void

    @State private var isDropped = false

    var body: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 190)

            Text("OOF")
                .font(.system(size: 96, weight: .black, design: .rounded))
                .foregroundStyle(
                    LinearGradient(
                        colors: [
                            Color(red: 0.96, green: 0.22, blue: 0.24),
                            Color(red: 1.00, green: 0.57, blue: 0.18)
                        ],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .scaleEffect(isDropped ? 1 : 2.4)
                .opacity(isDropped ? 1 : 0)
                .rotationEffect(.degrees(isDropped ? 0 : -8))
                .shadow(color: Color(red: 0.96, green: 0.22, blue: 0.24).opacity(0.16), radius: isDropped ? 18 : 2, y: 10)
                .accessibilityLabel(copy.oofAccessibilityLabel)

            TypewriterText(
                text: copy.oofBadNewsSubtitle,
                resetToken: "oof-\(copy.oofBadNewsSubtitle)",
                startDelayNanoseconds: 420_000_000,
                characterDelayNanoseconds: 44_000_000
            )
            .font(.system(size: 30, weight: .black, design: .rounded))
            .foregroundStyle(.black)
            .multilineTextAlignment(.center)
            .lineLimit(3)
            .minimumScaleFactor(0.72)
            .frame(maxWidth: .infinity, alignment: .center)
            .padding(.horizontal, 50)
            .padding(.top, 72)

            Spacer()

            if !isBrainPetIPadCompatibilityLayout {
                OnboardingInlineSkipButton(title: copy.nextTitle, action: onNext)
                    .padding(.bottom, 18)
            }
        }
        .task {
            isDropped = false
            guard !reduceMotion else {
                isDropped = true
                return
            }

            try? await Task.sleep(nanoseconds: 170_000_000)
            guard !Task.isCancelled else { return }

            withAnimation(.interpolatingSpring(stiffness: 330, damping: 13)) {
                isDropped = true
            }
        }
    }
}

private struct OnboardingYearDaysStoryPage: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let copy: BrainPetOnboardingCopy
    let projection: BrainPetLifeProjection
    let onNext: () -> Void

    @State private var displayedDays = 0
    @State private var hasAppeared = false

    var body: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 230)

            VStack(spacing: 18) {
                Text(copy.yearlyDaysPrefix)
                    .font(.system(size: 32, weight: .black, design: .rounded))
                    .foregroundStyle(.black)
                    .multilineTextAlignment(.center)

                Text(copy.yearlyDaysValue(displayedDays))
                    .font(.system(size: 76, weight: .black, design: .rounded))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [
                                Color(red: 0.96, green: 0.22, blue: 0.24),
                                Color(red: 1.00, green: 0.62, blue: 0.18)
                            ],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .contentTransition(.numericText())
                    .scaleEffect(hasAppeared ? 1 : 0.92)

                Text(copy.yearlyDaysSuffix)
                    .font(.system(size: 33, weight: .black, design: .rounded))
                    .foregroundStyle(.black)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .minimumScaleFactor(0.72)
            }
            .padding(.horizontal, 28)

            Spacer()

            if !isBrainPetIPadCompatibilityLayout {
                OnboardingInlineSkipButton(title: copy.nextTitle, action: onNext)
                    .padding(.bottom, 18)
            }
        }
        .task(id: projection.yearlyPhoneDays) {
            await animateDays()
        }
    }

    private func animateDays() async {
        displayedDays = 0
        hasAppeared = false

        if reduceMotion {
            displayedDays = projection.yearlyPhoneDays
            hasAppeared = true
            return
        }

        try? await Task.sleep(nanoseconds: 180_000_000)
        guard !Task.isCancelled else { return }

        await MainActor.run {
            withAnimation(.spring(response: 0.36, dampingFraction: 0.75)) {
                hasAppeared = true
            }
        }

        let target = projection.yearlyPhoneDays
        let steps = min(max(target, 18), 90)

        for step in 1...steps {
            guard !Task.isCancelled else { return }
            try? await Task.sleep(nanoseconds: 12_000_000)
            let next = Int((Double(step) / Double(steps) * Double(target)).rounded())

            await MainActor.run {
                withAnimation(.linear(duration: 0.03)) {
                    displayedDays = min(max(next, displayedDays), target)
                }
            }
        }
    }
}

private struct OnboardingRotProjectionPage: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let copy: BrainPetOnboardingCopy
    let projection: BrainPetLifeProjection
    let onNext: () -> Void

    @State private var showBrain = false

    var body: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 126)

            VStack(spacing: 18) {
                Text(copy.lifeRotProjectionPrefix)
                    .font(.system(size: 32, weight: .black, design: .rounded))
                    .foregroundStyle(.black)
                    .multilineTextAlignment(.center)

                Text(copy.yearsValue(projection.projectedPhoneYears))
                    .font(.system(size: 74, weight: .black, design: .rounded))
                    .foregroundStyle(Color(red: 1.0, green: 0.22, blue: 0.25))
                    .contentTransition(.numericText())

                Text(copy.lifeRotProjectionSuffix)
                    .font(.system(size: 30, weight: .black, design: .rounded))
                    .foregroundStyle(.black)
                    .multilineTextAlignment(.center)
                    .lineLimit(3)
                    .minimumScaleFactor(0.72)
            }
            .padding(.horizontal, 30)

            BrainHeroArtView(size: 286, stage: 7)
                .opacity(showBrain ? 1 : 0)
                .scaleEffect(showBrain ? 1 : 0.88)
                .offset(y: showBrain ? 0 : 16)
                .padding(.top, 62)

            Spacer()

            Text(copy.projectionFootnote)
                .font(.system(size: 16, weight: .bold, design: .rounded))
                .foregroundStyle(secondaryLabelColor)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 28)
                .padding(.bottom, 20)

            if !isBrainPetIPadCompatibilityLayout {
                OnboardingInlinePrimaryButton(title: copy.nextTitle, action: onNext)
                    .padding(.horizontal, 24)
                    .padding(.bottom, 18)
            }
        }
        .task {
            showBrain = false
            try? await Task.sleep(nanoseconds: reduceMotion ? 0 : 260_000_000)
            guard !Task.isCancelled else { return }

            withAnimation(reduceMotion ? .easeInOut(duration: 0.01) : .spring(response: 0.48, dampingFraction: 0.78)) {
                showBrain = true
            }
        }
    }
}

private struct OnboardingMeaningPage: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let copy: BrainPetOnboardingCopy
    let projection: BrainPetLifeProjection
    let onNext: () -> Void

    @State private var isVisible = false

    var body: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 250)

            (
                Text(copy.meaningPrefix)
                    .foregroundStyle(.black)
                + Text(copy.yearsValue(projection.projectedPhoneYears))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [
                                Color(red: 0.96, green: 0.22, blue: 0.24),
                                Color(red: 1.00, green: 0.60, blue: 0.20)
                            ],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                + Text(copy.meaningSuffix)
                    .foregroundStyle(.black)
            )
            .font(.system(size: 35, weight: .black, design: .rounded))
            .multilineTextAlignment(.center)
            .lineLimit(5)
            .minimumScaleFactor(0.68)
            .padding(.horizontal, 28)
            .opacity(isVisible ? 1 : 0)
            .scaleEffect(isVisible ? 1 : 0.94)

            Spacer()

            if !isBrainPetIPadCompatibilityLayout {
                OnboardingInlineSkipButton(title: copy.nextTitle, action: onNext)
                    .padding(.bottom, 18)
            }
        }
        .task {
            isVisible = false
            try? await Task.sleep(nanoseconds: reduceMotion ? 0 : 140_000_000)
            guard !Task.isCancelled else { return }

            withAnimation(reduceMotion ? .easeInOut(duration: 0.01) : .spring(response: 0.34, dampingFraction: 0.78)) {
                isVisible = true
            }
        }
    }
}

private enum OnboardingLifeMapMode {
    case current
    case remaining
    case phoneSpent
    case saving
    case savedFinal
}

private struct OnboardingLifeMapPage: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let copy: BrainPetOnboardingCopy
    let projection: BrainPetLifeProjection
    let onNext: () -> Void

    @State private var visibleBaseDots = 0
    @State private var visibleGreenDots = 0
    @State private var visibleRedDots = 0
    @State private var visibleSavedDots = 0
    @State private var greenOpacity = 1.0
    @State private var titleVisible = false
    @State private var skipButtonVisible = false
    @State private var finalButtonVisible = false
    @State private var finalWordIndex = 0
    @State private var phase: OnboardingLifeMapMode = .current

    private let totalDots = 80
    private var dotSize: CGFloat {
        isBrainPetIPadCompatibilityLayout ? 15 : 18
    }

    private var dotGridSpacing: CGFloat {
        isBrainPetIPadCompatibilityLayout ? 10 : 14
    }

    private var columns: [GridItem] {
        Array(repeating: GridItem(.fixed(isBrainPetIPadCompatibilityLayout ? 19 : 22), spacing: dotGridSpacing), count: 8)
    }

    private var savedYears: Int { max(min(projection.regainedYears, projection.projectedPhoneYears), 1) }
    private var savedColumns: [GridItem] {
        Array(
            repeating: GridItem(.fixed(isBrainPetIPadCompatibilityLayout ? 19 : 23), spacing: isBrainPetIPadCompatibilityLayout ? 10 : 16),
            count: min(max(savedYears, 1), 8)
        )
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            Group {
                if phase == .savedFinal {
                    savedFinalContent
                        .transition(.scale(scale: 0.96).combined(with: .opacity))
                } else {
                    lifeMapContent
                        .transition(.opacity)
                }
            }
            .animation(reduceMotion ? .easeInOut(duration: 0.12) : .spring(response: 0.46, dampingFraction: 0.86), value: phase)

            if !isBrainPetIPadCompatibilityLayout, skipButtonVisible, !finalButtonVisible {
                OnboardingSmallSkipButton(title: copy.skipTitle, action: onNext)
                    .padding(.bottom, 20)
                    .transition(.opacity)
            }
        }
        .task(id: "\(projection.assumedAge)-\(projection.projectedPhoneYears)-\(projection.regainedYears)") {
            await runAnimation()
        }
    }

    private var lifeMapContent: some View {
        VStack(spacing: 0) {
            Spacer(minLength: isBrainPetIPadCompatibilityLayout ? 62 : 102)

            Text(title)
                .font(.system(size: isBrainPetIPadCompatibilityLayout ? 34 : 38, weight: .black, design: .rounded))
                .foregroundStyle(.black)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(0.72)
                .padding(.horizontal, 24)
                .opacity(titleVisible ? 1 : 0)
                .offset(y: titleVisible ? 0 : 10)
                .animation(reduceMotion ? .easeInOut(duration: 0.12) : .spring(response: 0.36, dampingFraction: 0.84), value: title)

            LazyVGrid(columns: columns, spacing: dotGridSpacing) {
                ForEach(0..<totalDots, id: \.self) { index in
                    ZStack {
                        Circle()
                            .fill(Color.black.opacity(0.13))
                            .opacity(visibleBaseDots > index ? 1 : 0)

                        if index < projection.assumedAge {
                            Circle()
                                .fill(Color(red: 0.16, green: 0.78, blue: 0.36))
                                .opacity(visibleGreenDots > index ? greenOpacity : 0)
                                .shadow(color: Color(red: 0.16, green: 0.78, blue: 0.36).opacity(0.42 * greenOpacity), radius: 10)
                        }

                        if redDotOffset(for: index) < visibleRedDots {
                            Circle()
                                .fill(Color(red: 1.0, green: 0.20, blue: 0.24))
                                .opacity(savedDotOffset(for: index) < visibleSavedDots ? 0 : 1)
                                .shadow(color: Color(red: 1.0, green: 0.20, blue: 0.24).opacity(0.42), radius: 10)
                        }

                        if savedDotOffset(for: index) < visibleSavedDots {
                            Circle()
                                .fill(savedBlueGradient)
                                .shadow(color: Color(red: 0.18, green: 0.78, blue: 0.90).opacity(0.48), radius: 12)
                                .transition(.scale(scale: 1.35).combined(with: .opacity))
                        }
                    }
                    .frame(width: dotSize, height: dotSize)
                    .scaleEffect(dotScale(index: index))
                    .animation(.spring(response: 0.30, dampingFraction: 0.78), value: visibleBaseDots)
                    .animation(.spring(response: 0.30, dampingFraction: 0.78), value: visibleGreenDots)
                    .animation(.spring(response: 0.30, dampingFraction: 0.78), value: visibleRedDots)
                    .animation(.spring(response: 0.36, dampingFraction: 0.58), value: visibleSavedDots)
                }
            }
            .padding(.top, isBrainPetIPadCompatibilityLayout ? 34 : 50)

            VStack(alignment: .leading, spacing: isBrainPetIPadCompatibilityLayout ? 11 : 15) {
                if phase == .current || phase == .remaining {
                    OnboardingLifeLegendRow(
                        color: Color(red: 0.16, green: 0.78, blue: 0.36).opacity(phase == .remaining ? 0.48 : 1),
                        text: copy.youAreHereLabel(age: projection.assumedAge)
                    )
                }

                if phase == .remaining || phase == .phoneSpent {
                    OnboardingLifeLegendRow(
                        color: Color.black.opacity(0.13),
                        text: copy.lifeRemainingLegend
                    )
                }

                if phase == .phoneSpent || phase == .saving {
                    OnboardingLifeLegendRow(
                        color: Color(red: 1.0, green: 0.20, blue: 0.24),
                        text: copy.phoneYearsLegend(years: projection.projectedPhoneYears)
                    )
                }

                if phase == .saving {
                    OnboardingLifeLegendRow(
                        color: Color(red: 0.24, green: 0.78, blue: 0.90),
                        text: copy.savedYearsLegend(years: savedYears)
                    )
                }
            }
            .frame(maxWidth: 300, alignment: .leading)
            .padding(.top, isBrainPetIPadCompatibilityLayout ? 26 : 40)

            Spacer()
        }
    }

    private var savedFinalContent: some View {
        VStack(spacing: 0) {
            Spacer(minLength: isBrainPetIPadCompatibilityLayout ? 82 : 118)

            OnboardingSavedYearsHeadline(
                prefix: copy.moreYearsPrefix(savedYears),
                words: copy.savedYearsWords,
                activeWordIndex: finalWordIndex,
                wordStyle: .sunset
            )
            .padding(.horizontal, 18)

            LazyVGrid(columns: savedColumns, spacing: isBrainPetIPadCompatibilityLayout ? 10 : 16) {
                ForEach(0..<savedYears, id: \.self) { index in
                    Circle()
                        .fill(savedBlueGradient)
                        .frame(width: dotSize, height: dotSize)
                        .shadow(color: Color(red: 0.18, green: 0.78, blue: 0.90).opacity(0.36), radius: 10)
                        .opacity(visibleSavedDots > index ? 1 : 0)
                        .scaleEffect(visibleSavedDots > index ? 1 : 0.42)
                }
            }
            .frame(maxWidth: 330)
            .padding(.top, isBrainPetIPadCompatibilityLayout ? 72 : 118)

            Spacer()

            if !isBrainPetIPadCompatibilityLayout, finalButtonVisible {
                OnboardingInlinePrimaryButton(title: copy.letsDoThisTitle, action: onNext)
                    .padding(.horizontal, 24)
                    .padding(.bottom, 20)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
    }

    private var title: String {
        switch phase {
        case .current:
            return copy.lifeMapTitle
        case .remaining, .phoneSpent:
            return copy.lifeRemainingTitle
        case .saving:
            return copy.savedYearsLegend(years: savedYears)
        case .savedFinal:
            return ""
        }
    }

    private var savedBlueGradient: LinearGradient {
        LinearGradient(
            colors: [
                Color(red: 0.31, green: 0.87, blue: 0.94),
                Color(red: 0.16, green: 0.70, blue: 0.88)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    private func redDotOffset(for index: Int) -> Int {
        let start = max(totalDots - projection.projectedPhoneYears, 0)
        return index >= start ? index - start : Int.max
    }

    private func savedDotOffset(for index: Int) -> Int {
        let start = max(totalDots - projection.projectedPhoneYears, 0)
        return index >= start && index < start + savedYears ? index - start : Int.max
    }

    private func dotScale(index: Int) -> CGFloat {
        if savedDotOffset(for: index) < visibleSavedDots {
            return 1.22
        }

        if redDotOffset(for: index) < visibleRedDots {
            return 1.10
        }

        if index < projection.assumedAge && visibleGreenDots > index {
            return 1.05
        }

        return 1
    }

    private func runAnimation() async {
        phase = .current
        visibleBaseDots = 0
        visibleGreenDots = 0
        visibleRedDots = 0
        visibleSavedDots = 0
        greenOpacity = 1
        titleVisible = false
        skipButtonVisible = false
        finalButtonVisible = false
        finalWordIndex = 0

        if reduceMotion {
            titleVisible = true
            phase = .savedFinal
            visibleBaseDots = 0
            visibleGreenDots = 0
            visibleRedDots = 0
            visibleSavedDots = savedYears
            greenOpacity = 0
            finalButtonVisible = true
            return
        }

        let skipRevealTask = Task {
            await revealSkipButtonAfterDelay()
        }
        defer {
            skipRevealTask.cancel()
        }

        withAnimation(.spring(response: 0.34, dampingFraction: 0.82)) {
            titleVisible = true
        }

        await revealBaseDots()
        await revealGreenDots()
        try? await Task.sleep(nanoseconds: 1_250_000_000)
        guard !Task.isCancelled else { return }

        withAnimation(.easeInOut(duration: 0.42)) {
            phase = .remaining
        }

        try? await Task.sleep(nanoseconds: 900_000_000)
        guard !Task.isCancelled else { return }

        withAnimation(.easeInOut(duration: 1.35)) {
            greenOpacity = 0
        }

        try? await Task.sleep(nanoseconds: 1_250_000_000)
        guard !Task.isCancelled else { return }

        withAnimation(.easeInOut(duration: 0.42)) {
            phase = .phoneSpent
        }

        try? await Task.sleep(nanoseconds: 760_000_000)
        guard !Task.isCancelled else { return }

        await revealRedDots()

        try? await Task.sleep(nanoseconds: 650_000_000)
        guard !Task.isCancelled else { return }

        withAnimation(.easeInOut(duration: 0.34)) {
            phase = .saving
        }

        await revealSavedDots()

        try? await Task.sleep(nanoseconds: 780_000_000)
        guard !Task.isCancelled else { return }

        await MainActor.run {
            withAnimation(.spring(response: 0.48, dampingFraction: 0.84)) {
                phase = .savedFinal
                visibleBaseDots = 0
                visibleGreenDots = 0
                visibleRedDots = 0
                greenOpacity = 0
                visibleSavedDots = savedYears
            }
        }

        await rotateFinalWords()

        guard !Task.isCancelled else { return }
        await MainActor.run {
            withAnimation(.spring(response: 0.34, dampingFraction: 0.84)) {
                finalButtonVisible = true
            }
        }
    }

    private func revealSkipButtonAfterDelay() async {
        try? await Task.sleep(for: .seconds(8))
        guard !Task.isCancelled else { return }

        await MainActor.run {
            guard !finalButtonVisible else { return }
            withAnimation(.easeOut(duration: 0.24)) {
                skipButtonVisible = true
            }
        }
    }

    private func revealBaseDots() async {
        for count in 1...totalDots {
            try? await Task.sleep(nanoseconds: 28_000_000)
            guard !Task.isCancelled else { return }

            await MainActor.run {
                visibleBaseDots = count
            }
        }
    }

    private func revealGreenDots() async {
        for count in 1...projection.assumedAge {
            try? await Task.sleep(nanoseconds: 64_000_000)
            guard !Task.isCancelled else { return }

            await MainActor.run {
                visibleGreenDots = count
            }
        }
    }

    private func revealRedDots() async {
        guard projection.projectedPhoneYears > 0 else { return }

        for count in 1...projection.projectedPhoneYears {
            try? await Task.sleep(nanoseconds: 180_000_000)
            guard !Task.isCancelled else { return }

            await MainActor.run {
                visibleRedDots = count
            }
        }
    }

    private func revealSavedDots() async {
        guard savedYears > 0 else { return }

        for count in 1...savedYears {
            try? await Task.sleep(nanoseconds: 760_000_000)
            guard !Task.isCancelled else { return }

            await MainActor.run {
                withAnimation(.spring(response: 0.62, dampingFraction: 0.64)) {
                    visibleSavedDots = count
                }
            }
        }
    }

    private func rotateFinalWords() async {
        guard copy.savedYearsWords.count > 1 else { return }

        for index in 1..<copy.savedYearsWords.count {
            try? await Task.sleep(nanoseconds: 2_200_000_000)
            guard !Task.isCancelled else { return }

            await MainActor.run {
                withAnimation(.easeInOut(duration: 0.86)) {
                    finalWordIndex = index
                }
            }
        }
    }
}

private struct OnboardingLifeLegendRow: View {
    let color: Color
    let text: String

    var body: some View {
        HStack(spacing: isBrainPetIPadCompatibilityLayout ? 10 : 14) {
            Circle()
                .fill(color)
                .frame(width: isBrainPetIPadCompatibilityLayout ? 14 : 16, height: isBrainPetIPadCompatibilityLayout ? 14 : 16)

            Text(text)
                .font(.system(size: isBrainPetIPadCompatibilityLayout ? 16 : 18, weight: .black, design: .rounded))
                .foregroundStyle(.black.opacity(0.86))
                .lineLimit(2)
                .minimumScaleFactor(0.72)
        }
    }
}

private struct OnboardingSavedYearsHeadline: View {
    enum WordStyle {
        case sunset
        case aqua
    }

    let prefix: String
    let words: [String]
    let activeWordIndex: Int
    let wordStyle: WordStyle

    private var safeWords: [String] {
        words.isEmpty ? [""] : words
    }

    private var activeWord: String {
        safeWords[activeWordIndex % safeWords.count]
    }

    private var nonWrappingPrefix: String {
        prefix.replacingOccurrences(of: " ", with: "\u{00a0}")
    }

    var body: some View {
        ViewThatFits(in: .horizontal) {
            headlineRow(fontSize: 27, wordWidth: 126)
            headlineRow(fontSize: 24, wordWidth: 116)
            headlineRow(fontSize: 21, wordWidth: 106)
            headlineRow(fontSize: 19, wordWidth: 96)
        }
        .frame(maxWidth: 342, alignment: .center)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(prefix) \(activeWord)")
    }

    private func headlineRow(fontSize: CGFloat, wordWidth: CGFloat) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 7) {
            Text(nonWrappingPrefix)
                .foregroundStyle(.black)
                .lineLimit(1)
                .minimumScaleFactor(0.72)
                .layoutPriority(3)

            ZStack(alignment: .leading) {
                ForEach(Array(safeWords.enumerated()), id: \.offset) { index, word in
                    animatedWord(word, isActive: index == activeWordIndex % safeWords.count)
                }
            }
            .frame(width: wordWidth, alignment: .leading)
            .layoutPriority(1)
            .clipped()
        }
        .font(.system(size: fontSize, weight: .black, design: .rounded))
        .lineLimit(1)
        .minimumScaleFactor(0.72)
    }

    @ViewBuilder
    private func animatedWord(_ word: String, isActive: Bool) -> some View {
        let yOffset: CGFloat = wordStyle == .sunset ? 16 : 18
        let blurRadius: CGFloat = wordStyle == .sunset ? 5 : 4

        switch wordStyle {
        case .sunset:
            Text(word)
                .foregroundStyle(
                    LinearGradient(
                        colors: [
                            Color(red: 0.94, green: 0.34, blue: 0.30),
                            Color(red: 0.96, green: 0.57, blue: 0.24)
                        ],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .opacity(isActive ? 1 : 0)
                .offset(y: isActive ? 0 : yOffset)
                .blur(radius: isActive ? 0 : blurRadius)
        case .aqua:
            Text(word)
                .foregroundStyle(Color(red: 0.24, green: 0.76, blue: 0.86).opacity(isActive ? 0.42 : 0))
                .offset(y: isActive ? 0 : yOffset)
                .blur(radius: isActive ? 0 : blurRadius)
        }
    }
}

private struct OnboardingGoodNewsPage: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let copy: BrainPetOnboardingCopy
    let projection: BrainPetLifeProjection
    let onFinish: () -> Void

    @State private var displayedYears = 0
    @State private var showBrain = false

    var body: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 58)

            VStack(spacing: 14) {
                Text(copy.goodNewsTop)
                    .font(.system(size: 30, weight: .black, design: .rounded))
                    .foregroundStyle(.black)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .minimumScaleFactor(0.78)
                    .fixedSize(horizontal: false, vertical: true)
                    .layoutPriority(2)

                Text(copy.goodNewsMiddle)
                    .font(.system(size: 28, weight: .black, design: .rounded))
                    .foregroundStyle(.black)
                    .multilineTextAlignment(.center)
                    .lineLimit(3)
                    .minimumScaleFactor(0.66)
                    .fixedSize(horizontal: false, vertical: true)
                    .layoutPriority(2)

                Text(copy.yearsBackValue(displayedYears))
                    .font(.system(size: 62, weight: .black, design: .rounded))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [
                                Color(red: 0.22, green: 0.80, blue: 0.36),
                                Color(red: 0.20, green: 0.72, blue: 0.92),
                                Color(red: 0.74, green: 0.92, blue: 0.28)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .multilineTextAlignment(.center)
                    .lineLimit(3)
                    .minimumScaleFactor(0.66)
                    .fixedSize(horizontal: false, vertical: true)
                    .tracking(-1)
                    .shadow(color: Color(red: 0.20, green: 0.80, blue: 0.38).opacity(0.22), radius: 18, y: 8)
                    .contentTransition(.numericText())
                    .layoutPriority(3)
            }
            .padding(.horizontal, 24)

            BrainHeroArtView(size: 316, stage: 2)
                .opacity(showBrain ? 1 : 0)
                .scaleEffect(showBrain ? 1 : 0.92)
                .padding(.top, 30)

            Spacer()

            OnboardingInlinePrimaryButton(title: copy.letsDoThisTitle, action: onFinish)
                .padding(.horizontal, 24)
                .padding(.bottom, brainPetOnboardingBottomPadding(34))
        }
        .task(id: projection.regainedYears) {
            await animateResult()
        }
    }

    private func animateResult() async {
        displayedYears = 0
        showBrain = false

        if reduceMotion {
            displayedYears = projection.regainedYears
            showBrain = true
            return
        }

        try? await Task.sleep(nanoseconds: 220_000_000)
        guard !Task.isCancelled else { return }

        for value in 1...projection.regainedYears {
            try? await Task.sleep(nanoseconds: 210_000_000)
            guard !Task.isCancelled else { return }

            await MainActor.run {
                withAnimation(.spring(response: 0.30, dampingFraction: 0.72)) {
                    displayedYears = value
                }
            }
        }

        try? await Task.sleep(nanoseconds: 150_000_000)
        guard !Task.isCancelled else { return }

        await MainActor.run {
            withAnimation(.spring(response: 0.45, dampingFraction: 0.78)) {
                showBrain = true
            }
        }
    }
}

private struct OnboardingSavedYearsPage: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let copy: BrainPetOnboardingCopy
    let projection: BrainPetLifeProjection
    let onNext: () -> Void

    @State private var visibleDots = 0
    @State private var wordIndex = 0

    private var savedYears: Int { max(projection.regainedYears, 1) }
    private var columns: [GridItem] {
        Array(repeating: GridItem(.fixed(23), spacing: 16), count: min(max(savedYears, 1), 8))
    }

    var body: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 112)

            OnboardingSavedYearsHeadline(
                prefix: copy.moreYearsPrefix(savedYears),
                words: copy.savedYearsWords,
                activeWordIndex: wordIndex,
                wordStyle: .aqua
            )
            .padding(.horizontal, 18)

            LazyVGrid(columns: columns, spacing: 16) {
                ForEach(0..<savedYears, id: \.self) { index in
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color(red: 0.31, green: 0.87, blue: 0.94),
                                    Color(red: 0.16, green: 0.70, blue: 0.88)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 18, height: 18)
                        .shadow(color: Color(red: 0.18, green: 0.78, blue: 0.90).opacity(0.35), radius: 10)
                        .opacity(visibleDots > index ? 1 : 0)
                        .scaleEffect(visibleDots > index ? 1 : 0.45)
                }
            }
            .frame(maxWidth: 330)
            .padding(.top, 78)

            Spacer()

            VStack(spacing: 8) {
                OnboardingInlinePrimaryButton(title: copy.letsDoThisTitle, action: onNext)

                OnboardingSmallSkipButton(title: copy.skipTitle, action: onNext)
            }
                .padding(.horizontal, 24)
                .padding(.bottom, brainPetOnboardingBottomPadding(20))
        }
        .task(id: savedYears) {
            await animate()
        }
    }

    private func animate() async {
        visibleDots = reduceMotion ? savedYears : 0
        wordIndex = 0

        if !reduceMotion {
            for count in 1...savedYears {
                try? await Task.sleep(nanoseconds: 320_000_000)
                guard !Task.isCancelled else { return }

                await MainActor.run {
                    withAnimation(.spring(response: 0.34, dampingFraction: 0.76)) {
                        visibleDots = count
                    }
                }
            }
        }

        guard !copy.savedYearsWords.isEmpty else { return }

        while !Task.isCancelled {
            try? await Task.sleep(nanoseconds: reduceMotion ? 2_000_000_000 : 1_900_000_000)
            guard !Task.isCancelled else { return }

            await MainActor.run {
                withAnimation(.easeInOut(duration: reduceMotion ? 0.01 : 0.62)) {
                    wordIndex = (wordIndex + 1) % copy.savedYearsWords.count
                }
            }
        }
    }
}

private struct OnboardingDopamineLoopsPage: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let copy: BrainPetOnboardingCopy
    let onNext: () -> Void

    @State private var visibleRows: Set<Int> = []

    var body: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 108)

            Text(copy.dopamineLoopsTitle)
                .font(.system(size: 34, weight: .black, design: .rounded))
                .foregroundStyle(.black)
                .multilineTextAlignment(.center)
                .lineLimit(3)
                .minimumScaleFactor(0.68)
                .padding(.horizontal, 28)

            VStack(spacing: 18) {
                OnboardingOutlinedPill(text: copy.dopamineLoopsReason1)
                    .onboardingRevealRow(index: 0, visibleRows: visibleRows)
                OnboardingOutlinedPill(text: copy.dopamineLoopsReason2)
                    .onboardingRevealRow(index: 1, visibleRows: visibleRows)
                OnboardingOutlinedPill(text: copy.dopamineLoopsReason3)
                    .onboardingRevealRow(index: 2, visibleRows: visibleRows)
            }
            .padding(.horizontal, 34)
            .padding(.top, 54)

            Spacer()

            if !isBrainPetIPadCompatibilityLayout {
                OnboardingInlinePrimaryButton(title: copy.nextTitle, action: onNext)
                    .padding(.horizontal, 24)
                    .padding(.bottom, 34)
            }
        }
        .task { await revealRows(count: 3) }
    }

    private func revealRows(count: Int) async {
        visibleRows = []
        for index in 0..<count {
            if !reduceMotion {
                try? await Task.sleep(nanoseconds: UInt64(160_000_000 + index * 170_000_000))
            }
            guard !Task.isCancelled else { return }

            await MainActor.run {
                withAnimation(reduceMotion ? .easeInOut(duration: 0.01) : .spring(response: 0.34, dampingFraction: 0.82)) {
                    _ = visibleRows.insert(index)
                }
            }
        }
    }
}

private struct OnboardingWhyBrainPetWorksPage: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let copy: BrainPetOnboardingCopy
    let onNext: () -> Void

    @State private var visibleRows: Set<Int> = []

    var body: some View {
        VStack(spacing: 0) {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    Text(copy.whyBrainPetWorksTitle)
                        .font(.system(size: 36, weight: .black, design: .rounded))
                        .foregroundStyle(.black)
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                        .minimumScaleFactor(0.72)
                        .padding(.horizontal, 28)

                    VStack(spacing: 15) {
                        OnboardingComparisonPill(symbol: "xmark", text: copy.whyWorksBlockers, tint: Color(red: 1.0, green: 0.25, blue: 0.28), fill: Color(red: 0.98, green: 0.82, blue: 0.82))
                            .onboardingRevealRow(index: 0, visibleRows: visibleRows)
                        OnboardingComparisonPill(symbol: "xmark", text: copy.whyWorksTimers, tint: Color(red: 1.0, green: 0.25, blue: 0.28), fill: Color(red: 0.98, green: 0.82, blue: 0.82))
                            .onboardingRevealRow(index: 1, visibleRows: visibleRows)
                        OnboardingComparisonPill(symbol: "checkmark", text: copy.whyWorksBrainPet, tint: Color(red: 0.08, green: 0.62, blue: 0.24), fill: Color(red: 0.82, green: 0.97, blue: 0.83))
                            .onboardingRevealRow(index: 2, visibleRows: visibleRows)
                    }
                    .padding(14)
                    .background(
                        RoundedRectangle(cornerRadius: 36, style: .continuous)
                            .fill(Color.white.opacity(0.70))
                            .overlay(
                                RoundedRectangle(cornerRadius: 36, style: .continuous)
                                    .stroke(Color.black.opacity(0.06), lineWidth: 1.2)
                            )
                            .shadow(color: Color.black.opacity(0.045), radius: 18, y: 10)
                    )
                    .padding(.horizontal, 22)
                    .padding(.top, 42)
                }
                .padding(.top, 72)
                .padding(.bottom, 26)
            }

            if !isBrainPetIPadCompatibilityLayout {
                OnboardingInlinePrimaryButton(title: copy.nextTitle, action: onNext)
                    .padding(.horizontal, 24)
                    .padding(.bottom, 34)
            }
        }
        .task { await revealRows(count: 3) }
    }

    private func revealRows(count: Int) async {
        visibleRows = []
        for index in 0..<count {
            if !reduceMotion {
                try? await Task.sleep(nanoseconds: UInt64(130_000_000 + index * 190_000_000))
            }
            guard !Task.isCancelled else { return }

            await MainActor.run {
                withAnimation(reduceMotion ? .easeInOut(duration: 0.01) : .spring(response: 0.34, dampingFraction: 0.82)) {
                    _ = visibleRows.insert(index)
                }
            }
        }
    }
}

private struct OnboardingBehaviorSciencePage: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let copy: BrainPetOnboardingCopy
    let onNext: () -> Void

    @State private var visibleRows: Set<Int> = []

    var body: some View {
        VStack(spacing: 0) {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    Text(copy.behaviorScienceTitle)
                        .font(.system(size: 34, weight: .black, design: .rounded))
                        .foregroundStyle(.black)
                        .multilineTextAlignment(.center)
                        .lineLimit(3)
                        .minimumScaleFactor(0.68)
                        .padding(.horizontal, 28)

                    VStack(spacing: 14) {
                        OnboardingScienceCard(icon: "brain.head.profile", title: copy.behaviorSciencePrinciple1Title, subtitle: copy.behaviorSciencePrinciple1Subtitle, tint: Color(red: 0.35, green: 0.54, blue: 0.94))
                            .onboardingRevealRow(index: 0, visibleRows: visibleRows)
                        OnboardingScienceCard(icon: "hand.raised.fill", title: copy.behaviorSciencePrinciple2Title, subtitle: copy.behaviorSciencePrinciple2Subtitle, tint: Color(red: 0.98, green: 0.55, blue: 0.28))
                            .onboardingRevealRow(index: 1, visibleRows: visibleRows)
                        OnboardingScienceCard(icon: "lock.shield.fill", title: copy.behaviorSciencePrinciple3Title, subtitle: copy.behaviorSciencePrinciple3Subtitle, tint: Color(red: 0.25, green: 0.74, blue: 0.45))
                            .onboardingRevealRow(index: 2, visibleRows: visibleRows)
                    }
                    .padding(.horizontal, 30)
                    .padding(.top, 38)
                }
                .padding(.top, 58)
                .padding(.bottom, 26)
            }

            if !isBrainPetIPadCompatibilityLayout {
                OnboardingInlinePrimaryButton(title: copy.nextTitle, action: onNext)
                    .padding(.horizontal, 24)
                    .padding(.bottom, 34)
            }
        }
        .task { await revealRows(count: 3) }
    }

    private func revealRows(count: Int) async {
        visibleRows = []
        for index in 0..<count {
            if !reduceMotion {
                try? await Task.sleep(nanoseconds: UInt64(160_000_000 + index * 170_000_000))
            }
            guard !Task.isCancelled else { return }

            await MainActor.run {
                withAnimation(reduceMotion ? .easeInOut(duration: 0.01) : .spring(response: 0.34, dampingFraction: 0.82)) {
                    _ = visibleRows.insert(index)
                }
            }
        }
    }
}

private struct OnboardingResearchProofPage: View {
    let copy: BrainPetOnboardingCopy
    let onNext: () -> Void

    private let universityLogos = [
        OnboardingUniversityLogo(name: "oxford.svg", maxWidth: 292, height: 74),
        OnboardingUniversityLogo(name: "harvard.svg", maxWidth: 292, height: 74),
        OnboardingUniversityLogo(name: "cambridge", maxWidth: 326, height: 128, scale: 1.50, yOffset: -20)
    ]

    var body: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 34)

            Text(copy.researchProofTitle)
                .font(.system(size: 37, weight: .black, design: .rounded))
                .foregroundStyle(.black)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(0.64)
                .fixedSize(horizontal: false, vertical: true)
                .layoutPriority(1)
                .padding(.horizontal, 26)

            VStack(spacing: 20) {
                ForEach(universityLogos) { logo in
                    OnboardingBundlePNGImage(name: logo.name)
                        .scaledToFit()
                        .frame(maxWidth: logo.maxWidth)
                        .frame(height: logo.height)
                        .scaleEffect(logo.scale)
                        .offset(y: logo.yOffset)
                        .accessibilityHidden(true)
                }
            }
            .padding(.top, 48)

            Spacer(minLength: 18)

            VStack(spacing: 18) {
                Text(copy.researchProofLine1)
                Text(copy.researchProofLine2)
                Text(copy.researchProofLine3)
                    .foregroundStyle(secondaryLabelColor.opacity(0.32))
            }
            .font(.system(size: 22, weight: .black, design: .rounded))
            .foregroundStyle(.black)
            .multilineTextAlignment(.center)
            .lineLimit(1)
            .minimumScaleFactor(0.72)
            .padding(.horizontal, 28)
            .padding(.bottom, 22)

            if !isBrainPetIPadCompatibilityLayout {
                OnboardingInlinePrimaryButton(title: copy.nextTitle, action: onNext)
                    .padding(.horizontal, 24)
                    .padding(.bottom, 30)
            }
        }
    }
}

private struct OnboardingUniversityLogo: Identifiable {
    let name: String
    let maxWidth: CGFloat
    let height: CGFloat
    var scale: CGFloat = 1
    var yOffset: CGFloat = 0

    var id: String { name }
}

private struct OnboardingSocialProofPage: View {
    @Environment(\.requestReview) private var requestReview
    let copy: BrainPetOnboardingCopy
    let onNext: () -> Void
    @State private var didRequestReview = false

    var body: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 58)

            Text(copy.ratingTitle)
                .font(.system(size: 37, weight: .black, design: .rounded))
                .foregroundStyle(.black)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(0.68)
                .padding(.horizontal, 28)

            OnboardingBundlePNGImage(name: "brainstar")
                .scaledToFit()
                .frame(width: 230, height: 230)
                .padding(.top, 38)
                .accessibilityHidden(true)

            Text(copy.ratingSubtitle)
                .font(.system(size: 22, weight: .bold, design: .rounded))
                .foregroundStyle(.black.opacity(0.68))
                .multilineTextAlignment(.center)
                .lineLimit(4)
                .minimumScaleFactor(0.72)
                .padding(.horizontal, 34)
                .padding(.top, 24)

            Spacer(minLength: 26)

            if !isBrainPetIPadCompatibilityLayout {
                OnboardingInlinePrimaryButton(title: copy.nextTitle, action: onNext)
                    .padding(.horizontal, 24)
                    .padding(.bottom, 34)
            }
        }
        .task {
            await requestReviewIfNeeded()
        }
    }

    private func requestReviewIfNeeded() async {
        guard !didRequestReview else { return }
        didRequestReview = true

        try? await Task.sleep(nanoseconds: 420_000_000)
        guard !Task.isCancelled else { return }

        await MainActor.run {
            requestReview()
        }
    }
}

private struct OnboardingBeforeAfterResultsPage: View {
    let copy: BrainPetOnboardingCopy
    let projection: BrainPetLifeProjection
    let dailyScreenHours: Double
    let onNext: () -> Void

    private var beforeHours: Double {
        min(max(dailyScreenHours, 3.2), 9.5)
    }

    private var afterHours: Double {
        max(0.7, beforeHours * 0.34)
    }

    private var gainedHours: Int {
        max(1, Int((beforeHours - afterHours).rounded(.down)))
    }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    OnboardingBeforeAfterCard(
                        copy: copy,
                        beforeHours: beforeHours,
                        afterHours: afterHours
                    )

                    OnboardingGainHeadline(
                        copy: copy,
                        hours: gainedHours,
                        years: projection.regainedYears
                    )

                    VStack(spacing: 16) {
                        OnboardingBenefitRow(
                            imageName: "studing",
                            title: copy.beforeAfterFocusTitle,
                            subtitle: copy.beforeAfterFocusSubtitle
                        )
                        OnboardingBenefitRow(
                            imageName: "notebook",
                            title: copy.beforeAfterOwnTimeTitle,
                            subtitle: copy.beforeAfterOwnTimeSubtitle
                        )
                        OnboardingBenefitRow(
                            imageName: "detox",
                            title: copy.beforeAfterPresentTitle,
                            subtitle: copy.beforeAfterPresentSubtitle
                        )
                    }
                }
                .padding(.horizontal, 30)
                .padding(.top, -14)
                .padding(.bottom, 34)
            }

            if !isBrainPetIPadCompatibilityLayout {
                Button(action: onNext) {
                    Text(copy.nextTitle)
                        .font(.system(size: 19, weight: .black, design: .rounded))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 20)
                        .background(
                            Capsule(style: .continuous)
                                .fill(Color(red: 0.61, green: 0.28, blue: 0.93))
                                .shadow(color: Color(red: 0.39, green: 0.17, blue: 0.62).opacity(0.18), radius: 14, y: 7)
                        )
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 24)
                .padding(.bottom, 14)
            }
        }
    }
}

private struct OnboardingBeforeAfterCard: View {
    let copy: BrainPetOnboardingCopy
    let beforeHours: Double
    let afterHours: Double

    var body: some View {
        ZStack(alignment: .top) {
            Rectangle()
                .fill(Color.black.opacity(0.14))
                .frame(width: 1.2, height: 238)
                .offset(y: 70)

            HStack(alignment: .top, spacing: 34) {
                OnboardingBeforeAfterColumn(
                    title: copy.beforeAfterBeforeTitle,
                    dailyAverageLabel: copy.beforeAfterDailyAverage,
                    duration: copy.compactDuration(hours: beforeHours),
                    bars: [0.52, 0.78, 0.82, 0.62],
                    barColor: Color(red: 0.96, green: 0.50, blue: 0.15),
                    accentColor: Color(red: 0.33, green: 0.60, blue: 0.94)
                )

                OnboardingBeforeAfterColumn(
                    title: copy.beforeAfterAfterTitle,
                    dailyAverageLabel: copy.beforeAfterDailyAverage,
                    duration: copy.compactDuration(hours: afterHours),
                    bars: [0.18, 0.24, 0.20],
                    barColor: Color(red: 0.96, green: 0.50, blue: 0.15),
                    accentColor: Color(red: 0.48, green: 0.80, blue: 0.54)
                )
            }
            .padding(.top, 104)

            OnboardingBundlePNGImage(name: "beforeafter")
                .scaledToFit()
                .frame(width: 116, height: 116)
                .offset(y: -2)
                .accessibilityHidden(true)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 370)
    }
}

private struct OnboardingBeforeAfterColumn: View {
    let title: String
    let dailyAverageLabel: String
    let duration: String
    let bars: [Double]
    let barColor: Color
    let accentColor: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            Text(title)
                .font(.system(size: 28, weight: .black, design: .rounded))
                .foregroundStyle(.black)
                .multilineTextAlignment(.leading)
                .lineLimit(2)
                .minimumScaleFactor(0.62)

            VStack(alignment: .leading, spacing: 4) {
                Text(dailyAverageLabel)
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundStyle(secondaryLabelColor.opacity(0.75))

                Text(duration)
                    .font(.system(size: 30, weight: .medium, design: .rounded))
                    .foregroundStyle(.black.opacity(0.84))
                    .lineLimit(1)
                    .minimumScaleFactor(0.64)
            }

            OnboardingUsageBars(
                bars: bars,
                barColor: barColor,
                accentColor: accentColor
            )
        }
        .frame(maxWidth: .infinity)
    }
}

private struct OnboardingUsageBars: View {
    let bars: [Double]
    let barColor: Color
    let accentColor: Color

    var body: some View {
        HStack(alignment: .bottom, spacing: 10) {
            ForEach(Array(bars.enumerated()), id: \.offset) { index, value in
                VStack(spacing: 0) {
                    RoundedRectangle(cornerRadius: 3, style: .continuous)
                        .fill(accentColor.opacity(index.isMultiple(of: 2) ? 0.60 : 0.30))
                        .frame(width: 19, height: max(3, CGFloat(value) * 13))

                    RoundedRectangle(cornerRadius: 3, style: .continuous)
                        .fill(barColor.opacity(0.92))
                        .frame(width: 19, height: max(12, CGFloat(value) * 66))
                }
                .frame(height: 82, alignment: .bottom)
            }
        }
        .frame(height: 86)
        .accessibilityHidden(true)
    }
}

private struct OnboardingGainHeadline: View {
    let copy: BrainPetOnboardingCopy
    let hours: Int
    let years: Int

    var body: some View {
        VStack(spacing: 10) {
            if copy.language == .korean {
                (
                    Text("BrainPet으로 하루\n")
                    + Text("\(hours)+시간")
                        .foregroundStyle(Color(red: 0.62, green: 0.30, blue: 0.95))
                    + Text(" 되찾기")
                )
                .font(.system(size: 34, weight: .black, design: .rounded))
                .foregroundStyle(.black)
                .multilineTextAlignment(.center)
                .lineLimit(3)
                .minimumScaleFactor(0.72)
            } else {
                Text(copy.beforeAfterGainTitle(hours: hours))
                    .font(.system(size: 34, weight: .black, design: .rounded))
                    .foregroundStyle(.black)
                    .multilineTextAlignment(.center)
                    .lineLimit(3)
                    .minimumScaleFactor(0.68)
            }

            Text(copy.beforeAfterGainSubtitle(years: years))
                .font(.system(size: 15, weight: .black, design: .rounded))
                .foregroundStyle(secondaryLabelColor)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(0.72)
        }
        .frame(maxWidth: .infinity)
    }
}

private struct OnboardingBenefitRow: View {
    let imageName: String
    let title: String
    let subtitle: String

    var body: some View {
        HStack(spacing: 14) {
            OnboardingBundlePNGImage(name: imageName)
                .scaledToFit()
                .frame(width: 76, height: 76)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.system(size: 20, weight: .black, design: .rounded))
                    .foregroundStyle(.black)
                    .lineLimit(2)
                    .minimumScaleFactor(0.72)

                Text(subtitle)
                    .font(.system(size: 18, weight: .regular, design: .rounded))
                    .foregroundStyle(.black.opacity(0.82))
                    .lineLimit(2)
                    .minimumScaleFactor(0.70)
            }

            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

private struct OnboardingReviewSummary: View {
    let copy: BrainPetOnboardingCopy

    var body: some View {
        VStack(spacing: 3) {
            Text("★★★★★")
                .font(.system(size: 27, weight: .black, design: .rounded))
                .foregroundStyle(Color(red: 1.0, green: 0.76, blue: 0.08))

            Text(copy.beforeAfterReviewsTitle)
                .font(.system(size: 18, weight: .black, design: .rounded))
                .foregroundStyle(.black)

            Text(copy.beforeAfterReviewsSubtitle)
                .font(.system(size: 14, weight: .bold, design: .rounded))
                .foregroundStyle(secondaryLabelColor)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(0.70)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 2)
    }
}

private struct OnboardingBundlePNGImage: View {
    let name: String

    var body: some View {
        Group {
            if let image = image {
                Image(uiImage: image)
                    .resizable()
            } else {
                Color.clear
            }
        }
    }

    private var image: UIImage? {
        guard let url = Bundle.main.url(forResource: name, withExtension: "png") else {
            return nil
        }

        return UIImage(contentsOfFile: url.path)
    }
}

private struct OnboardingScreenTimeConnectPage: View {
    let copy: BrainPetOnboardingCopy
    let onNext: () -> Void

    var body: some View {
        ZStack {
            Circle()
                .fill(Color(red: 0.44, green: 0.68, blue: 1.0).opacity(0.10))
                .frame(width: 310, height: 310)
                .blur(radius: 30)
                .offset(y: -168)

            VStack(spacing: 0) {
                Spacer(minLength: 56)

                OnboardingScreenTimeLinkArt()
                    .frame(height: 238)

                VStack(spacing: 18) {
                    Text(copy.connectScreenTimeTitle)
                        .font(.system(size: 34, weight: .black, design: .rounded))
                        .foregroundStyle(.black)
                        .multilineTextAlignment(.center)
                        .lineLimit(3)
                        .minimumScaleFactor(0.68)

                    Text(copy.connectScreenTimeSubtitle)
                        .font(.system(size: 21, weight: .bold, design: .rounded))
                        .foregroundStyle(secondaryLabelColor)
                        .multilineTextAlignment(.center)
                        .lineSpacing(3)
                        .lineLimit(3)
                        .minimumScaleFactor(0.72)
                }
                .padding(.horizontal, 34)
                .padding(.top, 32)

                HStack(spacing: 10) {
                    OnboardingTrustBadge(symbol: "lock.shield.fill", text: copy.behaviorSciencePrinciple3Title, tint: Color(red: 0.25, green: 0.55, blue: 0.92))
                    OnboardingTrustBadge(symbol: "iphone", text: copy.connectOnDeviceBadge, tint: Color(red: 0.20, green: 0.72, blue: 0.42))
                }
                .padding(.horizontal, 26)
                .padding(.top, 26)

                Spacer(minLength: 18)

                if !isBrainPetIPadCompatibilityLayout {
                    OnboardingInlinePrimaryButton(title: copy.nextTitle, action: onNext)
                        .padding(.horizontal, 24)
                        .padding(.bottom, 34)
                }
            }
        }
    }
}

private struct OnboardingScreenTimeLinkArt: View {
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 42, style: .continuous)
                .fill(Color.white.opacity(0.35))
                .frame(width: 260, height: 178)
                .blur(radius: 1)
                .shadow(color: Color(red: 0.24, green: 0.32, blue: 0.70).opacity(0.08), radius: 28, y: 18)

            ZStack {
                RoundedRectangle(cornerRadius: 31, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color(red: 0.65, green: 0.88, blue: 0.98),
                                Color(red: 0.43, green: 0.76, blue: 0.96)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )

                BrainHeroArtView(size: 108, stage: 2)
            }
            .frame(width: 138, height: 138)
            .rotationEffect(.degrees(-10))
            .offset(x: -48, y: 4)
            .shadow(color: Color(red: 0.22, green: 0.42, blue: 0.64).opacity(0.20), radius: 18, y: 11)

            ZStack {
                RoundedRectangle(cornerRadius: 31, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color(red: 0.44, green: 0.42, blue: 0.92),
                                Color(red: 0.24, green: 0.26, blue: 0.68)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )

                Image(systemName: "hourglass")
                    .font(.system(size: 61, weight: .black))
                    .foregroundStyle(.white)
            }
            .frame(width: 138, height: 138)
            .rotationEffect(.degrees(9))
            .offset(x: 48, y: -2)
            .shadow(color: Color(red: 0.20, green: 0.20, blue: 0.58).opacity(0.24), radius: 18, y: 11)

            Image(systemName: "link")
                .font(.system(size: 24, weight: .black))
                .foregroundStyle(Color(red: 0.98, green: 0.60, blue: 0.32))
                .padding(13)
                .background(Circle().fill(Color.white.opacity(0.96)))
                .shadow(color: Color(red: 0.72, green: 0.38, blue: 0.20).opacity(0.16), radius: 12, y: 6)
                .offset(y: 68)
        }
        .accessibilityHidden(true)
    }
}

private struct OnboardingTrustBadge: View {
    let symbol: String
    let text: String
    let tint: Color

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: symbol)
                .font(.system(size: 13, weight: .black))
            Text(text)
                .font(.system(size: 13, weight: .black, design: .rounded))
                .lineLimit(1)
                .minimumScaleFactor(0.66)
        }
        .foregroundStyle(tint)
        .padding(.horizontal, 13)
        .padding(.vertical, 10)
        .frame(maxWidth: .infinity)
        .background(
            Capsule(style: .continuous)
                .fill(Color.white.opacity(0.70))
                .overlay(Capsule(style: .continuous).stroke(Color.black.opacity(0.05), lineWidth: 1))
                .shadow(color: tint.opacity(0.08), radius: 12, y: 6)
        )
    }
}

private struct OnboardingScreenTimePermissionPage: View {
    let copy: BrainPetOnboardingCopy
    let onRequestPermission: () -> Void
    let onFinish: () -> Void

    @ObservedObject private var blocker = ScreenTimeBlocker.shared
    @State private var isRequestingAuthorization = false

    private var isAuthorized: Bool {
        blocker.authorizationStatus == .approved
    }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    Text(copy.permissionTitle)
                        .font(.system(size: 32, weight: .black, design: .rounded))
                        .foregroundStyle(.black)
                        .multilineTextAlignment(.center)
                        .lineLimit(3)
                        .minimumScaleFactor(0.62)
                        .padding(.horizontal, 28)

                    OnboardingPermissionDialogPreview(
                        copy: copy,
                        isRequesting: isRequestingAuthorization && !isAuthorized,
                        onContinue: requestPermission
                    )
                        .padding(.horizontal, 28)
                        .padding(.top, 42)

                    Text(copy.permissionTapContinue)
                        .font(.system(size: 22, weight: .black, design: .rounded))
                        .foregroundStyle(.black)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 28)
                        .padding(.top, 22)

                    BrainHeroArtView(size: 112, stage: 2)
                        .padding(.top, 16)
                }
                .padding(.top, 42)
                .padding(.bottom, 18)
            }

            if !isBrainPetIPadCompatibilityLayout {
                Button {
                    guard isAuthorized else { return }
                    onFinish()
                } label: {
                    Text(copy.nextTitle)
                        .font(.system(size: 19, weight: .black, design: .rounded))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 19)
                        .background(
                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                .fill(Color(red: 0.95, green: 0.62, blue: 0.42))
                                .shadow(color: Color(red: 0.72, green: 0.38, blue: 0.20).opacity(isAuthorized ? 0.18 : 0.03), radius: 12, y: 6)
                        )
                }
                .buttonStyle(.plain)
                .disabled(!isAuthorized)
                .opacity(isAuthorized ? 1 : 0.42)
                .padding(.horizontal, 24)
                .padding(.bottom, 34)
            }
        }
        .onChange(of: blocker.authorizationStatus) { _, _ in
            isRequestingAuthorization = false
        }
    }

    private func requestPermission() {
        guard !isAuthorized, !isRequestingAuthorization else { return }
        isRequestingAuthorization = true
        onRequestPermission()

        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 1_200_000_000)
            guard !Task.isCancelled, !isAuthorized else { return }
            isRequestingAuthorization = false
        }
    }
}

private struct OnboardingOutlinedPill: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.system(size: 20, weight: .black, design: .rounded))
            .foregroundStyle(.black.opacity(0.86))
            .multilineTextAlignment(.center)
            .lineLimit(2)
            .minimumScaleFactor(0.72)
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 22)
            .padding(.vertical, 22)
            .background(
                Capsule(style: .continuous)
                    .fill(Color.white.opacity(0.24))
                    .overlay(Capsule(style: .continuous).stroke(Color.black.opacity(0.13), lineWidth: 2))
            )
    }
}

private struct OnboardingComparisonPill: View {
    let symbol: String
    let text: String
    let tint: Color
    let fill: Color

    var body: some View {
        HStack(spacing: 17) {
            ZStack {
                Circle()
                    .fill(Color.white.opacity(0.74))
                    .shadow(color: tint.opacity(0.16), radius: 12, y: 5)

                Image(systemName: symbol)
                    .font(.system(size: 22, weight: .black))
                    .foregroundStyle(tint)
            }
            .frame(width: 54, height: 54)

            Text(text)
                .font(.system(size: 21, weight: .black, design: .rounded))
                .foregroundStyle(.black)
                .lineLimit(2)
                .minimumScaleFactor(0.72)

            Spacer(minLength: 0)
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 17)
        .background(
            RoundedRectangle(cornerRadius: 30, style: .continuous)
                .fill(fill.opacity(0.82))
                .shadow(color: Color.black.opacity(0.04), radius: 14, y: 7)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 30, style: .continuous)
                .stroke(Color.black.opacity(0.045), lineWidth: 1.1)
        )
    }
}

private struct OnboardingScienceCard: View {
    let icon: String
    let title: String
    let subtitle: String
    let tint: Color

    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(tint.opacity(0.14))

                Image(systemName: icon)
                    .font(.system(size: 23, weight: .black))
                    .foregroundStyle(tint)
            }
            .frame(width: 52, height: 52)

            VStack(alignment: .leading, spacing: 5) {
                Text(title)
                    .font(.system(size: 19, weight: .black, design: .rounded))
                    .foregroundStyle(.black)
                    .lineLimit(1)
                    .minimumScaleFactor(0.76)

                Text(subtitle)
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                    .foregroundStyle(secondaryLabelColor)
                    .lineLimit(2)
                    .minimumScaleFactor(0.72)
            }

            Spacer(minLength: 0)
        }
        .padding(.vertical, 7)
    }
}

private struct OnboardingMiniReviewCard: View {
    let copy: BrainPetOnboardingCopy

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 12) {
                Text("🌙")
                    .font(.system(size: 28))
                    .frame(width: 52, height: 52)
                    .background(Circle().fill(Color(red: 0.91, green: 0.93, blue: 1.0)))

                Text(copy.socialProofReviewer)
                    .font(.system(size: 21, weight: .black, design: .rounded))
                    .foregroundStyle(.black)

                Spacer()

                Text("★★★★★")
                    .font(.system(size: 18, weight: .black, design: .rounded))
                    .foregroundStyle(Color(red: 0.98, green: 0.56, blue: 0.17))
            }

            Text(copy.socialProofReview)
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundStyle(secondaryLabelColor)
                .lineSpacing(3)
                .lineLimit(4)
                .minimumScaleFactor(0.76)
        }
        .padding(22)
        .background(
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .fill(Color.white.opacity(0.78))
                .overlay(RoundedRectangle(cornerRadius: 26, style: .continuous).stroke(Color.black.opacity(0.06), lineWidth: 1))
        )
    }
}

private struct OnboardingPermissionDialogPreview: View {
    let copy: BrainPetOnboardingCopy
    let isRequesting: Bool
    let onContinue: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            VStack(spacing: 9) {
                Text(copy.permissionDialogTitle)
                    .font(.system(size: 20, weight: .semibold, design: .default))
                    .foregroundStyle(.black)
                    .multilineTextAlignment(.center)
                    .lineLimit(3)
                    .minimumScaleFactor(0.72)
                    .fixedSize(horizontal: false, vertical: true)

                Text(copy.permissionDialogBody)
                    .font(.system(size: 16, weight: .regular, design: .default))
                    .foregroundStyle(.black.opacity(0.88))
                    .multilineTextAlignment(.center)
                    .lineSpacing(2)
                    .lineLimit(5)
                    .minimumScaleFactor(0.72)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, 24)
            .padding(.top, 23)
            .padding(.bottom, 20)

            Divider()

            HStack(spacing: 0) {
                Button(action: onContinue) {
                    Text(copy.permissionContinueTitle)
                        .lineLimit(1)
                        .minimumScaleFactor(0.72)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .disabled(isRequesting)
                .opacity(isRequesting ? 0.5 : 1)
                .accessibilityLabel(copy.permissionContinueTitle)

                Divider()

                Text(copy.permissionDontAllow)
                    .lineLimit(1)
                    .minimumScaleFactor(0.72)
                    .frame(maxWidth: .infinity)
            }
            .font(.system(size: 21, weight: .regular, design: .default))
            .foregroundStyle(Color(red: 0.03, green: 0.45, blue: 0.92))
            .frame(height: 56)
        }
        .frame(maxWidth: 344)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(Color(red: 0.94, green: 0.95, blue: 0.97))
                .shadow(color: Color.black.opacity(0.08), radius: 14, y: 7)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(Color.black.opacity(0.86), lineWidth: 2.4)
        )
    }
}

private extension View {
    func onboardingRevealRow(index: Int, visibleRows: Set<Int>) -> some View {
        self
            .opacity(visibleRows.contains(index) ? 1 : 0)
            .offset(y: visibleRows.contains(index) ? 0 : 16)
    }
}

private struct OnboardingInlinePrimaryButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 19, weight: .black, design: .rounded))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 19)
                .background(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(Color(red: 0.95, green: 0.62, blue: 0.42))
                        .shadow(color: Color(red: 0.72, green: 0.38, blue: 0.20).opacity(0.18), radius: 12, y: 6)
                )
        }
        .buttonStyle(.plain)
    }
}

private struct OnboardingInlineSkipButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 19, weight: .bold, design: .rounded))
                .foregroundStyle(secondaryLabelColor)
                .padding(.horizontal, 24)
                .padding(.vertical, 12)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

private struct OnboardingSmallSkipButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 14, weight: .bold, design: .rounded))
                .foregroundStyle(secondaryLabelColor)
                .padding(.horizontal, 18)
                .padding(.vertical, 7)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

private enum BrainPetAttentionProfileKind: CaseIterable, Hashable {
    case compulsiveChecker
    case nightDrifter
    case focusLeaker
    case overstimulatedBrain
}

private struct BrainPetAttentionProfile {
    let kind: BrainPetAttentionProfileKind
    let checkFrequency: Double
    let vulnerability: Double

    var brainStage: Int {
        switch kind {
        case .compulsiveChecker:
            return checkFrequency > 0.74 ? 4 : 3
        case .nightDrifter:
            return vulnerability > 0.68 ? 5 : 4
        case .focusLeaker:
            return checkFrequency > 0.68 ? 4 : 2
        case .overstimulatedBrain:
            return 5
        }
    }

    init(
        goalIDs: Set<String>,
        impactIDs: Set<String>,
        personaIDs: Set<String>,
        vulnerableTimeIDs: Set<String>,
        triedBeforeIDs: Set<String>,
        dailyScreenHours: Double
    ) {
        let dailyWeight = min(max(dailyScreenHours, 0), 12) / 12
        var checkFrequency = 0.24 + dailyWeight * 0.46

        if goalIDs.contains("scrolling") { checkFrequency += 0.13 }
        if vulnerableTimeIDs.contains("all_day") { checkFrequency += 0.11 }
        if impactIDs.contains("overstimulated") || impactIDs.contains("fried") { checkFrequency += 0.08 }
        if triedBeforeIDs.contains("yes_did_not_stick") || triedBeforeIDs.contains("yes_briefly_worked") { checkFrequency += 0.05 }
        if personaIDs.contains("student") || personaIDs.contains("knowledge") { checkFrequency += 0.04 }

        self.checkFrequency = Self.clamp(checkFrequency, lowerBound: 0.16, upperBound: 0.96)
        self.vulnerability = Self.vulnerabilityScore(from: vulnerableTimeIDs, impactIDs: impactIDs, goalIDs: goalIDs)
        self.kind = Self.profileKind(
            goalIDs: goalIDs,
            impactIDs: impactIDs,
            personaIDs: personaIDs,
            vulnerableTimeIDs: vulnerableTimeIDs,
            triedBeforeIDs: triedBeforeIDs,
            dailyScreenHours: dailyScreenHours
        )
    }

    private static func profileKind(
        goalIDs: Set<String>,
        impactIDs: Set<String>,
        personaIDs: Set<String>,
        vulnerableTimeIDs: Set<String>,
        triedBeforeIDs: Set<String>,
        dailyScreenHours: Double
    ) -> BrainPetAttentionProfileKind {
        var scores: [BrainPetAttentionProfileKind: Double] = [
            .compulsiveChecker: 0,
            .nightDrifter: 0,
            .focusLeaker: 0,
            .overstimulatedBrain: 0
        ]

        if goalIDs.contains("scrolling") { scores[.compulsiveChecker, default: 0] += 2.0 }
        if goalIDs.contains("sleep") { scores[.nightDrifter, default: 0] += 2.0 }
        if goalIDs.contains("focus") || goalIDs.contains("productive") { scores[.focusLeaker, default: 0] += 2.0 }
        if goalIDs.contains("present") { scores[.overstimulatedBrain, default: 0] += 1.0 }

        if impactIDs.contains("bad_sleep") { scores[.nightDrifter, default: 0] += 2.2 }
        if impactIDs.contains("overstimulated") || impactIDs.contains("fried") { scores[.overstimulatedBrain, default: 0] += 2.3 }
        if impactIDs.contains("focus_loss") || impactIDs.contains("productivity_loss") { scores[.focusLeaker, default: 0] += 2.1 }
        if impactIDs.contains("relationships") { scores[.compulsiveChecker, default: 0] += 1.0 }

        if personaIDs.contains("knowledge") || personaIDs.contains("founder") || personaIDs.contains("student") {
            scores[.focusLeaker, default: 0] += 1.8
        }
        if personaIDs.contains("creator") { scores[.overstimulatedBrain, default: 0] += 1.0 }
        if personaIDs.contains("athlete") || personaIDs.contains("better_life") { scores[.focusLeaker, default: 0] += 0.8 }

        if vulnerableTimeIDs.contains("evening") { scores[.nightDrifter, default: 0] += 1.6 }
        if vulnerableTimeIDs.contains("all_day") { scores[.compulsiveChecker, default: 0] += 1.8 }
        if vulnerableTimeIDs.contains("daytime") { scores[.focusLeaker, default: 0] += 1.4 }
        if vulnerableTimeIDs.contains("morning") { scores[.compulsiveChecker, default: 0] += 0.8 }

        if triedBeforeIDs.contains("yes_did_not_stick") {
            scores[.compulsiveChecker, default: 0] += 1.1
        }
        if triedBeforeIDs.contains("yes_briefly_worked") {
            scores[.focusLeaker, default: 0] += 0.8
        }

        if dailyScreenHours >= 9 {
            scores[.overstimulatedBrain, default: 0] += 1.4
            scores[.compulsiveChecker, default: 0] += 1.0
        } else if dailyScreenHours >= 6 {
            scores[.compulsiveChecker, default: 0] += 1.1
        } else if dailyScreenHours <= 4 {
            scores[.focusLeaker, default: 0] += 0.7
        }

        return BrainPetAttentionProfileKind.allCases.max {
            (scores[$0] ?? 0) < (scores[$1] ?? 0)
        } ?? .focusLeaker
    }

    private static func vulnerabilityScore(
        from vulnerableTimeIDs: Set<String>,
        impactIDs: Set<String>,
        goalIDs: Set<String>
    ) -> Double {
        var scores: [Double] = []

        if vulnerableTimeIDs.contains("morning") { scores.append(0.18) }
        if vulnerableTimeIDs.contains("daytime") { scores.append(0.44) }
        if vulnerableTimeIDs.contains("evening") { scores.append(0.78) }
        if vulnerableTimeIDs.contains("all_day") { scores.append(0.62) }
        if vulnerableTimeIDs.contains("not_sure") { scores.append(0.50) }

        if scores.isEmpty {
            scores.append(0.48)
        }

        var average = scores.reduce(0, +) / Double(scores.count)
        if impactIDs.contains("bad_sleep") || goalIDs.contains("sleep") { average += 0.10 }
        if impactIDs.contains("focus_loss") || goalIDs.contains("focus") { average -= 0.06 }

        return clamp(average, lowerBound: 0.10, upperBound: 0.94)
    }

    private static func clamp(_ value: Double, lowerBound: Double, upperBound: Double) -> Double {
        min(max(value, lowerBound), upperBound)
    }
}

private struct OnboardingAttentionTrapPage: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let copy: BrainPetOnboardingCopy
    @State private var activeBubbles: [OnboardingAttentionBubbleModel] = []

    private var bubbles: [OnboardingAttentionBubbleModel] {
        [
            OnboardingAttentionBubbleModel(id: 1, text: \.bubbleLiked, color: Color(red: 1.0, green: 0.58, blue: 0.16), offset: CGSize(width: -110, height: -128)),
            OnboardingAttentionBubbleModel(id: 2, text: \.bubblePost, color: Color(red: 0.98, green: 0.23, blue: 0.28), offset: CGSize(width: 56, height: -92)),
            OnboardingAttentionBubbleModel(id: 3, text: \.bubbleMiss, color: Color(red: 0.72, green: 0.18, blue: 0.94), offset: CGSize(width: -104, height: 28)),
            OnboardingAttentionBubbleModel(id: 4, text: \.bubbleTalking, color: Color(red: 0.78, green: 0.18, blue: 0.88), offset: CGSize(width: 88, height: 76)),
            OnboardingAttentionBubbleModel(id: 5, text: \.bubbleTagged, color: Color(red: 0.20, green: 0.55, blue: 0.95), offset: CGSize(width: 112, height: -14)),
            OnboardingAttentionBubbleModel(id: 6, text: \.bubbleTrending, color: Color(red: 0.98, green: 0.48, blue: 0.20), offset: CGSize(width: -84, height: -78)),
            OnboardingAttentionBubbleModel(id: 7, text: \.bubbleMessage, color: Color(red: 0.25, green: 0.70, blue: 0.44), offset: CGSize(width: 84, height: -126)),
            OnboardingAttentionBubbleModel(id: 8, text: \.bubbleLive, color: Color(red: 0.92, green: 0.22, blue: 0.48), offset: CGSize(width: -98, height: 82)),
            OnboardingAttentionBubbleModel(id: 9, text: \.bubbleWait, color: Color(red: 0.55, green: 0.34, blue: 0.92), offset: CGSize(width: 22, height: 118)),
            OnboardingAttentionBubbleModel(id: 10, text: \.bubbleUnlock, color: Color(red: 0.95, green: 0.74, blue: 0.14), offset: CGSize(width: 112, height: 34))
        ]
    }

    var body: some View {
        let isCompactIPad = isBrainPetIPadCompatibilityLayout

        VStack(spacing: isCompactIPad ? 18 : 28) {
            Spacer(minLength: isCompactIPad ? 2 : 22)

            VStack(spacing: 10) {
                Text(copy.exploitedTitle)
                    .font(.system(size: isCompactIPad ? 34 : 38, weight: .black, design: .rounded))
                    .foregroundStyle(.black)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .minimumScaleFactor(0.72)

                Text(copy.exploitedSubtitle)
                    .font(.system(size: isCompactIPad ? 21 : 24, weight: .bold, design: .rounded))
                    .foregroundStyle(.black.opacity(0.82))
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .minimumScaleFactor(0.74)
            }
            .padding(.horizontal, 24)

            ZStack {
                BrainHeroArtView(size: isCompactIPad ? 246 : 302, stage: 7)
                    .opacity(0.92)
                    .scaleEffect(isCompactIPad ? 0.98 : 1.02)

                ForEach(activeBubbles) { bubble in
                    OnboardingAttentionBubble(
                        text: copy[keyPath: bubble.text],
                        dotColor: bubble.color,
                        isCompact: isCompactIPad
                    )
                    .offset(scaledBubbleOffset(bubble.offset))
                    .transition(reduceMotion ? .opacity : .scale(scale: 0.82).combined(with: .opacity))
                }
            }
            .frame(height: isCompactIPad ? 272 : 352)
            .padding(.horizontal, 14)

            VStack(spacing: 18) {
                Text(copy.attentionBody1)
                Text(copy.attentionBody2)
            }
            .font(.system(size: isCompactIPad ? 19 : 24, weight: .bold, design: .rounded))
            .foregroundStyle(secondaryLabelColor)
            .multilineTextAlignment(.center)
            .lineLimit(4)
            .minimumScaleFactor(0.72)
            .padding(.horizontal, 28)

            Spacer(minLength: isCompactIPad ? 4 : 12)
        }
        .task {
            activeBubbles = []
            if reduceMotion {
                activeBubbles = Array(bubbles.prefix(5))
                return
            }

            for (index, bubble) in bubbles.enumerated() {
                try? await Task.sleep(nanoseconds: UInt64(index == 0 ? 220_000_000 : 520_000_000))
                guard !Task.isCancelled else { return }

                withAnimation(.spring(response: 0.34, dampingFraction: 0.74)) {
                    if activeBubbles.count >= 5 {
                        activeBubbles.removeFirst()
                    }

                    activeBubbles.append(bubble)
                }
            }
        }
    }

    private func scaledBubbleOffset(_ offset: CGSize) -> CGSize {
        guard isBrainPetIPadCompatibilityLayout else { return offset }

        return CGSize(width: offset.width * 0.74, height: offset.height * 0.68)
    }
}

private struct OnboardingAttentionBubbleModel: Identifiable {
    let id: Int
    let text: KeyPath<BrainPetOnboardingCopy, String>
    let color: Color
    let offset: CGSize
}

private struct OnboardingAttentionBubble: View {
    let text: String
    let dotColor: Color
    var isCompact = false

    var body: some View {
        HStack(spacing: isCompact ? 8 : 10) {
            Circle()
                .fill(dotColor)
                .frame(width: isCompact ? 7 : 9, height: isCompact ? 7 : 9)

            Text(text)
                .font(.system(size: isCompact ? 13 : 15, weight: .black, design: .rounded))
                .foregroundStyle(.black.opacity(0.88))
                .lineLimit(1)
                .minimumScaleFactor(0.76)
        }
        .padding(.horizontal, isCompact ? 12 : 16)
        .padding(.vertical, isCompact ? 10 : 13)
        .brainLockGlassCapsule(
            tint: dotColor,
            isInteractive: false,
            fallbackFill: Color.white.opacity(0.72),
            shadowOpacity: 0.06
        )
    }
}

private struct TypewriterText: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let text: String
    let resetToken: String
    var startDelayNanoseconds: UInt64 = 0
    var characterDelayNanoseconds: UInt64 = 28_000_000

    @State private var displayedText = ""

    var body: some View {
        Text(displayedText)
            .task(id: resetToken) {
                await animateText()
            }
    }

    private func animateText() async {
        await MainActor.run {
            displayedText = ""
        }

        if reduceMotion {
            await MainActor.run {
                displayedText = text
            }
            return
        }

        if startDelayNanoseconds > 0 {
            try? await Task.sleep(nanoseconds: startDelayNanoseconds)
        }

        for character in text {
            guard !Task.isCancelled else { return }
            try? await Task.sleep(nanoseconds: characterDelayNanoseconds)
            guard !Task.isCancelled else { return }

            await MainActor.run {
                displayedText.append(character)
            }
        }
    }
}

private struct OnboardingTermsText: View {
    let copy: BrainPetOnboardingCopy
    private let legalLinkColor = Color(red: 0.30, green: 0.52, blue: 0.92)

    var body: some View {
        Text(agreementAttributedText)
            .tint(legalLinkColor)
    }

    private var agreementAttributedText: AttributedString {
        let markdown = copy.termsAgreementMarkdown(
            termsURL: brainLockTermsOfServiceURL,
            privacyURL: brainLockPrivacyPolicyURL
        )
        var attributedText = (try? AttributedString(markdown: markdown)) ?? AttributedString(copy.termsAgreementPlainText)

        for run in attributedText.runs {
            attributedText[run.range].foregroundColor = run.link == nil ? secondaryLabelColor : legalLinkColor
        }

        return attributedText
    }
}

private struct BrainPetOnboardingCopy {
    let language: AppLanguage

    var introTitle: String {
        switch language {
        case .korean:
            return "스크롤은 줄이고\n브레인은 살리기"
        case .japanese:
            return "スクロールを止めて\n脳を守ろう"
        case .simplifiedChinese:
            return "少刷一点\n救救大脑"
        case .traditionalChinese:
            return "少滑一點\n救救大腦"
        case .spanish:
            return "Deja de deslizar.\nCuida tu cerebro."
        case .portugueseBrazil:
            return "Pare de rolar.\nCuide do cérebro."
        case .german:
            return "Weniger Scrollen.\nMehr Hirn."
        case .french:
            return "Moins de scroll.\nPlus de cerveau."
        default:
            return "Stop scrolling.\nSave your brain."
        }
    }

    var introSubtitle: String {
        switch language {
        default:
            return ""
        }
    }

    var welcomeTitle: String {
        switch language {
        case .korean:
            return "BrainPet에 오신 걸\n환영해요"
        case .japanese:
            return "BrainPetへようこそ"
        case .simplifiedChinese:
            return "欢迎来到 BrainPet"
        case .traditionalChinese:
            return "歡迎來到 BrainPet"
        case .spanish:
            return "Bienvenido a BrainPet"
        case .portugueseBrazil:
            return "Bem-vindo ao BrainPet"
        case .german:
            return "Willkommen bei BrainPet"
        case .french:
            return "Bienvenue sur BrainPet"
        default:
            return "Welcome to BrainPet"
        }
    }

    var welcomeSubtitle: String {
        switch language {
        case .korean:
            return "이제 내 브레인을 돌볼 시간이에요."
        case .japanese:
            return "そろそろ脳をケアする時間です。"
        case .simplifiedChinese:
            return "是时候照顾你的大脑了。"
        case .traditionalChinese:
            return "是時候照顧你的大腦了。"
        case .spanish:
            return "Es hora de cuidar tu cerebro."
        case .portugueseBrazil:
            return "É hora de cuidar do seu cérebro."
        case .german:
            return "Zeit, dein Gehirn zu pflegen."
        case .french:
            return "Il est temps de prendre soin de ton cerveau."
        default:
            return "It’s time to take care of your brain."
        }
    }

    var meetTitle: String {
        switch language {
        case .korean:
            return "내 브레인을 만나보세요"
        case .japanese:
            return "あなたの脳ペットです"
        case .simplifiedChinese:
            return "认识你的大脑宠物"
        case .traditionalChinese:
            return "認識你的大腦寵物"
        case .spanish:
            return "Conoce a tu cerebro"
        case .portugueseBrazil:
            return "Conheça seu cérebro"
        case .german:
            return "Lern dein BrainPet kennen"
        case .french:
            return "Voici ton cerveau"
        default:
            return "Meet your brain pet"
        }
    }

    var meetSubtitle: String {
        switch language {
        case .korean:
            return "더 많이 스크롤할수록 브레인은 더 빨리 지쳐요."
        case .japanese:
            return "スクロールが増えるほど、脳は疲れていきます。"
        case .simplifiedChinese:
            return "刷得越多，大脑越容易被耗尽。"
        case .traditionalChinese:
            return "滑得越多，大腦越容易被耗盡。"
        case .spanish:
            return "Cuanto más deslizas, más se agota tu cerebro."
        case .portugueseBrazil:
            return "Quanto mais você rola, mais seu cérebro se desgasta."
        case .german:
            return "Je mehr du scrollst, desto schneller ist dein Gehirn platt."
        case .french:
            return "Plus tu scrolles, plus ton cerveau se fatigue."
        default:
            return "The more you scroll, the more your brain burns energy."
        }
    }

    var petNameTitle: String {
        switch language {
        case .korean:
            return "브레인펫 이름을\n정해주세요"
        case .japanese:
            return "BrainPetに名前を\nつけましょう"
        case .simplifiedChinese:
            return "给你的 BrainPet\n取个名字"
        case .traditionalChinese:
            return "幫你的 BrainPet\n取個名字"
        case .spanish:
            return "Ponle nombre a tu\nBrainPet"
        case .portugueseBrazil:
            return "Dê um nome ao seu\nBrainPet"
        case .german:
            return "Gib deinem BrainPet\neinen Namen"
        case .french:
            return "Donne un nom à ton\nBrainPet"
        default:
            return "Name your\nBrainPet"
        }
    }

    var petNameSubtitle: String {
        switch language {
        case .korean:
            return "앞으로 이 이름으로 회복을 도와줄게요."
        case .japanese:
            return "これからこの名前で回復をサポートします。"
        case .simplifiedChinese:
            return "之后它会用这个名字陪你恢复专注。"
        case .traditionalChinese:
            return "之後牠會用這個名字陪你恢復專注。"
        case .spanish:
            return "Lo usarás para cuidar tu enfoque cada día."
        case .portugueseBrazil:
            return "Você vai cuidar do foco com esse nome todos os dias."
        case .german:
            return "Mit diesem Namen hilft es dir täglich beim Erholen."
        case .french:
            return "Ce nom t’accompagnera pour reprendre le contrôle."
        default:
            return "This is the name you’ll see while rebuilding focus."
        }
    }

    var petNamePlaceholder: String {
        switch language {
        case .korean:
            return "예: 브레니"
        case .japanese:
            return "例：ブレニー"
        case .simplifiedChinese:
            return "例如：小脑袋"
        case .traditionalChinese:
            return "例如：小腦袋"
        case .spanish:
            return "Ej. Braini"
        case .portugueseBrazil:
            return "Ex.: Braini"
        case .german:
            return "z. B. Braini"
        case .french:
            return "Ex. Braini"
        default:
            return "e.g. Braini"
        }
    }

    var petNameHint: String {
        switch language {
        case .korean:
            return "나중에 설정에서 바꿀 수 있어요."
        case .japanese:
            return "あとで設定から変更できます。"
        case .simplifiedChinese:
            return "之后可以在设置里修改。"
        case .traditionalChinese:
            return "之後可以在設定裡修改。"
        case .spanish:
            return "Puedes cambiarlo más tarde en ajustes."
        case .portugueseBrazil:
            return "Você pode mudar depois nas configurações."
        case .german:
            return "Du kannst ihn später in den Einstellungen ändern."
        case .french:
            return "Tu peux le changer plus tard dans les réglages."
        default:
            return "You can change it later in Settings."
        }
    }

    var sliderTitle: String {
        switch language {
        case .korean:
            return "내 현재 상태 고르기"
        case .japanese:
            return "今の状態を選ぶ"
        case .simplifiedChinese:
            return "选择当前状态"
        case .traditionalChinese:
            return "選擇目前狀態"
        case .spanish:
            return "Elige tu estado actual"
        case .portugueseBrazil:
            return "Escolha seu estado atual"
        case .german:
            return "Wähle deinen Status"
        case .french:
            return "Choisis ton état actuel"
        default:
            return "Pick your current status"
        }
    }

    var exploitedTitle: String {
        switch language {
        case .korean:
            return "중독이 아니에요."
        case .japanese:
            return "依存だけではありません。"
        case .simplifiedChinese:
            return "这不只是上瘾。"
        case .traditionalChinese:
            return "這不只是上癮。"
        case .spanish:
            return "No es solo adicción."
        case .portugueseBrazil:
            return "Não é só vício."
        case .german:
            return "Du bist nicht nur süchtig."
        case .french:
            return "Ce n’est pas juste une addiction."
        default:
            return "You’re not addicted."
        }
    }

    var exploitedSubtitle: String {
        switch language {
        case .korean:
            return "브레인이 설계된 자극에 당하고 있어요."
        case .japanese:
            return "脳が設計された刺激に狙われています。"
        case .simplifiedChinese:
            return "你的大脑正在被设计好的刺激利用。"
        case .traditionalChinese:
            return "你的大腦正在被設計好的刺激利用。"
        case .spanish:
            return "Tu cerebro está siendo explotado."
        case .portugueseBrazil:
            return "Seu cérebro está sendo explorado."
        case .german:
            return "Dein Gehirn wird ausgenutzt."
        case .french:
            return "Ton cerveau est exploité."
        default:
            return "Your brain is being exploited."
        }
    }

    var attentionBody1: String {
        switch language {
        case .korean:
            return "요즘 앱은 집중력을 빼앗도록 설계돼 있어요."
        case .japanese:
            return "現代のアプリは注意を奪うように作られています。"
        case .simplifiedChinese:
            return "现代应用就是为了劫持注意力而设计。"
        case .traditionalChinese:
            return "現代 App 就是為了劫持注意力而設計。"
        case .spanish:
            return "Las apps modernas están diseñadas para secuestrar tu atención."
        case .portugueseBrazil:
            return "Apps modernos são feitos para sequestrar sua atenção."
        case .german:
            return "Moderne Apps sind darauf gebaut, Aufmerksamkeit zu kapern."
        case .french:
            return "Les apps modernes sont conçues pour détourner l’attention."
        default:
            return "Modern apps are engineered to hijack attention."
        }
    }

    var attentionBody2: String {
        switch language {
        case .korean:
            return "BrainPet은 앱을 지우지 않고도 다시 통제하게 도와줘요."
        case .japanese:
            return "BrainPetはアプリを消さずに主導権を取り戻します。"
        case .simplifiedChinese:
            return "BrainPet 帮你不删应用，也能重新掌控。"
        case .traditionalChinese:
            return "BrainPet 幫你不刪 App，也能重新掌控。"
        case .spanish:
            return "BrainPet te ayuda a recuperar el control sin borrar tus apps."
        case .portugueseBrazil:
            return "O BrainPet ajuda você a retomar o controle sem apagar apps."
        case .german:
            return "BrainPet hilft dir, Kontrolle zurückzuholen, ohne Apps zu löschen."
        case .french:
            return "BrainPet t’aide à reprendre le contrôle sans supprimer tes apps."
        default:
            return "BrainPet helps you take control without deleting your apps."
        }
    }

    var getStarted: String {
        switch language {
        case .korean: return "시작하기"
        case .japanese: return "始める"
        case .simplifiedChinese: return "开始"
        case .traditionalChinese: return "開始"
        case .spanish: return "Empezar"
        case .portugueseBrazil: return "Começar"
        case .german: return "Loslegen"
        case .french: return "Commencer"
        default: return "Get started"
        }
    }

    var continueTitle: String {
        switch language {
        case .korean: return "계속"
        case .japanese: return "続ける"
        case .simplifiedChinese: return "继续"
        case .traditionalChinese: return "繼續"
        case .spanish: return "Continuar"
        case .portugueseBrazil: return "Continuar"
        case .german: return "Weiter"
        case .french: return "Continuer"
        default: return "Continue"
        }
    }

    var goodToKnow: String {
        switch language {
        case .korean: return "알겠어요"
        case .japanese: return "理解しました"
        case .simplifiedChinese: return "明白了"
        case .traditionalChinese: return "了解"
        case .spanish: return "Entendido"
        case .portugueseBrazil: return "Entendi"
        case .german: return "Gut zu wissen"
        case .french: return "Compris"
        default: return "Good to know"
        }
    }

    var termsPrefix: String {
        switch language {
        case .korean: return "계속하면 다음에 동의하게 됩니다"
        case .japanese: return "続行すると同意したことになります"
        case .simplifiedChinese: return "继续即表示你同意"
        case .traditionalChinese: return "繼續即表示你同意"
        case .spanish: return "Al continuar, aceptas"
        case .portugueseBrazil: return "Ao continuar, você aceita"
        case .german: return "Mit dem Fortfahren stimmst du zu"
        case .french: return "En continuant, tu acceptes"
        default: return "By continuing, you agree to our"
        }
    }

    var termsAnd: String {
        switch language {
        case .korean, .japanese, .simplifiedChinese, .traditionalChinese: return "및"
        case .german: return "und"
        case .french: return "et"
        case .spanish: return "y"
        case .portugueseBrazil: return "e"
        default: return "and"
        }
    }

    var termsOfService: String {
        switch language {
        case .korean: return "이용약관"
        case .japanese: return "利用規約"
        case .simplifiedChinese: return "服务条款"
        case .traditionalChinese: return "服務條款"
        case .spanish: return "Términos"
        case .portugueseBrazil: return "Termos"
        case .german: return "Bedingungen"
        case .french: return "Conditions"
        default: return "Terms of Service"
        }
    }

    var privacyPolicy: String {
        switch language {
        case .korean: return "개인정보 처리방침"
        case .japanese: return "プライバシーポリシー"
        case .simplifiedChinese: return "隐私政策"
        case .traditionalChinese: return "隱私政策"
        case .spanish: return "Privacidad"
        case .portugueseBrazil: return "Privacidade"
        case .german: return "Datenschutz"
        case .french: return "Confidentialité"
        default: return "Privacy Policy"
        }
    }

    var termsAgreementPlainText: String {
        switch language {
        case .korean:
            return "계속하면 \(termsOfService) 및 \(privacyPolicy)에 동의하게 됩니다."
        case .japanese:
            return "続行すると、\(termsOfService)と\(privacyPolicy)に同意したことになります。"
        case .simplifiedChinese:
            return "继续即表示你同意\(termsOfService)和\(privacyPolicy)。"
        case .traditionalChinese:
            return "繼續即表示你同意\(termsOfService)和\(privacyPolicy)。"
        case .spanish:
            return "Al continuar, aceptas los \(termsOfService) y la \(privacyPolicy)."
        case .portugueseBrazil:
            return "Ao continuar, você aceita os \(termsOfService) e a \(privacyPolicy)."
        case .german:
            return "Mit dem Fortfahren stimmst du den \(termsOfService) und dem \(privacyPolicy) zu."
        case .french:
            return "En continuant, tu acceptes les \(termsOfService) et la \(privacyPolicy)."
        default:
            return "By continuing, you agree\nto our \(termsOfService) and \(privacyPolicy)."
        }
    }

    func termsAgreementMarkdown(termsURL: URL, privacyURL: URL) -> String {
        let termsLink = "[\(termsOfService)](\(termsURL.absoluteString))"
        let privacyLink = "[\(privacyPolicy)](\(privacyURL.absoluteString))"

        switch language {
        case .korean:
            return "계속하면 \(termsLink) 및 \(privacyLink)에 동의하게 됩니다."
        case .japanese:
            return "続行すると、\(termsLink)と\(privacyLink)に同意したことになります。"
        case .simplifiedChinese:
            return "继续即表示你同意\(termsLink)和\(privacyLink)。"
        case .traditionalChinese:
            return "繼續即表示你同意\(termsLink)和\(privacyLink)。"
        case .spanish:
            return "Al continuar, aceptas los \(termsLink) y la \(privacyLink)."
        case .portugueseBrazil:
            return "Ao continuar, você aceita os \(termsLink) e a \(privacyLink)."
        case .german:
            return "Mit dem Fortfahren stimmst du den \(termsLink) und dem \(privacyLink) zu."
        case .french:
            return "En continuant, tu acceptes les \(termsLink) et la \(privacyLink)."
        default:
            return "By continuing, you agree\nto our \(termsLink) and \(privacyLink)."
        }
    }

    var sliderHealthy: String {
        switch language {
        case .korean: return "말짱"
        case .japanese: return "健康"
        case .simplifiedChinese: return "健康"
        case .traditionalChinese: return "健康"
        case .spanish: return "Sano"
        case .portugueseBrazil: return "Saudável"
        case .german: return "Fit"
        case .french: return "Sain"
        default: return "Healthy"
        }
    }

    var sliderFullRot: String {
        switch language {
        case .korean: return "풀 방전"
        case .japanese: return "限界"
        case .simplifiedChinese: return "完全透支"
        case .traditionalChinese: return "完全透支"
        case .spanish: return "Fundido"
        case .portugueseBrazil: return "Esgotado"
        case .german: return "Platt"
        case .french: return "Épuisé"
        default: return "Full rot"
        }
    }

    var stage1Name: String { localizedStageName(english: "Brain Flex", korean: "브레인 플렉스") }
    var stage2Name: String { localizedStageName(english: "Sharp Brain", korean: "말짱 브레인") }
    var stage3Name: String { localizedStageName(english: "Pickled Brain", korean: "브레인 절임") }
    var stage4Name: String { localizedStageName(english: "Stale Brain", korean: "브레인 찌듦") }
    var stage5Name: String { localizedStageName(english: "Brain Crash", korean: "브레인 떡락") }
    var stage6Name: String { localizedStageName(english: "Brain Wreck", korean: "브레인 폐급") }
    var stage7Name: String { localizedStageName(english: "Brain Dead", korean: "브레인 사망") }

    var bubbleLiked: String {
        switch language {
        case .korean: return "누가 좋아요 눌렀어요"
        case .japanese: return "誰かがいいねしました"
        case .simplifiedChinese: return "有人点赞了"
        case .traditionalChinese: return "有人按讚了"
        case .spanish: return "A alguien le gustó"
        case .portugueseBrazil: return "Alguém curtiu"
        case .german: return "Jemand hat geliked"
        case .french: return "Quelqu’un a aimé"
        default: return "Someone liked"
        }
    }

    var bubblePost: String {
        switch language {
        case .korean: return "새 게시물이 떴어요"
        case .japanese: return "新しい投稿があります"
        case .simplifiedChinese: return "新帖子来了"
        case .traditionalChinese: return "新貼文來了"
        case .spanish: return "Nueva publicación"
        case .portugueseBrazil: return "Post novo no ar"
        case .german: return "Neuer Post ist da"
        case .french: return "Nouveau post"
        default: return "New post just dropped"
        }
    }

    var bubbleMiss: String {
        switch language {
        case .korean: return "놓치지 마세요"
        case .japanese: return "見逃さないで"
        case .simplifiedChinese: return "别错过"
        case .traditionalChinese: return "別錯過"
        case .spanish: return "No te lo pierdas"
        case .portugueseBrazil: return "Não perca"
        case .german: return "Nicht verpassen"
        case .french: return "Ne rate pas ça"
        default: return "Don’t miss this"
        }
    }

    var bubbleTalking: String {
        switch language {
        case .korean: return "다들 얘기 중이에요"
        case .japanese: return "みんな話しています"
        case .simplifiedChinese: return "大家都在聊"
        case .traditionalChinese: return "大家都在聊"
        case .spanish: return "Todos hablan de esto"
        case .portugueseBrazil: return "Todo mundo falando"
        case .german: return "Alle reden darüber"
        case .french: return "Tout le monde en parle"
        default: return "People are talking"
        }
    }

    var bubbleTagged: String {
        switch language {
        case .korean: return "당신이 태그됐어요"
        case .japanese: return "タグ付けされました"
        case .simplifiedChinese: return "有人提到了你"
        case .traditionalChinese: return "有人提到了你"
        case .spanish: return "Te etiquetaron"
        case .portugueseBrazil: return "Marcaram você"
        case .german: return "Du wurdest markiert"
        case .french: return "On t’a identifié"
        default: return "You were tagged"
        }
    }

    var bubbleTrending: String {
        switch language {
        case .korean: return "지금 뜨는 중"
        case .japanese: return "今話題です"
        case .simplifiedChinese: return "正在热门"
        case .traditionalChinese: return "正在熱門"
        case .spanish: return "Está en tendencia"
        case .portugueseBrazil: return "Está bombando"
        case .german: return "Trend gerade"
        case .french: return "Ça fait le buzz"
        default: return "Trending now"
        }
    }

    var bubbleMessage: String {
        switch language {
        case .korean: return "새 메시지가 왔어요"
        case .japanese: return "新しいメッセージ"
        case .simplifiedChinese: return "新消息来了"
        case .traditionalChinese: return "新訊息來了"
        case .spanish: return "Nuevo mensaje"
        case .portugueseBrazil: return "Mensagem nova"
        case .german: return "Neue Nachricht"
        case .french: return "Nouveau message"
        default: return "New message"
        }
    }

    var bubbleLive: String {
        switch language {
        case .korean: return "지금 라이브 중"
        case .japanese: return "ライブ配信中"
        case .simplifiedChinese: return "正在直播"
        case .traditionalChinese: return "正在直播"
        case .spanish: return "En vivo ahora"
        case .portugueseBrazil: return "Ao vivo agora"
        case .german: return "Jetzt live"
        case .french: return "En direct"
        default: return "Live right now"
        }
    }

    var bubbleWait: String {
        switch language {
        case .korean: return "잠깐만 봐요"
        case .japanese: return "少しだけ見て"
        case .simplifiedChinese: return "就看一下"
        case .traditionalChinese: return "就看一下"
        case .spanish: return "Solo mira esto"
        case .portugueseBrazil: return "Só dá uma olhada"
        case .german: return "Nur kurz schauen"
        case .french: return "Juste un coup d’œil"
        default: return "Just one peek"
        }
    }

    var bubbleUnlock: String {
        switch language {
        case .korean: return "보상 받아가세요"
        case .japanese: return "報酬を受け取って"
        case .simplifiedChinese: return "领取奖励"
        case .traditionalChinese: return "領取獎勵"
        case .spanish: return "Reclama tu premio"
        case .portugueseBrazil: return "Pegue sua recompensa"
        case .german: return "Belohnung abholen"
        case .french: return "Récupère ta récompense"
        default: return "Claim your reward"
        }
    }

    var personalizeTitle: String {
        localized(
            en: "Let’s personalize\nBrainPet for you",
            ko: "나에게 맞는\nBrainPet 만들기",
            ja: "あなた向けに\nBrainPetを調整しましょう",
            zhHans: "为你定制\nBrainPet",
            zhHant: "為你客製\nBrainPet",
            es: "Personalicemos\nBrainPet para ti",
            ptBR: "Vamos personalizar\no BrainPet para você",
            de: "Lass uns BrainPet\nauf dich anpassen",
            fr: "Personnalisons\nBrainPet pour toi"
        )
    }

    var personalizeSubtitle: String {
        localized(
            en: "Your answers help us map your attention patterns",
            ko: "답변을 바탕으로 집중 패턴을 맞춰볼게요",
            ja: "回答から注意のパターンを把握します",
            zhHans: "你的回答会帮助我们了解注意力模式",
            zhHant: "你的回答會幫助我們了解注意力模式",
            es: "Tus respuestas nos ayudan a entender tus patrones de atención",
            ptBR: "Suas respostas ajudam a mapear seus padrões de atenção",
            de: "Deine Antworten helfen, deine Aufmerksamkeitsmuster zu verstehen",
            fr: "Tes réponses nous aident à comprendre tes schémas d’attention"
        )
    }

    var personalizeButton: String {
        localized(en: "Let’s do it", ko: "맞춤 설정 시작", ja: "始めましょう", zhHans: "开始设置", zhHant: "開始設定", es: "Vamos", ptBR: "Vamos lá", de: "Los geht’s", fr: "C’est parti")
    }

    var analyzeButton: String {
        localized(en: "Analyze my brain", ko: "내 브레인 분석하기", ja: "脳を分析する", zhHans: "分析我的大脑", zhHant: "分析我的大腦", es: "Analizar mi cerebro", ptBR: "Analisar meu cérebro", de: "Mein Gehirn analysieren", fr: "Analyser mon cerveau")
    }

    var makesSense: String {
        localized(en: "Makes sense", ko: "맞는 것 같아요", ja: "納得です", zhHans: "有道理", zhHant: "有道理", es: "Tiene sentido", ptBR: "Faz sentido", de: "Ergibt Sinn", fr: "Ça me parle")
    }

    var finishSetup: String {
        localized(en: "Finish setup", ko: "설정 완료", ja: "設定を完了", zhHans: "完成设置", zhHant: "完成設定", es: "Terminar configuración", ptBR: "Concluir configuração", de: "Einrichtung abschließen", fr: "Terminer la configuration")
    }

    var discoverySourceQuestionTitle: String {
        localized(en: "How did you hear about us?", ko: "우리 앱을 어디서 알게 되었나요?", ja: "このアプリをどこで知りましたか？", zhHans: "你是在哪里知道我们的？", zhHant: "你是在哪裡知道我們的？", es: "¿Dónde nos conociste?", ptBR: "Onde você conheceu o app?", de: "Wo hast du von uns erfahren?", fr: "Où nous as-tu découverts ?")
    }

    var goalQuestionTitle: String {
        localized(en: "What is your goal with the app?", ko: "BrainPet으로 무엇을 바꾸고 싶나요?", ja: "このアプリで何を変えたいですか？", zhHans: "你想用 BrainPet 改变什么？", zhHant: "你想用 BrainPet 改變什麼？", es: "¿Cuál es tu objetivo con la app?", ptBR: "Qual é seu objetivo com o app?", de: "Was ist dein Ziel mit der App?", fr: "Quel est ton objectif avec l’app ?")
    }

    var impactQuestionTitle: String {
        localized(en: "How does screen time affect you the most?", ko: "스크린타임이 가장 크게 건드리는 부분은?", ja: "スクリーンタイムの一番の影響は？", zhHans: "屏幕时间最影响你的哪一部分？", zhHant: "螢幕時間最影響你的哪一部分？", es: "¿Cómo te afecta más el tiempo de pantalla?", ptBR: "Como o tempo de tela mais afeta você?", de: "Wie wirkt sich Bildschirmzeit am stärksten aus?", fr: "Comment le temps d’écran t’affecte le plus ?")
    }

    var personaQuestionTitle: String {
        localized(en: "Which best describes you?", ko: "나와 가장 가까운 유형은?", ja: "あなたに一番近いのは？", zhHans: "哪一个最像你？", zhHant: "哪一個最像你？", es: "¿Qué te describe mejor?", ptBR: "O que mais combina com você?", de: "Was beschreibt dich am besten?", fr: "Qu’est-ce qui te décrit le mieux ?")
    }

    var vulnerableTimeQuestionTitle: String {
        localized(en: "When do you usually lose control?", ko: "보통 언제 가장 무너지나요?", ja: "いつ一番コントロールを失いますか？", zhHans: "你通常什么时候最容易失控？", zhHant: "你通常什麼時候最容易失控？", es: "¿Cuándo sueles perder el control?", ptBR: "Quando você costuma perder o controle?", de: "Wann verlierst du meist die Kontrolle?", fr: "Quand perds-tu le plus le contrôle ?")
    }

    var triedBeforeQuestionTitle: String {
        localized(en: "Have you tried to reduce screen time before?", ko: "전에 스크린타임을 줄여본 적 있나요?", ja: "以前スクリーンタイムを減らそうとしましたか？", zhHans: "你以前试过减少屏幕时间吗？", zhHant: "你以前試過減少螢幕時間嗎？", es: "¿Has intentado reducir tu tiempo de pantalla?", ptBR: "Você já tentou reduzir o tempo de tela?", de: "Hast du schon versucht, Bildschirmzeit zu reduzieren?", fr: "As-tu déjà essayé de réduire ton temps d’écran ?")
    }

    var factsTitle: String {
        localized(en: "Did you know?", ko: "알고 있었나요?", ja: "知っていましたか？", zhHans: "你知道吗？", zhHant: "你知道嗎？", es: "¿Sabías que...?", ptBR: "Você sabia?", de: "Wusstest du schon?", fr: "Le savais-tu ?")
    }

    var ageQuestionTitle: String {
        localized(en: "How old are you?", ko: "나이를 선택해주세요", ja: "年齢を教えてください", zhHans: "你的年龄是？", zhHant: "你的年齡是？", es: "¿Qué edad tienes?", ptBR: "Quantos anos você tem?", de: "Wie alt bist du?", fr: "Quel âge as-tu ?")
    }

    var dailyScreenTimeTitle: String {
        localized(en: "How much time do you spend on screens daily?", ko: "하루에 화면을 얼마나 보나요?", ja: "1日にどれくらい画面を見ますか？", zhHans: "你每天看屏幕多久？", zhHant: "你每天看螢幕多久？", es: "¿Cuánto tiempo pasas en pantallas al día?", ptBR: "Quanto tempo você passa em telas por dia?", de: "Wie viel Zeit verbringst du täglich am Bildschirm?", fr: "Combien de temps passes-tu sur les écrans chaque jour ?")
    }

    var dailyScreenTimeSubtitle: String {
        localized(en: "You can tell the truth", ko: "솔직하게 골라도 괜찮아요", ja: "正直に答えて大丈夫です", zhHans: "可以说实话", zhHant: "可以說實話", es: "Puedes decir la verdad", ptBR: "Pode falar a verdade", de: "Du kannst ehrlich sein", fr: "Tu peux dire la vérité")
    }

    var dailyScreenTimeWarning: String {
        localized(en: "That is a serious chunk of your day", ko: "하루에서 꽤 큰 비중이에요", ja: "1日の中でかなり大きな割合です", zhHans: "这已经占了你一天中很大一部分", zhHant: "這已經占了你一天中很大一部分", es: "Es una parte importante de tu día", ptBR: "É uma parte grande do seu dia", de: "Das ist ein großer Teil deines Tages", fr: "C’est une grosse partie de ta journée")
    }

    var dailyMinimumLabel: String { localized(en: "0h", ko: "0시간", ja: "0時間", zhHans: "0小时", zhHant: "0小時", es: "0 h", ptBR: "0 h", de: "0 Std.", fr: "0 h") }
    var dailyMaximumLabel: String { localized(en: "12h+", ko: "12시간+", ja: "12時間+", zhHans: "12小时+", zhHant: "12小時+", es: "12 h+", ptBR: "12 h+", de: "12 Std.+", fr: "12 h+") }

    var analysisHabits: String {
        localized(en: "Analyzing your habits...", ko: "사용 습관 분석 중...", ja: "習慣を分析中...", zhHans: "正在分析你的习惯...", zhHant: "正在分析你的習慣...", es: "Analizando tus hábitos...", ptBR: "Analisando seus hábitos...", de: "Gewohnheiten werden analysiert...", fr: "Analyse de tes habitudes...")
    }

    var analysisProfile: String {
        localized(en: "Calculating your BrainPet profile...", ko: "BrainPet 프로필 계산 중...", ja: "BrainPetプロフィールを計算中...", zhHans: "正在计算你的 BrainPet 档案...", zhHant: "正在計算你的 BrainPet 檔案...", es: "Calculando tu perfil BrainPet...", ptBR: "Calculando seu perfil BrainPet...", de: "BrainPet-Profil wird berechnet...", fr: "Calcul de ton profil BrainPet...")
    }

    var analysisInsights: String {
        localized(en: "Generating your reset plan...", ko: "회복 플랜 생성 중...", ja: "リセットプランを作成中...", zhHans: "正在生成重置计划...", zhHant: "正在產生重置計畫...", es: "Generando tu plan de reinicio...", ptBR: "Gerando seu plano de reset...", de: "Reset-Plan wird erstellt...", fr: "Création de ton plan de reset...")
    }

    var analysisAccessibilityLabel: String {
        localized(en: "BrainPet is analyzing your onboarding answers.", ko: "BrainPet이 온보딩 답변을 분석하고 있습니다.", ja: "BrainPetがオンボーディングの回答を分析しています。", zhHans: "BrainPet 正在分析你的引导回答。", zhHant: "BrainPet 正在分析你的引導回答。", es: "BrainPet está analizando tus respuestas.", ptBR: "O BrainPet está analisando suas respostas.", de: "BrainPet analysiert deine Antworten.", fr: "BrainPet analyse tes réponses.")
    }

    var profilePrefix: String {
        localized(en: "Your attention profile is", ko: "당신의 집중 프로필은", ja: "あなたの注意プロフィールは", zhHans: "你的注意力档案是", zhHant: "你的注意力檔案是", es: "Tu perfil de atención es", ptBR: "Seu perfil de atenção é", de: "Dein Aufmerksamkeitsprofil ist", fr: "Ton profil d’attention est")
    }

    var profileCheckFrequency: String {
        localized(en: "Check frequency", ko: "확인 빈도", ja: "チェック頻度", zhHans: "查看频率", zhHant: "查看頻率", es: "Frecuencia de revisión", ptBR: "Frequência de checagem", de: "Check-Häufigkeit", fr: "Fréquence de vérification")
    }

    var profileVulnerability: String {
        localized(en: "Daytime vulnerability", ko: "취약 시간대", ja: "弱くなりやすい時間帯", zhHans: "易失控时段", zhHant: "易失控時段", es: "Momento vulnerable", ptBR: "Horário vulnerável", de: "Anfällige Tageszeit", fr: "Moment vulnérable")
    }

    var profileLow: String { localized(en: "Low", ko: "낮음", ja: "低い", zhHans: "低", zhHant: "低", es: "Bajo", ptBR: "Baixo", de: "Niedrig", fr: "Faible") }
    var profileHigh: String { localized(en: "High", ko: "높음", ja: "高い", zhHans: "高", zhHant: "高", es: "Alto", ptBR: "Alto", de: "Hoch", fr: "Élevé") }
    var profileMornings: String { localized(en: "Mornings", ko: "아침", ja: "朝", zhHans: "早上", zhHant: "早上", es: "Mañanas", ptBR: "Manhãs", de: "Morgens", fr: "Matin") }
    var profileEvenings: String { localized(en: "Evenings", ko: "저녁", ja: "夜", zhHans: "晚上", zhHant: "晚上", es: "Noches", ptBR: "Noites", de: "Abends", fr: "Soir") }

    func profileTitle(for kind: BrainPetAttentionProfileKind) -> String {
        switch kind {
        case .compulsiveChecker:
            return localized(en: "The Compulsive Checker", ko: "반사 확인러", ja: "反射チェック型", zhHans: "反射查看型", zhHant: "反射查看型", es: "El revisor compulsivo", ptBR: "O checador compulsivo", de: "Der Zwangs-Checker", fr: "Le vérificateur compulsif")
        case .nightDrifter:
            return localized(en: "The Night Drifter", ko: "밤샘 스크롤러", ja: "夜ふかし漂流型", zhHans: "夜间漂流型", zhHant: "夜間漂流型", es: "El noctámbulo del scroll", ptBR: "O navegante noturno", de: "Der Nacht-Drifter", fr: "Le dériveur nocturne")
        case .focusLeaker:
            return localized(en: "The Focus Leaker", ko: "집중 누수형", ja: "集中漏れ型", zhHans: "专注流失型", zhHant: "專注流失型", es: "La fuga de foco", ptBR: "O vazamento de foco", de: "Der Fokus-Leaker", fr: "La fuite de focus")
        case .overstimulatedBrain:
            return localized(en: "The Overheated Brain", ko: "과열 브레인", ja: "過熱ブレイン型", zhHans: "过热大脑型", zhHant: "過熱大腦型", es: "El cerebro sobrecalentado", ptBR: "O cérebro superaquecido", de: "Das überhitzte Gehirn", fr: "Le cerveau en surchauffe")
        }
    }

    func profileDescription(for kind: BrainPetAttentionProfileKind) -> String {
        switch kind {
        case .compulsiveChecker:
            return localized(en: "Short checks turn into long sessions, driven by automatic habits rather than intention.", ko: "잠깐 확인이 긴 세션으로 바뀌고, 의도보다 습관이 먼저 움직여요.", ja: "少しの確認が長いセッションになり、意図より習慣が先に動きます。", zhHans: "短暂查看容易变成长时间停留，更多是习惯驱动而不是主动选择。", zhHant: "短暫查看容易變成長時間停留，更多是習慣驅動而不是主動選擇。", es: "Las revisiones cortas se vuelven sesiones largas, guiadas por hábito más que intención.", ptBR: "Checagens rápidas viram sessões longas, guiadas mais por hábito do que intenção.", de: "Kurze Checks werden zu langen Sessions, eher aus Gewohnheit als Absicht.", fr: "Les petits checks deviennent de longues sessions, guidées par l’habitude plus que l’intention.")
        case .nightDrifter:
            return localized(en: "Your brain is most vulnerable when the day slows down and one more scroll feels harmless.", ko: "하루가 느슨해지는 시간에 브레인이 가장 약해지고, 한 번 더 스크롤이 쉽게 시작돼요.", ja: "1日が落ち着く時間ほど脳が弱くなり、もう少しだけが始まりやすいタイプです。", zhHans: "一天慢下来时，大脑最容易松动，“再刷一下”就会开始。", zhHant: "一天慢下來時，大腦最容易鬆動，「再滑一下」就會開始。", es: "Tu cerebro es más vulnerable cuando baja el ritmo del día y otro scroll parece inofensivo.", ptBR: "Seu cérebro fica mais vulnerável quando o dia desacelera e mais uma rolagem parece inofensiva.", de: "Dein Gehirn ist am anfälligsten, wenn der Tag ruhiger wird und ein weiterer Scroll harmlos wirkt.", fr: "Ton cerveau est plus vulnérable quand la journée ralentit et qu’un scroll de plus semble anodin.")
        case .focusLeaker:
            return localized(en: "Tiny interruptions leak focus before you notice, making it harder to start or finish deep work.", ko: "작은 확인들이 집중력을 새어나가게 해서, 깊은 일을 시작하거나 끝내기 어려워져요.", ja: "小さな中断が集中を少しずつ漏らし、深い作業の開始や完了を難しくします。", zhHans: "细小打断会悄悄泄掉专注力，让深度工作更难开始或完成。", zhHant: "細小打斷會悄悄漏掉專注力，讓深度工作更難開始或完成。", es: "Pequeñas interrupciones drenan el foco y hacen más difícil empezar o terminar trabajo profundo.", ptBR: "Pequenas interrupções vazam seu foco e dificultam começar ou terminar trabalho profundo.", de: "Kleine Unterbrechungen lassen Fokus auslaufen und erschweren tiefes Arbeiten.", fr: "De petites interruptions font fuir ton focus et rendent le travail profond plus difficile.")
        case .overstimulatedBrain:
            return localized(en: "Your brain gets overloaded by too many rewards, alerts, and fast switches in a short window.", ko: "짧은 시간 안에 보상, 알림, 전환이 몰리면서 브레인이 쉽게 과열돼요.", ja: "短時間に報酬、通知、切り替えが重なり、脳が過熱しやすいタイプです。", zhHans: "短时间内太多奖励、提醒和切换，会让大脑快速过载。", zhHant: "短時間內太多獎勵、提醒和切換，會讓大腦快速過載。", es: "Tu cerebro se sobrecarga con demasiadas recompensas, alertas y cambios rápidos.", ptBR: "Seu cérebro sobrecarrega com recompensas, alertas e trocas rápidas demais.", de: "Dein Gehirn überlädt durch zu viele Belohnungen, Alerts und schnelle Wechsel.", fr: "Ton cerveau surcharge avec trop de récompenses, d’alertes et de changements rapides.")
        }
    }

    func profilePercent(_ value: Double) -> String {
        "\(Int((value * 100).rounded()))%"
    }

    var goalImproveFocus: String { localized(en: "Improve focus", ko: "집중력 회복", ja: "集中力を高める", zhHans: "提升专注力", zhHant: "提升專注力", es: "Mejorar la concentración", ptBR: "Melhorar o foco", de: "Fokus verbessern", fr: "Améliorer la concentration") }
    var sourceAppStore: String { localized(en: "App Store", ko: "앱스토어", ja: "App Store", zhHans: "App Store", zhHant: "App Store", es: "App Store", ptBR: "App Store", de: "App Store", fr: "App Store") }
    var sourceInstagram: String { localized(en: "Instagram", ko: "인스타그램", ja: "Instagram", zhHans: "Instagram", zhHant: "Instagram", es: "Instagram", ptBR: "Instagram", de: "Instagram", fr: "Instagram") }
    var sourceTikTok: String { localized(en: "TikTok", ko: "틱톡", ja: "TikTok", zhHans: "TikTok", zhHant: "TikTok", es: "TikTok", ptBR: "TikTok", de: "TikTok", fr: "TikTok") }
    var sourceYouTube: String { localized(en: "YouTube", ko: "유튜브", ja: "YouTube", zhHans: "YouTube", zhHant: "YouTube", es: "YouTube", ptBR: "YouTube", de: "YouTube", fr: "YouTube") }
    var sourceThreads: String { localized(en: "Threads", ko: "쓰레드", ja: "Threads", zhHans: "Threads", zhHant: "Threads", es: "Threads", ptBR: "Threads", de: "Threads", fr: "Threads") }
    var sourceGoogle: String { localized(en: "Google", ko: "구글", ja: "Google", zhHans: "Google", zhHant: "Google", es: "Google", ptBR: "Google", de: "Google", fr: "Google") }
    var sourceX: String { localized(en: "X", ko: "X", ja: "X", zhHans: "X", zhHant: "X", es: "X", ptBR: "X", de: "X", fr: "X") }
    var sourceOther: String { localized(en: "Other", ko: "기타", ja: "その他", zhHans: "其他", zhHant: "其他", es: "Otro", ptBR: "Outro", de: "Andere", fr: "Autre") }

    var goalReduceScrolling: String { localized(en: "Reduce mindless scrolling", ko: "무의식 스크롤 줄이기", ja: "無意識のスクロールを減らす", zhHans: "减少无意识刷屏", zhHant: "減少無意識滑手機", es: "Reducir el scroll automático", ptBR: "Reduzir rolagem sem pensar", de: "Gedankenloses Scrollen reduzieren", fr: "Réduire le scroll automatique") }
    var goalSleepBetter: String { localized(en: "Sleep better", ko: "수면 개선", ja: "睡眠を良くする", zhHans: "睡得更好", zhHant: "睡得更好", es: "Dormir mejor", ptBR: "Dormir melhor", de: "Besser schlafen", fr: "Mieux dormir") }
    var goalBePresent: String { localized(en: "Be more present", ko: "현재에 더 집중하기", ja: "今に集中する", zhHans: "更专注当下", zhHant: "更專注當下", es: "Estar más presente", ptBR: "Estar mais presente", de: "Präsenter sein", fr: "Être plus présent") }
    var goalBeProductive: String { localized(en: "Be more productive", ko: "생산성 높이기", ja: "もっと生産的になる", zhHans: "更高效", zhHant: "更高效", es: "Ser más productivo", ptBR: "Ser mais produtivo", de: "Produktiver sein", fr: "Être plus productif") }
    var goalJustCurious: String { localized(en: "Just curious", ko: "그냥 궁금해서", ja: "少し気になるだけ", zhHans: "只是好奇", zhHant: "只是好奇", es: "Solo curiosidad", ptBR: "Só curiosidade", de: "Nur neugierig", fr: "Juste curieux") }

    var impactFocusLoss: String { localized(en: "No focus / procrastination", ko: "집중 안 됨 / 미루기", ja: "集中できない / 先延ばし", zhHans: "无法专注 / 拖延", zhHant: "無法專注 / 拖延", es: "Falta de foco / procrastinación", ptBR: "Sem foco / procrastinação", de: "Kein Fokus / Aufschieben", fr: "Manque de focus / procrastination") }
    var impactOverstimulated: String { localized(en: "Anxiety / overstimulation", ko: "불안 / 과자극", ja: "不安 / 刺激過多", zhHans: "焦虑 / 过度刺激", zhHant: "焦慮 / 過度刺激", es: "Ansiedad / sobreestimulación", ptBR: "Ansiedade / estímulo demais", de: "Unruhe / Überreizung", fr: "Anxiété / surstimulation") }
    var impactBadSleep: String { localized(en: "Bad sleep", ko: "수면 망가짐", ja: "睡眠の質が下がる", zhHans: "睡眠变差", zhHant: "睡眠變差", es: "Mal sueño", ptBR: "Sono ruim", de: "Schlechter Schlaf", fr: "Mauvais sommeil") }
    var impactProductivityLoss: String { localized(en: "Productivity loss", ko: "생산성 손실", ja: "生産性の低下", zhHans: "效率下降", zhHant: "效率下降", es: "Pérdida de productividad", ptBR: "Perda de produtividade", de: "Produktivitätsverlust", fr: "Perte de productivité") }
    var impactFried: String { localized(en: "My brain feels fried", ko: "브레인이 튀겨진 느낌", ja: "脳が焼き切れた感じ", zhHans: "感觉大脑被炸干了", zhHant: "感覺大腦被炸乾了", es: "Siento el cerebro frito", ptBR: "Meu cérebro parece frito", de: "Mein Gehirn fühlt sich frittiert an", fr: "J’ai le cerveau grillé") }
    var impactRelationships: String { localized(en: "Less time with people I care about", ko: "소중한 사람과의 시간 감소", ja: "大切な人との時間が減る", zhHans: "陪重要的人变少", zhHant: "陪重要的人變少", es: "Menos tiempo con gente importante", ptBR: "Menos tempo com pessoas importantes", de: "Weniger Zeit mit wichtigen Menschen", fr: "Moins de temps avec mes proches") }

    var personaCreator: String { localized(en: "Builder / Creator", ko: "빌더 / 크리에이터", ja: "ビルダー / クリエイター", zhHans: "创造者 / 创作者", zhHant: "創造者 / 創作者", es: "Builder / creador", ptBR: "Builder / criador", de: "Builder / Creator", fr: "Builder / créateur") }
    var personaKnowledgeWorker: String { localized(en: "Knowledge worker", ko: "지식 근로자", ja: "知識労働者", zhHans: "知识工作者", zhHant: "知識工作者", es: "Trabajador del conocimiento", ptBR: "Trabalhador do conhecimento", de: "Wissensarbeiter", fr: "Travailleur du savoir") }
    var personaFounder: String { localized(en: "Founder / Entrepreneur", ko: "창업자 / 사업가", ja: "創業者 / 起業家", zhHans: "创始人 / 创业者", zhHant: "創辦人 / 創業者", es: "Fundador / emprendedor", ptBR: "Fundador / empreendedor", de: "Gründer / Unternehmer", fr: "Fondateur / entrepreneur") }
    var personaAthlete: String { localized(en: "Sports / Athlete", ko: "운동 / 선수", ja: "スポーツ / アスリート", zhHans: "运动 / 运动员", zhHant: "運動 / 運動員", es: "Deporte / atleta", ptBR: "Esporte / atleta", de: "Sport / Athlet", fr: "Sport / athlète") }
    var personaStudent: String { localized(en: "Student", ko: "학생", ja: "学生", zhHans: "学生", zhHant: "學生", es: "Estudiante", ptBR: "Estudante", de: "Student", fr: "Étudiant") }
    var personaBetterLife: String { localized(en: "Just trying to live better", ko: "그냥 더 잘 살고 싶음", ja: "少しでも良く暮らしたい", zhHans: "只是想过得更好", zhHant: "只是想過得更好", es: "Solo quiero vivir mejor", ptBR: "Só quero viver melhor", de: "Ich will einfach besser leben", fr: "Je veux juste mieux vivre") }

    var timeMorning: String { localized(en: "Mornings", ko: "아침", ja: "朝", zhHans: "早上", zhHant: "早上", es: "Mañanas", ptBR: "Manhãs", de: "Morgens", fr: "Le matin") }
    var timeDaytime: String { localized(en: "During the day", ko: "낮 시간", ja: "日中", zhHans: "白天", zhHant: "白天", es: "Durante el día", ptBR: "Durante o dia", de: "Tagsüber", fr: "Pendant la journée") }
    var timeEvening: String { localized(en: "Evenings", ko: "저녁", ja: "夜", zhHans: "晚上", zhHant: "晚上", es: "Noches", ptBR: "Noites", de: "Abends", fr: "Le soir") }
    var timeAllDay: String { localized(en: "All day", ko: "하루 종일", ja: "一日中", zhHans: "一整天", zhHant: "一整天", es: "Todo el día", ptBR: "O dia todo", de: "Den ganzen Tag", fr: "Toute la journée") }
    var timeNotSure: String { localized(en: "Not sure", ko: "잘 모르겠어요", ja: "わからない", zhHans: "不确定", zhHant: "不確定", es: "No estoy seguro", ptBR: "Não sei", de: "Nicht sicher", fr: "Je ne sais pas") }

    var triedDidNotStick: String { localized(en: "Yes, didn’t stick", ko: "네, 오래 못 갔어요", ja: "はい、続きませんでした", zhHans: "试过，但没坚持住", zhHant: "試過，但沒堅持住", es: "Sí, no duró", ptBR: "Sim, não durou", de: "Ja, hat nicht gehalten", fr: "Oui, mais ça n’a pas tenu") }
    var triedBrieflyWorked: String { localized(en: "Yes, briefly worked", ko: "네, 잠깐은 됐어요", ja: "はい、少しは効きました", zhHans: "试过，短暂有效", zhHant: "試過，短暫有效", es: "Sí, funcionó un poco", ptBR: "Sim, funcionou por pouco tempo", de: "Ja, kurz hat es geklappt", fr: "Oui, ça a marché un temps") }
    var triedFirstTime: String { localized(en: "No, first time", ko: "아니요, 처음이에요", ja: "いいえ、初めてです", zhHans: "没有，这是第一次", zhHant: "沒有，這是第一次", es: "No, es la primera vez", ptBR: "Não, primeira vez", de: "Nein, zum ersten Mal", fr: "Non, première fois") }

    var ageUnder18: String { localized(en: "Under 18", ko: "18세 미만", ja: "18歳未満", zhHans: "18岁以下", zhHant: "18歲以下", es: "Menos de 18", ptBR: "Menos de 18", de: "Unter 18", fr: "Moins de 18") }
    var age18To24: String { "18-24" }
    var age25To34: String { "25-34" }
    var age35To44: String { "35-44" }
    var age45To54: String { "45-54" }
    var age55Plus: String { "55+" }

    var factMinutesBecomeHours: String { localized(en: "A few quick minutes can turn into hours before you notice.", ko: "잠깐 몇 분이 어느새 몇 시간으로 늘어나요.", ja: "少しのつもりが、気づくと何時間にもなります。", zhHans: "原本几分钟，很容易不知不觉变成几小时。", zhHant: "原本幾分鐘，很容易不知不覺變成幾小時。", es: "Unos minutos rápidos pueden convertirse en horas sin darte cuenta.", ptBR: "Poucos minutos podem virar horas sem você perceber.", de: "Ein paar Minuten werden schnell zu Stunden.", fr: "Quelques minutes peuvent vite devenir des heures.") }
    var factPhoneChecksLoop: String { localized(en: "Phone checks become a loop when every app asks for attention.", ko: "앱마다 관심을 요구하면 확인 습관은 루프가 돼요.", ja: "アプリが注意を求めるほど、確認はループになります。", zhHans: "每个应用都抢注意力时，查看手机会变成循环。", zhHant: "每個 App 都搶注意力時，查看手機會變成循環。", es: "Revisar el teléfono se vuelve un bucle cuando cada app pide atención.", ptBR: "Checar o celular vira um ciclo quando todo app pede atenção.", de: "Handychecks werden zur Schleife, wenn jede App Aufmerksamkeit will.", fr: "Les vérifications deviennent une boucle quand chaque app réclame ton attention.") }
    var factScrollingDrains: String { localized(en: "Too much scrolling can drain memory, focus, and sleep.", ko: "과한 스크롤은 기억력, 집중력, 수면을 갉아먹을 수 있어요.", ja: "スクロールしすぎると記憶、集中、睡眠が削られます。", zhHans: "刷太久会消耗记忆、专注和睡眠。", zhHant: "滑太久會消耗記憶、專注和睡眠。", es: "Demasiado scroll puede agotar memoria, foco y sueño.", ptBR: "Scroll demais pode drenar memória, foco e sono.", de: "Zu viel Scrollen kann Gedächtnis, Fokus und Schlaf auslaugen.", fr: "Trop scroller peut vider mémoire, focus et sommeil.") }
    var factFrictionHelps: String { localized(en: "A little friction helps your brain pause before the next scroll.", ko: "작은 마찰만 있어도 다음 스크롤 전에 멈출 수 있어요.", ja: "少しの摩擦が、次のスクロール前の一呼吸になります。", zhHans: "一点阻力就能让大脑在下一次滑动前停一下。", zhHant: "一點阻力就能讓大腦在下一次滑動前停一下。", es: "Un poco de fricción ayuda a tu cerebro a pausar antes del siguiente scroll.", ptBR: "Um pouco de atrito ajuda seu cérebro a pausar antes de rolar de novo.", de: "Ein wenig Reibung hilft deinem Gehirn, vor dem nächsten Scrollen zu pausieren.", fr: "Un peu de friction aide ton cerveau à faire une pause avant le prochain scroll.") }

    var skipTitle: String { localized(en: "Skip", ko: "건너뛰기", ja: "スキップ", zhHans: "跳过", zhHant: "略過", es: "Omitir", ptBR: "Pular", de: "Überspringen", fr: "Passer") }
    var nextTitle: String { localized(en: "Continue", ko: "다음", ja: "次へ", zhHans: "继续", zhHant: "繼續", es: "Continuar", ptBR: "Continuar", de: "Weiter", fr: "Continuer") }
    var letsDoThisTitle: String { localized(en: "Let’s do this!", ko: "바로 시작하기", ja: "始めましょう！", zhHans: "开始吧！", zhHant: "開始吧！", es: "¡Vamos a hacerlo!", ptBR: "Vamos nessa!", de: "Los geht’s!", fr: "On y va !") }

    var oofAccessibilityLabel: String { localized(en: "Oof", ko: "으악", ja: "うわ", zhHans: "糟了", zhHant: "糟了", es: "Uf", ptBR: "Eita", de: "Autsch", fr: "Oups") }
    var oofBadNewsSubtitle: String { localized(en: "I have some bad news for you...", ko: "살짝 안 좋은 소식이 있어요...", ja: "少し悪い知らせがあります...", zhHans: "有个不太好的消息...", zhHant: "有個不太好的消息...", es: "Tengo una mala noticia...", ptBR: "Tenho uma notícia ruim...", de: "Ich habe schlechte Nachrichten...", fr: "J’ai une mauvaise nouvelle...") }

    var yearlyDaysPrefix: String { localized(en: "Looks like you’ll spend", ko: "올해 폰에", ja: "今年スマホに使う時間は", zhHans: "看起来你今年会把", zhHant: "看起來你今年會把", es: "Parece que pasarás", ptBR: "Parece que você vai passar", de: "Du wirst dieses Jahr wohl", fr: "Tu risques de passer") }
    var yearlyDaysSuffix: String { localized(en: "on your phone this year", ko: "정도 쓸 흐름이에요", ja: "くらいになりそうです", zhHans: "花在手机上", zhHant: "花在手機上", es: "en tu teléfono este año", ptBR: "no celular este ano", de: "am Handy verbringen", fr: "sur ton téléphone cette année") }

    var lifeRotProjectionPrefix: String { localized(en: "You’re on track to spend", ko: "지금 흐름이면", ja: "このままだと", zhHans: "照这个趋势，你会花掉", zhHant: "照這個趨勢，你會花掉", es: "Vas camino de pasar", ptBR: "Nesse ritmo, você vai passar", de: "Du bist auf Kurs für", fr: "À ce rythme, tu passeras") }
    var lifeRotProjectionSuffix: String { localized(en: "of your life rotting on this phone", ko: "을 폰 위에서 녹여버릴 수 있어요", ja: "をスマホで溶かすことになります", zhHans: "的人生在这台手机上消耗掉", zhHant: "的人生在這台手機上消耗掉", es: "de tu vida pudriéndose en este teléfono", ptBR: "da sua vida derretendo no celular", de: "deines Lebens am Handy", fr: "de ta vie à te faire aspirer par ce téléphone") }
    var projectionFootnote: String { localized(en: "Projection based on 16 waking hours per day", ko: "하루 16시간 깨어있다고 가정한 예상치예요", ja: "1日16時間起きている前提の推定です", zhHans: "按每天清醒 16 小时估算", zhHant: "按每天清醒 16 小時估算", es: "Proyección basada en 16 horas despierto al día", ptBR: "Projeção baseada em 16 horas acordado por dia", de: "Schätzung auf Basis von 16 wachen Stunden pro Tag", fr: "Projection basée sur 16 heures éveillé par jour") }

    var meaningPrefix: String { localized(en: "Do you understand what it means to spend ", ko: "인생에서 ", ja: "人生のうち ", zhHans: "你知道把 ", zhHant: "你知道把 ", es: "¿Entiendes lo que significa pasar ", ptBR: "Você entende o que significa passar ", de: "Verstehst du, was es heißt, ", fr: "Tu réalises ce que signifie passer ") }
    var meaningSuffix: String { localized(en: " on your phone?", ko: "을 폰에 쓰는 게 무슨 뜻인지 이해되나요?", ja: " をスマホに使う意味がわかりますか？", zhHans: "花在手机上意味着什么吗？", zhHant: "花在手機上意味著什麼嗎？", es: " en tu teléfono?", ptBR: " no celular?", de: " am Handy zu verbringen?", fr: " sur ton téléphone ?") }

    var lifeMapTitle: String { localized(en: "This is your life", ko: "이게 당신의 인생이에요", ja: "これがあなたの人生です", zhHans: "这就是你的人生", zhHant: "這就是你的人生", es: "Esta es tu vida", ptBR: "Esta é sua vida", de: "Das ist dein Leben", fr: "Voici ta vie") }
    var lifeRemainingTitle: String { localized(en: "This is what you have left", ko: "그리고 남은 시간은 이 정도예요", ja: "残っているのはこれだけです", zhHans: "这是你剩下的时间", zhHant: "這是你剩下的時間", es: "Esto es lo que te queda", ptBR: "Isso é o que resta", de: "Das bleibt dir übrig", fr: "Voilà ce qu’il te reste") }
    var lifeRemainingLegend: String { localized(en: "Life remaining", ko: "남은 인생", ja: "残りの人生", zhHans: "剩余人生", zhHant: "剩餘人生", es: "Vida restante", ptBR: "Vida restante", de: "Verbleibendes Leben", fr: "Vie restante") }
    var goodNewsTop: String { localized(en: "The good news is...", ko: "좋은 소식은...", ja: "良い知らせは...", zhHans: "好消息是...", zhHant: "好消息是...", es: "La buena noticia es...", ptBR: "A boa notícia é...", de: "Die gute Nachricht ist...", fr: "La bonne nouvelle...") }
    var goodNewsMiddle: String { localized(en: "BrainPet can help you get", ko: "BrainPet이 되찾게 도와줄 수 있어요", ja: "BrainPetなら取り戻せます", zhHans: "BrainPet 可以帮你拿回", zhHant: "BrainPet 可以幫你拿回", es: "BrainPet puede ayudarte a recuperar", ptBR: "O BrainPet pode ajudar você a recuperar", de: "BrainPet kann dir zurückgeben", fr: "BrainPet peut t’aider à récupérer") }
    var savedYearsWords: [String] {
        switch language {
        case .korean:
            return ["사랑하기", "성장하기", "잠들기", "만들기", "살아가기"]
        case .japanese:
            return ["愛する", "育つ", "眠る", "作る", "生きる"]
        case .simplifiedChinese:
            return ["去爱", "成长", "好好睡", "创造", "生活"]
        case .traditionalChinese:
            return ["去愛", "成長", "好好睡", "創造", "生活"]
        case .spanish:
            return ["amar", "crecer", "dormir", "crear", "vivir"]
        case .portugueseBrazil:
            return ["amar", "crescer", "dormir", "criar", "viver"]
        case .german:
            return ["lieben", "wachsen", "schlafen", "bauen", "leben"]
        case .french:
            return ["aimer", "grandir", "dormir", "créer", "vivre"]
        default:
            return ["loving", "growing", "sleeping", "creating", "living"]
        }
    }

    var dopamineLoopsTitle: String { localized(en: "Willpower does not work against dopamine loops.", ko: "의지만으로는 도파민 루프를 이기기 어려워요.", ja: "意志力だけではドーパミンループに勝てません。", zhHans: "光靠意志力，很难对抗多巴胺循环。", zhHant: "光靠意志力，很難對抗多巴胺循環。", es: "La fuerza de voluntad no vence los bucles de dopamina.", ptBR: "Força de vontade não vence loops de dopamina.", de: "Willenskraft allein schlägt keine Dopamin-Loops.", fr: "La volonté seule ne bat pas les boucles de dopamine.") }
    var dopamineLoopsReason1: String { localized(en: "Apps use variable rewards", ko: "앱은 예측 불가 보상을 써요", ja: "アプリは変動報酬を使います", zhHans: "应用会利用随机奖励", zhHant: "App 會利用隨機獎勵", es: "Las apps usan recompensas variables", ptBR: "Apps usam recompensas variáveis", de: "Apps nutzen variable Belohnungen", fr: "Les apps utilisent des récompenses variables") }
    var dopamineLoopsReason2: String { localized(en: "Hard blocking can trigger rebound", ko: "강한 차단은 반동을 만들 수 있어요", ja: "強すぎるブロックは反動を生みます", zhHans: "强硬封锁可能引发反弹", zhHant: "強硬封鎖可能引發反彈", es: "Bloquear fuerte puede provocar rebote", ptBR: "Bloqueio rígido pode gerar rebote", de: "Harte Sperren können Rückfall auslösen", fr: "Un blocage dur peut provoquer un rebond") }
    var dopamineLoopsReason3: String { localized(en: "Sustainable change is behavioral", ko: "오래 가는 변화는 행동 설계에서 와요", ja: "続く変化は行動設計から生まれます", zhHans: "可持续改变来自行为设计", zhHant: "可持續改變來自行為設計", es: "El cambio sostenible es conductual", ptBR: "Mudança sustentável é comportamental", de: "Nachhaltige Veränderung ist Verhalten", fr: "Le changement durable est comportemental") }

    var whyBrainPetWorksTitle: String { localized(en: "Why BrainPet works", ko: "BrainPet이 작동하는 이유", ja: "BrainPetが効く理由", zhHans: "BrainPet 为什么有效", zhHant: "BrainPet 為什麼有效", es: "Por qué funciona BrainPet", ptBR: "Por que o BrainPet funciona", de: "Warum BrainPet funktioniert", fr: "Pourquoi BrainPet fonctionne") }
    var whyWorksBlockers: String { localized(en: "Blockers alone → rebound", ko: "차단만 하면 → 반동", ja: "ブロックだけ → 反動", zhHans: "只靠屏蔽 → 反弹", zhHant: "只靠封鎖 → 反彈", es: "Solo bloqueo → rebote", ptBR: "Só bloqueio → rebote", de: "Nur Sperren → Rückfall", fr: "Blocage seul → rebond") }
    var whyWorksTimers: String { localized(en: "Timers alone → ignored", ko: "타이머만 두면 → 무시", ja: "タイマーだけ → 無視", zhHans: "只靠计时器 → 忽略", zhHant: "只靠計時器 → 忽略", es: "Solo temporizadores → ignorados", ptBR: "Só timers → ignorados", de: "Nur Timer → ignoriert", fr: "Timers seuls → ignorés") }
    var whyWorksBrainPet: String { localized(en: "BrainPet → retrain the habit", ko: "BrainPet → 습관 재훈련", ja: "BrainPet → 習慣を再訓練", zhHans: "BrainPet → 重练习惯", zhHant: "BrainPet → 重練習慣", es: "BrainPet → reentrena el hábito", ptBR: "BrainPet → retreina o hábito", de: "BrainPet → Gewohnheit umlernen", fr: "BrainPet → réentraîne l’habitude") }

    var behaviorScienceTitle: String { localized(en: "BrainPet is built on behavior science", ko: "BrainPet은 행동과학 기반으로 설계됐어요", ja: "BrainPetは行動科学をもとに設計されています", zhHans: "BrainPet 基于行为科学设计", zhHant: "BrainPet 基於行為科學設計", es: "BrainPet se basa en ciencia conductual", ptBR: "BrainPet usa ciência comportamental", de: "BrainPet basiert auf Verhaltenswissenschaft", fr: "BrainPet s’appuie sur la science du comportement") }
    var behaviorSciencePrinciple1Title: String { localized(en: "Tiny friction", ko: "작은 마찰", ja: "小さな摩擦", zhHans: "一点阻力", zhHant: "一點阻力", es: "Pequeña fricción", ptBR: "Pequeno atrito", de: "Kleine Reibung", fr: "Petite friction") }
    var behaviorSciencePrinciple1Subtitle: String { localized(en: "A pause before the next reflex tap.", ko: "반사 터치 전에 한 번 멈추게 해요.", ja: "反射タップの前に一呼吸を作ります。", zhHans: "在反射点击前先停一下。", zhHant: "在反射點擊前先停一下。", es: "Una pausa antes del toque automático.", ptBR: "Uma pausa antes do toque automático.", de: "Eine Pause vor dem Reflex-Tap.", fr: "Une pause avant le tap réflexe.") }
    var behaviorSciencePrinciple2Title: String { localized(en: "Visible feedback", ko: "보이는 피드백", ja: "見えるフィードバック", zhHans: "可见反馈", zhHant: "可見回饋", es: "Feedback visible", ptBR: "Feedback visível", de: "Sichtbares Feedback", fr: "Retour visible") }
    var behaviorSciencePrinciple2Subtitle: String { localized(en: "Your brain pet reacts to your choices.", ko: "내 선택에 브레인 펫이 반응해요.", ja: "選択にブレインペットが反応します。", zhHans: "你的脑宠会回应你的选择。", zhHant: "你的腦寵會回應你的選擇。", es: "Tu mascota cerebral reacciona a tus decisiones.", ptBR: "Seu pet cerebral reage às suas escolhas.", de: "Dein BrainPet reagiert auf Entscheidungen.", fr: "Ton BrainPet réagit à tes choix.") }
    var behaviorSciencePrinciple3Title: String { localized(en: "Private by design", ko: "처음부터 프라이빗", ja: "最初からプライベート", zhHans: "默认私密", zhHant: "預設私密", es: "Privado por diseño", ptBR: "Privado por design", de: "Privat entworfen", fr: "Privé par conception") }
    var behaviorSciencePrinciple3Subtitle: String { localized(en: "Screen Time data stays on this device.", ko: "Screen Time 데이터는 기기에 남아요.", ja: "Screen Timeデータは端末内に残ります。", zhHans: "屏幕时间数据留在设备上。", zhHant: "螢幕時間資料留在裝置上。", es: "Tus datos de Screen Time se quedan en el dispositivo.", ptBR: "Dados de Tempo de Uso ficam no aparelho.", de: "Screen-Time-Daten bleiben auf dem Gerät.", fr: "Les données Screen Time restent sur l’appareil.") }

    var researchProofTitle: String { localized(en: "BrainPet is built based\non research", ko: "BrainPet은 연구를 바탕으로\n만들었어요", ja: "BrainPetは研究をもとに\n作られています", zhHans: "BrainPet 基于研究\n打造", zhHant: "BrainPet 基於研究\n打造", es: "BrainPet se basa en\ninvestigación", ptBR: "BrainPet é baseado em\npesquisa", de: "BrainPet basiert auf\nForschung", fr: "BrainPet s’appuie sur\nla recherche") }
    var researchProofLine1: String { localized(en: "Behavioral psychology", ko: "행동심리학", ja: "行動心理学", zhHans: "行为心理学", zhHant: "行為心理學", es: "Psicología conductual", ptBR: "Psicologia comportamental", de: "Verhaltenspsychologie", fr: "Psychologie comportementale") }
    var researchProofLine2: String { localized(en: "Designed for sustainable focus", ko: "지속 가능한 집중을 위해 설계", ja: "続けられる集中のための設計", zhHans: "为可持续专注而设计", zhHant: "為可持續專注而設計", es: "Diseñado para foco sostenible", ptBR: "Criado para foco sustentável", de: "Für nachhaltigen Fokus entwickelt", fr: "Conçu pour une concentration durable") }
    var researchProofLine3: String { localized(en: "No shame, no punishment", ko: "죄책감도 처벌도 없이", ja: "恥も罰もなく", zhHans: "没有羞耻，没有惩罚", zhHant: "沒有羞恥，沒有懲罰", es: "Sin culpa ni castigo", ptBR: "Sem culpa, sem punição", de: "Keine Scham, keine Strafe", fr: "Sans honte, sans punition") }

    var socialProofTitle: String { localized(en: "Made for people like you", ko: "당신 같은 사람을 위해 만들었어요", ja: "あなたのような人のために", zhHans: "为像你这样的人设计", zhHant: "為像你這樣的人設計", es: "Hecho para gente como tú", ptBR: "Feito para pessoas como você", de: "Für Menschen wie dich", fr: "Fait pour les gens comme toi") }
    var socialProofSubtitle: String { localized(en: "Designed for calmer screen habits", ko: "더 차분한 화면 습관을 위해", ja: "落ち着いた画面習慣のために", zhHans: "为更平静的用屏习惯而设计", zhHant: "為更平靜的用螢幕習慣而設計", es: "Diseñado para hábitos más tranquilos", ptBR: "Criado para hábitos de tela mais calmos", de: "Für ruhigere Bildschirmgewohnheiten", fr: "Conçu pour des habitudes plus calmes") }
    var socialProofMadeForYou: String { localized(en: "Students, builders, night scrollers", ko: "학생, 빌더, 밤샘 스크롤러까지", ja: "学生、ビルダー、夜スクロール派にも", zhHans: "学生、创作者、夜间刷屏者", zhHant: "學生、創作者、夜間滑手機者", es: "Estudiantes, creadores y noctámbulos", ptBR: "Estudantes, builders e notívagos", de: "Studierende, Builder, Nacht-Scroller", fr: "Étudiants, créateurs, scroll nocturne") }
    var socialProofReviewer: String { localized(en: "Night scroller", ko: "밤샘 스크롤러", ja: "夜スクロール派", zhHans: "夜间刷屏者", zhHant: "夜間滑手機者", es: "Noctámbulo", ptBR: "Scroll noturno", de: "Nacht-Scroller", fr: "Scroll nocturne") }
    var socialProofReview: String { localized(en: "The goal is not shame. It is a small pause before the next scroll.", ko: "목표는 죄책감이 아니라, 다음 스크롤 전에 생기는 작은 멈춤이에요.", ja: "目的は罪悪感ではなく、次のスクロール前の小さな停止です。", zhHans: "目标不是羞耻感，而是下一次滑动前的小停顿。", zhHant: "目標不是羞恥感，而是下一次滑動前的小停頓。", es: "La meta no es culpa. Es una pequeña pausa antes del siguiente scroll.", ptBR: "O objetivo não é culpa. É uma pequena pausa antes de rolar de novo.", de: "Es geht nicht um Scham, sondern um eine kleine Pause vor dem nächsten Scroll.", fr: "Le but n’est pas la culpabilité, mais une petite pause avant le prochain scroll.") }
    var ratingTitle: String { localized(en: "Give us rating", ko: "Give us rating", ja: "Give us rating", zhHans: "Give us rating", zhHant: "Give us rating", es: "Give us rating", ptBR: "Give us rating", de: "Give us rating", fr: "Give us rating") }
    var ratingSubtitle: String { localized(en: "A quick rating helps us keep improving BrainLock and build a calmer app for people like you.", ko: "짧은 별점 하나가 BrainLock을 더 좋은 앱으로 발전시키는 데 큰 도움이 돼요.", ja: "短い評価が、BrainLockをもっと良いアプリに育てる助けになります。", zhHans: "一个简短评分能帮助我们继续改进 BrainLock。", zhHant: "一個簡短評分能幫助我們繼續改進 BrainLock。", es: "Una valoración rápida nos ayuda a seguir mejorando BrainLock.", ptBR: "Uma avaliação rápida nos ajuda a melhorar o BrainLock.", de: "Eine kurze Bewertung hilft uns, BrainLock weiter zu verbessern.", fr: "Une note rapide nous aide à améliorer BrainLock.") }

    var beforeAfterBeforeTitle: String { localized(en: "Before BrainPet", ko: "BrainPet 전", ja: "BrainPet前", zhHans: "使用前", zhHant: "使用前", es: "Antes de BrainPet", ptBR: "Antes do BrainPet", de: "Vor BrainPet", fr: "Avant BrainPet") }
    var beforeAfterAfterTitle: String { localized(en: "After BrainPet", ko: "BrainPet 후", ja: "BrainPet後", zhHans: "使用后", zhHant: "使用後", es: "Después de BrainPet", ptBR: "Depois do BrainPet", de: "Nach BrainPet", fr: "Après BrainPet") }
    var beforeAfterDailyAverage: String { localized(en: "Daily Avg", ko: "일평균", ja: "1日平均", zhHans: "日均", zhHant: "日均", es: "Media diaria", ptBR: "Média diária", de: "Tagesdurchschnitt", fr: "Moy. jour") }
    var beforeAfterFocusTitle: String { localized(en: "Focus, uninterrupted.", ko: "집중을 끊기지 않게.", ja: "集中を途切れさせない。", zhHans: "专注，不被打断。", zhHant: "專注，不被打斷。", es: "Enfócate sin interrupciones.", ptBR: "Foco sem interrupções.", de: "Fokus ohne Unterbrechung.", fr: "Concentration sans interruption.") }
    var beforeAfterFocusSubtitle: String { localized(en: "Protect deep work from reflex taps.", ko: "반사 터치로부터 몰입을 지켜요.", ja: "反射タップから深い集中を守ります。", zhHans: "保护深度工作，不被反射点击打断。", zhHant: "保護深度工作，不被反射點擊打斷。", es: "Protege el trabajo profundo de los toques automáticos.", ptBR: "Proteja o trabalho profundo dos toques automáticos.", de: "Schützt Deep Work vor Reflex-Taps.", fr: "Protège le travail profond des taps réflexes.") }
    var beforeAfterOwnTimeTitle: String { localized(en: "Own your time.", ko: "내 시간을 되찾기.", ja: "時間を取り戻す。", zhHans: "掌控你的时间。", zhHant: "掌控你的時間。", es: "Recupera tu tiempo.", ptBR: "Assuma seu tempo.", de: "Hol dir deine Zeit zurück.", fr: "Reprends ton temps.") }
    var beforeAfterOwnTimeSubtitle: String { localized(en: "Fill your day with intention.", ko: "하루를 더 의도적으로 채워요.", ja: "1日をもっと意図的に使いましょう。", zhHans: "让每天更有目的。", zhHant: "讓每天更有目的。", es: "Llena tu día con intención.", ptBR: "Preencha seu dia com intenção.", de: "Fülle deinen Tag bewusster.", fr: "Remplis ta journée avec intention.") }
    var beforeAfterPresentTitle: String { localized(en: "Be fully present.", ko: "지금에 더 머물기.", ja: "今にもっと集中。", zhHans: "更专注于当下。", zhHant: "更專注於當下。", es: "Vive más presente.", ptBR: "Esteja mais presente.", de: "Sei ganz präsent.", fr: "Sois pleinement présent.") }
    var beforeAfterPresentSubtitle: String { localized(en: "Let your brain recover instead of chasing feeds.", ko: "피드 대신 브레인이 회복하게 해요.", ja: "フィードを追う代わりに脳を回復させます。", zhHans: "别再追动态，让大脑恢复。", zhHant: "別再追動態，讓大腦恢復。", es: "Deja que tu cerebro se recupere, no que persiga feeds.", ptBR: "Deixe seu cérebro se recuperar, não perseguir feeds.", de: "Lass dein Gehirn erholen statt Feeds jagen.", fr: "Laisse ton cerveau récupérer au lieu de courir après les fils.") }
    var beforeAfterReviewsTitle: String { localized(en: "10,000+ mindful wins", ko: "10,000+개의 차분한 성공", ja: "10,000件以上の落ち着いた成功", zhHans: "10,000+ 次清醒胜利", zhHant: "10,000+ 次清醒勝利", es: "10,000+ victorias conscientes", ptBR: "10.000+ vitórias conscientes", de: "10.000+ bewusste Erfolge", fr: "10 000+ victoires conscientes") }
    var beforeAfterReviewsSubtitle: String { localized(en: "A gentler way to build screen discipline.", ko: "화면 습관을 부드럽게 바꾸는 방식.", ja: "画面習慣をやさしく整える方法。", zhHans: "更温和地建立屏幕自律。", zhHant: "更溫和地建立螢幕自律。", es: "Una forma más amable de crear disciplina digital.", ptBR: "Um jeito mais gentil de criar disciplina digital.", de: "Ein sanfterer Weg zu Bildschirm-Disziplin.", fr: "Une façon plus douce de reprendre le contrôle.") }

    func beforeAfterGainTitle(hours: Int) -> String {
        localized(
            en: "Use BrainPet and gain \(hours)+ hours back",
            ko: "BrainPet으로 하루 \(hours)+시간 되찾기",
            ja: "BrainPetで1日\(hours)+時間を取り戻す",
            zhHans: "用 BrainPet 每天拿回 \(hours)+ 小时",
            zhHant: "用 BrainPet 每天拿回 \(hours)+ 小時",
            es: "Usa BrainPet y recupera \(hours)+ horas",
            ptBR: "Use o BrainPet e recupere \(hours)+ horas",
            de: "Mit BrainPet \(hours)+ Stunden zurückholen",
            fr: "Avec BrainPet, récupère \(hours)+ heures"
        )
    }

    func beforeAfterGainSubtitle(years: Int) -> String {
        localized(
            en: "Small pauses can add up to \(yearsValue(years)) of better days.",
            ko: "작은 멈춤이 쌓이면 \(yearsValue(years))만큼 더 나은 하루가 생겨요.",
            ja: "小さな停止が積み重なると、\(yearsValue(years))分の良い日々になります。",
            zhHans: "小小的停顿累积起来，能变成 \(yearsValue(years)) 更好的日子。",
            zhHant: "小小的停頓累積起來，能變成 \(yearsValue(years)) 更好的日子。",
            es: "Pequeñas pausas pueden sumar \(yearsValue(years)) de mejores días.",
            ptBR: "Pequenas pausas podem virar \(yearsValue(years)) de dias melhores.",
            de: "Kleine Pausen können \(yearsValue(years)) bessere Tage ergeben.",
            fr: "De petites pauses peuvent ajouter \(yearsValue(years)) de meilleurs jours."
        )
    }

    var connectScreenTimeTitle: String { localized(en: "Connect BrainPet to Screen Time", ko: "BrainPet을 Screen Time에 연결하기", ja: "BrainPetをScreen Timeに接続", zhHans: "将 BrainPet 连接到屏幕时间", zhHant: "將 BrainPet 連接到 Screen Time", es: "Conecta BrainPet a Screen Time", ptBR: "Conecte o BrainPet ao Tempo de Uso", de: "BrainPet mit Screen Time verbinden", fr: "Connecte BrainPet à Screen Time") }
    var connectScreenTimeSubtitle: String { localized(en: "Your data stays private and never leaves your device.", ko: "데이터는 비공개이며 기기를 벗어나지 않아요.", ja: "データは非公開で、端末の外に出ません。", zhHans: "你的数据保持私密，不会离开设备。", zhHant: "你的資料保持私密，不會離開裝置。", es: "Tus datos son privados y no salen del dispositivo.", ptBR: "Seus dados são privados e não saem do aparelho.", de: "Deine Daten bleiben privat und auf deinem Gerät.", fr: "Tes données restent privées et sur ton appareil.") }
    var connectOnDeviceBadge: String { localized(en: "On-device only", ko: "기기 안에서만", ja: "端末内のみ", zhHans: "仅在设备上", zhHant: "僅在裝置上", es: "Solo en el dispositivo", ptBR: "Só no aparelho", de: "Nur auf dem Gerät", fr: "Sur l’appareil uniquement") }
    var permissionTitle: String { localized(en: "Connect BrainPet to Screen Time", ko: "Screen Time 권한을 연결해주세요", ja: "Screen Time権限を接続してください", zhHans: "连接屏幕时间权限", zhHant: "連接 Screen Time 權限", es: "Conecta el permiso de Screen Time", ptBR: "Conecte a permissão de Tempo de Uso", de: "Screen-Time-Berechtigung verbinden", fr: "Connecte l’autorisation Screen Time") }
    var permissionTapContinue: String { localized(en: "↑ Tap Continue", ko: "↑ 계속을 눌러주세요", ja: "↑ 続けるをタップ", zhHans: "↑ 点继续", zhHant: "↑ 點繼續", es: "↑ Toca Continuar", ptBR: "↑ Toque em Continuar", de: "↑ Tippe auf Weiter", fr: "↑ Touche Continuer") }
    var permissionDialogTitle: String { localized(en: "“BrainPet” Would Like to Access Screen Time", ko: "“BrainPet”이 Screen Time 접근을 요청합니다", ja: "“BrainPet”がScreen Timeへのアクセスを求めています", zhHans: "“BrainPet” 想访问屏幕时间", zhHant: "“BrainPet” 想取用 Screen Time", es: "“BrainPet” quiere acceder a Screen Time", ptBR: "“BrainPet” quer acessar Tempo de Uso", de: "“BrainPet” möchte auf Screen Time zugreifen", fr: "“BrainPet” souhaite accéder à Screen Time") }
    var permissionDialogBody: String { localized(en: "Providing “BrainPet” access to Screen Time may allow it to see your activity data, restrict content, and limit the usage of apps and websites.", ko: "“BrainPet”에 Screen Time 접근을 허용하면 활동 데이터를 보고, 콘텐츠를 제한하며, 앱과 웹사이트 사용을 제한할 수 있습니다.", ja: "“BrainPet”にScreen Timeへのアクセスを許可すると、アクティビティデータの確認、コンテンツの制限、アプリやWebサイトの使用制限が可能になります。", zhHans: "允许“BrainPet”访问屏幕时间后，它可能会查看你的活动数据、限制内容，并限制应用和网站的使用。", zhHant: "允許「BrainPet」取用 Screen Time 後，它可能會查看你的活動資料、限制內容，並限制 App 和網站的使用。", es: "Dar acceso a “BrainPet” a Screen Time puede permitirle ver tus datos de actividad, restringir contenido y limitar el uso de apps y sitios web.", ptBR: "Conceder acesso do “BrainPet” ao Tempo de Uso pode permitir ver seus dados de atividade, restringir conteúdo e limitar o uso de apps e sites.", de: "Wenn du “BrainPet” Zugriff auf Screen Time gibst, kann es Aktivitätsdaten sehen, Inhalte beschränken und die Nutzung von Apps und Websites begrenzen.", fr: "Autoriser “BrainPet” à accéder à Screen Time peut lui permettre de voir tes données d’activité, restreindre du contenu et limiter l’usage des apps et sites web.") }
    var permissionContinueTitle: String { localized(en: "Continue", ko: "계속", ja: "続ける", zhHans: "继续", zhHant: "繼續", es: "Continuar", ptBR: "Continuar", de: "Weiter", fr: "Continuer") }
    var permissionDontAllow: String { localized(en: "Don’t Allow", ko: "허용 안 함", ja: "許可しない", zhHans: "不允许", zhHant: "不允許", es: "No permitir", ptBR: "Não permitir", de: "Nicht erlauben", fr: "Ne pas autoriser") }

    func yearlyDaysValue(_ days: Int) -> String {
        switch language {
        case .korean, .japanese:
            return "\(days)일"
        case .simplifiedChinese, .traditionalChinese:
            return "\(days)天"
        case .spanish:
            return days == 1 ? "1 día" : "\(days) días"
        case .portugueseBrazil:
            return days == 1 ? "1 dia" : "\(days) dias"
        case .german:
            return days == 1 ? "1 Tag" : "\(days) Tage"
        case .french:
            return days == 1 ? "1 jour" : "\(days) jours"
        default:
            return days == 1 ? "1 day" : "\(days) days"
        }
    }

    func yearsValue(_ years: Int) -> String {
        switch language {
        case .korean:
            return "\(years)년"
        case .japanese:
            return "\(years)年"
        case .simplifiedChinese, .traditionalChinese:
            return "\(years)年"
        case .spanish:
            return years == 1 ? "1 año" : "\(years) años"
        case .portugueseBrazil:
            return years == 1 ? "1 ano" : "\(years) anos"
        case .german:
            return years == 1 ? "1 Jahr" : "\(years) Jahre"
        case .french:
            return years == 1 ? "1 an" : "\(years) ans"
        default:
            return years == 1 ? "1 year" : "\(years) years"
        }
    }

    func yearsBackValue(_ years: Int) -> String {
        switch language {
        case .korean:
            return "\(years)년\n되찾기"
        case .japanese:
            return "\(years)年\n取り戻す"
        case .simplifiedChinese:
            return "拿回\n\(years)年"
        case .traditionalChinese:
            return "拿回\n\(years)年"
        case .spanish:
            return years == 1 ? "1 año\nde vuelta" : "\(years) años\nde vuelta"
        case .portugueseBrazil:
            return years == 1 ? "1 ano\nde volta" : "\(years) anos\nde volta"
        case .german:
            return years == 1 ? "1 Jahr\nzurück" : "\(years) Jahre\nzurück"
        case .french:
            return years == 1 ? "1 an\nen retour" : "\(years) ans\nen retour"
        default:
            return years == 1 ? "1 year\nback" : "\(years) years\nback"
        }
    }

    func moreYearsPrefix(_ years: Int) -> String {
        switch language {
        case .korean:
            return "\(yearsValue(years)) 더"
        case .japanese:
            return "\(yearsValue(years))もっと"
        case .simplifiedChinese:
            return "多出\(yearsValue(years))去"
        case .traditionalChinese:
            return "多出\(yearsValue(years))去"
        case .spanish:
            return "\(yearsValue(years)) más para"
        case .portugueseBrazil:
            return "\(yearsValue(years)) a mais para"
        case .german:
            return "\(yearsValue(years)) mehr zum"
        case .french:
            return "\(yearsValue(years)) de plus pour"
        default:
            return years == 1 ? "1 more year of" : "\(years) more years of"
        }
    }

    func youAreHereLabel(age: Int) -> String {
        localized(en: "You are here (assuming age \(age))", ko: "현재 위치 (나이 \(age)세 기준)", ja: "現在地（\(age)歳想定）", zhHans: "你在这里（按 \(age) 岁估算）", zhHant: "你在這裡（按 \(age) 歲估算）", es: "Estás aquí (edad estimada \(age))", ptBR: "Você está aqui (idade \(age))", de: "Du bist hier (Alter \(age))", fr: "Tu es ici (âge estimé \(age))")
    }

    func phoneYearsLegend(years: Int) -> String {
        localized(en: "\(yearsValue(years)) spent looking down at your phone", ko: "폰을 내려다보며 사라질 \(yearsValue(years))", ja: "スマホを見下ろして消える\(yearsValue(years))", zhHans: "低头看手机花掉的 \(yearsValue(years))", zhHant: "低頭看手機花掉的 \(yearsValue(years))", es: "\(yearsValue(years)) mirando el teléfono", ptBR: "\(yearsValue(years)) olhando para o celular", de: "\(yearsValue(years)) mit Blick aufs Handy", fr: "\(yearsValue(years)) à regarder ton téléphone")
    }

    func savedYearsLegend(years: Int) -> String {
        localized(en: "\(yearsValue(years)) saved with BrainPet", ko: "BrainPet이 되찾아줄 \(yearsValue(years))", ja: "BrainPetで取り戻す\(yearsValue(years))", zhHans: "BrainPet 帮你拿回 \(yearsValue(years))", zhHant: "BrainPet 幫你拿回 \(yearsValue(years))", es: "\(yearsValue(years)) recuperados con BrainPet", ptBR: "\(yearsValue(years)) recuperados com BrainPet", de: "\(yearsValue(years)) mit BrainPet zurück", fr: "\(yearsValue(years)) récupérés avec BrainPet")
    }

    func dailyHoursValue(_ value: Double) -> String {
        let rounded = (value * 2).rounded() / 2
        let number = formattedHourNumber(rounded)

        switch language {
        case .korean:
            return "\(number)시간"
        case .japanese:
            return "\(number)時間"
        case .simplifiedChinese:
            return "\(number)小时"
        case .traditionalChinese:
            return "\(number)小時"
        case .spanish, .portugueseBrazil, .french:
            return "\(number) h"
        case .german:
            return "\(number) Std."
        default:
            return rounded == 1 ? "1 hour" : "\(number) hours"
        }
    }

    func compactDuration(hours: Double) -> String {
        let totalMinutes = max(0, Int((hours * 60).rounded()))
        let hourValue = totalMinutes / 60
        let minuteValue = totalMinutes % 60

        switch language {
        case .korean:
            return hourValue > 0 ? "\(hourValue)시간 \(minuteValue)분" : "\(minuteValue)분"
        case .japanese:
            return hourValue > 0 ? "\(hourValue)時間\(minuteValue)分" : "\(minuteValue)分"
        case .simplifiedChinese, .traditionalChinese:
            return hourValue > 0 ? "\(hourValue)小时\(minuteValue)分" : "\(minuteValue)分"
        case .spanish, .portugueseBrazil, .french:
            return hourValue > 0 ? "\(hourValue)h \(minuteValue)m" : "\(minuteValue)m"
        case .german:
            return hourValue > 0 ? "\(hourValue) Std. \(minuteValue) Min." : "\(minuteValue) Min."
        default:
            return hourValue > 0 ? "\(hourValue)h \(minuteValue)m" : "\(minuteValue)m"
        }
    }

    private func localizedStageName(english: String, korean: String) -> String {
        switch language {
        case .korean:
            return korean
        default:
            return english
        }
    }

    private func localized(
        en: String,
        ko: String,
        ja: String,
        zhHans: String,
        zhHant: String,
        es: String,
        ptBR: String,
        de: String,
        fr: String
    ) -> String {
        switch language {
        case .korean:
            return ko
        case .japanese:
            return ja
        case .simplifiedChinese:
            return zhHans
        case .traditionalChinese:
            return zhHant
        case .spanish:
            return es
        case .portugueseBrazil:
            return ptBR
        case .german:
            return de
        case .french:
            return fr
        default:
            return en
        }
    }

    private func formattedHourNumber(_ value: Double) -> String {
        if value.rounded() == value {
            return "\(Int(value))"
        }

        return String(format: "%.1f", value)
    }
}

private struct AppStartupSplashScreen: View {
    var body: some View {
        ZStack {
            appBackground
                .ignoresSafeArea()

            VStack(spacing: 18) {
                Image("LaunchBrain")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 108, height: 108)
                    .accessibilityHidden(true)

                ProgressView()
                    .tint(Color(red: 0.95, green: 0.62, blue: 0.42))
                    .scaleEffect(1.08)
                    .accessibilityLabel("Loading")
            }
        }
    }
}

private struct AuthLoadingScreen: View {
    @ObservedObject private var localizer = AppLocalizer.shared

    var body: some View {
        ZStack {
            appBackground
                .ignoresSafeArea()

            VStack(spacing: 20) {
                Image("BrainHero")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 120, height: 120)

                ProgressView()
                    .tint(.black)

                Text(loadingText)
                    .font(.system(size: 17, weight: .semibold, design: .rounded))
                    .foregroundStyle(secondaryLabelColor)
            }
        }
    }

    private var loadingText: String {
        switch localizer.resolvedLanguage {
        case .korean: return "세션 복원 중…"
        case .japanese: return "セッションを復元中…"
        case .german: return "Sitzung wird wiederhergestellt…"
        case .french: return "Restauration de la session…"
        case .simplifiedChinese: return "正在恢复会话…"
        case .traditionalChinese: return "正在恢復工作階段…"
        case .spanish: return "Restaurando sesión…"
        case .portugueseBrazil: return "Restaurando sessão…"
        default: return "Restoring session…"
        }
    }
}

private struct AuthenticationScreen: View {
    @EnvironmentObject private var authStore: AuthStore
    @ObservedObject private var localizer = AppLocalizer.shared

    @State private var mode: AuthenticationMode = .signIn
    @State private var email = ""
    @State private var password = ""
    @State private var recoveryEmail = ""
    @State private var isRecoveryPresented = false
    @State private var isResetSentAlertPresented = false
    @State private var isAppleSignInInFlight = false
    @State private var currentAppleNonce: String?
    @State private var localAuthMessage: String?
    @State private var entryRoute: AuthenticationEntryRoute = .choices
    @FocusState private var focusedField: Field?

    private enum AuthenticationEntryRoute {
        case choices
        case email
    }

    private enum Field {
        case email
        case password
    }

    var body: some View {
        ZStack {
            appBackground
                .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 22) {
                    heroHeader
                    authCard
                }
                .padding(.horizontal, 22)
                .padding(.vertical, 30)
                .frame(maxWidth: 430)
                .frame(maxWidth: .infinity)
            }
        }
        .sheet(isPresented: $isRecoveryPresented) {
            PasswordRecoverySheet(email: recoveryEmail) {
                isResetSentAlertPresented = true
            }
            .environmentObject(authStore)
            .presentationDetents([.height(390), .medium])
            .presentationDragIndicator(.visible)
        }
        .alert(authResetAlertTitle, isPresented: $isResetSentAlertPresented) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(authResetAlertMessage)
        }
        .onChange(of: email) { _, _ in
            clearMessages()
        }
        .onChange(of: password) { _, _ in
            clearMessages()
        }
        .onChange(of: mode) { _, _ in
            clearMessages()
        }
        .environment(\.locale, localizer.locale)
    }

    private var heroHeader: some View {
        VStack(spacing: 10) {
            Image("BrainHero")
                .resizable()
                .scaledToFit()
                .frame(width: 124, height: 124)
                .padding(.top, 12)

            VStack(spacing: 5) {
                Text(authWelcomeTitle)
                    .font(.system(size: 34, weight: .black, design: .rounded))
                    .foregroundStyle(.black)
                    .lineLimit(1)
                    .minimumScaleFactor(0.72)

                Text(authWelcomeSubtitle)
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                    .foregroundStyle(secondaryLabelColor)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private var authCard: some View {
        Group {
            switch entryRoute {
            case .choices:
                authChoiceCard
            case .email:
                emailAuthCard
            }
        }
        .animation(.easeOut(duration: 0.2), value: entryRoute)
    }

    private var authChoiceCard: some View {
        VStack(spacing: 17) {
            VStack(spacing: 6) {
                Text(authContinueTitle)
                    .font(.system(size: 23, weight: .black, design: .rounded))
                    .foregroundStyle(.black)

                Text(authContinueSubtitle)
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                    .foregroundStyle(secondaryLabelColor)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.bottom, 4)

            SignInWithAppleButton(.continue, onRequest: configureAppleRequest, onCompletion: handleAppleCompletion)
                .signInWithAppleButtonStyle(.black)
                .frame(height: 54)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                .disabled(authStore.isSubmitting || isAppleSignInInFlight || authStore.configurationError != nil)
                .opacity(authStore.configurationError == nil ? 1 : 0.55)

            Button {
                clearMessages()
                withAnimation(.easeOut(duration: 0.2)) {
                    entryRoute = .email
                }
            } label: {
                HStack(spacing: 12) {
                    Image(systemName: "envelope.fill")
                        .font(.system(size: 17, weight: .black))
                        .foregroundStyle(.black)

                    Text(authContinueEmail)
                        .font(.system(size: 18, weight: .black, design: .rounded))
                        .foregroundStyle(.black)

                    Spacer()

                    Image(systemName: "chevron.right")
                        .font(.system(size: 15, weight: .black))
                        .foregroundStyle(secondaryLabelColor)
                }
                .padding(.horizontal, 18)
                .frame(height: 56)
                .background(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(Color.white.opacity(0.82))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(Color.black.opacity(0.08), lineWidth: 1)
                )
            }
            .buttonStyle(.plain)

            if let configurationError = authStore.configurationError {
                AuthNoticeCard(
                    title: authErrorSetupTitle,
                    message: configurationError + "\n\nCreate `Config/Secrets.xcconfig` from the example file and add only your Supabase host plus anon key."
                )
            }

            if let authMessage = localAuthMessage ?? authStore.authMessage {
                AuthNoticeCard(
                    title: authErrorGenericTitle,
                    message: authMessage
                )
            }

            Text(authAppleFootnote)
                .font(.system(size: 13, weight: .medium, design: .rounded))
                .foregroundStyle(secondaryLabelColor)
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(20)
        .brainLockGlassSurface(
            in: RoundedRectangle(cornerRadius: 30, style: .continuous),
            fallbackFill: Color.white.opacity(0.76),
            fallbackMaterialOpacity: 0.62,
            strokeOpacity: 0.55,
            shadowOpacity: 0.05,
            shadowRadius: 16,
            shadowY: 8
        )
    }

    private var emailAuthCard: some View {
        VStack(spacing: 17) {
            Button {
                clearMessages()
                focusedField = nil
                withAnimation(.easeOut(duration: 0.2)) {
                    entryRoute = .choices
                }
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 13, weight: .black))

                    Text(authBackLabel)
                        .font(.system(size: 13, weight: .black, design: .rounded))
                }
                .foregroundStyle(secondaryLabelColor)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .buttonStyle(.plain)

            modeSelector

            VStack(spacing: 12) {
                AuthInputField(
                    title: authEmailLabel,
                    text: $email,
                    keyboardType: .emailAddress,
                    textContentType: .emailAddress,
                    isSecure: false
                )
                .focused($focusedField, equals: .email)

                AuthInputField(
                    title: authPasswordLabel,
                    text: $password,
                    keyboardType: .default,
                    textContentType: mode == .signIn ? .password : .newPassword,
                    isSecure: true
                )
                .focused($focusedField, equals: .password)
            }

            if mode == .signIn {
                Button {
                    recoveryEmail = email
                    isRecoveryPresented = true
                } label: {
                    Text(authForgotPassword)
                        .font(.system(size: 14, weight: .black, design: .rounded))
                        .foregroundStyle(Color(red: 0.29, green: 0.61, blue: 0.97))
                        .frame(maxWidth: .infinity, alignment: .trailing)
                }
                .buttonStyle(.plain)
            }

            if let configurationError = authStore.configurationError {
                AuthNoticeCard(
                    title: authErrorSetupTitle,
                    message: configurationError + "\n\n" + authErrorSetupGuidance
                )
            }

            if let authMessage = localAuthMessage ?? authStore.authMessage {
                AuthNoticeCard(
                    title: authErrorGenericTitle,
                    message: authMessage
                )
            }

            Text(mode.footnote(for: localizer.resolvedLanguage))
                .font(.system(size: 13, weight: .medium, design: .rounded))
                .foregroundStyle(secondaryLabelColor)
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)

            Button(action: submitEmailAuth) {
                HStack(spacing: 10) {
                    if authStore.isSubmitting && !isAppleSignInInFlight {
                        ProgressView()
                            .tint(.white)
                    }

                    Text(mode.actionTitle(for: localizer.resolvedLanguage))
                        .font(.system(size: 18, weight: .black, design: .rounded))
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 18)
                .foregroundStyle(.white)
                .background(
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .fill(Color(red: 0.29, green: 0.61, blue: 0.97))
                )
                .shadow(color: Color(red: 0.29, green: 0.61, blue: 0.97).opacity(0.22), radius: 14, y: 8)
            }
            .buttonStyle(.plain)
            .disabled(authStore.isSubmitting || authStore.configurationError != nil)
            .opacity(authStore.configurationError == nil ? 1 : 0.6)
        }
        .padding(20)
        .brainLockGlassSurface(
            in: RoundedRectangle(cornerRadius: 30, style: .continuous),
            fallbackFill: Color.white.opacity(0.76),
            fallbackMaterialOpacity: 0.62,
            strokeOpacity: 0.55,
            shadowOpacity: 0.05,
            shadowRadius: 16,
            shadowY: 8
        )
    }

    private var modeSelector: some View {
        HStack(spacing: 6) {
            ForEach(AuthenticationMode.allCases) { candidate in
                Button {
                    withAnimation(.easeOut(duration: 0.18)) {
                        mode = candidate
                    }
                } label: {
                    Text(candidate.title(for: localizer.resolvedLanguage))
                        .font(.system(size: 15, weight: .black, design: .rounded))
                        .foregroundStyle(mode == candidate ? .black : secondaryLabelColor)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background {
                            if mode == candidate {
                                RoundedRectangle(cornerRadius: 15, style: .continuous)
                                    .fill(Color.white)
                                    .shadow(color: Color.black.opacity(0.05), radius: 8, y: 3)
                            }
                        }
                }
                .buttonStyle(.plain)
            }
        }
        .padding(4)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color.black.opacity(0.055))
        )
    }

    private func submitEmailAuth() {
        hideKeyboard()
        clearMessages()

        Task {
            switch mode {
            case .signIn:
                _ = await authStore.signIn(email: email, password: password)
            case .signUp:
                _ = await authStore.signUp(email: email, password: password)
            }
        }
    }

    private func configureAppleRequest(_ request: ASAuthorizationAppleIDRequest) {
        let nonce = AppleSignInNonce.randomString()
        currentAppleNonce = nonce
        request.requestedScopes = [.fullName, .email]
        request.nonce = AppleSignInNonce.sha256(nonce)
        clearMessages()
    }

    private func handleAppleCompletion(_ result: Result<ASAuthorization, Error>) {
        switch result {
        case .success(let authorization):
            guard let credential = authorization.credential as? ASAuthorizationAppleIDCredential,
                  let nonce = currentAppleNonce,
                  let tokenData = credential.identityToken,
                  let identityToken = String(data: tokenData, encoding: .utf8) else {
                localAuthMessage = "Apple sign-in could not be completed. Try again."
                currentAppleNonce = nil
                return
            }

            isAppleSignInInFlight = true

            Task { @MainActor in
                let didSignIn = await authStore.signInWithApple(identityToken: identityToken, nonce: nonce)
                isAppleSignInInFlight = false
                currentAppleNonce = nil

                if !didSignIn {
                    localAuthMessage = authStore.authMessage
                }
            }
        case .failure(let error):
            currentAppleNonce = nil

            if let authorizationError = error as? ASAuthorizationError,
               authorizationError.code == .canceled {
                return
            }

            localAuthMessage = error.localizedDescription
        }
    }

    private func clearMessages() {
        localAuthMessage = nil
        authStore.clearMessage()
    }

    private func hideKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }

    // MARK: - Localized auth strings

    private var lang: AppLanguage { localizer.resolvedLanguage }

    private var authWelcomeTitle: String {
        switch lang {
        case .korean: return "BrainPet에 오신 걸 환영해요"
        case .japanese: return "BrainPetへようこそ"
        case .german: return "Willkommen bei BrainPet"
        case .french: return "Bienvenue sur BrainPet"
        case .simplifiedChinese: return "欢迎来到 BrainPet"
        case .traditionalChinese: return "歡迎來到 BrainPet"
        case .spanish: return "Bienvenido a BrainPet"
        case .portugueseBrazil: return "Bem-vindo ao BrainPet"
        default: return "Welcome to BrainPet"
        }
    }

    private var authWelcomeSubtitle: String {
        switch lang {
        case .korean: return "로그인하면 펫, 케어 기록, 보호 규칙이 동기화돼요."
        case .japanese: return "ログインしてペット、ケア記録、保護ルールを同期しましょう。"
        case .german: return "Melde dich an, um Pet, Pflege und Schutzregeln zu synchronisieren."
        case .french: return "Connecte-toi pour synchroniser ton pet, tes soins et tes règles."
        case .simplifiedChinese: return "登录以同步你的宠物、照护记录和守护规则。"
        case .traditionalChinese: return "登入以同步你的寵物、照護紀錄和守護規則。"
        case .spanish: return "Inicia sesión para sincronizar tu mascota, cuidados y reglas."
        case .portugueseBrazil: return "Entre para sincronizar seu pet, cuidados e regras de proteção."
        default: return "Sign in to keep your pet, care sessions, and guard rules in sync."
        }
    }

    private var authContinueTitle: String {
        switch lang {
        case .korean: return "BrainPet 이어서 하기"
        case .japanese: return "BrainPetを続ける"
        case .german: return "BrainPet fortsetzen"
        case .french: return "Continuer avec BrainPet"
        case .simplifiedChinese: return "继续使用 BrainPet"
        case .traditionalChinese: return "繼續使用 BrainPet"
        case .spanish: return "Continúa con BrainPet"
        case .portugueseBrazil: return "Continue com o BrainPet"
        default: return "Continue your BrainPet"
        }
    }

    private var authContinueSubtitle: String {
        switch lang {
        case .korean: return "로그인 방법을 선택해 펫을 동기화하세요."
        case .japanese: return "ログイン方法を選んでペットを同期しましょう。"
        case .german: return "Wähle eine Anmeldemethode, um dein Pet zu synchronisieren."
        case .french: return "Choisis une méthode de connexion pour synchroniser ton pet."
        case .simplifiedChinese: return "选择一种登录方式来同步你的宠物。"
        case .traditionalChinese: return "選擇一種登入方式來同步你的寵物。"
        case .spanish: return "Elige un método de inicio de sesión para sincronizar tu mascota."
        case .portugueseBrazil: return "Escolha um método de login para sincronizar seu pet."
        default: return "Choose a sign-in method to keep your pet synced."
        }
    }

    private var authContinueEmail: String {
        switch lang {
        case .korean: return "이메일로 계속하기"
        case .japanese: return "メールで続ける"
        case .german: return "Mit E-Mail fortfahren"
        case .french: return "Continuer par e-mail"
        case .simplifiedChinese: return "使用邮箱继续"
        case .traditionalChinese: return "使用信箱繼續"
        case .spanish: return "Continuar con correo"
        case .portugueseBrazil: return "Continuar com e-mail"
        default: return "Continue with email"
        }
    }

    private var authAppleFootnote: String {
        switch lang {
        case .korean: return "Apple 로그인이 가장 빠른 방법이에요. 이메일 로그인은 기존 계정용으로 사용할 수 있어요."
        case .japanese: return "Appleサインインが最も簡単です。メールサインインは既存アカウントでも利用できます。"
        case .german: return "Apple-Anmeldung ist am schnellsten. E-Mail-Anmeldung bleibt für bestehende Konten verfügbar."
        case .french: return "La connexion Apple est la plus rapide. La connexion par e-mail reste disponible pour les comptes existants."
        case .simplifiedChinese: return "Apple 登录最快。邮箱登录适用于已有账号。"
        case .traditionalChinese: return "Apple 登入最快。信箱登入適用於既有帳號。"
        case .spanish: return "Iniciar sesión con Apple es lo más rápido. El correo sigue disponible para cuentas existentes."
        case .portugueseBrazil: return "Login com Apple é o mais rápido. Login por e-mail segue disponível para contas existentes."
        default: return "Apple sign-in is the fastest option. Email sign-in stays available for existing accounts."
        }
    }

    private var authBackLabel: String {
        switch lang {
        case .korean: return "로그인 옵션"
        case .japanese: return "ログイン方法"
        case .german: return "Anmeldeoptionen"
        case .french: return "options de connexion"
        case .simplifiedChinese: return "登录方式"
        case .traditionalChinese: return "登入方式"
        case .spanish: return "opciones de inicio"
        case .portugueseBrazil: return "opções de login"
        default: return "login options"
        }
    }

    private var authForgotPassword: String {
        switch lang {
        case .korean: return "비밀번호를 잊었나요?"
        case .japanese: return "パスワードを忘れた？"
        case .german: return "Passwort vergessen?"
        case .french: return "Mot de passe oublié ?"
        case .simplifiedChinese: return "忘记密码？"
        case .traditionalChinese: return "忘記密碼？"
        case .spanish: return "¿Olvidaste la contraseña?"
        case .portugueseBrazil: return "Esqueceu a senha?"
        default: return "Forgot password?"
        }
    }

    private var authResetAlertTitle: String {
        switch lang {
        case .korean: return "재설정 링크 전송됨"
        case .japanese: return "リセットリンクを送信しました"
        case .german: return "Reset-Link gesendet"
        case .french: return "Lien de réinitialisation envoyé"
        case .simplifiedChinese: return "重置链接已发送"
        case .traditionalChinese: return "重設連結已發送"
        case .spanish: return "Enlace de restablecimiento enviado"
        case .portugueseBrazil: return "Link de redefinição enviado"
        default: return "Reset link sent"
        }
    }

    private var authResetAlertMessage: String {
        switch lang {
        case .korean: return "입력한 이메일 주소로 비밀번호 재설정 링크를 보냈어요."
        case .japanese: return "入力したメールアドレスにパスワードリセットリンクを送りました。"
        case .german: return "Wir haben einen Link zum Zurücksetzen an diese E-Mail-Adresse gesendet."
        case .french: return "Nous avons envoyé un lien de réinitialisation à cette adresse e-mail."
        case .simplifiedChinese: return "我们已将密码重置链接发送到该邮箱。"
        case .traditionalChinese: return "我們已將密碼重設連結發送到該信箱。"
        case .spanish: return "Enviamos un enlace de restablecimiento a esa dirección de correo."
        case .portugueseBrazil: return "Enviamos um link de redefinição para esse endereço de e-mail."
        default: return "We sent a password reset link to that email address."
        }
    }
    private var authEmailLabel: String {
        switch lang {
        case .korean: return "이메일"
        case .japanese: return "メールアドレス"
        case .german: return "E-Mail"
        case .french: return "E-mail"
        case .simplifiedChinese: return "邮箱"
        case .traditionalChinese: return "電子信箱"
        case .spanish: return "Correo electrónico"
        case .portugueseBrazil: return "E-mail"
        default: return "Email"
        }
    }

    private var authPasswordLabel: String {
        switch lang {
        case .korean: return "비밀번호"
        case .japanese: return "パスワード"
        case .german: return "Passwort"
        case .french: return "Mot de passe"
        case .simplifiedChinese: return "密码"
        case .traditionalChinese: return "密碼"
        case .spanish: return "Contraseña"
        case .portugueseBrazil: return "Senha"
        default: return "Password"
        }
    }

    private var authErrorSetupTitle: String {
        switch lang {
        case .korean: return "설정이 필요해요"
        case .japanese: return "設定が必要です"
        case .german: return "Setup erforderlich"
        case .french: return "Configuration requise"
        case .simplifiedChinese: return "需要设置"
        case .traditionalChinese: return "需要設定"
        case .spanish: return "Se necesita configurar"
        case .portugueseBrazil: return "Configuração necessária"
        default: return "Supabase setup needed"
        }
    }

    private var authErrorGenericTitle: String {
        switch lang {
        case .korean: return "진행할 수 없어요"
        case .japanese: return "続行できませんでした"
        case .german: return "Konnte nicht fortfahren"
        case .french: return "Impossible de continuer"
        case .simplifiedChinese: return "无法继续"
        case .traditionalChinese: return "無法繼續"
        case .spanish: return "No se pudo continuar"
        case .portugueseBrazil: return "Não foi possível continuar"
        default: return "Couldn’t continue"
        }
    }

    private var authDividerText: String {
        switch lang {
        case .korean: return "또는"
        case .japanese: return "または"
        case .german: return "oder"
        case .french: return "ou"
        case .simplifiedChinese: return "或"
        case .traditionalChinese: return "或"
        case .spanish: return "o"
        case .portugueseBrazil: return "ou"
        default: return "or"
        }
    }
    private var authErrorSetupGuidance: String {
        switch lang {
        case .korean: return "예시 파일을 참고해 `Config/Secrets.xcconfig`를 만들고 Supabase 호스트와 anon 키를 추가하세요."
        case .japanese: return "例のファイルを参考に`Config/Secrets.xcconfig`を作成し、Supabaseホストとanonキーを追加してください。"
        case .german: return "Erstelle `Config/Secrets.xcconfig` aus der Beispieldatei und füge deinen Supabase-Host und den Anon-Key hinzu."
        case .french: return "Créez `Config/Secrets.xcconfig` à partir du fichier d'exemple et ajoutez votre hôte Supabase et votre clé anon."
        case .simplifiedChinese: return "参考示例文件创建 `Config/Secrets.xcconfig`，并添加你的 Supabase 主机和 anon 密钥。"
        case .traditionalChinese: return "參考範例檔案建立 `Config/Secrets.xcconfig`，並添加你的 Supabase 主機和 anon 金鑰。"
        case .spanish: return "Crea `Config/Secrets.xcconfig` desde el archivo de ejemplo y añade tu host de Supabase y la clave anon."
        case .portugueseBrazil: return "Crie `Config/Secrets.xcconfig` a partir do arquivo de exemplo e adicione seu host Supabase e chave anon."
        default: return "Create `Config/Secrets.xcconfig` from the example file and add only your Supabase host plus anon key."
        }
    }
}


private struct AuthDivider: View {
    @ObservedObject private var localizer = AppLocalizer.shared

    var body: some View {
        HStack(spacing: 12) {
            Rectangle()
                .fill(Color.black.opacity(0.10))
                .frame(height: 1)

            Text(dividerText)
                .font(.system(size: 13, weight: .black, design: .rounded))
                .foregroundStyle(secondaryLabelColor)

            Rectangle()
                .fill(Color.black.opacity(0.10))
                .frame(height: 1)
        }
    }

    private var dividerText: String {
        switch localizer.resolvedLanguage {
        case .korean: return "또는"
        case .japanese: return "または"
        case .german: return "oder"
        case .french: return "ou"
        case .simplifiedChinese: return "或"
        case .traditionalChinese: return "或"
        case .spanish: return "o"
        case .portugueseBrazil: return "ou"
        default: return "or"
        }
    }
}

private struct PasswordRecoverySheet: View {
    @EnvironmentObject private var authStore: AuthStore
    @ObservedObject private var localizer = AppLocalizer.shared
    @Environment(\.dismiss) private var dismiss
    @State var email: String
    let onSent: () -> Void
    @FocusState private var isEmailFocused: Bool

    private var lang: AppLanguage { localizer.resolvedLanguage }

    private var recoveryTitle: String {
        switch lang {
        case .korean: return "계정 찾기"
        case .japanese: return "アカウントを探す"
        case .german: return "Konto finden"
        case .french: return "Trouver votre compte"
        case .simplifiedChinese: return "找回账号"
        case .traditionalChinese: return "找回帳號"
        case .spanish: return "Buscar cuenta"
        case .portugueseBrazil: return "Encontrar conta"
        default: return "Find your account"
        }
    }

    private var recoverySubtitle: String {
        switch lang {
        case .korean: return "이메일을 입력하면 비밀번호 재설정 링크를 보내드려요."
        case .japanese: return "メールアドレスを入力すればパスワードリセットリンクを送ります。"
        case .german: return "Gib deine E-Mail ein, und wir senden dir einen Link zum Zurücksetzen."
        case .french: return "Saisis ton e-mail et nous t'enverrons un lien de réinitialisation."
        case .simplifiedChinese: return "输入你的邮箱，我们将发送密码重置链接。"
        case .traditionalChinese: return "輸入你的信箱，我們將發送密碼重設連結。"
        case .spanish: return "Introduce tu correo y te enviaremos un enlace de restablecimiento."
        case .portugueseBrazil: return "Insira seu e-mail e enviaremos um link de redefinição."
        default: return "Enter your email and we’ll send a password reset link."
        }
    }

    private var recoveryEmailLabel: String {
        switch lang {
        case .korean: return "이메일"
        case .japanese: return "メールアドレス"
        case .german: return "E-Mail"
        case .french: return "E-mail"
        case .simplifiedChinese: return "邮箱"
        case .traditionalChinese: return "電子信箱"
        case .spanish: return "Correo electrónico"
        case .portugueseBrazil: return "E-mail"
        default: return "Email"
        }
    }

    private var recoveryErrorTitle: String {
        switch lang {
        case .korean: return "링크를 보낼 수 없어요"
        case .japanese: return "リンクを送信できませんでした"
        case .german: return "Link konnte nicht gesendet werden"
        case .french: return "Impossible d'envoyer le lien"
        case .simplifiedChinese: return "无法发送链接"
        case .traditionalChinese: return "無法發送連結"
        case .spanish: return "No se pudo enviar el enlace"
        case .portugueseBrazil: return "Não foi possível enviar o link"
        default: return "Couldn’t send link"
        }
    }

    private var recoveryButtonLabel: String {
        switch lang {
        case .korean: return "재설정 링크 보내기"
        case .japanese: return "リセットリンクを送信"
        case .german: return "Reset-Link senden"
        case .french: return "Envoyer le lien"
        case .simplifiedChinese: return "发送重置链接"
        case .traditionalChinese: return "發送重設連結"
        case .spanish: return "Enviar enlace"
        case .portugueseBrazil: return "Enviar link"
        default: return "Send reset link"
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            VStack(alignment: .leading, spacing: 8) {
                Text(recoveryTitle)
                    .font(.system(size: 29, weight: .black, design: .rounded))
                    .foregroundStyle(.black)

                Text(recoverySubtitle)
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                    .foregroundStyle(secondaryLabelColor)
                    .fixedSize(horizontal: false, vertical: true)
            }

            AuthInputField(
                title: recoveryEmailLabel,
                text: $email,
                keyboardType: .emailAddress,
                textContentType: .emailAddress,
                isSecure: false
            )
            .focused($isEmailFocused)

            if let authMessage = authStore.authMessage {
                AuthNoticeCard(title: recoveryErrorTitle, message: authMessage)
            }

            Button {
                Task { @MainActor in
                    let didSend = await authStore.requestPasswordReset(email: email)

                    if didSend {
                        onSent()
                        dismiss()
                    }
                }
            } label: {
                HStack(spacing: 10) {
                    if authStore.isSubmitting {
                        ProgressView()
                            .tint(.white)
                    }

                    Text(recoveryButtonLabel)
                        .font(.system(size: 18, weight: .black, design: .rounded))
                        .foregroundStyle(.white)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 18)
                .background(
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .fill(Color.black)
                )
            }
            .buttonStyle(.plain)
            .disabled(authStore.isSubmitting)

            Spacer(minLength: 0)
        }
        .padding(.horizontal, 22)
        .padding(.top, 28)
        .background(appBackground.ignoresSafeArea())
        .onAppear {
            authStore.clearMessage()
            isEmailFocused = true
        }
    }
}

private struct AuthInputField: View {
    let title: String
    @Binding var text: String
    let keyboardType: UIKeyboardType
    let textContentType: UITextContentType?
    let isSecure: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 14, weight: .bold, design: .rounded))
                .foregroundStyle(secondaryLabelColor)

            Group {
                if isSecure {
                    SecureField(title, text: $text)
                } else {
                    TextField(title, text: $text)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                }
            }
            .keyboardType(keyboardType)
            .textContentType(textContentType)
            .padding(.horizontal, 16)
            .padding(.vertical, 16)
            .brainLockGlassSurface(
                in: RoundedRectangle(cornerRadius: 18, style: .continuous),
                isInteractive: true,
                fallbackFill: Color.white.opacity(0.9),
                fallbackMaterialOpacity: 0.4,
                strokeOpacity: 0.32,
                shadowOpacity: 0.02,
                shadowRadius: 8,
                shadowY: 3
            )
        }
    }
}

private struct AuthNoticeCard: View {
    let title: String
    let message: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 14, weight: .bold, design: .rounded))
                .foregroundStyle(.black)

            Text(message)
                .font(.system(size: 14, weight: .medium, design: .rounded))
                .foregroundStyle(secondaryLabelColor)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .brainLockGlassSurface(
            in: RoundedRectangle(cornerRadius: 18, style: .continuous),
            fallbackFill: Color.white.opacity(0.86),
            fallbackMaterialOpacity: 0.42,
            strokeOpacity: 0.36,
            shadowOpacity: 0.02,
            shadowRadius: 8,
            shadowY: 3
        )
    }
}
