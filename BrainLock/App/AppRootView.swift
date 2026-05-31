import FamilyControls
import ManagedSettings
import SwiftUI
import UIKit
import WidgetKit

private enum BrainLockTab: Hashable {
    case home
    case history
    case blocking
    case settings
}

private enum RotDayState {
    case calm
    case warning
    case rough

    var fillColor: Color {
        switch self {
        case .calm:
            return Color(red: 0.88, green: 0.95, blue: 0.80)
        case .warning:
            return Color(red: 0.99, green: 0.90, blue: 0.76)
        case .rough:
            return Color(red: 0.98, green: 0.84, blue: 0.81)
        }
    }

    var symbolName: String {
        switch self {
        case .calm:
            return "checkmark"
        case .warning:
            return "minus"
        case .rough:
            return "exclamationmark"
        }
    }
}

let appBackground = Color(red: 0.986, green: 0.963, blue: 0.902)
let surfaceColor = Color.white.opacity(0.44)
let dividerColor = Color.black.opacity(0.08)
let secondaryLabelColor = Color.black.opacity(0.45)
let tertiaryLabelColor = Color.black.opacity(0.26)
private let brainPetNameFallback = "BrainPet"
let brainLockPrivacyPolicyURL = URL(string: "https://sharp-bacon-db8.notion.site/Privacy-Policy-350845a8c0408005a453d1f21a5a5005?source=copy_link")!
let brainLockTermsOfServiceURL = URL(string: "https://sharp-bacon-db8.notion.site/Terms-of-Service-350845a8c0408072b61ace1edadf1512?source=copy_link")!

private func normalizedBrainPetName(_ value: String, maxLength: Int = 18) -> String {
    let singleLine = value
        .components(separatedBy: .newlines)
        .joined(separator: " ")
        .replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression)
        .trimmingCharacters(in: .whitespacesAndNewlines)

    return String(singleLine.prefix(maxLength))
}

private func brainPetDisplayName(_ value: String) -> String {
    let normalized = normalizedBrainPetName(value)
    return normalized.isEmpty ? brainPetNameFallback : normalized
}

private var canRenderNativeLiquidGlass: Bool {
    // Keep one rendering path for launch until the iOS 26 physical-device path is verified.
    return false
}

extension View {
    @ViewBuilder
    func brainLockGlassSurface<S: Shape>(
        in shape: S,
        tint: Color = .white,
        isInteractive: Bool = false,
        fallbackFill: Color = surfaceColor,
        fallbackMaterialOpacity: Double = 0.72,
        strokeOpacity: Double = 0.58,
        shadowOpacity: Double = 0.08,
        shadowRadius: CGFloat = 20,
        shadowY: CGFloat = 10
    ) -> some View {
        modifier(
            BrainLockGlassSurfaceModifier(
                shape: shape,
                tint: tint,
                isInteractive: isInteractive,
                fallbackFill: fallbackFill,
                fallbackMaterialOpacity: fallbackMaterialOpacity,
                strokeOpacity: strokeOpacity,
                shadowOpacity: shadowOpacity,
                shadowRadius: shadowRadius,
                shadowY: shadowY
            )
        )
    }

    @ViewBuilder
    func brainLockGlassCapsule(
        tint: Color = .white,
        isInteractive: Bool = false,
        fallbackFill: Color = Color.white.opacity(0.55),
        shadowOpacity: Double = 0.04
    ) -> some View {
        brainLockGlassSurface(
            in: Capsule(style: .continuous),
            tint: tint,
            isInteractive: isInteractive,
            fallbackFill: fallbackFill,
            fallbackMaterialOpacity: 0.56,
            strokeOpacity: 0.48,
            shadowOpacity: shadowOpacity,
            shadowRadius: 10,
            shadowY: 4
        )
    }
}

private struct BrainLockGlassSurfaceModifier<S: Shape>: ViewModifier {
    let shape: S
    let tint: Color
    let isInteractive: Bool
    let fallbackFill: Color
    let fallbackMaterialOpacity: Double
    let strokeOpacity: Double
    let shadowOpacity: Double
    let shadowRadius: CGFloat
    let shadowY: CGFloat

    @ViewBuilder
    func body(content: Content) -> some View {
        #if compiler(>=6.2)
        if #available(iOS 26.0, *), canRenderNativeLiquidGlass {
            content
                .glassEffect(
                    .regular.tint(tint.opacity(0.18)).interactive(isInteractive),
                    in: shape
                )
                .shadow(color: Color.black.opacity(shadowOpacity), radius: shadowRadius, y: shadowY)
        } else {
            fallback(content)
        }
        #else
        fallback(content)
        #endif
    }

    @ViewBuilder
    private func fallback(_ content: Content) -> some View {
        content
            .background(
                shape
                    .fill(fallbackFill)
                    .background(
                        shape
                            .fill(.ultraThinMaterial)
                            .opacity(fallbackMaterialOpacity)
                    )
                    .overlay(
                        shape
                            .stroke(Color.white.opacity(strokeOpacity), lineWidth: 1)
                    )
                    .shadow(color: Color.black.opacity(shadowOpacity), radius: shadowRadius, y: shadowY)
            )
    }
}

func safeClampedProgress(_ value: Double, fallback: Double = 0) -> Double {
    guard value.isFinite else { return fallback }
    return min(max(value, 0), 1)
}

func safeBarWidth(containerWidth: CGFloat, progress: Double, minimumWidth: CGFloat) -> CGFloat {
    guard containerWidth.isFinite, containerWidth > 0 else { return minimumWidth }
    let resolvedProgress = safeClampedProgress(progress)
    let resolvedWidth = containerWidth * CGFloat(resolvedProgress)

    guard resolvedWidth.isFinite else { return minimumWidth }
    return max(resolvedWidth, minimumWidth)
}

private enum HomeOffenderListItem: Identifiable {
    case offender(BrainLockOffenderStat)
    case previousDayOffender(BrainLockOffenderStat, Date)
    case demo(BrainLockDemoOffenderStat)
    case empty

    var id: String {
        switch self {
        case .offender(let stat):
            return "offender-\(stat.id)"
        case .previousDayOffender(let stat, let date):
            return "previous-\(date.timeIntervalSince1970)-\(stat.id)"
        case .demo(let stat):
            return "demo-\(stat.id)"
        case .empty:
            return "empty"
        }
    }
}

private struct BrainLockDemoOffenderStat: Identifiable, Hashable {
    let id: String
    let title: String
    let systemImage: String
    let minutes: Int
}

private enum BrainLockDemoPresentation {
    static func offenders(for mode: BrainLockDemoMode) -> [BrainLockDemoOffenderStat] {
        guard mode.isEnabled else { return [] }

        let minutes: [Int]
        switch mode {
        case .off:
            minutes = [0, 0, 0]
        case .healthy:
            minutes = [76, 58, 43]
        case .steady:
            minutes = [126, 92, 74]
        case .drained:
            minutes = [238, 196, 171]
        }

        return [
            BrainLockDemoOffenderStat(id: "youtube", title: "YouTube", systemImage: "play.rectangle.fill", minutes: minutes[0]),
            BrainLockDemoOffenderStat(id: "shorts", title: "Shorts", systemImage: "bolt.fill", minutes: minutes[1]),
            BrainLockDemoOffenderStat(id: "social", title: "Social", systemImage: "bubble.left.and.bubble.right.fill", minutes: minutes[2])
        ]
    }
}

struct AppRootView: View {
    @Environment(\.scenePhase) private var scenePhase
    @State private var selectedTab: BrainLockTab = .home
    @State private var isDetoxSheetPresented = false
    @State private var petFeedbackMessage: String?
    @State private var petFeedbackDismissTask: Task<Void, Never>?
    @State private var hasPerformedInitialStartupRefresh = false
    @State private var hasCompletedInitialStartupRefresh = false
    @AppStorage(BrainLockSharedValues.hasSeenBlockingSetupPromptKey, store: BrainLockSharedValues.defaults) private var hasSeenBlockingSetupPrompt = false
    @AppStorage(BrainLockSharedValues.hasShownFirstHomeHelpKey, store: BrainLockSharedValues.defaults) private var hasShownFirstHomeHelp = false
    @State private var isBlockingSetupPromptPresented = false
    @State private var isFirstHomeHelpPresented = false
    @State private var shouldPresentFirstHomeHelpWhenHome = false
    @State private var hasQueuedInitialBlockingSetupPrompt = false
    @StateObject private var localizer = AppLocalizer.shared
    @StateObject private var blocker = ScreenTimeBlocker.shared
    @StateObject private var brainSession = BrainSessionStore.shared
    @StateObject private var analyticsStore = BrainLockAnalyticsStore.shared
    @StateObject private var detoxStore = DetoxModeStore.shared
    @StateObject private var rulesStore = BlockingRulesStore.shared

    var body: some View {
        rootContent
            .id("\(localizer.selectedLanguage.rawValue)-\(localizer.resolvedLanguage.rawValue)")
            .fullScreenCover(
                isPresented: Binding(
                    get: { blocker.pendingUnlockRequest != nil },
                    set: { isPresented in
                        if !isPresented {
                            blocker.dismissPendingUnlockRequest()
                        }
                    }
                )
            ) {
                PendingUnlockChooserScreen()
                    .environmentObject(localizer)
                    .environmentObject(blocker)
                    .environmentObject(brainSession)
            }
            .sheet(isPresented: $isDetoxSheetPresented) {
                DetoxSetupSheet(isPresented: $isDetoxSheetPresented) {
                    selectedTab = .home
                }
                    .environmentObject(localizer)
                    .environmentObject(blocker)
                    .environmentObject(brainSession)
                    .environmentObject(detoxStore)
            }
            .sheet(isPresented: $isBlockingSetupPromptPresented) {
                BlockingSetupPromptSheet(
                    onConfirm: handleBlockingSetupPromptConfirm,
                    onCancel: handleBlockingSetupPromptCancel
                )
                .environmentObject(localizer)
            }
            .sheet(isPresented: $isFirstHomeHelpPresented) {
                HomeHelpSheet()
                    .environmentObject(localizer)
                    .onAppear(perform: markFirstHomeHelpSeen)
            }
            .environmentObject(localizer)
            .environmentObject(blocker)
            .environmentObject(brainSession)
            .environmentObject(analyticsStore)
            .environmentObject(detoxStore)
            .environmentObject(rulesStore)
            .environment(\.locale, localizer.locale)
            .onAppear {
                guard !hasPerformedInitialStartupRefresh else { return }
                hasPerformedInitialStartupRefresh = true
                Task {
                    await performDeferredStartupRefresh()
                    BrainLockNotificationCoordinator.shared.requestAuthorizationIfNeeded()
                }
                queueInitialBlockingSetupPromptIfNeeded()
            }
            .onChange(of: scenePhase) { _, newPhase in
                guard newPhase == .active, hasCompletedInitialStartupRefresh else { return }
                Task {
                    await performDeferredActiveRefresh()
                }
            }
            .onChange(of: selectedTab) { _, newTab in
                guard newTab == .home else { return }
                presentQueuedFirstHomeHelpIfNeeded()
            }
    }

    @ViewBuilder
    private var rootContent: some View {
#if compiler(>=6.2)
        if #available(iOS 26.0, *) {
            liquidGlassTabRoot
        } else {
            legacyTabRoot
        }
#else
        legacyTabRoot
#endif
    }

    private var legacyTabRoot: some View {
        ZStack {
            appBackground
                .ignoresSafeArea()

            currentScreen

            if let petFeedbackMessage {
                VStack {
                    PetFeedbackToast(message: petFeedbackMessage)
                        .padding(.horizontal, 22)
                        .padding(.top, 12)

                    Spacer()
                }
                .transition(.move(edge: .top).combined(with: .opacity))
                .zIndex(2)
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            BrainLockBottomBar(
                selectedTab: $selectedTab,
                isDetoxActive: detoxStore.isDetoxActive,
                homeTitle: localizer.text(.tabHome),
                historyTitle: localizer.text(.tabStats),
                detoxTitle: localizer.text(.tabDetox),
                endDetoxTitle: localizer.text(.endDetox),
                blockingTitle: localizer.text(.tabBlocking),
                settingsTitle: localizer.text(.tabSettings),
                onTapDetox: handleDetoxButtonTapped
            )
        }
    }

#if compiler(>=6.2)
    @available(iOS 26.0, *)
    private var liquidGlassTabRoot: some View {
        ZStack {
            appBackground
                .ignoresSafeArea()

            TabView(selection: $selectedTab) {
                Tab(localizer.text(.tabHome), systemImage: selectedTab == .home ? "house.fill" : "house", value: BrainLockTab.home) {
                    HomeScreen(onHelpPresented: markFirstHomeHelpSeen)
                }

                Tab(localizer.text(.tabStats), systemImage: "clock.arrow.circlepath", value: BrainLockTab.history) {
                    StatsScreen()
                }

                Tab(localizer.text(.tabBlocking), systemImage: selectedTab == .blocking ? "hand.raised.fill" : "hand.raised", value: BrainLockTab.blocking) {
                    BlockingScreen()
                }

                Tab(localizer.text(.tabSettings), systemImage: selectedTab == .settings ? "gearshape.fill" : "gearshape", value: BrainLockTab.settings) {
                    SettingsScreen()
                }
            }
            .tabViewStyle(.tabBarOnly)
            .toolbarColorScheme(.dark, for: .tabBar)

            if let petFeedbackMessage {
                VStack {
                    PetFeedbackToast(message: petFeedbackMessage)
                        .padding(.horizontal, 22)
                        .padding(.top, 12)

                    Spacer()
                }
                .transition(.move(edge: .top).combined(with: .opacity))
                .zIndex(2)
            }

            VStack {
                Spacer()

                DetoxBarButton(
                    isActive: detoxStore.isDetoxActive,
                    inactiveTitle: localizer.text(.tabDetox),
                    activeTitle: localizer.text(.endDetox),
                    action: handleDetoxButtonTapped
                )
                .frame(width: 92, height: 76)
                .offset(y: -22)
            }
            .allowsHitTesting(true)
            .ignoresSafeArea(.keyboard, edges: .bottom)
        }
    }
#endif

    @ViewBuilder
    private var currentScreen: some View {
        switch selectedTab {
        case .home:
            HomeScreen(onHelpPresented: markFirstHomeHelpSeen)
        case .history:
            StatsScreen()
        case .blocking:
            BlockingScreen()
        case .settings:
            SettingsScreen()
        }
    }

    private func queueInitialBlockingSetupPromptIfNeeded() {
        guard !hasSeenBlockingSetupPrompt, !hasQueuedInitialBlockingSetupPrompt else { return }
        hasQueuedInitialBlockingSetupPrompt = true

        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(700))
            guard !hasSeenBlockingSetupPrompt,
                  selectedTab == .home,
                  !detoxStore.isDetoxActive,
                  !isDetoxSheetPresented,
                  !isFirstHomeHelpPresented
            else {
                return
            }

            isBlockingSetupPromptPresented = true
        }
    }

    private func handleBlockingSetupPromptConfirm() {
        hasSeenBlockingSetupPrompt = true
        isBlockingSetupPromptPresented = false
        if !hasShownFirstHomeHelp {
            shouldPresentFirstHomeHelpWhenHome = true
        }
        selectedTab = .blocking
    }

    private func handleBlockingSetupPromptCancel() {
        hasSeenBlockingSetupPrompt = true
        isBlockingSetupPromptPresented = false
        queueFirstHomeHelpPresentation()
    }

    private func queueFirstHomeHelpPresentation() {
        guard !hasShownFirstHomeHelp else { return }

        if selectedTab == .home {
            Task { @MainActor in
                try? await Task.sleep(for: .milliseconds(360))
                guard selectedTab == .home,
                      !hasShownFirstHomeHelp,
                      !isDetoxSheetPresented,
                      !isBlockingSetupPromptPresented
                else {
                    return
                }

                isFirstHomeHelpPresented = true
            }
        } else {
            shouldPresentFirstHomeHelpWhenHome = true
        }
    }

    private func presentQueuedFirstHomeHelpIfNeeded() {
        guard shouldPresentFirstHomeHelpWhenHome, !hasShownFirstHomeHelp else { return }
        shouldPresentFirstHomeHelpWhenHome = false
        queueFirstHomeHelpPresentation()
    }

    private func markFirstHomeHelpSeen() {
        hasShownFirstHomeHelp = true
        shouldPresentFirstHomeHelpWhenHome = false
    }

    private func handleDetoxButtonTapped() {
        if detoxStore.isDetoxActive {
            let scoreChange = detoxStore.endDetox()
            blocker.refreshSharedState()
            selectedTab = .home
            if let scoreChange, scoreChange.delta > 0 {
                showPetFeedback(localizer.format(.detoxRewardFeedbackFormat, scoreChange.delta))
            }
            return
        }

        isDetoxSheetPresented = true
    }

    private func applyDailyRecoveryFeedbackIfNeeded() {
        guard let scoreChange = brainSession.applyDailyRecoveryIfNeeded(analyticsStore: analyticsStore),
              scoreChange.delta > 0
        else {
            return
        }

        showPetFeedback(localizer.format(.dailyRecoveryRewardFeedbackFormat, scoreChange.delta))
    }

    @MainActor
    private func performDeferredStartupRefresh() async {
        await Task.yield()
        try? await Task.sleep(for: .milliseconds(650))
        performActiveRefresh()
        hasCompletedInitialStartupRefresh = true
    }

    @MainActor
    private func performDeferredActiveRefresh() async {
        await Task.yield()
        try? await Task.sleep(for: .milliseconds(250))
        performActiveRefresh()
    }

    @MainActor
    private func performActiveRefresh() {
        blocker.refreshSharedState()
        brainSession.refreshSharedState()
        analyticsStore.refreshSharedState()
        detoxStore.refreshSharedState()
        applyDailyRecoveryFeedbackIfNeeded()
        rulesStore.refreshSharedState()
        SupabaseSyncStore.shared.scheduleSync(reason: .appActive)
    }

    private func showPetFeedback(_ message: String) {
        petFeedbackDismissTask?.cancel()

        withAnimation(.spring(response: 0.28, dampingFraction: 0.86)) {
            petFeedbackMessage = message
        }

        petFeedbackDismissTask = Task {
            try? await Task.sleep(nanoseconds: 3_200_000_000)
            guard !Task.isCancelled else { return }

            await MainActor.run {
                withAnimation(.easeOut(duration: 0.2)) {
                    petFeedbackMessage = nil
                }
            }
        }
    }
}

private struct PetFeedbackToast: View {
    let message: String

    var body: some View {
        HStack(spacing: 12) {
            BrainHeroArtView(size: 38, stage: 2)

            Text(message)
                .font(.system(size: 14, weight: .bold, design: .rounded))
                .foregroundStyle(.black.opacity(0.82))
                .lineLimit(2)
                .multilineTextAlignment(.leading)

            Spacer(minLength: 0)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .frame(maxWidth: 430)
        .brainLockGlassSurface(
            in: RoundedRectangle(cornerRadius: 22, style: .continuous),
            tint: Color(red: 0.58, green: 0.78, blue: 0.45),
            fallbackFill: Color.white.opacity(0.80),
            fallbackMaterialOpacity: 0.62,
            strokeOpacity: 0.56,
            shadowOpacity: 0.08,
            shadowRadius: 18,
            shadowY: 9
        )
    }
}

private struct BlockingSetupPromptSheet: View {
    @EnvironmentObject private var localizer: AppLocalizer
    let onConfirm: () -> Void
    let onCancel: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            Capsule(style: .continuous)
                .fill(Color.black.opacity(0.14))
                .frame(width: 44, height: 5)
                .padding(.top, 12)

            ScrollView(showsIndicators: false) {
                VStack(spacing: 18) {
                    ZStack {
                        Circle()
                            .fill(Color(red: 0.91, green: 0.33, blue: 0.29).opacity(0.14))
                            .frame(width: 64, height: 64)

                        Image(systemName: "hand.raised.fill")
                            .font(.system(size: 26, weight: .black))
                            .foregroundStyle(Color(red: 0.88, green: 0.30, blue: 0.26))
                            .accessibilityHidden(true)
                    }
                    .padding(.top, 12)

                    VStack(spacing: 8) {
                        Text(localizer.text(.blockingSetupPromptTitle))
                            .font(.system(size: 25, weight: .black, design: .rounded))
                            .foregroundStyle(.black)
                            .multilineTextAlignment(.center)
                            .lineLimit(2)
                            .minimumScaleFactor(0.82)

                        Text(localizer.text(.blockingSetupPromptBody))
                            .font(.system(size: 15, weight: .medium, design: .rounded))
                            .foregroundStyle(secondaryLabelColor)
                            .multilineTextAlignment(.center)
                            .fixedSize(horizontal: false, vertical: true)
                    }

                    VStack(spacing: 10) {
                        BlockingSetupPromptRow(
                            iconName: "square.grid.2x2.fill",
                            tint: Color(red: 0.31, green: 0.55, blue: 0.92),
                            title: localizer.text(.blockingSetupPromptGroupTitle),
                            bodyText: localizer.text(.blockingSetupPromptGroupBody)
                        )

                        BlockingSetupPromptRow(
                            iconName: "calendar.badge.clock",
                            tint: Color(red: 0.28, green: 0.62, blue: 0.38),
                            title: localizer.text(.blockingSetupPromptRuleTitle),
                            bodyText: localizer.text(.blockingSetupPromptRuleBody)
                        )
                    }

                    HStack(spacing: 10) {
                        Button(action: onCancel) {
                            Text(localizer.text(.blockingSetupPromptCancel))
                                .font(.system(size: 16, weight: .black, design: .rounded))
                                .foregroundStyle(.black.opacity(0.68))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 15)
                                .background(
                                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                                        .fill(Color.white.opacity(0.72))
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                                .stroke(Color.black.opacity(0.06), lineWidth: 1)
                                        )
                                )
                        }
                        .buttonStyle(.plain)

                        Button(action: onConfirm) {
                            Text(localizer.text(.blockingSetupPromptConfirm))
                                .font(.system(size: 16, weight: .black, design: .rounded))
                                .foregroundStyle(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 15)
                                .background(
                                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                                        .fill(Color(red: 0.20, green: 0.45, blue: 0.95))
                                        .shadow(color: Color(red: 0.12, green: 0.28, blue: 0.68).opacity(0.18), radius: 14, y: 7)
                                )
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.top, 2)
                }
                .padding(.horizontal, 22)
                .padding(.bottom, 28)
            }
        }
        .frame(maxWidth: 430)
        .frame(maxWidth: .infinity)
        .presentationDetents([.fraction(0.78), .large])
        .presentationContentInteraction(.scrolls)
        .presentationDragIndicator(.hidden)
        .presentationCornerRadius(34)
        .interactiveDismissDisabled()
        .background(appBackground.ignoresSafeArea())
    }
}

private struct BlockingSetupPromptRow: View {
    let iconName: String
    let tint: Color
    let title: String
    let bodyText: String

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            RoundedRectangle(cornerRadius: 15, style: .continuous)
                .fill(tint.opacity(0.14))
                .frame(width: 44, height: 44)
                .overlay {
                    Image(systemName: iconName)
                        .font(.system(size: 17, weight: .bold))
                        .foregroundStyle(tint)
                        .accessibilityHidden(true)
                }

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 16, weight: .black, design: .rounded))
                    .foregroundStyle(.black)

                Text(bodyText)
                    .font(.system(size: 13, weight: .medium, design: .rounded))
                    .foregroundStyle(secondaryLabelColor)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: 0)
        }
        .padding(14)
        .brainLockGlassSurface(
            in: RoundedRectangle(cornerRadius: 20, style: .continuous),
            tint: tint,
            fallbackFill: Color.white.opacity(0.66),
            fallbackMaterialOpacity: 0.52,
            strokeOpacity: 0.42,
            shadowOpacity: 0.025,
            shadowRadius: 9,
            shadowY: 4
        )
    }
}

private struct BrainLockBottomBar: View {
    @Binding var selectedTab: BrainLockTab
    let isDetoxActive: Bool
    let homeTitle: String
    let historyTitle: String
    let detoxTitle: String
    let endDetoxTitle: String
    let blockingTitle: String
    let settingsTitle: String
    let onTapDetox: () -> Void

    var body: some View {
        HStack(alignment: .center, spacing: 0) {
            BrainLockBarItem(
                title: homeTitle,
                selectedSystemImage: "house.fill",
                unselectedSystemImage: "house",
                isSelected: selectedTab == .home
            ) {
                selectedTab = .home
            }

            BrainLockBarItem(
                title: historyTitle,
                selectedSystemImage: "clock.arrow.circlepath",
                unselectedSystemImage: "clock.arrow.circlepath",
                isSelected: selectedTab == .history
            ) {
                selectedTab = .history
            }

            DetoxBarButton(
                isActive: isDetoxActive,
                inactiveTitle: detoxTitle,
                activeTitle: endDetoxTitle,
                action: onTapDetox
            )
            .offset(y: isDetoxActive ? -2 : -8)

            BrainLockBarItem(
                title: blockingTitle,
                selectedSystemImage: "hand.raised.fill",
                unselectedSystemImage: "hand.raised",
                isSelected: selectedTab == .blocking
            ) {
                selectedTab = .blocking
            }

            BrainLockBarItem(
                title: settingsTitle,
                selectedSystemImage: "gearshape.fill",
                unselectedSystemImage: "gearshape",
                isSelected: selectedTab == .settings
            ) {
                selectedTab = .settings
            }
        }
        .padding(.horizontal, 10)
        .padding(.top, 6)
        .padding(.bottom, 5)
        .brainLockGlassSurface(
            in: RoundedRectangle(cornerRadius: 32, style: .continuous),
            isInteractive: true,
            fallbackFill: Color.white.opacity(0.42),
            fallbackMaterialOpacity: 0.84,
            strokeOpacity: 0.72,
            shadowOpacity: 0.08,
            shadowRadius: 20,
            shadowY: 10
        )
        .padding(.horizontal, 18)
        .padding(.top, 4)
        .padding(.bottom, 6)
    }
}

private struct BrainLockBarItem: View {
    let title: String
    let selectedSystemImage: String
    let unselectedSystemImage: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 3) {
                Image(systemName: isSelected ? selectedSystemImage : unselectedSystemImage)
                    .font(.system(size: 19, weight: .semibold))
                    .foregroundStyle(isSelected ? Color.black.opacity(0.92) : Color.black.opacity(0.34))
                    .frame(width: 34, height: 26)

                Text(title)
                    .font(.system(size: 10, weight: .bold, design: .rounded))
                    .foregroundStyle(isSelected ? Color.black.opacity(0.82) : Color.black.opacity(0.36))
            }
            .frame(maxWidth: .infinity)
            .frame(height: 46, alignment: .center)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

private struct DetoxBarButton: View {
    let isActive: Bool
    let inactiveTitle: String
    let activeTitle: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                Circle()
                    .fill(Color.clear)
                    .frame(width: 62, height: 62)
                    .brainLockGlassSurface(
                        in: Circle(),
                        tint: isActive ? Color(red: 0.94, green: 0.30, blue: 0.33) : .white,
                        isInteractive: true,
                        fallbackFill: Color.white.opacity(0.88),
                        fallbackMaterialOpacity: 0.7,
                        strokeOpacity: 0.82,
                        shadowOpacity: 0.1,
                        shadowRadius: 14,
                        shadowY: 6
                    )

                if isActive {
                    Circle()
                        .fill(Color(red: 0.94, green: 0.30, blue: 0.33))
                        .frame(width: 50, height: 50)
                        .overlay {
                            RoundedRectangle(cornerRadius: 8, style: .continuous)
                                .fill(.white)
                                .frame(width: 18, height: 18)
                        }
                } else {
                    Circle()
                        .fill(Color(red: 0.99, green: 0.98, blue: 0.95))
                        .frame(width: 50, height: 50)
                        .overlay {
                            Image("DetoxTab")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 48, height: 48)
                        }
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 62, alignment: .center)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(isActive ? activeTitle : inactiveTitle)
    }
}

private struct DetoxSetupSheet: View {
    @Binding var isPresented: Bool
    let onStarted: () -> Void
    @EnvironmentObject private var localizer: AppLocalizer
    @EnvironmentObject private var blocker: ScreenTimeBlocker
    @EnvironmentObject private var detoxStore: DetoxModeStore
    @StateObject private var appGroupStore = BlockingAppGroupStore.shared
    @State private var selectedDetent: PresentationDetent = .height(520)
    @State private var isExpanded = false

    private let durationOptions = [15, 30, 45, 60, 90]

    var body: some View {
        VStack(spacing: 0) {
            Button {
                guard !detoxStore.isLegendaryMode else { return }
                toggleSheetDetent()
            } label: {
                Capsule(style: .continuous)
                    .fill(Color.black.opacity(0.16))
                    .frame(width: 42, height: 5)
                    .frame(maxWidth: .infinity)
                    .frame(height: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(sheetHandleAccessibilityLabel)

            ScrollView(showsIndicators: false) {
                VStack(spacing: 13) {
                    VStack(spacing: 7) {
                        DetoxSheetTitle(title: localizer.text(.detoxSetupTitle))

                        Text(localizer.text(.detoxSetupSubtitle))
                            .font(.system(size: 15, weight: .semibold, design: .rounded))
                            .foregroundStyle(secondaryLabelColor)
                            .multilineTextAlignment(.center)
                            .lineLimit(2)
                            .minimumScaleFactor(0.82)
                    }
                    .padding(.top, 18)
                    .padding(.bottom, 8)

                    DetoxSheetMenuControlRow(
                        iconName: "stopwatch.fill",
                        iconTint: Color(red: 0.48, green: 0.51, blue: 0.56),
                        title: localizer.text(.detoxDuration),
                        value: "\(detoxStore.selectedDurationMinutes)m"
                    ) {
                        Picker(localizer.text(.detoxDuration), selection: $detoxStore.selectedDurationMinutes) {
                            ForEach(durationOptions, id: \.self) { minutes in
                                Text("\(minutes) min").tag(minutes)
                            }
                        }
                    }

                    DetoxSheetMenuControlRow(
                        iconName: "nosign",
                        iconTint: Color(red: 0.86, green: 0.22, blue: 0.16),
                        title: localizer.text(.detoxAppsToBlock),
                        value: detoxScopeTitle
                    ) {
                        Button(action: selectDetoxAllApps) {
                            Label(
                                localizer.text(.detoxAllApps),
                                systemImage: detoxStore.selectedBlockScope == .allApps ? "checkmark.circle.fill" : "circle"
                            )
                        }

                        Divider()

                        ForEach(appGroupStore.groups) { group in
                            Button {
                                selectDetoxGroup(group)
                            } label: {
                                Label(
                                    detoxGroupMenuTitle(group),
                                    systemImage: isSelectedDetoxGroup(group) ? "checkmark.circle.fill" : "app.badge"
                                )
                            }
                        }
                    }

                    DetoxSheetControlRow(
                        iconName: "figure.mind.and.body",
                        iconTint: Color(red: 0.70, green: 0.70, blue: 0.73),
                        title: localizer.text(.detoxLegendaryMode),
                        value: nil,
                        subtitle: localizer.text(.detoxLegendarySubtitle)
                    ) {
                        Toggle(localizer.text(.detoxLegendaryMode), isOn: $detoxStore.isLegendaryMode)
                            .labelsHidden()
                            .tint(Color(red: 0.20, green: 0.45, blue: 0.95))
                    }

                    Button(action: startDetox) {
                        Text(localizer.text(.detoxStartAction))
                            .font(.system(size: 19, weight: .bold, design: .rounded))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 17)
                            .background(
                                RoundedRectangle(cornerRadius: 18, style: .continuous)
                                    .fill(Color(red: 0.18, green: 0.43, blue: 0.95))
                                    .shadow(color: Color(red: 0.12, green: 0.28, blue: 0.68).opacity(0.20), radius: 14, y: 7)
                            )
                    }
                    .buttonStyle(.plain)
                    .padding(.top, 22)
                }
                .padding(.horizontal, 26)
                .padding(.bottom, 28)
            }
        }
        .presentationDetents([.height(520), .large], selection: $selectedDetent)
        .presentationDragIndicator(.hidden)
        .presentationCornerRadius(34)
        .background(appBackground.ignoresSafeArea())
    }

    private var detoxScopeTitle: String {
        switch detoxStore.selectedBlockScope {
        case .allApps:
            return localizer.text(.detoxAllApps)
        case .selectedApps:
            return appGroupStore.selectedGroup?.hasSelection == true
                ? (appGroupStore.selectedGroup?.name ?? localizer.text(.detoxSelectedApps))
                : localizer.text(.detoxSelectedApps)
        }
    }

    private var selectedDetoxSelection: FamilyActivitySelection {
        appGroupStore.selectedGroup?.selection ?? blocker.selection
    }

    private func selectDetoxAllApps() {
        detoxStore.selectedBlockScope = .allApps
    }

    private func selectDetoxGroup(_ group: BlockingAppGroup) {
        detoxStore.selectedBlockScope = .selectedApps
        appGroupStore.selectGroup(group.id)
        blocker.selection = group.selection
    }

    private func isSelectedDetoxGroup(_ group: BlockingAppGroup) -> Bool {
        detoxStore.selectedBlockScope == .selectedApps && appGroupStore.selectedGroupID == group.id
    }

    private func detoxGroupMenuTitle(_ group: BlockingAppGroup) -> String {
        "\(group.name) · \(localizedTargetSummary(group))"
    }

    private func localizedAppCount(_ count: Int) -> String {
        switch localizer.resolvedLanguage {
        case .korean:
            return "\(count)개 앱"
        default:
            return count == 1 ? "1 app" : "\(count) apps"
        }
    }

    private func localizedCategoryCount(_ count: Int) -> String {
        switch localizer.resolvedLanguage {
        case .korean:
            return "\(count)개 카테고리"
        default:
            return count == 1 ? "1 category" : "\(count) categories"
        }
    }

    private func localizedSiteCount(_ count: Int) -> String {
        switch localizer.resolvedLanguage {
        case .korean:
            return "\(count)개 사이트"
        default:
            return count == 1 ? "1 site" : "\(count) sites"
        }
    }

    private func localizedTargetSummary(_ group: BlockingAppGroup) -> String {
        var parts: [String] = []
        if !group.applicationTokens.isEmpty {
            parts.append(localizedAppCount(group.applicationTokens.count))
        }
        if !group.categoryTokens.isEmpty {
            parts.append(localizedCategoryCount(group.categoryTokens.count))
        }
        if !group.webDomainTokens.isEmpty {
            parts.append(localizedSiteCount(group.webDomainTokens.count))
        }
        return parts.isEmpty ? localizedAppCount(0) : parts.joined(separator: " · ")
    }

    private func toggleSheetDetent() {
        isExpanded.toggle()
        selectedDetent = isExpanded ? .large : .height(520)
    }

    private var sheetHandleAccessibilityLabel: String {
        switch localizer.resolvedLanguage {
        case .korean:
            return isExpanded ? "펫 회복 설정 접기" : "펫 회복 설정 펼치기"
        default:
            return isExpanded ? "Collapse pet recovery setup" : "Expand pet recovery setup"
        }
    }

    private func startDetox() {
        guard blocker.authorizationStatus == .approved else {
            blocker.requestAuthorization()
            blocker.errorKey = .detoxNeedsAuthorization
            return
        }

        guard detoxStore.selectedBlockScope == .allApps || selectedDetoxSelection.applicationTokens.isEmpty == false || selectedDetoxSelection.categoryTokens.isEmpty == false || selectedDetoxSelection.webDomainTokens.isEmpty == false else {
            blocker.errorKey = .detoxNeedsSelection
            return
        }

        if detoxStore.startDetox(using: selectedDetoxSelection) {
            onStarted()
            isPresented = false
        }
    }
}

private struct DetoxSheetControlRow<Accessory: View>: View {
    let iconName: String
    let iconTint: Color
    let title: String
    let value: String?
    var subtitle: String? = nil
    @ViewBuilder let accessory: Accessory

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: iconName)
                .font(.system(size: 22, weight: .semibold))
                .foregroundStyle(iconTint)
                .frame(width: 36, height: 36)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                    .foregroundStyle(secondaryLabelColor)
                    .lineLimit(1)

                if let value {
                    Text(value)
                        .font(.system(size: 21, weight: .black, design: .rounded))
                        .foregroundStyle(.black)
                        .lineLimit(1)
                        .minimumScaleFactor(0.72)
                }

                if let subtitle {
                    Text(subtitle)
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundStyle(secondaryLabelColor)
                        .lineLimit(2)
                        .minimumScaleFactor(0.76)
                }
            }
            .layoutPriority(1)

            Spacer(minLength: 8)

            accessory
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 14)
        .frame(minHeight: 74)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color.white.opacity(0.90))
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(Color.black.opacity(0.08), lineWidth: 1)
                )
                .shadow(color: Color.black.opacity(0.035), radius: 10, y: 4)
        )
    }
}

private struct DetoxSheetMenuControlRow<MenuContent: View>: View {
    let iconName: String
    let iconTint: Color
    let title: String
    let value: String?
    var subtitle: String? = nil
    @ViewBuilder let menuContent: MenuContent

    var body: some View {
        Menu {
            menuContent
        } label: {
            DetoxSheetControlRow(
                iconName: iconName,
                iconTint: iconTint,
                title: title,
                value: value,
                subtitle: subtitle
            ) {
                Image(systemName: "chevron.down")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(Color.black.opacity(0.56))
            }
        }
        .buttonStyle(.plain)
    }
}

private struct DetoxSheetTitle: View {
    let title: String

    private let detoxAccent = Color(red: 0.94, green: 0.27, blue: 0.25)

    var body: some View {
        highlightedTitle
            .font(.system(size: 33, weight: .black, design: .rounded))
            .multilineTextAlignment(.center)
            .lineLimit(1)
            .minimumScaleFactor(0.82)
    }

    private var highlightedTitle: Text {
        guard let range = title.range(of: "Detox", options: [.caseInsensitive, .diacriticInsensitive]) else {
            return Text(title).foregroundStyle(.black)
        }

        return Text(String(title[..<range.lowerBound])).foregroundStyle(.black)
            + Text(String(title[range])).foregroundStyle(detoxAccent)
            + Text(String(title[range.upperBound...])).foregroundStyle(.black)
    }
}

private struct DetoxSheetRow<Accessory: View>: View {
    let title: String
    var subtitle: String? = nil
    @ViewBuilder let accessory: Accessory

    var body: some View {
        HStack(spacing: 14) {
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 17, weight: .bold, design: .rounded))
                    .foregroundStyle(.black)
                    .lineLimit(1)
                    .minimumScaleFactor(0.82)

                if let subtitle {
                    Text(subtitle)
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundStyle(secondaryLabelColor)
                        .lineLimit(2)
                        .minimumScaleFactor(0.82)
                }
            }
            .layoutPriority(1)

            Spacer()

            accessory
                .font(.system(size: 17, weight: .bold, design: .rounded))
                .fixedSize()
        }
        .padding(.horizontal, 18)
        .padding(.vertical, subtitle == nil ? 17 : 14)
        .frame(minHeight: 62)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color.white.opacity(0.74))
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(Color.black.opacity(0.05), lineWidth: 1)
                )
        )
    }
}

private struct HomeScreen: View {
    @EnvironmentObject private var localizer: AppLocalizer
    @EnvironmentObject private var brainSession: BrainSessionStore
    @EnvironmentObject private var detoxStore: DetoxModeStore
    let onHelpPresented: () -> Void

    init(onHelpPresented: @escaping () -> Void = {}) {
        self.onHelpPresented = onHelpPresented
    }

    var body: some View {
        if detoxStore.isDetoxActive {
            ActiveDetoxHomeScreen()
        } else {
            HomeDashboardScreen(onHelpPresented: onHelpPresented)
        }
    }
}

private struct HomeDashboardScreen: View {
    @EnvironmentObject private var localizer: AppLocalizer
    @EnvironmentObject private var brainSession: BrainSessionStore
    @EnvironmentObject private var analyticsStore: BrainLockAnalyticsStore
    @EnvironmentObject private var blocker: ScreenTimeBlocker
    @AppStorage(BrainLockSharedValues.onboardingPetNameKey, store: BrainLockSharedValues.defaults) private var petName = ""
    @AppStorage(BrainLockSharedValues.demoModeKey, store: BrainLockSharedValues.defaults) private var demoModeRaw = BrainLockDemoMode.off.rawValue
    @State private var isTopOffendersExpanded = false
    @State private var selectedDate = Calendar.autoupdatingCurrent.startOfDay(for: .now)
    @State private var isHelpPresented = false
    @State private var isScoreHelpPresented = false
    let onHelpPresented: () -> Void

    init(onHelpPresented: @escaping () -> Void = {}) {
        self.onHelpPresented = onHelpPresented
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 0) {
                HomeTopBar(
                    selectedDate: selectedDate,
                    selectableDates: recentSelectableDates,
                    onSelectDate: { selectedDate = $0 },
                    onHelpTap: { isHelpPresented = true }
                )
                    .padding(.top, 12)

                Text(brainPetDisplayName(petName))
                    .font(.system(size: 26, weight: .heavy, design: .rounded))
                    .foregroundStyle(.black)
                    .lineLimit(1)
                    .minimumScaleFactor(0.72)
                    .padding(.top, 8)

                BrainHeroSection(stage: brainStage(for: displayedHealthScore))
                    .padding(.top, -20)

                PetMoodMessageText(score: displayedHealthScore)
                    .padding(.top, -14)

                Button {
                    isScoreHelpPresented = true
                } label: {
                    EnergyScoreView(
                        score: displayedHealthScore,
                        delta: energyScoreDelta
                    )
                }
                .buttonStyle(.plain)
                .accessibilityLabel(localizer.text(.scoreHelpTitle))
                .padding(.top, 16)

                HealthProgressSection(
                    progress: Double(displayedHealthScore) / 100.0,
                    pendingScore: BrainScorePolicy.dailyRecoveryReward(for: dashboardMetrics),
                    tint: brainHealthTint(for: displayedHealthScore)
                )
                .padding(.top, 2)

                PetStatusPill(score: displayedHealthScore)
                    .padding(.top, 7)

                HStack(spacing: 24) {
                    SummaryMetricView(
                        label: localizer.text(.screenTimeLabel),
                        value: localizer.compactDuration(minutes: dashboardMetrics.unlockedMinutes)
                    )

                    SummaryMetricView(
                        label: localizer.text(.pickupsLabel),
                        value: "\(dashboardMetrics.blockedAttempts)"
                    )
                }
                .padding(.top, 14)

                VStack(alignment: .leading, spacing: 14) {
                    HStack(alignment: .center, spacing: 12) {
                        Text(localizer.text(.topOffenders))
                            .font(.system(size: 25, weight: .black, design: .rounded))
                            .foregroundStyle(.black)

                        Spacer()

                        if canToggleTopOffenders {
                            Button {
                                withAnimation(.spring(response: 0.28, dampingFraction: 0.88)) {
                                    isTopOffendersExpanded.toggle()
                                }
                            } label: {
                                Image(systemName: isTopOffendersExpanded ? "chevron.up.circle.fill" : "chevron.down.circle.fill")
                                    .font(.system(size: 23, weight: .bold))
                                    .foregroundStyle(Color.black.opacity(0.42))
                                    .frame(width: 36, height: 36)
                                    .contentShape(Circle())
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    VStack(spacing: 0) {
                        ForEach(Array(visibleOffenders.enumerated()), id: \.element.id) { index, offender in
                            OffenderRow(item: offender)

                            if index < visibleOffenders.count - 1 {
                                Divider()
                                    .overlay(dividerColor)
                            }
                        }
                    }
                    .animation(.easeInOut(duration: 0.18), value: visibleOffenders.count)
                    .brainLockGlassSurface(
                        in: RoundedRectangle(cornerRadius: 24, style: .continuous),
                        fallbackFill: surfaceColor,
                        fallbackMaterialOpacity: 0.58,
                        strokeOpacity: 0.48,
                        shadowOpacity: 0.04,
                        shadowRadius: 14,
                        shadowY: 6
                    )
                }
                .padding(.top, 19)
                .padding(.bottom, 40)
            }
            .padding(.horizontal, 22)
            .frame(maxWidth: 430)
            .frame(maxWidth: .infinity)
        }
        .background(appBackground.ignoresSafeArea())
        .sheet(isPresented: $isHelpPresented) {
            HomeHelpSheet()
                .environmentObject(localizer)
                .onAppear(perform: onHelpPresented)
        }
        .sheet(isPresented: $isScoreHelpPresented) {
            ScoreHelpSheet()
                .environmentObject(localizer)
        }
        .onChange(of: selectedDate) { _, _ in
            isTopOffendersExpanded = false
        }
    }

    private var dashboardMetrics: BrainLockDashboardMetrics {
        analyticsStore.dashboardMetrics(for: selectedDate)
    }

    private var energyScoreDelta: Int? {
        analyticsStore.healthScoreDeltaComparedToPreviousDay(
            for: selectedDate,
            currentScore: displayedHealthScore
        )
    }

    private var demoMode: BrainLockDemoMode {
        BrainLockDemoMode(rawValue: demoModeRaw) ?? .off
    }

    private var displayedHealthScore: Int {
        demoMode.healthScore ?? brainSession.healthScore
    }

    private var recentSelectableDates: [Date] {
        let today = Calendar.autoupdatingCurrent.startOfDay(for: .now)
        return (0..<14).compactMap { offset in
            Calendar.autoupdatingCurrent.date(byAdding: .day, value: -offset, to: today)
        }
    }

    private var canToggleTopOffenders: Bool {
        offenderItems.count > 3
    }

    private var topOffenderLimit: Int {
        isTopOffendersExpanded ? 10 : 3
    }

    private var visibleOffenders: [HomeOffenderListItem] {
        let items = Array(offenderItems.prefix(topOffenderLimit))
        return items.isEmpty ? [.empty] : items
    }

    private var offenderItems: [HomeOffenderListItem] {
        if demoMode.isEnabled {
            return BrainLockDemoPresentation.offenders(for: demoMode).map(HomeOffenderListItem.demo)
        }

        let selectedDayOffenders = dashboardMetrics.topOffenders.map(HomeOffenderListItem.offender)
        if !selectedDayOffenders.isEmpty {
            return selectedDayOffenders
        }

        guard Calendar.autoupdatingCurrent.isDateInToday(selectedDate) else { return [] }
        return previousDaySelectedAppOffenders.map { HomeOffenderListItem.previousDayOffender($0, previousDay) }
    }

    private var previousDay: Date {
        let today = Calendar.autoupdatingCurrent.startOfDay(for: .now)
        return Calendar.autoupdatingCurrent.date(byAdding: .day, value: -1, to: today) ?? today
    }

    private var previousDaySelectedAppOffenders: [BrainLockOffenderStat] {
        let selectedApplications = blocker.selection.applicationTokens
        guard !selectedApplications.isEmpty else { return [] }

        return analyticsStore.dashboardMetrics(for: previousDay).topOffenders.filter { offender in
            if case .application(let token) = offender.target {
                return selectedApplications.contains(token)
            }

            return false
        }
    }

}

private struct ActiveDetoxHomeScreen: View {
    @EnvironmentObject private var localizer: AppLocalizer
    @EnvironmentObject private var brainSession: BrainSessionStore
    @EnvironmentObject private var detoxStore: DetoxModeStore
    @AppStorage(BrainLockSharedValues.onboardingPetNameKey, store: BrainLockSharedValues.defaults) private var petName = ""

    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { timeline in
            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    HomeTopBar()
                        .padding(.top, 12)

                    Text(brainPetDisplayName(petName))
                        .font(.system(size: 26, weight: .heavy, design: .rounded))
                        .foregroundStyle(.black)
                        .lineLimit(1)
                        .minimumScaleFactor(0.72)
                        .padding(.top, 16)

                    Image("DetoxTab")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 286, height: 258)
                        .shadow(color: Color.black.opacity(0.06), radius: 8, y: 3)
                        .accessibilityLabel(localizer.text(.brainMascotAccessibility))
                        .padding(.top, 8)

                    ProgressView()
                        .tint(Color(red: 0.78, green: 0.62, blue: 0.91))
                        .scaleEffect(1.35)
                        .padding(.top, 8)

                    GeometryReader { proxy in
                        ZStack(alignment: .leading) {
                            Capsule(style: .continuous)
                                .fill(Color(red: 0.87, green: 0.76, blue: 0.94))
                                .frame(height: 7)

                            Capsule(style: .continuous)
                                .fill(Color(red: 0.78, green: 0.62, blue: 0.91))
                                .frame(
                                    width: safeBarWidth(
                                        containerWidth: proxy.size.width,
                                        progress: progressValue(now: timeline.date),
                                        minimumWidth: 24
                                    ),
                                    height: 7
                                )
                        }
                    }
                    .frame(height: 7)
                    .padding(.horizontal, 30)
                    .padding(.top, 18)

                    Text("+\(currentReward(now: timeline.date)) \(localizer.text(.detoxRegenerating))")
                        .font(.system(size: 18, weight: .medium, design: .rounded))
                        .foregroundStyle(secondaryLabelColor)
                        .padding(.top, 10)

                    DetoxStatusHeroCard(
                        label: detoxStore.activeSession?.isLegendaryMode == true ? localizer.text(.legendaryActive) : localizer.text(.detoxTimeLeft),
                        primaryValue: timeString(now: timeline.date),
                        secondaryValue: secondaryString(now: timeline.date)
                    )
                    .padding(.top, 22)

                    DetoxBlockingScopeCard(scopeLabel: blockingLabel)
                        .padding(.top, 18)

                    Spacer(minLength: 28)
                }
                .padding(.horizontal, 22)
                .frame(maxWidth: 430)
                .frame(maxWidth: .infinity)
            }
            .background(appBackground.ignoresSafeArea())
        }
    }

    private func currentReward(now: Date) -> Int {
        guard let session = detoxStore.activeSession else { return 0 }
        let elapsedSeconds = max(now.timeIntervalSince(session.startedAt), 0)
        let elapsedMinutes = Int(elapsedSeconds / 60)

        let reward = BrainScorePolicy.detoxReward(
            elapsedMinutes: elapsedMinutes,
            isLegendaryMode: session.isLegendaryMode,
            completedPlannedDuration: false,
            blockScopeRawValue: session.blockScope.rawValue
        )

        // Ensure real-time display doesn't push total score over 100
        return min(reward, 100 - brainSession.healthScore)
    }

    private var blockingLabel: String {
        guard let session = detoxStore.activeSession else { return localizer.text(.detoxSelectedApps) }
        return session.blockScope == .allApps ? localizer.text(.detoxAllApps) : localizer.text(.detoxSelectedApps)
    }

    private func progressValue(now: Date) -> Double {
        guard let session = detoxStore.activeSession else { return 0.08 }
        if session.isLegendaryMode {
            return 0.62
        }

        guard
            let endsAt = session.endsAt,
            let durationMinutes = session.durationMinutes,
            durationMinutes > 0
        else {
            return 0.08
        }

        let total = Double(durationMinutes * 60)
        let remaining = max(endsAt.timeIntervalSince(now), 0)
        guard total.isFinite, total > 0 else { return 0.08 }
        return safeClampedProgress((total - remaining) / total, fallback: 0.08)
    }

    private func timeString(now: Date) -> String {
        guard let session = detoxStore.activeSession else { return "00:00" }

        let interval: TimeInterval
        if session.isLegendaryMode {
            interval = max(now.timeIntervalSince(session.startedAt), 0)
        } else {
            interval = max(session.endsAt?.timeIntervalSince(now) ?? 0, 0)
        }

        let totalSeconds = Int(interval)
        let hours = totalSeconds / 3600
        let minutes = (totalSeconds % 3600) / 60
        let seconds = totalSeconds % 60

        if hours > 0 {
            return String(format: "%02d:%02d:%02d", hours, minutes, seconds)
        }

        return String(format: "%02d:%02d", minutes, seconds)
    }

    private func secondaryString(now: Date) -> String {
        guard let session = detoxStore.activeSession else { return localizer.text(.detoxHealing) }
        if session.isLegendaryMode {
            return localizer.text(.detoxHealing)
        }

        guard let endsAt = session.endsAt else { return localizer.text(.detoxHealing) }
        let formatter = DateFormatter()
        formatter.locale = localizer.locale
        formatter.timeStyle = .short
        return localizer.format(.endsAtFormat, formatter.string(from: endsAt))
    }
}

private struct DetoxStatusHeroCard: View {
    let label: String
    let primaryValue: String
    let secondaryValue: String

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text(label)
                    .font(.system(size: 12, weight: .black, design: .rounded))
                    .foregroundStyle(Color(red: 0.64, green: 0.42, blue: 0.88))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(
                        Capsule(style: .continuous)
                            .fill(Color(red: 0.94, green: 0.88, blue: 0.98))
                    )

                Spacer()
            }

            Text(primaryValue)
                .font(.system(size: 48, weight: .black, design: .rounded))
                .foregroundStyle(.black)

            Text(secondaryValue)
                .font(.system(size: 17, weight: .medium, design: .rounded))
                .foregroundStyle(secondaryLabelColor)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(22)
        .brainLockGlassSurface(
            in: RoundedRectangle(cornerRadius: 28, style: .continuous),
            tint: Color(red: 0.78, green: 0.62, blue: 0.91),
            fallbackFill: Color.white.opacity(0.76),
            fallbackMaterialOpacity: 0.62,
            strokeOpacity: 0.52,
            shadowOpacity: 0.06,
            shadowRadius: 16,
            shadowY: 8
        )
    }
}

private struct DetoxBlockingScopeCard: View {
    let scopeLabel: String
    @EnvironmentObject private var localizer: AppLocalizer

    var body: some View {
        HStack(spacing: 14) {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color(red: 0.95, green: 0.39, blue: 0.36).opacity(0.14))
                .frame(width: 54, height: 54)
                .overlay {
                    Image(systemName: "nosign")
                        .font(.system(size: 21, weight: .bold))
                        .foregroundStyle(Color(red: 0.95, green: 0.39, blue: 0.36))
                }

            VStack(alignment: .leading, spacing: 4) {
                Text(localizer.text(.detoxBlocking))
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundStyle(secondaryLabelColor)

                Text(scopeLabel)
                    .font(.system(size: 23, weight: .black, design: .rounded))
                    .foregroundStyle(.black)
            }

            Spacer()
        }
        .padding(18)
        .brainLockGlassSurface(
            in: RoundedRectangle(cornerRadius: 24, style: .continuous),
            tint: Color(red: 0.95, green: 0.39, blue: 0.36),
            fallbackFill: Color.white.opacity(0.72),
            fallbackMaterialOpacity: 0.58,
            strokeOpacity: 0.5,
            shadowOpacity: 0.05,
            shadowRadius: 14,
            shadowY: 6
        )
    }
}

private struct HomeTopBar: View {
    @EnvironmentObject private var localizer: AppLocalizer
    let selectedDate: Date
    let selectableDates: [Date]
    var onSelectDate: ((Date) -> Void)?
    var onHelpTap: (() -> Void)?

    init(
        selectedDate: Date = .now,
        selectableDates: [Date] = [],
        onSelectDate: ((Date) -> Void)? = nil,
        onHelpTap: (() -> Void)? = nil
    ) {
        self.selectedDate = selectedDate
        self.selectableDates = selectableDates
        self.onSelectDate = onSelectDate
        self.onHelpTap = onHelpTap
    }

    var body: some View {
        HStack {
            if let onSelectDate, !selectableDates.isEmpty {
                Menu {
                    ForEach(selectableDates, id: \.self) { date in
                        Button {
                            onSelectDate(date)
                        } label: {
                            Label(
                                dateButtonTitle(for: date),
                                systemImage: Calendar.autoupdatingCurrent.isDate(date, inSameDayAs: selectedDate) ? "checkmark" : "calendar"
                            )
                        }
                    }
                } label: {
                    datePill(isInteractive: true)
                }
                .buttonStyle(.plain)
            } else {
                datePill(isInteractive: false)
            }

            Spacer()

            Button {
                onHelpTap?()
            } label: {
                HStack(spacing: 5) {
                    Text(localizer.text(.help))
                    Image(systemName: "questionmark.circle.fill")
                }
                .font(.system(size: 13, weight: .semibold, design: .rounded))
                .foregroundStyle(secondaryLabelColor)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .brainLockGlassCapsule(
                    isInteractive: onHelpTap != nil,
                    fallbackFill: Color.white.opacity(0.55),
                    shadowOpacity: 0.02
                )
            }
            .buttonStyle(.plain)
        }
    }

    private func datePill(isInteractive: Bool) -> some View {
        Label(dateButtonTitle(for: selectedDate), systemImage: "chevron.down")
            .labelStyle(.titleAndIcon)
            .font(.system(size: 13, weight: .semibold, design: .rounded))
            .foregroundStyle(secondaryLabelColor)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .brainLockGlassCapsule(
                isInteractive: isInteractive,
                fallbackFill: Color.white.opacity(0.55),
                shadowOpacity: 0.02
            )
    }

    private func dateButtonTitle(for date: Date) -> String {
        Calendar.autoupdatingCurrent.isDateInToday(date)
            ? localizer.text(.today)
            : localizer.shortMonthDayString(for: date)
    }
}

private struct HomeDateSelectionSheet: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var localizer: AppLocalizer
    @Binding var selectedDate: Date

    var body: some View {
        VStack(spacing: 18) {
            HStack {
                Text(localizer.text(.calendarTitle))
                    .font(.system(size: 24, weight: .black, design: .rounded))
                    .foregroundStyle(.black)

                Spacer()

                Button {
                    dismiss()
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(.black.opacity(0.68))
                        .frame(width: 34, height: 34)
                        .brainLockGlassSurface(
                            in: Circle(),
                            isInteractive: true,
                            fallbackFill: Color.white.opacity(0.72),
                            fallbackMaterialOpacity: 0.52,
                            strokeOpacity: 0.44,
                            shadowOpacity: 0.02,
                            shadowRadius: 7,
                            shadowY: 3
                        )
                }
                .buttonStyle(.plain)
            }

            DatePicker(
                "",
                selection: normalizedSelection,
                in: ...Date(),
                displayedComponents: .date
            )
            .datePickerStyle(.graphical)
            .labelsHidden()

            Button {
                selectedDate = Calendar.autoupdatingCurrent.startOfDay(for: .now)
                dismiss()
            } label: {
                Text(localizer.text(.today))
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundStyle(.black)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .brainLockGlassSurface(
                        in: RoundedRectangle(cornerRadius: 18, style: .continuous),
                        tint: Color(red: 0.31, green: 0.66, blue: 0.96),
                        isInteractive: true,
                        fallbackFill: Color(red: 0.31, green: 0.66, blue: 0.96).opacity(0.26),
                        fallbackMaterialOpacity: 0.42,
                        strokeOpacity: 0.32,
                        shadowOpacity: 0.03,
                        shadowRadius: 9,
                        shadowY: 4
                    )
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 22)
        .padding(.top, 18)
        .padding(.bottom, 24)
        .presentationDetents([.medium])
        .presentationDragIndicator(.hidden)
        .background(appBackground.ignoresSafeArea())
    }

    private var normalizedSelection: Binding<Date> {
        Binding(
            get: { selectedDate },
            set: { newValue in
                selectedDate = Calendar.autoupdatingCurrent.startOfDay(for: newValue)
                dismiss()
            }
        )
    }
}

private struct HomeHelpSheet: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var localizer: AppLocalizer

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            Capsule(style: .continuous)
                .fill(Color.black.opacity(0.14))
                .frame(width: 44, height: 5)
                .frame(maxWidth: .infinity)
                .padding(.top, 8)

            HStack(alignment: .top, spacing: 14) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(localizer.text(.homeHelpTitle))
                        .font(.system(size: 25, weight: .black, design: .rounded))
                        .foregroundStyle(.black)

                    Text(localizer.text(.homeHelpIntro))
                        .font(.system(size: 15, weight: .medium, design: .rounded))
                        .foregroundStyle(secondaryLabelColor)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Spacer()

                Button {
                    dismiss()
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 12, weight: .black))
                        .foregroundStyle(Color.black.opacity(0.62))
                        .frame(width: 34, height: 34)
                        .brainLockGlassSurface(
                            in: Circle(),
                            isInteractive: true,
                            fallbackFill: Color.white.opacity(0.72),
                            fallbackMaterialOpacity: 0.52,
                            strokeOpacity: 0.42,
                            shadowOpacity: 0.02,
                            shadowRadius: 7,
                            shadowY: 3
                        )
                }
                .buttonStyle(.plain)
            }

            ScrollView(showsIndicators: false) {
                VStack(spacing: 10) {
                    HomeHelpRow(
                        iconName: "bolt.heart.fill",
                        tint: Color(red: 0.30, green: 0.68, blue: 0.42),
                        title: localizer.text(.homeHelpEnergyTitle),
                        bodyText: localizer.text(.homeHelpEnergyBody)
                    )

                    HomeHelpRow(
                        iconName: "arrow.up.heart.fill",
                        tint: Color(red: 0.96, green: 0.45, blue: 0.45),
                        title: localizer.text(.homeHelpRecoveryTitle),
                        bodyText: localizer.text(.homeHelpRecoveryBody)
                    )

                    HomeHelpRow(
                        iconName: "calendar",
                        tint: Color(red: 0.32, green: 0.55, blue: 0.92),
                        title: localizer.text(.homeHelpUsageTitle),
                        bodyText: localizer.text(.homeHelpUsageBody)
                    )

                    HomeHelpRow(
                        iconName: "hand.raised.fill",
                        tint: Color(red: 0.88, green: 0.32, blue: 0.28),
                        title: localizer.text(.homeHelpGuardTitle),
                        bodyText: localizer.text(.homeHelpGuardBody)
                    )
                }
                .padding(.bottom, 20)
            }

            Spacer(minLength: 0)
        }
        .padding(.horizontal, 22)
        .presentationDetents([.fraction(0.78), .large])
        .presentationDragIndicator(.visible)
        .background(appBackground.ignoresSafeArea())
    }
}

private struct ScoreHelpSheet: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var localizer: AppLocalizer

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            Capsule(style: .continuous)
                .fill(Color.black.opacity(0.14))
                .frame(width: 44, height: 5)
                .frame(maxWidth: .infinity)
                .padding(.top, 8)

            HStack(alignment: .top, spacing: 14) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(localizer.text(.scoreHelpTitle))
                        .font(.system(size: 25, weight: .black, design: .rounded))
                        .foregroundStyle(.black)

                    Text(localizer.text(.scoreHelpIntro))
                        .font(.system(size: 15, weight: .medium, design: .rounded))
                        .foregroundStyle(secondaryLabelColor)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Spacer()

                Button {
                    dismiss()
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 12, weight: .black))
                        .foregroundStyle(Color.black.opacity(0.62))
                        .frame(width: 34, height: 34)
                        .brainLockGlassSurface(
                            in: Circle(),
                            isInteractive: true,
                            fallbackFill: Color.white.opacity(0.72),
                            fallbackMaterialOpacity: 0.52,
                            strokeOpacity: 0.42,
                            shadowOpacity: 0.02,
                            shadowRadius: 7,
                            shadowY: 3
                        )
                }
                .buttonStyle(.plain)
            }

            ScrollView(showsIndicators: false) {
                VStack(spacing: 10) {
                    HomeHelpRow(
                        iconName: "heart.fill",
                        tint: Color(red: 0.30, green: 0.68, blue: 0.42),
                        title: localizer.text(.scoreHelpUpCareTitle),
                        bodyText: localizer.text(.scoreHelpUpCareBody)
                    )

                    HomeHelpRow(
                        iconName: "shield.fill",
                        tint: Color(red: 0.32, green: 0.55, blue: 0.92),
                        title: localizer.text(.scoreHelpUpQuietTitle),
                        bodyText: localizer.text(.scoreHelpUpQuietBody)
                    )

                    HomeHelpRow(
                        iconName: "minus.circle.fill",
                        tint: Color(red: 0.88, green: 0.32, blue: 0.28),
                        title: localizer.text(.scoreHelpDownExtraTitle),
                        bodyText: localizer.text(.scoreHelpDownExtraBody)
                    )

                    HomeHelpRow(
                        iconName: "arrow.triangle.2.circlepath",
                        tint: Color(red: 0.90, green: 0.54, blue: 0.20),
                        title: localizer.text(.scoreHelpDownRepeatedTitle),
                        bodyText: localizer.text(.scoreHelpDownRepeatedBody)
                    )
                }
                .padding(.bottom, 20)
            }

            Spacer(minLength: 0)
        }
        .padding(.horizontal, 22)
        .presentationDetents([.fraction(0.78), .large])
        .presentationDragIndicator(.visible)
        .background(appBackground.ignoresSafeArea())
    }
}

private struct HomeHelpRow: View {
    let iconName: String
    let tint: Color
    let title: String
    let bodyText: String

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Circle()
                .fill(tint.opacity(0.14))
                .frame(width: 42, height: 42)
                .overlay {
                    Image(systemName: iconName)
                        .font(.system(size: 17, weight: .bold))
                        .foregroundStyle(tint)
                }

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 16, weight: .black, design: .rounded))
                    .foregroundStyle(.black)

                Text(bodyText)
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundStyle(secondaryLabelColor)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: 0)
        }
        .padding(14)
        .brainLockGlassSurface(
            in: RoundedRectangle(cornerRadius: 20, style: .continuous),
            tint: tint,
            fallbackFill: Color.white.opacity(0.66),
            fallbackMaterialOpacity: 0.52,
            strokeOpacity: 0.42,
            shadowOpacity: 0.025,
            shadowRadius: 9,
            shadowY: 4
        )
    }
}

private struct BrainHeroSection: View {
    @EnvironmentObject private var localizer: AppLocalizer
    let stage: Int

    var body: some View {
        ZStack {
            RadialGradient(
                colors: [
                    Color(red: 0.99, green: 0.79, blue: 0.62).opacity(0.58),
                    Color(red: 1.00, green: 0.88, blue: 0.68).opacity(0.34),
                    Color(red: 1.00, green: 0.96, blue: 0.82).opacity(0.12),
                    Color.clear
                ],
                center: .center,
                startRadius: 8,
                endRadius: 112
            )
            .frame(width: 238, height: 184)
            .blur(radius: 16)
            .offset(y: 22)
            .blendMode(.multiply)

            BrainHeroArtView(size: 286, stage: stage, placeholderTitle: localizer.text(.brainArtSlot))
        }
        .frame(height: 258)
        .accessibilityLabel(localizer.text(.brainMascotAccessibility))
    }
}

private struct PetMoodMessageText: View {
    @EnvironmentObject private var localizer: AppLocalizer
    let score: Int
    @State private var messageIndex = Int.random(in: 0..<10)

    private var stage: Int {
        brainStage(for: score)
    }

    private var messageKey: AppTextKey {
        let keys = petMoodMessageKeys(forStage: stage)
        return keys[messageIndex % keys.count]
    }

    var body: some View {
        Text(localizer.text(messageKey))
            .font(.system(size: 14, weight: .bold, design: .rounded))
            .foregroundStyle(.black.opacity(0.64))
            .multilineTextAlignment(.center)
            .lineLimit(2)
            .minimumScaleFactor(0.78)
            .padding(.horizontal, 16)
            .padding(.vertical, 11)
            .frame(maxWidth: 340)
            .background {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(Color.white.opacity(0.90))
                    .overlay(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .stroke(Color.white.opacity(0.96), lineWidth: 1)
                    )
                    .shadow(color: Color.black.opacity(0.05), radius: 10, y: 5)
            }
            .overlay(alignment: .top) {
                Image(systemName: "triangle.fill")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(Color.white.opacity(0.90))
                    .offset(y: -7)
                    .accessibilityHidden(true)
            }
            .onChange(of: stage) { _, _ in
                messageIndex = Int.random(in: 0..<10)
            }
    }
}

private func petMoodMessageKeys(forStage stage: Int) -> [AppTextKey] {
    switch stage {
    case 1:
        return [
            .petMoodGlowing1, .petMoodGlowing2, .petMoodGlowing3, .petMoodGlowing4, .petMoodGlowing5,
            .petMoodGlowing6, .petMoodGlowing7, .petMoodGlowing8, .petMoodGlowing9, .petMoodGlowing10
        ]
    case 2:
        return [
            .petMoodContent1, .petMoodContent2, .petMoodContent3, .petMoodContent4, .petMoodContent5,
            .petMoodContent6, .petMoodContent7, .petMoodContent8, .petMoodContent9, .petMoodContent10
        ]
    case 3:
        return [
            .petMoodSleepy1, .petMoodSleepy2, .petMoodSleepy3, .petMoodSleepy4, .petMoodSleepy5,
            .petMoodSleepy6, .petMoodSleepy7, .petMoodSleepy8, .petMoodSleepy9, .petMoodSleepy10
        ]
    case 4:
        return [
            .petMoodRestless1, .petMoodRestless2, .petMoodRestless3, .petMoodRestless4, .petMoodRestless5,
            .petMoodRestless6, .petMoodRestless7, .petMoodRestless8, .petMoodRestless9, .petMoodRestless10
        ]
    case 5:
        return [
            .petMoodWilted1, .petMoodWilted2, .petMoodWilted3, .petMoodWilted4, .petMoodWilted5,
            .petMoodWilted6, .petMoodWilted7, .petMoodWilted8, .petMoodWilted9, .petMoodWilted10
        ]
    case 6:
        return [
            .petMoodFragile1, .petMoodFragile2, .petMoodFragile3, .petMoodFragile4, .petMoodFragile5,
            .petMoodFragile6, .petMoodFragile7, .petMoodFragile8, .petMoodFragile9, .petMoodFragile10
        ]
    default:
        return [
            .petMoodHibernating1, .petMoodHibernating2, .petMoodHibernating3, .petMoodHibernating4, .petMoodHibernating5,
            .petMoodHibernating6, .petMoodHibernating7, .petMoodHibernating8, .petMoodHibernating9, .petMoodHibernating10
        ]
    }
}

private struct EnergyScoreView: View {
    let score: Int
    let delta: Int?

    var body: some View {
        HStack(alignment: .lastTextBaseline, spacing: 8) {
            Text("\(score)")
                .font(.system(size: 62, weight: .black, design: .rounded))

            if let delta {
                Text(deltaText(for: delta))
                    .font(.system(size: 13, weight: .black, design: .rounded))
                    .foregroundStyle(deltaColor(for: delta))
                    .padding(.horizontal, 9)
                    .padding(.vertical, 5)
                    .background(
                        Capsule(style: .continuous)
                            .fill(deltaColor(for: delta).opacity(0.13))
                    )
                    .offset(y: -8)
            }
        }
        .foregroundStyle(.black)
    }

    private func deltaText(for value: Int) -> String {
        if value > 0 {
            return "+\(value)"
        }

        return "\(value)"
    }

    private func deltaColor(for value: Int) -> Color {
        if value > 0 {
            return Color(red: 0.24, green: 0.63, blue: 0.34)
        }

        if value < 0 {
            return Color(red: 0.86, green: 0.28, blue: 0.25)
        }

        return secondaryLabelColor
    }
}

private struct HealthProgressSection: View {
    let progress: Double
    var pendingScore: Int = 0
    let tint: Color

    var body: some View {
        GeometryReader { proxy in
            let fillWidth = safeBarWidth(
                containerWidth: proxy.size.width,
                progress: progress,
                minimumWidth: 18
            )

            let totalProgress = min(progress + Double(pendingScore) / 100.0, 1.0)
            let pendingWidth = safeBarWidth(
                containerWidth: proxy.size.width,
                progress: totalProgress,
                minimumWidth: 18
            )

            ZStack(alignment: .leading) {
                Capsule(style: .continuous)
                    .fill(Color.black.opacity(0.10))
                    .frame(height: 8)
                    .overlay(
                        Capsule(style: .continuous)
                            .stroke(Color.white.opacity(0.82), lineWidth: 1)
                    )

                if pendingScore > 0 && totalProgress > progress {
                    Capsule(style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [
                                    tint.opacity(0.15),
                                    tint.opacity(0.35)
                                ],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: pendingWidth, height: 8)
                        .overlay(alignment: .trailing) {
                            Text("+\(pendingScore)")
                                .font(.system(size: 11, weight: .black, design: .rounded))
                                .foregroundStyle(tint.opacity(0.85))
                                .offset(x: 4, y: -14)
                        }
                }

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
                    .opacity(progress > 0.02 ? 1 : 0)
            }
        }
        .frame(height: 14)
        .padding(.horizontal, 1)
        .accessibilityHidden(true)
    }
}

private struct PetStatusPill: View {
    @EnvironmentObject private var localizer: AppLocalizer
    let score: Int

    var body: some View {
        HStack(spacing: 8) {
            Circle()
                .fill(brainHealthTint(for: score).opacity(0.22))
                .frame(width: 24, height: 24)
                .overlay {
                    Image(systemName: "heart.fill")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(brainHealthTint(for: score))
                }

            Text(localizer.format(.homePetStatusFormat, localizer.text(petScoreBandKey(for: score))))
                .font(.system(size: 15, weight: .bold, design: .rounded))
                .foregroundStyle(.black.opacity(0.76))
                .lineLimit(1)
                .minimumScaleFactor(0.72)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 9)
        .brainLockGlassCapsule(
            tint: brainHealthTint(for: score),
            fallbackFill: Color.white.opacity(0.54),
            shadowOpacity: 0.02
        )
    }
}

private struct SummaryMetricView: View {
    let label: String
    let value: String

    var body: some View {
        VStack(spacing: 6) {
            Text(label)
                .font(.system(size: 13, weight: .medium, design: .rounded))
                .foregroundStyle(secondaryLabelColor)
                .multilineTextAlignment(.center)
                .lineLimit(2)

            Text(value)
                .font(.system(size: 34, weight: .black, design: .rounded))
                .foregroundStyle(.black)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity)
    }
}

private struct OffenderRow: View {
    @EnvironmentObject private var localizer: AppLocalizer

    let item: HomeOffenderListItem

    var body: some View {
        HStack(spacing: 12) {
            switch item {
            case .offender(let stat):
                offenderIdentity(for: stat.target)
                Spacer()
                Text(localizer.compactDuration(minutes: stat.grantedMinutes))
                    .font(.system(size: 16, weight: .medium, design: .rounded))
                    .foregroundStyle(secondaryLabelColor)
            case .previousDayOffender(let stat, let date):
                offenderIdentity(for: stat.target)
                Spacer()
                VStack(alignment: .trailing, spacing: 2) {
                    Text(localizer.compactDuration(minutes: stat.grantedMinutes))
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                        .foregroundStyle(secondaryLabelColor)

                    Text(localizer.shortMonthDayString(for: date))
                        .font(.system(size: 11, weight: .bold, design: .rounded))
                        .foregroundStyle(tertiaryLabelColor)
                }
            case .demo(let stat):
                Label {
                    Text(stat.title)
                } icon: {
                    Image(systemName: stat.systemImage)
                        .font(.system(size: 15, weight: .black))
                        .foregroundStyle(Color(red: 0.31, green: 0.50, blue: 0.92))
                        .frame(width: 28, height: 28)
                        .background(Circle().fill(Color.white.opacity(0.74)))
                }
                .labelStyle(.titleAndIcon)
                .font(.system(size: 18, weight: .semibold, design: .rounded))
                .foregroundStyle(.black)

                Spacer()

                Text(localizer.compactDuration(minutes: stat.minutes))
                    .font(.system(size: 16, weight: .medium, design: .rounded))
                    .foregroundStyle(secondaryLabelColor)
            case .empty:
                Text("-")
                    .font(.system(size: 18, weight: .semibold, design: .rounded))
                    .foregroundStyle(secondaryLabelColor)

                Spacer()

                Text(localizer.compactDuration(minutes: 0))
                    .font(.system(size: 16, weight: .medium, design: .rounded))
                    .foregroundStyle(secondaryLabelColor)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
    }

    @ViewBuilder
    private func offenderIdentity(for target: BrainLockOffenderTarget) -> some View {
        switch target {
        case .application(let token):
            Label(token)
                .labelStyle(.titleAndIcon)
                .font(.system(size: 18, weight: .semibold, design: .rounded))
                .foregroundStyle(.black)
        case .category(let token):
            Label(token)
                .labelStyle(.titleAndIcon)
                .font(.system(size: 18, weight: .semibold, design: .rounded))
                .foregroundStyle(.black)
        case .webDomain(let token):
            Label(token)
                .labelStyle(.titleAndIcon)
                .font(.system(size: 18, weight: .semibold, design: .rounded))
                .foregroundStyle(.black)
        }
    }
}

private struct StatsScreen: View {
    @EnvironmentObject private var localizer: AppLocalizer
    @EnvironmentObject private var brainSession: BrainSessionStore
    @EnvironmentObject private var analyticsStore: BrainLockAnalyticsStore
    @Environment(\.scenePhase) private var scenePhase
    @AppStorage(BrainLockSharedValues.demoModeKey, store: BrainLockSharedValues.defaults) private var demoModeRaw = BrainLockDemoMode.off.rawValue
    @State private var isCalendarSheetPresented = false
    @State private var reportReferenceDate = Date()
    @State private var displayedMonthStart = Calendar.autoupdatingCurrent.date(
        from: Calendar.autoupdatingCurrent.dateComponents([.year, .month], from: .now)
    ) ?? .now

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 6), count: 7)
    private let reportRefreshTimer = Timer.publish(every: 60, on: .main, in: .common).autoconnect()

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 0) {
                reportHeader
                    .padding(.top, 14)

                weeklyReportContent
            }
            .padding(.horizontal, 22)
            .frame(maxWidth: 430)
            .frame(maxWidth: .infinity)
        }
        .background(appBackground.ignoresSafeArea())
        .sheet(isPresented: $isCalendarSheetPresented) {
            calendarSheet
        }
        .onAppear {
            refreshReportReferenceDateIfNeeded(.now)
        }
        .onChange(of: scenePhase) { _, newPhase in
            guard newPhase == .active else { return }
            refreshReportReferenceDateIfNeeded(.now)
        }
        .onReceive(reportRefreshTimer) { date in
            refreshReportReferenceDateIfNeeded(date)
        }
        .onReceive(NotificationCenter.default.publisher(for: .NSCalendarDayChanged)) { _ in
            refreshReportReferenceDate(.now, force: true)
        }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.significantTimeChangeNotification)) { _ in
            refreshReportReferenceDate(.now, force: true)
        }
    }

    private var reportHeader: some View {
        VStack(spacing: 3) {
            Text(localizer.text(.weeklyReportTitle))
                .font(.system(size: 27, weight: .black, design: .rounded))
                .foregroundStyle(.black)
                .lineLimit(1)
                .minimumScaleFactor(0.75)

            Text(localizer.text(.lastSevenDays))
                .font(.system(size: 12, weight: .bold, design: .rounded))
                .foregroundStyle(secondaryLabelColor)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }

    private var calendarSheet: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 0) {
                Capsule(style: .continuous)
                    .fill(Color.black.opacity(0.12))
                    .frame(width: 44, height: 5)
                    .padding(.top, 10)

                Text(localizer.text(.calendarTitle))
                    .font(.system(size: 26, weight: .black, design: .rounded))
                    .foregroundStyle(.black)
                    .padding(.top, 18)

                calendarContent
            }
            .padding(.horizontal, 22)
            .padding(.bottom, 12)
            .frame(maxWidth: 430)
            .frame(maxWidth: .infinity)
        }
        .presentationDetents([.height(calendarSheetDetentHeight), .large])
        .presentationDragIndicator(.hidden)
        .background(appBackground.ignoresSafeArea())
    }

    private var calendarSheetDetentHeight: CGFloat {
        let visibleCellCount = leadingEmptyDayCount + monthMetrics.dayMetrics.count
        let rowCount = max(1, Int(ceil(Double(visibleCellCount) / 7.0)))
        let gridHeight = CGFloat(rowCount) * 56 + CGFloat(max(rowCount - 1, 0)) * 8
        return gridHeight + 186
    }

    private var calendarContent: some View {
        VStack(spacing: 0) {
            HStack {
                Button(action: showPreviousMonth) {
                    Image(systemName: "chevron.left")
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Previous month")

                Spacer()
                Text(localizer.calendarMonthTitle(for: monthMetrics.monthStart))
                Spacer()

                Button(action: showNextMonth) {
                    Image(systemName: "chevron.right")
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Next month")
            }
            .font(.system(size: 18, weight: .semibold, design: .rounded))
            .foregroundStyle(.black)
            .padding(.top, 24)

            HStack {
                ForEach(Array(localizer.orderedVeryShortWeekdaySymbols().enumerated()), id: \.offset) { _, day in
                    Text(day)
                        .font(.system(size: 12, weight: .semibold, design: .rounded))
                        .foregroundStyle(tertiaryLabelColor)
                        .frame(maxWidth: .infinity)
                }
            }
            .padding(.top, 18)

            LazyVGrid(columns: columns, spacing: 8) {
                ForEach(Array(0..<leadingEmptyDayCount), id: \.self) { _ in
                    Color.clear
                        .frame(height: 56)
                }

                ForEach(monthMetrics.dayMetrics) { day in
                    CalendarDayView(
                        day: day,
                        currentBrainStage: brainStage(for: displayedHealthScore)
                    )
                }
            }
            .padding(.top, 10)
        }
    }

    private var weeklyReportContent: some View {
        VStack(alignment: .leading, spacing: 18) {
            Button {
                isCalendarSheetPresented = true
            } label: {
                WeeklyReportDayStrip(
                    days: weeklyReportDays,
                    currentBrainStage: brainStage(for: displayedHealthScore)
                )
            }
            .buttonStyle(.plain)
            .accessibilityLabel(localizer.text(.reportOpenCalendar))
            .padding(.top, 18)

            WeeklyReportSummaryPanel(
                totalMinutes: weeklyTotalScreenTimeMinutes,
                averageMinutes: weeklyAverageScreenTimeMinutes,
                peakDay: weeklyScreenTimePeakDay,
                pickups: weeklyPickupCount,
                averagePickups: weeklyAveragePickups
            )

            WeeklyPatternInsightsSection(insights: weeklyPatternInsights)

            WeeklyBrainRotPerDayChart(
                days: weeklyReportDays,
                currentHealthScore: displayedHealthScore
            )

            WeeklyOffendersSection(
                offenders: weeklyTopOffenders,
                demoOffenders: BrainLockDemoPresentation.offenders(for: demoMode)
            )
        }
        .padding(.top, 14)
        .padding(.bottom, 40)
    }

    private var monthMetrics: BrainLockMonthMetrics {
        analyticsStore.monthMetrics(for: displayedMonthStart)
    }

    private var weeklyReportDays: [BrainLockDayMetrics] {
        let today = calendar.startOfDay(for: reportReferenceDate)
        return (0..<7)
            .reversed()
            .compactMap { offset in
                calendar.date(byAdding: .day, value: -offset, to: today)
            }
            .map { analyticsStore.dayMetrics(for: $0) }
    }

    private var patternInsightDays: [BrainLockDayMetrics] {
        let today = calendar.startOfDay(for: reportReferenceDate)
        guard let lastCompletedDay = calendar.date(byAdding: .day, value: -1, to: today) else {
            return []
        }

        return (0..<7)
            .reversed()
            .compactMap { offset in
                calendar.date(byAdding: .day, value: -offset, to: lastCompletedDay)
            }
            .map { analyticsStore.dayMetrics(for: $0) }
    }

    private var weeklyTotalRotMinutes: Int {
        weeklyReportDays.reduce(0) { $0 + $1.netRotMinutes }
    }

    private var weeklyAverageRotMinutes: Int {
        weeklyTotalRotMinutes / max(weeklyReportDays.count, 1)
    }

    private var weeklyPeakDay: BrainLockDayMetrics? {
        weeklyReportDays
            .filter { $0.netRotMinutes > 0 }
            .max { lhs, rhs in
                if lhs.netRotMinutes == rhs.netRotMinutes {
                    return lhs.date < rhs.date
                }

                return lhs.netRotMinutes < rhs.netRotMinutes
            }
    }

    // MARK: - Screen Time (unlockedMinutes) based metrics for summary panel
    private var weeklyTotalScreenTimeMinutes: Int {
        weeklyReportDays.reduce(0) { $0 + $1.unlockedMinutes }
    }

    private var weeklyAverageScreenTimeMinutes: Int {
        weeklyTotalScreenTimeMinutes / max(weeklyReportDays.count, 1)
    }

    private var weeklyScreenTimePeakDay: BrainLockDayMetrics? {
        weeklyReportDays
            .filter { $0.unlockedMinutes > 0 }
            .max { lhs, rhs in
                if lhs.unlockedMinutes == rhs.unlockedMinutes {
                    return lhs.date < rhs.date
                }
                return lhs.unlockedMinutes < rhs.unlockedMinutes
            }
    }

    private var weeklyPickupCount: Int {
        weeklyReportDays.reduce(0) { $0 + $1.blockedAttempts }
    }

    private var weeklyAveragePickups: Int {
        weeklyPickupCount / max(weeklyReportDays.count, 1)
    }

    private var weeklyTopOffenders: [BrainLockOffenderStat] {
        topOffenders(for: weeklyReportDays)
    }

    private var patternTopOffenders: [BrainLockOffenderStat] {
        topOffenders(for: patternInsightDays)
    }

    private func topOffenders(for days: [BrainLockDayMetrics]) -> [BrainLockOffenderStat] {
        struct AggregateValue {
            var target: BrainLockOffenderTarget
            var grantedMinutes = 0
            var blockedAttempts = 0
        }

        var aggregates: [String: AggregateValue] = [:]

        for day in days {
            for offender in analyticsStore.dashboardMetrics(for: day.date).topOffenders {
                var value = aggregates[offender.id] ?? AggregateValue(target: offender.target)
                value.grantedMinutes += offender.grantedMinutes
                value.blockedAttempts += offender.blockedAttempts
                aggregates[offender.id] = value
            }
        }

        return aggregates.values
            .map {
                BrainLockOffenderStat(
                    target: $0.target,
                    grantedMinutes: $0.grantedMinutes,
                    blockedAttempts: $0.blockedAttempts
                )
            }
            .sorted { lhs, rhs in
                if lhs.grantedMinutes == rhs.grantedMinutes {
                    return lhs.blockedAttempts > rhs.blockedAttempts
                }

                return lhs.grantedMinutes > rhs.grantedMinutes
            }
    }

    private var weeklyPatternInsights: [BrainLockPatternInsight] {
        BrainLockPatternInsightEngine.weeklyInsights(
            events: analyticsStore.events,
            days: patternInsightDays,
            topOffenders: patternTopOffenders,
            language: localizer.resolvedLanguage,
            calendar: calendar
        )
    }

    private var calendar: Calendar {
        var calendar = Calendar.autoupdatingCurrent
        calendar.locale = localizer.locale
        return calendar
    }

    private var demoMode: BrainLockDemoMode {
        BrainLockDemoMode(rawValue: demoModeRaw) ?? .off
    }

    private var displayedHealthScore: Int {
        demoMode.healthScore ?? brainSession.healthScore
    }

    private var leadingEmptyDayCount: Int {
        let firstWeekday = calendar.component(.weekday, from: monthMetrics.monthStart)
        return (firstWeekday - calendar.firstWeekday + 7) % 7
    }

    private func showPreviousMonth() {
        displayedMonthStart = calendar.date(byAdding: .month, value: -1, to: displayedMonthStart) ?? displayedMonthStart
    }

    private func showNextMonth() {
        let nextMonth = calendar.date(byAdding: .month, value: 1, to: displayedMonthStart) ?? displayedMonthStart
        let currentMonth = calendar.date(from: calendar.dateComponents([.year, .month], from: reportReferenceDate)) ?? reportReferenceDate
        displayedMonthStart = min(nextMonth, currentMonth)
    }

    private func refreshReportReferenceDateIfNeeded(_ date: Date) {
        refreshReportReferenceDate(date, force: false)
    }

    private func refreshReportReferenceDate(_ date: Date, force: Bool) {
        guard force || !calendar.isDate(date, inSameDayAs: reportReferenceDate) else { return }
        reportReferenceDate = date
        displayedMonthStart = calendar.date(from: calendar.dateComponents([.year, .month], from: date)) ?? date
        analyticsStore.refreshSharedState()
    }

}

private struct WeeklyReportDayStrip: View {
    @EnvironmentObject private var localizer: AppLocalizer
    let days: [BrainLockDayMetrics]
    let currentBrainStage: Int

    var body: some View {
        HStack(spacing: 7) {
            ForEach(days) { day in
                VStack(spacing: 5) {
                    Text(weekdayText(for: day.date))
                        .font(.system(size: 10, weight: .bold, design: .rounded))
                        .foregroundStyle(secondaryLabelColor)

                    if let stage = displayedStage(for: day) {
                        BrainHeroArtView(size: 39, stage: stage)
                    } else {
                        Circle()
                            .fill(Color.black.opacity(0.04))
                            .frame(width: 39, height: 39)
                            .overlay {
                                Image(systemName: "minus")
                                    .font(.system(size: 10, weight: .black))
                                    .foregroundStyle(tertiaryLabelColor)
                            }
                    }

                    Text("\(Calendar.autoupdatingCurrent.component(.day, from: day.date))")
                        .font(.system(size: 12, weight: .black, design: .rounded))
                        .foregroundStyle(.black.opacity(0.66))
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(
                    RoundedRectangle(cornerRadius: 13, style: .continuous)
                        .fill(stripFillColor(for: day))
                )
            }
        }
        .accessibilityElement(children: .contain)
    }

    private func weekdayText(for date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = localizer.locale
        formatter.setLocalizedDateFormatFromTemplate("EEE")
        return formatter.string(from: date)
    }

    private func displayedStage(for day: BrainLockDayMetrics) -> Int? {
        if Calendar.autoupdatingCurrent.isDateInToday(day.date) {
            return currentBrainStage
        }

        guard hasBrainCalendarRecord(for: day) else {
            return nil
        }

        return brainStage(for: day)
    }

    private func stripFillColor(for day: BrainLockDayMetrics) -> Color {
        if let stage = displayedStage(for: day) {
            return brainCalendarFillColor(forStage: stage).opacity(0.88)
        }

        return Color.white.opacity(0.34)
    }
}

private struct WeeklyReportSummaryPanel: View {
    @EnvironmentObject private var localizer: AppLocalizer
    let totalMinutes: Int
    let averageMinutes: Int
    let peakDay: BrainLockDayMetrics?
    let pickups: Int
    let averagePickups: Int

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 0) {
                WeeklyReportSummaryMetric(
                    title: localizer.text(.reportTotal),
                    value: localizer.compactDuration(minutes: totalMinutes),
                    footnote: nil
                )

                Divider()
                    .overlay(dividerColor)

                WeeklyReportSummaryMetric(
                    title: localizer.text(.reportDailyAverage),
                    value: localizer.compactDuration(minutes: averageMinutes),
                    footnote: nil
                )
            }
            .frame(height: 74)

            Divider()
                .overlay(dividerColor)

            HStack(spacing: 0) {
                WeeklyReportSummaryMetric(
                    title: localizer.text(.reportPeakDay),
                    value: peakDay.map { shortWeekday(for: $0.date) } ?? "-",
                    footnote: peakDay.map { localizer.compactDuration(minutes: $0.unlockedMinutes) }
                )

                Divider()
                    .overlay(dividerColor)

                WeeklyReportSummaryMetric(
                    title: localizer.text(.reportPickups),
                    value: "\(pickups)",
                    footnote: localizer.format(.reportPickupsPerDayFormat, averagePickups)
                )
            }
            .frame(height: 74)
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 8)
        .brainLockGlassSurface(
            in: RoundedRectangle(cornerRadius: 26, style: .continuous),
            fallbackFill: Color.white.opacity(0.72),
            fallbackMaterialOpacity: 0.66,
            strokeOpacity: 0.58,
            shadowOpacity: 0.09,
            shadowRadius: 18,
            shadowY: 8
        )
    }

    private func shortWeekday(for date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = localizer.locale
        formatter.setLocalizedDateFormatFromTemplate("EEE")
        return formatter.string(from: date)
    }
}

private struct WeeklyReportSummaryMetric: View {
    let title: String
    let value: String
    let footnote: String?

    var body: some View {
        VStack(spacing: 6) {
            Text(title)
                .font(.system(size: 11, weight: .black, design: .rounded))
                .foregroundStyle(secondaryLabelColor)
                .lineLimit(1)

            Text(value)
                .font(.system(size: 21, weight: .black, design: .rounded))
                .foregroundStyle(.black)
                .lineLimit(1)
                .minimumScaleFactor(0.72)

            if let footnote {
                Text(footnote)
                    .font(.system(size: 12, weight: .bold, design: .rounded))
                    .foregroundStyle(secondaryLabelColor)
                    .lineLimit(1)
            }
        }
        .frame(maxWidth: .infinity)
    }
}

private struct WeeklyPatternInsightsSection: View {
    @EnvironmentObject private var localizer: AppLocalizer
    let insights: [BrainLockPatternInsight]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .firstTextBaseline, spacing: 10) {
                Text(BrainLockPatternInsightEngine.sectionTitle(language: localizer.resolvedLanguage))
                    .font(.system(size: 19, weight: .black, design: .rounded))
                    .foregroundStyle(.black)

                Spacer(minLength: 10)

                Text(BrainLockPatternInsightEngine.generationNote(language: localizer.resolvedLanguage))
                    .font(.system(size: 11, weight: .bold, design: .rounded))
                    .foregroundStyle(tertiaryLabelColor)
                    .lineLimit(1)
                    .minimumScaleFactor(0.72)
            }

            VStack(spacing: 10) {
                ForEach(insights) { insight in
                    WeeklyPatternInsightCard(insight: insight)
                }
            }
        }
        .accessibilityElement(children: .contain)
    }
}

private struct WeeklyPatternInsightCard: View {
    let insight: BrainLockPatternInsight

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: insight.systemImage)
                .font(.system(size: 15, weight: .black))
                .foregroundStyle(tintColor)
                .frame(width: 34, height: 34)
                .background(
                    Circle()
                        .fill(tintColor.opacity(0.12))
                )

            VStack(alignment: .leading, spacing: 5) {
                Text(insight.title)
                    .font(.system(size: 15, weight: .black, design: .rounded))
                    .foregroundStyle(.black)
                    .fixedSize(horizontal: false, vertical: true)

                Text(insight.body)
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                    .foregroundStyle(secondaryLabelColor)
                    .fixedSize(horizontal: false, vertical: true)

                if let offenderTarget = insight.offenderTarget {
                    PatternInsightOffenderLabel(target: offenderTarget)
                        .padding(.top, 3)
                }
            }

            Spacer(minLength: 0)
        }
        .padding(14)
        .brainLockGlassSurface(
            in: RoundedRectangle(cornerRadius: 20, style: .continuous),
            fallbackFill: Color.white.opacity(0.58),
            fallbackMaterialOpacity: 0.58,
            strokeOpacity: 0.42,
            shadowOpacity: 0.035,
            shadowRadius: 12,
            shadowY: 5
        )
    }

    private var tintColor: Color {
        switch insight.tone {
        case .recovery:
            return Color(red: 0.30, green: 0.64, blue: 0.38)
        case .warning:
            return Color(red: 0.86, green: 0.36, blue: 0.27)
        case .habit:
            return Color(red: 0.78, green: 0.48, blue: 0.22)
        case .focus:
            return Color(red: 0.24, green: 0.52, blue: 0.95)
        case .neutral:
            return Color.black.opacity(0.56)
        }
    }
}

private struct PatternInsightOffenderLabel: View {
    let target: BrainLockOffenderTarget

    var body: some View {
        offenderLabel
            .labelStyle(.titleAndIcon)
            .font(.system(size: 12, weight: .black, design: .rounded))
            .foregroundStyle(.black.opacity(0.78))
            .lineLimit(1)
            .minimumScaleFactor(0.72)
    }

    @ViewBuilder
    private var offenderLabel: some View {
        switch target {
        case .application(let token):
            Label(token)
        case .category(let token):
            Label(token)
        case .webDomain(let token):
            Label(token)
        }
    }
}

private struct WeeklyBrainRotPerDayChart: View {
    @EnvironmentObject private var localizer: AppLocalizer
    let days: [BrainLockDayMetrics]
    let currentHealthScore: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(localizer.text(.weeklyCarePerDay))
                .font(.system(size: 17, weight: .black, design: .rounded))
                .foregroundStyle(.black)

            ZStack {
                WeeklyChartGrid()

                HStack(alignment: .bottom, spacing: 8) {
                    ForEach(days) { day in
                        WeeklyBrainRotBar(
                            day: day,
                            score: displayedScore(for: day),
                            stage: displayedStage(for: day),
                            weekday: weekdayText(for: day.date),
                            duration: localizer.compactDuration(minutes: day.unlockedMinutes),
                            isToday: Calendar.autoupdatingCurrent.isDateInToday(day.date)
                        )
                    }
                }
                .padding(.horizontal, 4)
            }
            .frame(height: 206)
        }
        .padding(16)
        .brainLockGlassSurface(
            in: RoundedRectangle(cornerRadius: 24, style: .continuous),
            tint: Color(red: 0.49, green: 0.70, blue: 0.93),
            fallbackFill: Color.white.opacity(0.58),
            fallbackMaterialOpacity: 0.62,
            strokeOpacity: 0.52,
            shadowOpacity: 0.05,
            shadowRadius: 16,
            shadowY: 7
        )
    }

    private func displayedStage(for day: BrainLockDayMetrics) -> Int? {
        if let score = displayedScore(for: day) {
            return brainStage(for: score)
        }

        guard hasBrainCalendarRecord(for: day) else {
            return nil
        }

        return brainStage(for: day)
    }

    private func displayedScore(for day: BrainLockDayMetrics) -> Int? {
        if Calendar.autoupdatingCurrent.isDateInToday(day.date) {
            return currentHealthScore
        }

        return day.healthScore
    }

    private func weekdayText(for date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = localizer.locale
        formatter.setLocalizedDateFormatFromTemplate("EEE")
        return formatter.string(from: date)
    }
}

private struct WeeklyChartGrid: View {
    var body: some View {
        GeometryReader { proxy in
            Path { path in
                let rows = 4
                for row in 0...rows {
                    let y = proxy.size.height * CGFloat(row) / CGFloat(rows)
                    path.move(to: CGPoint(x: 0, y: y))
                    path.addLine(to: CGPoint(x: proxy.size.width, y: y))
                }
            }
            .stroke(
                Color.black.opacity(0.08),
                style: StrokeStyle(lineWidth: 1, dash: [4, 7], dashPhase: 0)
            )
        }
    }
}

private struct WeeklyBrainRotBar: View {
    let day: BrainLockDayMetrics
    let score: Int?
    let stage: Int?
    let weekday: String
    let duration: String
    let isToday: Bool

    private var barHeight: CGFloat {
        guard let resolvedScore else { return 8 }
        let normalized = CGFloat(min(max(resolvedScore, 0), 100)) / 100
        return max(22, min(118, 118 * normalized))
    }

    var body: some View {
        VStack(spacing: 5) {
            ZStack(alignment: .bottom) {
                VStack(spacing: 3) {
                    if hasVisibleDayData {
                        Text(duration)
                            .font(.system(size: 9, weight: .black, design: .rounded))
                            .foregroundStyle(Color.black.opacity(0.48))
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)

                        if let stage {
                            BrainHeroArtView(size: 34, stage: stage)
                                .shadow(color: barTopColor.opacity(0.22), radius: 8, y: 4)
                        }
                    }

                    RoundedRectangle(cornerRadius: 9, style: .continuous)
                        .fill(barFill)
                        .frame(width: 31, height: barHeight)
                        .shadow(color: barTopColor.opacity(0.20), radius: 9, y: 5)
                }
            }
            .frame(height: 158, alignment: .bottom)

            Text(weekday)
                .font(.system(size: 10, weight: isToday ? .black : .bold, design: .rounded))
                .foregroundStyle(isToday ? Color(red: 0.18, green: 0.49, blue: 0.94) : .black)
                .lineLimit(1)
                .minimumScaleFactor(0.7)

            Text("\(Calendar.autoupdatingCurrent.component(.day, from: day.date))")
                .font(.system(size: 10, weight: .black, design: .rounded))
                .foregroundStyle(isToday ? .white : secondaryLabelColor)
                .frame(minWidth: 20, minHeight: 18)
                .background {
                    if isToday {
                        Capsule(style: .continuous)
                            .fill(Color(red: 0.18, green: 0.49, blue: 0.94))
                            .shadow(color: Color(red: 0.18, green: 0.49, blue: 0.94).opacity(0.28), radius: 6, y: 2)
                    }
                }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 2)
        .accessibilityElement(children: .combine)
    }

    private var barFill: LinearGradient {
        LinearGradient(
            colors: [barTopColor.opacity(hasVisibleDayData ? 0.92 : 0.20), barBottomColor.opacity(hasVisibleDayData ? 0.96 : 0.18)],
            startPoint: .top,
            endPoint: .bottom
        )
    }

    private var hasVisibleDayData: Bool {
        resolvedScore != nil || day.unlockedMinutes > 0
    }

    private var resolvedScore: Int? {
        if let score {
            return score
        }

        guard let stage else { return nil }

        switch stage {
        case 1: return 96
        case 2: return 82
        case 3: return 67
        case 4: return 52
        case 5: return 37
        case 6: return 22
        default: return 8
        }
    }

    private var barTopColor: Color {
        brainStageAccentColor(forStage: stage ?? 2)
    }

    private var barBottomColor: Color {
        switch stage ?? 2 {
        case 1:
            return Color(red: 0.28, green: 0.66, blue: 0.43)
        case 2:
            return Color(red: 0.22, green: 0.62, blue: 0.53)
        case 3:
            return Color(red: 0.83, green: 0.60, blue: 0.14)
        case 4:
            return Color(red: 0.86, green: 0.42, blue: 0.12)
        case 5:
            return Color(red: 0.74, green: 0.20, blue: 0.20)
        case 6:
            return Color(red: 0.67, green: 0.17, blue: 0.36)
        default:
            return Color(red: 0.47, green: 0.08, blue: 0.24)
        }
    }
}

private struct WeeklyOffendersSection: View {
    @EnvironmentObject private var localizer: AppLocalizer
    let offenders: [BrainLockOffenderStat]
    let demoOffenders: [BrainLockDemoOffenderStat]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(localizer.text(.weeklyTemptations))
                .font(.system(size: 17, weight: .black, design: .rounded))
                .foregroundStyle(.black)

            VStack(spacing: 0) {
                if !demoOffenders.isEmpty {
                    ForEach(Array(demoOffenders.prefix(3).enumerated()), id: \.element.id) { index, offender in
                        WeeklyDemoOffenderRow(rank: index + 1, offender: offender)

                        if index < min(demoOffenders.count, 3) - 1 {
                            Divider()
                                .overlay(dividerColor)
                                .padding(.leading, 54)
                        }
                    }
                } else if offenders.isEmpty {
                    HStack {
                        Text("-")
                            .font(.system(size: 18, weight: .black, design: .rounded))
                            .foregroundStyle(secondaryLabelColor)

                        Spacer()

                        Text(localizer.compactDuration(minutes: 0))
                            .font(.system(size: 15, weight: .black, design: .rounded))
                            .foregroundStyle(secondaryLabelColor)
                    }
                    .padding(16)
                } else {
                    ForEach(Array(offenders.prefix(3).enumerated()), id: \.element.id) { index, offender in
                        WeeklyOffenderRow(rank: index + 1, offender: offender)

                        if index < min(offenders.count, 3) - 1 {
                            Divider()
                                .overlay(dividerColor)
                                .padding(.leading, 54)
                        }
                    }
                }
            }
            .brainLockGlassSurface(
                in: RoundedRectangle(cornerRadius: 24, style: .continuous),
                fallbackFill: Color.white.opacity(0.58),
                fallbackMaterialOpacity: 0.62,
                strokeOpacity: 0.52,
                shadowOpacity: 0.05,
                shadowRadius: 16,
                shadowY: 7
            )
        }
    }
}

private struct WeeklyDemoOffenderRow: View {
    @EnvironmentObject private var localizer: AppLocalizer
    let rank: Int
    let offender: BrainLockDemoOffenderStat

    var body: some View {
        HStack(spacing: 12) {
            Text("\(rank)")
                .font(.system(size: 14, weight: .black, design: .rounded))
                .foregroundStyle(secondaryLabelColor)
                .frame(width: 22)

            Label {
                Text(offender.title)
            } icon: {
                Image(systemName: offender.systemImage)
                    .font(.system(size: 13, weight: .black))
                    .foregroundStyle(Color(red: 0.31, green: 0.50, blue: 0.92))
            }
            .labelStyle(.titleAndIcon)
            .font(.system(size: 15, weight: .bold, design: .rounded))
            .foregroundStyle(.black)
            .lineLimit(1)
            .minimumScaleFactor(0.65)

            Spacer()

            Text(localizer.compactDuration(minutes: offender.minutes))
                .font(.system(size: 15, weight: .black, design: .rounded))
                .foregroundStyle(.black)
                .lineLimit(1)
                .minimumScaleFactor(0.72)
        }
        .padding(16)
    }
}

private struct WeeklyOffenderRow: View {
    @EnvironmentObject private var localizer: AppLocalizer
    let rank: Int
    let offender: BrainLockOffenderStat

    var body: some View {
        HStack(spacing: 12) {
            Text("\(rank)")
                .font(.system(size: 14, weight: .black, design: .rounded))
                .foregroundStyle(secondaryLabelColor)
                .frame(width: 22)

            offenderIdentity(for: offender.target)
                .lineLimit(1)
                .minimumScaleFactor(0.65)

            Spacer()

            Text(localizer.compactDuration(minutes: offender.grantedMinutes))
                .font(.system(size: 15, weight: .black, design: .rounded))
                .foregroundStyle(.black)
                .lineLimit(1)
                .minimumScaleFactor(0.72)
        }
        .padding(16)
    }

    @ViewBuilder
    private func offenderIdentity(for target: BrainLockOffenderTarget) -> some View {
        switch target {
        case .application(let token):
            Label(token)
                .labelStyle(.titleAndIcon)
                .font(.system(size: 15, weight: .bold, design: .rounded))
                .foregroundStyle(.black)
        case .category(let token):
            Label(token)
                .labelStyle(.titleAndIcon)
                .font(.system(size: 15, weight: .bold, design: .rounded))
                .foregroundStyle(.black)
        case .webDomain(let token):
            Label(token)
                .labelStyle(.titleAndIcon)
                .font(.system(size: 15, weight: .bold, design: .rounded))
                .foregroundStyle(.black)
        }
    }
}


private struct CalendarDayView: View {
    let day: BrainLockDayMetrics
    let currentBrainStage: Int

    var body: some View {
        VStack(spacing: 2) {
            Text("\(Calendar.autoupdatingCurrent.component(.day, from: day.date))")
                .font(.system(size: 10, weight: .bold, design: .rounded))
                .foregroundStyle(Color.black.opacity(0.54))

            if let stage = displayedBrainStage {
                BrainHeroArtView(size: 34, stage: stage)
            } else {
                Color.clear
                    .frame(width: 34, height: 34)
            }
        }
        .frame(height: 56)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(calendarFillColor)
        )
        .overlay {
            if isToday {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(Color.black.opacity(0.12), lineWidth: 1)
            }
        }
    }

    private var isToday: Bool {
        Calendar.autoupdatingCurrent.isDateInToday(day.date)
    }

    private var displayedBrainStage: Int? {
        if isToday {
            return currentBrainStage
        }

        guard hasBrainCalendarRecord(for: day) else {
            return nil
        }

        return brainStage(for: day)
    }

    private var calendarFillColor: Color {
        if isToday {
            return brainCalendarFillColor(forStage: currentBrainStage)
        }

        return brainCalendarFillColor(for: day)
    }
}

private struct MonthlyWorstDayValue: View {
    @EnvironmentObject private var localizer: AppLocalizer
    let day: BrainLockDayMetrics

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 5) {
            Text(localizer.shortMonthDayString(for: day.date))
                .font(.system(size: 17, weight: .black, design: .rounded))
                .foregroundStyle(.black)
                .lineLimit(1)
                .minimumScaleFactor(0.7)

            Text("·")
                .font(.system(size: 13, weight: .black, design: .rounded))
                .foregroundStyle(secondaryLabelColor)

            Text(localizer.compactDuration(minutes: day.netRotMinutes))
                .font(.system(size: 13, weight: .bold, design: .rounded))
                .foregroundStyle(secondaryLabelColor)
                .lineLimit(1)
                .minimumScaleFactor(0.65)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

private struct MonthlyOffenderSummaryValue: View {
    @EnvironmentObject private var localizer: AppLocalizer
    let offender: BrainLockOffenderStat?

    var body: some View {
        if let offender {
            VStack(alignment: .leading, spacing: 4) {
                offenderIdentity(for: offender.target)
                    .lineLimit(1)
                    .minimumScaleFactor(0.55)

                Text(localizer.compactDuration(minutes: offender.grantedMinutes))
                    .font(.system(size: 12, weight: .bold, design: .rounded))
                    .foregroundStyle(secondaryLabelColor)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        } else {
            MonthlyEmptySummaryValue()
        }
    }

    @ViewBuilder
    private func offenderIdentity(for target: BrainLockOffenderTarget) -> some View {
        switch target {
        case .application(let token):
            Label(token)
                .labelStyle(.titleAndIcon)
                .font(.system(size: 15, weight: .bold, design: .rounded))
                .foregroundStyle(.black)
        case .category(let token):
            Label(token)
                .labelStyle(.titleAndIcon)
                .font(.system(size: 15, weight: .bold, design: .rounded))
                .foregroundStyle(.black)
        case .webDomain(let token):
            Label(token)
                .labelStyle(.titleAndIcon)
                .font(.system(size: 15, weight: .bold, design: .rounded))
                .foregroundStyle(.black)
        }
    }
}

private struct MonthlyEmptySummaryValue: View {
    var body: some View {
        Text("-")
            .font(.system(size: 20, weight: .black, design: .rounded))
            .foregroundStyle(.black)
            .lineLimit(1)
    }
}

private struct MonthlySummaryCard<Content: View>: View {
    let title: String
    let tint: Color
    let symbolName: String
    let content: Content

    init(
        title: String,
        tint: Color,
        symbolName: String,
        @ViewBuilder content: () -> Content
    ) {
        self.title = title
        self.tint = tint
        self.symbolName = symbolName
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Circle()
                    .fill(tint.opacity(0.22))
                    .frame(width: 28, height: 28)
                    .overlay {
                        Image(systemName: symbolName)
                            .font(.system(size: 12, weight: .bold))
                            .foregroundStyle(tint)
                    }

                Text(title)
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                    .foregroundStyle(secondaryLabelColor)
                    .lineLimit(1)
                    .minimumScaleFactor(0.72)
            }

            content
                .frame(minHeight: 24, alignment: .leading)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .brainLockGlassSurface(
            in: RoundedRectangle(cornerRadius: 24, style: .continuous),
            tint: tint,
            fallbackFill: surfaceColor,
            fallbackMaterialOpacity: 0.58,
            strokeOpacity: 0.46,
            shadowOpacity: 0.04,
            shadowRadius: 14,
            shadowY: 6
        )
    }
}

private struct BlockingScreen: View {
    @EnvironmentObject private var localizer: AppLocalizer
    @EnvironmentObject private var blocker: ScreenTimeBlocker
    @EnvironmentObject private var rulesStore: BlockingRulesStore
    @StateObject private var appGroupStore = BlockingAppGroupStore.shared
    @State private var editorState: BlockingRuleEditorState?
    @State private var groupEditorState: BlockingAppGroupEditorState?
    @State private var isHelpPresented = false
    @State private var currentDate = Date()
    private let statusRefreshTimer = Timer.publish(every: 30, on: .main, in: .common).autoconnect()

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 18) {
                HStack {
                    Spacer()

                    Text(localizer.text(.blockingRules))
                        .font(.system(size: 27, weight: .black, design: .rounded))

                    Spacer()
                }
                .overlay(alignment: .trailing) {
                    Button {
                        isHelpPresented = true
                    } label: {
                        Circle()
                            .fill(Color.white.opacity(0.82))
                            .frame(width: 32, height: 32)
                            .overlay {
                            Image(systemName: "info.circle.fill")
                                .font(.system(size: 15, weight: .bold))
                                .foregroundStyle(secondaryLabelColor)
                            }
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(localizer.text(.blockingHelpTitle))
                }
                .padding(.top, 10)

                VStack(alignment: .leading, spacing: 9) {
                    BlockingAppsSelectionCard(
                        authorizeTitle: localizer.text(.authorize),
                        authorizedTitle: localizer.text(.authorized),
                        selectionSubtitle: selectedGroupSubtitle,
                        chooseAppsTitle: localizer.text(.chooseAppsToBlock),
                        selectedTokens: selectedGroupPreviewTokens,
                        isAuthorized: blocker.authorizationStatus == .approved,
                        maxVisibleTokens: 7,
                        iconSize: 42,
                        iconSpacing: -12,
                        overflowStyle: .plain,
                        onAuthorize: blocker.requestAuthorization,
                        onSelectApps: openSelectedGroupEditor
                    )

                    BlockingAppGroupSelector(
                        groups: appGroupStore.groups,
                        selectedGroupID: appGroupStore.selectedGroupID,
                        addTitle: appGroupAddButtonTitle,
                        summaryProvider: appGroupSummary,
                        onSelect: openGroupEditor,
                        onAdd: addBlockingGroup
                    )
                }

                HStack {
                    Text(localizer.text(.allRules))
                        .font(.system(size: 20, weight: .black, design: .rounded))
                        .foregroundStyle(.black)

                    Spacer()

                    Button {
                        editorState = .new
                    } label: {
                        Image(systemName: "plus")
                            .font(.system(size: 17, weight: .black))
                            .foregroundStyle(.black)
                            .frame(width: 38, height: 38)
                            .brainLockGlassSurface(
                                in: Circle(),
                                isInteractive: true,
                                fallbackFill: Color.white.opacity(0.82),
                                fallbackMaterialOpacity: 0.52,
                                strokeOpacity: 0.48,
                                shadowOpacity: 0.03,
                                shadowRadius: 8,
                                shadowY: 4
                            )
                    }
                    .buttonStyle(.plain)
                }
                .padding(.top, 2)

                    BlockingCurrentRuleCard(
                        headerTitle: "\(localizer.text(.blockingNowTitle)) (\(activeRuleCount))",
                        title: localizer.text(.brickModeTitle),
                        subtitle: localizer.text(.blockSelectedAppsSubtitle),
                        scopeLabel: guardModeGroupBadgeText,
                        statusText: blocker.isBlockingEnabled ? localizer.text(.detoxBlocking) : localizer.text(.statusPaused),
                        isEnabled: $blocker.isBlockingEnabled
                    ) {
                    openSelectedGroupEditor()
                }

                if !rulesStore.rules.isEmpty {
                    VStack(alignment: .leading, spacing: 10) {
                        HStack(spacing: 8) {
                            Image(systemName: "calendar.badge.clock")
                                .font(.system(size: 15, weight: .bold))
                                .foregroundStyle(Color(red: 0.24, green: 0.49, blue: 0.86))

                            Text("\(localizer.text(.schedules)) (\(rulesStore.rules.count))")
                                .font(.system(size: 16, weight: .black, design: .rounded))
                                .foregroundStyle(.black.opacity(0.82))

                            Image(systemName: "chevron.down")
                                .font(.system(size: 10, weight: .bold))
                                .foregroundStyle(secondaryLabelColor)

                            Spacer()
                        }
                        .padding(.top, 2)

                        ForEach(rulesStore.rules) { rule in
                            BlockingCompactSavedRuleRow(summary: makeSavedRuleSummary(from: rule)) {
                                editorState = .edit(rule)
                            }
                        }
                    }
                }

                VStack(alignment: .leading, spacing: 10) {
                    Text(localizer.text(.quickSetup))
                        .font(.system(size: 18, weight: .black, design: .rounded))
                        .foregroundStyle(.black)

                    ForEach(BlockingRulesStore.quickTemplates, id: \.id) { template in
                        BlockingCompactTemplateRow(
                            iconName: template.symbolName,
                            tint: Color(blockingRulesHex: template.tintHex),
                            title: localizedQuickTemplateTitle(for: template),
                            subtitle: localizedQuickTemplateSubtitle(for: template),
                            detail: template.scope == .allApps ? localizer.text(.detoxAllApps) : localizer.text(.detoxSelectedApps)
                        ) {
                            openTemplateEditor(for: template)
                        }
                    }
                }

                if let infoKey = blocker.infoKey {
                    BlockingInlineNote(
                        message: localizer.text(infoKey),
                        tint: Color(red: 0.53, green: 0.78, blue: 0.56)
                    )
                }

                if let errorKey = blocker.errorKey {
                    BlockingInlineNote(
                        message: localizer.text(errorKey),
                        tint: Color(red: 0.93, green: 0.49, blue: 0.46)
                    )
                }

                if selectedGroupHasSelection {
                    Button(role: .destructive) {
                        clearSelectedGroup()
                    } label: {
                        Text(localizer.text(.clearSelectedApps))
                            .font(.system(size: 14, weight: .bold, design: .rounded))
                            .foregroundStyle(Color(red: 0.68, green: 0.20, blue: 0.20))
                    }
                    .buttonStyle(.plain)
                    .padding(.top, 4)
                }

                Spacer(minLength: 8)
            }
            .padding(.horizontal, 22)
            .padding(.top, 14)
            .padding(.bottom, 20)
            .frame(maxWidth: 430)
        }
        .sheet(item: $editorState) { state in
            BlockingRuleEditorSheetView(
                state: state,
                onClose: { editorState = nil },
                onSave: saveRuleDraft,
                onDelete: deleteEditedRule
            )
            .environmentObject(localizer)
        }
        .sheet(item: $groupEditorState) { state in
            BlockingAppGroupEditorSheetView(
                state: state,
                isAuthorized: blocker.authorizationStatus == .approved,
                onAuthorize: blocker.requestAuthorization,
                onClose: { groupEditorState = nil },
                onSave: saveAppGroupDraft,
                onDelete: deleteAppGroup
            )
            .environmentObject(localizer)
        }
        .sheet(isPresented: $isHelpPresented) {
            BlockingHelpSheet()
                .environmentObject(localizer)
                .presentationDetents([.height(540), .large])
                .presentationDragIndicator(.hidden)
                .presentationCornerRadius(34)
        }
        .onReceive(statusRefreshTimer) { date in
            currentDate = date
            blocker.refreshSharedState()
            rulesStore.refreshSharedState()
        }
        .background(appBackground.ignoresSafeArea())
    }

    private var selectionSummaryText: String {
        localizer.selectionSummary(
            apps: selectedGroupAppsCount,
            categories: selectedGroupCategoriesCount,
            websites: selectedGroupSitesCount
        )
    }

    private var selectedGroup: BlockingAppGroup? {
        appGroupStore.selectedGroup
    }

    private var selectedGroupHasSelection: Bool {
        selectedGroup?.hasSelection ?? blocker.hasSelection
    }

    private var selectedGroupPreviewTokens: [ApplicationToken] {
        Array(selectedGroup?.applicationTokens ?? blocker.selection.applicationTokens)
    }

    private var selectedGroupAppsCount: Int {
        selectedGroup?.applicationTokens.count ?? blocker.selection.applicationTokens.count
    }

    private var selectedGroupCategoriesCount: Int {
        selectedGroup?.categoryTokens.count ?? blocker.selection.categoryTokens.count
    }

    private var selectedGroupSitesCount: Int {
        selectedGroup?.webDomainTokens.count ?? blocker.selection.webDomainTokens.count
    }

    private var selectedGroupSubtitle: String {
        guard let selectedGroup, selectedGroup.hasSelection else {
            return localizer.text(.authorized)
        }

        return appGroupSummary(selectedGroup)
    }

    private var activeRuleCount: Int {
        let manualRule = blocker.isBlockingEnabled ? 1 : 0
        let scheduledRules = rulesStore.rules.filter { $0.isActive(on: currentDate) }.count
        return manualRule + scheduledRules
    }

    private var activeRuleCardModel: BlockingRuleHighlight {
        BlockingRuleHighlight(
            title: blocker.isBlockingEnabled ? localizer.text(.blockingNowTitle) : localizer.text(.brickModeTitle),
            subtitle: localizer.text(.blockSelectedAppsSubtitle),
            symbolName: "bolt.fill",
            tintHex: "#F2B93C",
            startHour: 0,
            startMinute: 0,
            endHour: 23,
            endMinute: 59,
            weekdays: Set(BlockingRuleWeekday.allCases),
            scope: .apps,
            isEnabled: blocker.isBlockingEnabled,
            status: BlockingRuleStatusBadge(
                text: blocker.isBlockingEnabled ? localizer.text(.detoxBlocking) : localizer.text(.statusPaused),
                tone: blocker.isBlockingEnabled ? .live : .paused
            ),
            targetsSummary: selectionScopeLabel,
            eyebrow: localizer.text(.blockingNowTitle),
            detailFacts: [
                BlockingRuleFact(title: localizer.text(.appsCountLabel), value: "\(selectedGroupAppsCount)", icon: "app.fill"),
                BlockingRuleFact(title: localizer.text(.categoriesCountLabel), value: "\(selectedGroupCategoriesCount)", icon: "square.grid.2x2.fill"),
                BlockingRuleFact(title: localizer.text(.sitesCountLabel), value: "\(selectedGroupSitesCount)", icon: "globe")
            ],
            primaryActionTitle: localizer.text(.chooseAppsToBlock)
        )
    }

    private func makeQuickPresetModel(from template: BlockingRuleTemplate) -> BlockingRulePreset {
        BlockingRulePreset(
            title: localizedQuickTemplateTitle(for: template),
            subtitle: localizedQuickTemplateSubtitle(for: template),
            detail: template.scope == .allApps ? localizer.text(.detoxAllApps) : localizer.text(.detoxSelectedApps),
            icon: template.symbolName,
            accent: Color(blockingRulesHex: template.tintHex),
            badgeText: localizer.text(.newBadge),
            draftTemplate: BlockingRuleDraft(
                title: localizedQuickTemplateTitle(for: template),
                subtitle: localizedQuickTemplateSubtitle(for: template),
                symbolName: template.symbolName,
                tintHex: template.tintHex,
                startHour: template.startHour,
                startMinute: template.startMinute,
                endHour: template.endHour,
                endMinute: template.endMinute,
                weekdays: Set(template.weekdays.compactMap(BlockingRuleWeekday.init(calendarWeekday:))),
                scope: .apps,
                isEnabled: true,
                allowTemporaryUnlocks: true,
                sendStartReminder: false,
                selectedAppsSummary: selectionScopeLabel,
                selectedCategoriesSummary: localizer.text(.categoriesCountLabel),
                selectedWebsitesSummary: localizer.text(.sitesCountLabel),
                shieldMessage: "",
                mode: .timeWindow
            )
        )
    }

    private var selectionScopeLabel: String {
        if let selectedGroup, selectedGroup.hasSelection {
            return selectedGroup.name
        }

        return blocker.hasSelection ? localizer.text(.detoxSelectedApps) : localizer.text(.chooseAppsToBlock)
    }

    private var guardModeGroupBadgeText: String? {
        guard let selectedGroup, selectedGroup.hasSelection else { return nil }

        let trimmedName = selectedGroup.name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty, trimmedName != "Default" else { return nil }
        return trimmedName
    }

    private var appGroupAddButtonTitle: String {
        switch localizer.resolvedLanguage {
        case .korean:
            return "그룹"
        default:
            return "Group"
        }
    }

    private func appGroupSummary(_ group: BlockingAppGroup) -> String {
        localizedTargetSummary(group)
    }

    private func localizedAppCount(_ count: Int) -> String {
        switch localizer.resolvedLanguage {
        case .korean:
            return "\(count)개 앱"
        default:
            return count == 1 ? "1 app" : "\(count) apps"
        }
    }

    private func localizedCategoryCount(_ count: Int) -> String {
        switch localizer.resolvedLanguage {
        case .korean:
            return "\(count)개 카테고리"
        default:
            return count == 1 ? "1 category" : "\(count) categories"
        }
    }

    private func localizedSiteCount(_ count: Int) -> String {
        switch localizer.resolvedLanguage {
        case .korean:
            return "\(count)개 사이트"
        default:
            return count == 1 ? "1 site" : "\(count) sites"
        }
    }

    private func localizedTargetSummary(_ group: BlockingAppGroup) -> String {
        var parts: [String] = []
        if !group.applicationTokens.isEmpty {
            parts.append(localizedAppCount(group.applicationTokens.count))
        }
        if !group.categoryTokens.isEmpty {
            parts.append(localizedCategoryCount(group.categoryTokens.count))
        }
        if !group.webDomainTokens.isEmpty {
            parts.append(localizedSiteCount(group.webDomainTokens.count))
        }
        return parts.isEmpty ? localizedAppCount(0) : parts.joined(separator: " · ")
    }

    private func selectAppGroup(_ group: BlockingAppGroup) {
        appGroupStore.selectGroup(group.id)
        blocker.selection = group.selection
    }

    private func addBlockingGroup() {
        groupEditorState = BlockingAppGroupEditorState(
            group: nil,
            defaultName: "Group \(appGroupStore.groups.count + 1)"
        )
    }

    private func openGroupEditor(_ group: BlockingAppGroup) {
        selectAppGroup(group)
        groupEditorState = BlockingAppGroupEditorState(group: group, defaultName: group.name)
    }

    private func openSelectedGroupEditor() {
        if let selectedGroup {
            openGroupEditor(selectedGroup)
        } else {
            addBlockingGroup()
        }
    }

    private func saveAppGroupDraft(_ draft: BlockingAppGroupEditorDraft, editingGroupID: UUID?) {
        let savedGroup: BlockingAppGroup
        if let editingGroupID {
            appGroupStore.updateGroup(editingGroupID, name: draft.name, selection: draft.selection)
            savedGroup = appGroupStore.selectedGroup ?? BlockingAppGroup(name: draft.name, selection: draft.selection)
        } else {
            savedGroup = appGroupStore.createGroup(named: draft.name, selection: draft.selection)
        }

        rulesStore.updateAppGroupName(savedGroup.id, name: savedGroup.name)
        blocker.selection = savedGroup.selection
        if !hasAnySelection(savedGroup.selection) {
            blocker.isBlockingEnabled = false
        }
        blocker.refreshSharedState()
        rulesStore.refreshSharedState()
        groupEditorState = nil
    }

    private func deleteAppGroup(_ id: UUID) {
        appGroupStore.deleteGroup(id)
        let nextSelection = appGroupStore.selectedGroup?.selection ?? FamilyActivitySelection()
        blocker.selection = nextSelection
        if !hasAnySelection(nextSelection) {
            blocker.isBlockingEnabled = false
        }
        blocker.refreshSharedState()
        rulesStore.refreshSharedState()
        groupEditorState = nil
    }

    private func hasAnySelection(_ selection: FamilyActivitySelection) -> Bool {
        !selection.applicationTokens.isEmpty ||
            !selection.categoryTokens.isEmpty ||
            !selection.webDomainTokens.isEmpty
    }

    private func clearSelectedGroup() {
        blocker.selection = FamilyActivitySelection()
        blocker.isBlockingEnabled = false
    }

    private func localizedQuickTemplateTitle(for template: BlockingRuleTemplate) -> String {
        guard let titleKey = template.titleKey else { return template.title }
        return localizer.text(titleKey)
    }

    private func localizedQuickTemplateSubtitle(for template: BlockingRuleTemplate) -> String {
        guard let subtitleKey = template.subtitleKey else { return template.subtitle }
        return localizer.text(subtitleKey)
    }

    private func localizedSavedRuleTitle(_ title: String) -> String {
        guard let template = BlockingRulesStore.quickTemplates.first(where: { $0.title == title }) else {
            return title
        }
        return localizedQuickTemplateTitle(for: template)
    }

    private func localizedSavedRuleSubtitle(_ subtitle: String) -> String {
        guard let template = BlockingRulesStore.quickTemplates.first(where: { $0.subtitle == subtitle }) else {
            return subtitle
        }
        return localizedQuickTemplateSubtitle(for: template)
    }

    private func localizedScheduleSummary(from rule: BlockingRule) -> String {
        let weekdays = Set(rule.weekdays.compactMap(BlockingRuleWeekday.init(calendarWeekday:)))
        let start = localizedTimeString(hour: rule.startHour, minute: rule.startMinute)
        let end = localizedTimeString(hour: rule.endHour, minute: rule.endMinute)
        return "\(localizedWeekdaySummary(for: weekdays)), \(start)-\(end)"
    }

    private func localizedWeekdaySummary(for weekdays: Set<BlockingRuleWeekday>) -> String {
        let ordered = BlockingRuleWeekday.allCases.filter { weekdays.contains($0) }

        switch ordered.count {
        case 0:
            return localizer.text(.scheduleNoDays)
        case 7:
            return localizer.text(.scheduleEveryDay)
        case 5 where ordered == [.monday, .tuesday, .wednesday, .thursday, .friday]:
            return localizer.text(.scheduleWeekdays)
        case 2 where ordered == [.saturday, .sunday]:
            return localizer.text(.scheduleWeekend)
        default:
            return ordered
                .map { localizer.shortWeekdaySymbol(calendarWeekday: $0.calendarWeekday) }
                .joined(separator: ", ")
        }
    }

    private func localizedTimeString(hour: Int, minute: Int) -> String {
        let formatter = DateFormatter()
        formatter.locale = localizer.locale
        formatter.timeStyle = .short
        return formatter.string(from: BlockingRuleScheduleFormatter.date(hour: hour, minute: minute))
    }

    private func makeSavedRuleSummary(from rule: BlockingRule) -> BlockingRuleSummary {
        let status: BlockingRuleStatusBadge
        if rule.isActive(on: currentDate) {
            status = BlockingRuleStatusBadge(text: localizer.text(.statusLive), tone: .live)
        } else if rule.isEnabled {
            status = BlockingRuleStatusBadge(text: localizer.text(.statusScheduled), tone: .scheduled)
        } else {
            status = BlockingRuleStatusBadge(text: localizer.text(.statusPaused), tone: .paused)
        }

        return BlockingRuleSummary(
            title: localizedSavedRuleTitle(rule.title),
            subtitle: localizedSavedRuleSubtitle(rule.subtitle),
            scheduleSummary: localizedScheduleSummary(from: rule),
            targetsSummary: rule.scope == .allApps
                ? localizer.text(.detoxAllApps)
                : (rule.appGroupName ?? localizer.text(.detoxSelectedApps)),
            icon: rule.symbolName,
            accent: Color(blockingRulesHex: rule.tintHex),
            status: status,
            isEnabled: rule.isEnabled
        )
    }

    private func openTemplateEditor(for template: BlockingRuleTemplate) {
        let appGroupID = template.scope == .selectedApps ? selectedGroup?.id : nil
        let appGroupName = template.scope == .selectedApps ? selectedGroup?.name : nil

        editorState = .template(
            BlockingRuleEditorDraftValue(
                title: localizedQuickTemplateTitle(for: template),
                subtitle: localizedQuickTemplateSubtitle(for: template),
                symbolName: template.symbolName,
                tintHex: template.tintHex,
                startTime: BlockingRuleScheduleFormatter.date(hour: template.startHour, minute: template.startMinute),
                endTime: BlockingRuleScheduleFormatter.date(hour: template.endHour, minute: template.endMinute),
                weekdays: Set(template.weekdays.compactMap(BlockingRuleWeekday.init(calendarWeekday:))),
                scope: template.scope,
                appGroupID: appGroupID,
                appGroupName: appGroupName,
                isEnabled: true
            )
        )
    }

    private func saveRuleDraft(_ draft: BlockingRuleEditorDraftValue, existingRuleID: UUID?) {
        let calendar = Calendar.autoupdatingCurrent
        let startHour = calendar.component(.hour, from: draft.startTime)
        let startMinute = calendar.component(.minute, from: draft.startTime)
        let endHour = calendar.component(.hour, from: draft.endTime)
        let endMinute = calendar.component(.minute, from: draft.endTime)
        let appGroupID = draft.scope == .selectedApps ? (draft.appGroupID ?? selectedGroup?.id) : nil
        let appGroupName = draft.scope == .selectedApps
            ? (draft.appGroupName ?? appGroupStore.groups.first(where: { $0.id == appGroupID })?.name ?? selectedGroup?.name)
            : nil

        let rule = BlockingRule(
            id: existingRuleID ?? UUID(),
            title: draft.title.isEmpty ? localizer.text(.customRule) : draft.title,
            subtitle: draft.subtitle.isEmpty ? localizer.text(.blockSelectedAppsSubtitle) : draft.subtitle,
            symbolName: draft.symbolName,
            tintHex: draft.tintHex,
            startHour: startHour,
            startMinute: startMinute,
            endHour: endHour,
            endMinute: endMinute,
            weekdays: draft.weekdays.map(\.calendarWeekday),
            scope: draft.scope,
            appGroupID: appGroupID,
            appGroupName: appGroupName,
            isEnabled: draft.isEnabled
        )

        rulesStore.save(rule: rule)
        blocker.refreshSharedState()
        editorState = nil
    }

    private func deleteEditedRule(existingRuleID: UUID?) {
        guard let existingRuleID else { return }
        rulesStore.delete(ruleID: existingRuleID)
        blocker.refreshSharedState()
        editorState = nil
    }
}

private struct BlockingHelpSheet: View {
    @EnvironmentObject private var localizer: AppLocalizer
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 0) {
            Capsule(style: .continuous)
                .fill(Color.black.opacity(0.14))
                .frame(width: 44, height: 5)
                .padding(.top, 10)

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 16) {
                    HStack(alignment: .top, spacing: 12) {
                        VStack(alignment: .leading, spacing: 7) {
                            Text(localizer.text(.blockingHelpTitle))
                                .font(.system(size: 28, weight: .black, design: .rounded))
                                .foregroundStyle(.black)

                            Text(localizer.text(.blockingHelpIntro))
                                .font(.system(size: 16, weight: .medium, design: .rounded))
                                .foregroundStyle(secondaryLabelColor)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .layoutPriority(1)

                        Button {
                            dismiss()
                        } label: {
                            Image(systemName: "xmark")
                                .font(.system(size: 13, weight: .bold))
                                .foregroundStyle(.black.opacity(0.72))
                                .frame(width: 34, height: 34)
                                .brainLockGlassSurface(
                                    in: Circle(),
                                    isInteractive: true,
                                    fallbackFill: Color.white.opacity(0.76),
                                    fallbackMaterialOpacity: 0.52,
                                    strokeOpacity: 0.44,
                                    shadowOpacity: 0.03,
                                    shadowRadius: 8,
                                    shadowY: 4
                                )
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(localizer.text(.cancel))
                    }

                    BlockingHelpRow(
                        symbolName: "hand.raised.fill",
                        tint: Color(red: 0.32, green: 0.58, blue: 0.94),
                        title: localizer.text(.blockingHelpManualTitle),
                        bodyText: localizer.text(.blockingHelpManualBody)
                    )

                    BlockingHelpRow(
                        symbolName: "calendar.badge.clock",
                        tint: Color(red: 0.95, green: 0.58, blue: 0.22),
                        title: localizer.text(.blockingHelpScheduleTitle),
                        bodyText: localizer.text(.blockingHelpScheduleBody)
                    )

                    BlockingHelpRow(
                        symbolName: "timer",
                        tint: Color(red: 0.43, green: 0.76, blue: 0.52),
                        title: localizer.text(.blockingHelpTemporaryTitle),
                        bodyText: localizer.text(.blockingHelpTemporaryBody)
                    )
                }
                .padding(.horizontal, 22)
                .padding(.top, 22)
                .padding(.bottom, 28)
                .frame(maxWidth: 430)
                .frame(maxWidth: .infinity)
            }
        }
        .background(appBackground.ignoresSafeArea())
    }
}

private struct BlockingHelpRow: View {
    let symbolName: String
    let tint: Color
    let title: String
    let bodyText: String

    var body: some View {
        HStack(alignment: .top, spacing: 13) {
            Circle()
                .fill(tint.opacity(0.16))
                .frame(width: 42, height: 42)
                .overlay {
                    Image(systemName: symbolName)
                        .font(.system(size: 17, weight: .bold))
                        .foregroundStyle(tint)
                }
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 5) {
                Text(title)
                    .font(.system(size: 17, weight: .black, design: .rounded))
                    .foregroundStyle(.black)
                    .fixedSize(horizontal: false, vertical: true)

                Text(bodyText)
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundStyle(secondaryLabelColor)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .layoutPriority(1)
        }
        .padding(14)
        .brainLockGlassSurface(
            in: RoundedRectangle(cornerRadius: 20, style: .continuous),
            tint: tint,
            fallbackFill: Color.white.opacity(0.60),
            fallbackMaterialOpacity: 0.58,
            strokeOpacity: 0.42,
            shadowOpacity: 0.03,
            shadowRadius: 10,
            shadowY: 5
        )
    }
}

private enum BlockingAppIconOverflowStyle {
    case capsule
    case plain
}

private struct BlockingAppIconStrip: View {
    let tokens: [ApplicationToken]
    let maxVisible: Int
    let iconSize: CGFloat
    let spacing: CGFloat
    var placeholderIconNames: [String] = []
    var overflowStyle: BlockingAppIconOverflowStyle = .capsule

    private var visibleTokens: [ApplicationToken] {
        Array(tokens.prefix(maxVisible))
    }

    private var overflowCount: Int {
        max(tokens.count - maxVisible, 0)
    }

    var body: some View {
        HStack(spacing: 0) {
            HStack(spacing: spacing) {
                if visibleTokens.isEmpty {
                    ForEach(placeholderIconNames, id: \.self) { iconName in
                        Image(systemName: iconName)
                            .font(.system(size: iconSize * 0.62, weight: .bold))
                            .foregroundStyle(secondaryLabelColor)
                            .frame(width: iconSize, height: iconSize)
                    }
                } else {
                    ForEach(visibleTokens, id: \.self) { token in
                        Label(token)
                            .labelStyle(.iconOnly)
                            .frame(width: iconSize, height: iconSize)
                            .clipShape(RoundedRectangle(cornerRadius: iconSize * 0.20, style: .continuous))
                    }
                }
            }

            if overflowCount > 0 {
                Spacer(minLength: 8)

                switch overflowStyle {
                case .capsule:
                    Text("+\(overflowCount)")
                        .font(.system(size: max(11, iconSize * 0.30), weight: .black, design: .rounded))
                        .foregroundStyle(.white)
                        .lineLimit(1)
                        .minimumScaleFactor(0.72)
                        .frame(width: iconSize * 0.92, height: iconSize * 0.74)
                        .background(Capsule(style: .continuous).fill(Color.black.opacity(0.78)))
                case .plain:
                    Text("+\(overflowCount)")
                        .font(.system(size: max(15, iconSize * 0.34), weight: .black, design: .rounded))
                        .foregroundStyle(.black)
                        .lineLimit(1)
                        .minimumScaleFactor(0.72)
                        .frame(minWidth: iconSize * 0.54, alignment: .center)
                }
            }
        }
    }
}

private struct BlockingAppsSelectionCard: View {
    let authorizeTitle: String
    let authorizedTitle: String
    let selectionSubtitle: String?
    let chooseAppsTitle: String
    let selectedTokens: [ApplicationToken]
    let isAuthorized: Bool
    var showsSelectionSummary = true
    var maxVisibleTokens = 6
    var iconSize: CGFloat = 42
    var iconSpacing: CGFloat = -2
    var overflowStyle: BlockingAppIconOverflowStyle = .capsule
    let onAuthorize: () -> Void
    let onSelectApps: () -> Void

    private let placeholderIconNames = ["app.fill", "square.grid.2x2.fill", "globe"]

    var body: some View {
        Button(action: isAuthorized ? onSelectApps : onAuthorize) {
            HStack(spacing: 6) {
                BlockingAppIconStrip(
                    tokens: selectedTokens,
                    maxVisible: maxVisibleTokens,
                    iconSize: iconSize,
                    spacing: iconSpacing,
                    placeholderIconNames: placeholderIconNames,
                    overflowStyle: overflowStyle
                )

                if showsSelectionSummary,
                   selectedTokens.isEmpty,
                   let selectionSubtitle,
                   selectionSubtitle != authorizedTitle {
                    Text(selectionSubtitle)
                        .font(.system(size: 13, weight: .black, design: .rounded))
                        .foregroundStyle(Color.black.opacity(0.62))
                        .lineLimit(1)
                        .minimumScaleFactor(0.72)
                        .layoutPriority(1)
                }

                Spacer()

                if isAuthorized {
                    Image(systemName: "chevron.right")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(Color.black.opacity(0.48))
                } else {
                    Image(systemName: "lock.open")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(Color.black.opacity(0.48))
                }
            }
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(chooseAppsTitle)
        .accessibilityValue(isAuthorized ? (selectionSubtitle ?? authorizedTitle) : authorizeTitle)
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity, minHeight: 66, alignment: .leading)
        .brainLockGlassSurface(
            in: RoundedRectangle(cornerRadius: 18, style: .continuous),
            isInteractive: true,
            fallbackFill: Color.white.opacity(0.42),
            fallbackMaterialOpacity: 0.50,
            strokeOpacity: 0.34,
            shadowOpacity: 0.02,
            shadowRadius: 8,
            shadowY: 3
        )
    }
}

private struct BlockingAppGroupEditorState: Identifiable {
    let id: String
    let group: BlockingAppGroup?
    let defaultName: String

    init(group: BlockingAppGroup?, defaultName: String) {
        self.group = group
        self.defaultName = defaultName
        id = group?.id.uuidString ?? "new-\(UUID().uuidString)"
    }

    var editingGroupID: UUID? {
        group?.id
    }
}

private struct BlockingAppGroupEditorDraft {
    let name: String
    let selection: FamilyActivitySelection
}

private enum BlockingAppGroupEditorCopyKey {
    case addTitle
    case editTitle
    case nameTitle
    case namePlaceholder
    case saveTitle
    case updateTitle
    case deleteTitle
    case deleteConfirmationTitle
}

private struct BlockingAppGroupEditorSheetView: View {
    let state: BlockingAppGroupEditorState
    let isAuthorized: Bool
    let onAuthorize: () -> Void
    let onClose: () -> Void
    let onSave: (BlockingAppGroupEditorDraft, UUID?) -> Void
    let onDelete: (UUID) -> Void

    @EnvironmentObject private var localizer: AppLocalizer
    @State private var groupName: String
    @State private var selection: FamilyActivitySelection
    @State private var isPickerPresented = false
    @State private var isDeleteConfirmationPresented = false

    init(
        state: BlockingAppGroupEditorState,
        isAuthorized: Bool,
        onAuthorize: @escaping () -> Void,
        onClose: @escaping () -> Void,
        onSave: @escaping (BlockingAppGroupEditorDraft, UUID?) -> Void,
        onDelete: @escaping (UUID) -> Void
    ) {
        self.state = state
        self.isAuthorized = isAuthorized
        self.onAuthorize = onAuthorize
        self.onClose = onClose
        self.onSave = onSave
        self.onDelete = onDelete
        _groupName = State(initialValue: state.group?.name ?? state.defaultName)
        _selection = State(initialValue: state.group?.selection ?? FamilyActivitySelection())
    }

    var body: some View {
        VStack(spacing: 0) {
            Capsule(style: .continuous)
                .fill(Color.black.opacity(0.14))
                .frame(width: 44, height: 5)
                .padding(.top, 10)

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 16) {
                    header

                    editorCard(title: localizedCopy(.nameTitle)) {
                        TextField(localizedCopy(.namePlaceholder), text: $groupName)
                            .font(.system(size: 18, weight: .bold, design: .rounded))
                            .textInputAutocapitalization(.words)
                            .submitLabel(.done)
                    }

                    editorCard(title: localizer.text(.detoxAppsToBlock)) {
                        BlockingAppsSelectionCard(
                            authorizeTitle: localizer.text(.authorize),
                            authorizedTitle: localizer.text(.authorized),
                            selectionSubtitle: selectionSummary,
                            chooseAppsTitle: localizer.text(.chooseAppsToBlock),
                            selectedTokens: Array(selection.applicationTokens),
                            isAuthorized: isAuthorized,
                            maxVisibleTokens: 5,
                            iconSize: 50,
                            iconSpacing: -10,
                            overflowStyle: .plain,
                            onAuthorize: onAuthorize,
                            onSelectApps: { isPickerPresented = true }
                        )

                        HStack(spacing: 8) {
                            SelectionBadge(value: selection.applicationTokens.count, title: localizer.text(.appsCountLabel))
                            SelectionBadge(value: selection.categoryTokens.count, title: localizer.text(.categoriesCountLabel))
                            SelectionBadge(value: selection.webDomainTokens.count, title: localizer.text(.sitesCountLabel))
                        }
                    }

                    Button(action: saveGroup) {
                        Text(state.editingGroupID == nil ? localizedCopy(.saveTitle) : localizedCopy(.updateTitle))
                            .font(.system(size: 17, weight: .bold, design: .rounded))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .brainLockGlassSurface(
                                in: RoundedRectangle(cornerRadius: 20, style: .continuous),
                                tint: Color(red: 0.31, green: 0.66, blue: 0.96),
                                isInteractive: true,
                                fallbackFill: Color(red: 0.31, green: 0.66, blue: 0.96),
                                fallbackMaterialOpacity: 0,
                                strokeOpacity: 0.18,
                                shadowOpacity: 0.08,
                                shadowRadius: 14,
                                shadowY: 7
                            )
                    }
                    .buttonStyle(.plain)
                    .padding(.top, 4)

                    if let editingGroupID = state.editingGroupID {
                        Button(role: .destructive) {
                            isDeleteConfirmationPresented = true
                        } label: {
                            Text(localizedCopy(.deleteTitle))
                                .font(.system(size: 15, weight: .bold, design: .rounded))
                                .foregroundStyle(Color(red: 0.73, green: 0.18, blue: 0.18))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                        }
                        .buttonStyle(.plain)
                        .confirmationDialog(
                            localizedCopy(.deleteConfirmationTitle),
                            isPresented: $isDeleteConfirmationPresented,
                            titleVisibility: .visible
                        ) {
                            Button(localizedCopy(.deleteTitle), role: .destructive) {
                                onDelete(editingGroupID)
                            }
                        }
                    }
                }
                .padding(.horizontal, 22)
                .padding(.top, 22)
                .padding(.bottom, 30)
                .frame(maxWidth: 430)
                .frame(maxWidth: .infinity)
            }
        }
        .familyActivityPicker(
            headerText: localizer.text(.pickerHeader),
            footerText: localizer.text(.pickerFooter),
            isPresented: $isPickerPresented,
            selection: $selection
        )
        .presentationDetents([.height(560), .large])
        .presentationDragIndicator(.hidden)
        .presentationCornerRadius(34)
        .background(appBackground.ignoresSafeArea())
    }

    private var header: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 6) {
                Text(state.editingGroupID == nil ? localizedCopy(.addTitle) : localizedCopy(.editTitle))
                    .font(.system(size: 28, weight: .black, design: .rounded))
                    .foregroundStyle(.black)

                Text(selectionSummary)
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundStyle(secondaryLabelColor)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: 12)

            Button(action: onClose) {
                Image(systemName: "xmark")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(.black.opacity(0.72))
                    .frame(width: 34, height: 34)
                    .brainLockGlassSurface(
                        in: Circle(),
                        isInteractive: true,
                        fallbackFill: Color.white.opacity(0.76),
                        fallbackMaterialOpacity: 0.52,
                        strokeOpacity: 0.44,
                        shadowOpacity: 0.03,
                        shadowRadius: 8,
                        shadowY: 4
                    )
            }
            .buttonStyle(.plain)
            .accessibilityLabel(localizer.text(.cancel))
        }
    }

    private func editorCard<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.system(size: 13, weight: .bold, design: .rounded))
                .foregroundStyle(secondaryLabelColor)

            content()
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .brainLockGlassSurface(
            in: RoundedRectangle(cornerRadius: 22, style: .continuous),
            isInteractive: true,
            fallbackFill: Color.white.opacity(0.76),
            fallbackMaterialOpacity: 0.58,
            strokeOpacity: 0.5,
            shadowOpacity: 0.04,
            shadowRadius: 12,
            shadowY: 5
        )
    }

    private var selectionSummary: String {
        localizer.selectionSummary(
            apps: selection.applicationTokens.count,
            categories: selection.categoryTokens.count,
            websites: selection.webDomainTokens.count
        )
    }

    private func saveGroup() {
        onSave(
            BlockingAppGroupEditorDraft(name: resolvedGroupName, selection: selection),
            state.editingGroupID
        )
    }

    private var resolvedGroupName: String {
        let trimmedName = groupName.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmedName.isEmpty ? state.defaultName : trimmedName
    }

    private func localizedCopy(_ key: BlockingAppGroupEditorCopyKey) -> String {
        switch localizer.resolvedLanguage {
        case .korean:
            switch key {
            case .addTitle: return "그룹 추가"
            case .editTitle: return "그룹 수정"
            case .nameTitle: return "그룹 이름"
            case .namePlaceholder: return "예: 공부 시간"
            case .saveTitle: return "그룹 저장"
            case .updateTitle: return "그룹 업데이트"
            case .deleteTitle: return "그룹 삭제"
            case .deleteConfirmationTitle: return "이 그룹을 삭제할까요?"
            }
        default:
            switch key {
            case .addTitle: return "Add group"
            case .editTitle: return "Edit group"
            case .nameTitle: return "Group name"
            case .namePlaceholder: return "Example: Study time"
            case .saveTitle: return "Save group"
            case .updateTitle: return "Update group"
            case .deleteTitle: return "Delete group"
            case .deleteConfirmationTitle: return "Delete this group?"
            }
        }
    }
}

private struct BlockingAppGroupSelector: View {
    let groups: [BlockingAppGroup]
    let selectedGroupID: UUID
    let addTitle: String
    let summaryProvider: (BlockingAppGroup) -> String
    let onSelect: (BlockingAppGroup) -> Void
    let onAdd: () -> Void

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 9) {
                ForEach(groups) { group in
                    Button {
                        onSelect(group)
                    } label: {
                        VStack(alignment: .leading, spacing: 8) {
                            HStack(spacing: 5) {
                                Image(systemName: selectedGroupID == group.id ? "checkmark.circle.fill" : "circle")
                                    .font(.system(size: 13, weight: .black))
                                    .foregroundStyle(selectedGroupID == group.id ? Color(red: 0.20, green: 0.52, blue: 0.96) : secondaryLabelColor)

                                Text(group.name)
                                    .font(.system(size: 13, weight: .black, design: .rounded))
                                    .foregroundStyle(.black)
                                    .lineLimit(1)
                                    .truncationMode(.tail)
                            }

                            HStack(spacing: 6) {
                                BlockingGroupTargetSummary(group: group, emptyText: summaryProvider(group))
                                    .layoutPriority(1)

                                Spacer(minLength: 0)

                                BlockingAppIconStrip(
                                    tokens: Array(group.applicationTokens),
                                    maxVisible: 4,
                                    iconSize: 28,
                                    spacing: -12,
                                    placeholderIconNames: placeholderIconNames(for: group)
                                )
                                .frame(width: 88, alignment: .trailing)
                            }
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 9)
                        .frame(width: 168, height: 74, alignment: .leading)
                        .brainLockGlassSurface(
                            in: RoundedRectangle(cornerRadius: 16, style: .continuous),
                            isInteractive: true,
                            fallbackFill: selectedGroupID == group.id ? Color.white.opacity(0.84) : Color.white.opacity(0.42),
                            fallbackMaterialOpacity: 0.52,
                            strokeOpacity: selectedGroupID == group.id ? 0.62 : 0.32,
                            shadowOpacity: selectedGroupID == group.id ? 0.04 : 0.015,
                            shadowRadius: 8,
                            shadowY: 4
                        )
                    }
                    .buttonStyle(.plain)
                }

                Button(action: onAdd) {
                    VStack(spacing: 5) {
                        Image(systemName: "plus")
                            .font(.system(size: 16, weight: .black))

                        Text(addTitle)
                            .font(.system(size: 11, weight: .black, design: .rounded))
                    }
                    .foregroundStyle(Color(red: 0.20, green: 0.52, blue: 0.96))
                    .frame(width: 72, height: 72)
                    .brainLockGlassSurface(
                        in: RoundedRectangle(cornerRadius: 16, style: .continuous),
                        isInteractive: true,
                        fallbackFill: Color.white.opacity(0.50),
                        fallbackMaterialOpacity: 0.48,
                        strokeOpacity: 0.34,
                        shadowOpacity: 0.015,
                        shadowRadius: 8,
                        shadowY: 4
                    )
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 2)
            .padding(.vertical, 2)
        }
    }

    private func placeholderIconNames(for group: BlockingAppGroup) -> [String] {
        guard group.applicationTokens.isEmpty else { return [] }

        var names: [String] = []
        if !group.categoryTokens.isEmpty {
            names.append("square.grid.2x2.fill")
        }
        if !group.webDomainTokens.isEmpty {
            names.append("globe")
        }
        return names
    }
}

private struct BlockingGroupTargetSummary: View {
    let group: BlockingAppGroup
    let emptyText: String

    private var items: [TargetItem] {
        var nextItems: [TargetItem] = []
        if !group.applicationTokens.isEmpty {
            nextItems.append(TargetItem(symbolName: "app.fill", count: group.applicationTokens.count))
        }
        if !group.categoryTokens.isEmpty {
            nextItems.append(TargetItem(symbolName: "square.grid.2x2.fill", count: group.categoryTokens.count))
        }
        if !group.webDomainTokens.isEmpty {
            nextItems.append(TargetItem(symbolName: "globe", count: group.webDomainTokens.count))
        }
        return nextItems
    }

    var body: some View {
        if items.isEmpty {
            Text(emptyText)
                .font(.system(size: 11, weight: .semibold, design: .rounded))
                .foregroundStyle(secondaryLabelColor)
                .lineLimit(1)
                .minimumScaleFactor(0.72)
        } else {
            HStack(spacing: 6) {
                ForEach(items) { item in
                    HStack(spacing: 2) {
                        Image(systemName: item.symbolName)
                            .font(.system(size: 9, weight: .bold))
                        Text("\(item.count)")
                            .font(.system(size: 11, weight: .black, design: .rounded))
                            .monospacedDigit()
                    }
                    .foregroundStyle(secondaryLabelColor)
                    .lineLimit(1)
                }
            }
            .fixedSize(horizontal: true, vertical: false)
        }
    }

    private struct TargetItem: Identifiable {
        let id = UUID()
        let symbolName: String
        let count: Int
    }
}

private struct BlockingCurrentRuleCard: View {
    let headerTitle: String
    let title: String
    let subtitle: String
    let scopeLabel: String?
    let statusText: String
    @Binding var isEnabled: Bool
    let onTap: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                Image(systemName: "bolt.fill")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(Color(red: 0.93, green: 0.24, blue: 0.22))

                HStack(spacing: 4) {
                    Text(headerTitle)
                        .lineLimit(1)
                        .minimumScaleFactor(0.78)
                    Image(systemName: "chevron.down")
                        .font(.system(size: 10, weight: .bold))
                }
                .font(.system(size: 14, weight: .bold, design: .rounded))
                .foregroundStyle(.black.opacity(0.78))
                .layoutPriority(1)

                Spacer()

                HStack(spacing: 6) {
                    Circle()
                        .fill(isEnabled ? Color(red: 0.84, green: 0.12, blue: 0.12) : Color.black.opacity(0.16))
                        .frame(width: 6, height: 6)

                    Text(statusText)
                        .font(.system(size: 11, weight: .semibold, design: .rounded))
                        .foregroundStyle(isEnabled ? Color(red: 0.68, green: 0.16, blue: 0.16) : secondaryLabelColor)
                        .lineLimit(1)
                        .minimumScaleFactor(0.72)
                }
                .fixedSize(horizontal: true, vertical: false)

                Toggle("", isOn: $isEnabled)
                    .labelsHidden()
                    .tint(Color(red: 0.97, green: 0.81, blue: 0.35))
            }

            Divider()
                .overlay(dividerColor)

            Button(action: onTap) {
                VStack(alignment: .leading, spacing: 10) {
                    HStack(alignment: .top, spacing: 12) {
                        Circle()
                            .fill(Color(red: 0.94, green: 0.30, blue: 0.33).opacity(0.16))
                            .frame(width: 42, height: 42)
                            .overlay {
                                Circle()
                                    .fill(Color(red: 0.94, green: 0.30, blue: 0.33))
                                    .frame(width: 9, height: 9)
                            }

                        VStack(alignment: .leading, spacing: 4) {
                            Text(title)
                                .font(.system(size: 17, weight: .black, design: .rounded))
                                .foregroundStyle(.black)
                                .lineLimit(2)
                                .minimumScaleFactor(0.78)
                                .fixedSize(horizontal: false, vertical: true)

                            HStack(alignment: .top, spacing: 4) {
                                Image(systemName: "moon.fill")
                                    .font(.system(size: 10, weight: .bold))
                                    .padding(.top, 2)
                                Text(subtitle)
                                    .lineLimit(3)
                                    .minimumScaleFactor(0.82)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            .font(.system(size: 12, weight: .medium, design: .rounded))
                            .foregroundStyle(Color(red: 0.76, green: 0.18, blue: 0.18).opacity(0.78))
                        }
                        .layoutPriority(1)

                        if let scopeLabel {
                            Text(scopeLabel)
                                .font(.system(size: 11, weight: .black, design: .rounded))
                                .foregroundStyle(.black.opacity(0.62))
                                .lineLimit(1)
                                .minimumScaleFactor(0.68)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 7)
                                .frame(maxWidth: 112)
                                .background(
                                    Capsule(style: .continuous)
                                        .fill(Color.white.opacity(0.64))
                                )
                        }
                    }

                }
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .brainLockGlassSurface(
            in: RoundedRectangle(cornerRadius: 18, style: .continuous),
            tint: isEnabled ? Color(red: 0.94, green: 0.30, blue: 0.33) : Color(red: 0.95, green: 0.71, blue: 0.22),
            isInteractive: true,
            fallbackFill: isEnabled ? Color(red: 1.0, green: 0.95, blue: 0.95).opacity(0.72) : Color.white.opacity(0.52),
            fallbackMaterialOpacity: 0.46,
            strokeOpacity: isEnabled ? 0.72 : 0.38,
            shadowOpacity: 0.04,
            shadowRadius: 12,
            shadowY: 5
        )
    }
}

private struct BlockingCompactTemplateRow: View {
    let iconName: String
    let tint: Color
    let title: String
    let subtitle: String
    let detail: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Circle()
                    .fill(tint.opacity(0.14))
                    .frame(width: 42, height: 42)
                    .overlay {
                        Image(systemName: iconName)
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundStyle(tint)
                    }

                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                        .foregroundStyle(.black)
                        .lineLimit(1)

                    Text(subtitle)
                        .font(.system(size: 12, weight: .medium, design: .rounded))
                        .foregroundStyle(.black.opacity(0.7))
                        .lineLimit(2)

                    Text(detail)
                        .font(.system(size: 11, weight: .bold, design: .rounded))
                        .foregroundStyle(secondaryLabelColor)
                        .lineLimit(1)
                }

                Spacer()

                Circle()
                    .fill(Color(red: 0.34, green: 0.57, blue: 0.95))
                    .frame(width: 24, height: 24)
                    .overlay {
                        Image(systemName: "plus")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundStyle(.white)
                    }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 11)
            .brainLockGlassSurface(
                in: RoundedRectangle(cornerRadius: 17, style: .continuous),
                tint: tint,
                isInteractive: true,
                fallbackFill: Color.white.opacity(0.46),
                fallbackMaterialOpacity: 0.50,
                strokeOpacity: 0.30,
                shadowOpacity: 0.018,
                shadowRadius: 8,
                shadowY: 3
            )
        }
        .buttonStyle(.plain)
    }
}

private struct BlockingCompactSavedRuleRow: View {
    let summary: BlockingRuleSummary
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Circle()
                    .fill(iconBackground)
                    .frame(width: 42, height: 42)
                    .overlay {
                        Image(systemName: summary.icon)
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundStyle(iconForeground)
                    }
                    .overlay(alignment: .topTrailing) {
                        if isRunning {
                            Circle()
                                .fill(Color(red: 0.25, green: 0.70, blue: 0.34))
                                .frame(width: 9, height: 9)
                                .overlay {
                                    Circle()
                                        .stroke(Color.white, lineWidth: 2)
                                }
                                .offset(x: 1, y: -1)
                        }
                    }

                VStack(alignment: .leading, spacing: 4) {
                    Text(summary.title)
                        .font(.system(size: 16, weight: .black, design: .rounded))
                        .foregroundStyle(.black)
                        .lineLimit(1)

                    Text(summary.scheduleSummary)
                        .font(.system(size: 12, weight: .medium, design: .rounded))
                        .foregroundStyle(.black.opacity(0.7))
                        .lineLimit(2)

                    Text(summary.targetsSummary)
                        .font(.system(size: 11, weight: .bold, design: .rounded))
                        .foregroundStyle(secondaryLabelColor)
                        .lineLimit(1)
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 6) {
                    HStack(spacing: 5) {
                        if isRunning {
                            Image(systemName: "bolt.fill")
                                .font(.system(size: 9, weight: .black))
                        }

                        Text(summary.status.text)
                            .font(.system(size: 11, weight: .bold, design: .rounded))
                    }
                    .foregroundStyle(statusForeground)
                    .padding(.horizontal, isRunning ? 11 : 10)
                    .padding(.vertical, 6)
                    .background(
                        Capsule(style: .continuous)
                            .fill(statusBackground)
                    )

                    Image(systemName: "chevron.right")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(Color.black.opacity(0.38))
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 11)
            .brainLockGlassSurface(
                in: RoundedRectangle(cornerRadius: 17, style: .continuous),
                tint: summary.accent,
                isInteractive: true,
                fallbackFill: isRunning ? summary.accent.opacity(0.12) : Color.white.opacity(0.46),
                fallbackMaterialOpacity: isRunning ? 0.58 : 0.50,
                strokeOpacity: isRunning ? 0.56 : 0.30,
                shadowOpacity: isRunning ? 0.04 : 0.018,
                shadowRadius: isRunning ? 11 : 8,
                shadowY: isRunning ? 5 : 3
            )
        }
        .buttonStyle(.plain)
    }

    private var isRunning: Bool {
        if case .live = summary.status.tone {
            return true
        }
        return false
    }

    private var iconBackground: Color {
        isRunning ? summary.accent.opacity(0.22) : summary.accent.opacity(0.14)
    }

    private var iconForeground: Color {
        isRunning ? summary.accent : summary.accent
    }

    private var statusBackground: Color {
        switch summary.status.tone {
        case .live:
            return Color(red: 0.24, green: 0.55, blue: 0.95).opacity(0.16)
        case .scheduled:
            return Color.black.opacity(0.06)
        case .paused:
            return Color.black.opacity(0.05)
        case .attention:
            return Color(red: 0.93, green: 0.49, blue: 0.46).opacity(0.14)
        case .neutral:
            return Color.black.opacity(0.06)
        }
    }

    private var statusForeground: Color {
        switch summary.status.tone {
        case .live:
            return Color(red: 0.21, green: 0.46, blue: 0.88)
        case .scheduled:
            return secondaryLabelColor
        case .paused:
            return Color.black.opacity(0.45)
        case .attention:
            return Color(red: 0.71, green: 0.23, blue: 0.21)
        case .neutral:
            return secondaryLabelColor
        }
    }
}

private struct BlockingInlineNote: View {
    let message: String
    let tint: Color

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            Circle()
                .fill(tint)
                .frame(width: 8, height: 8)
                .padding(.top, 4)

            Text(message)
                .font(.system(size: 13, weight: .medium, design: .rounded))
                .foregroundStyle(.black.opacity(0.64))
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

private struct SelectionBadge: View {
    let value: Int
    let title: String

    var body: some View {
        VStack(spacing: 2) {
            Text("\(value)")
                .font(.system(size: 18, weight: .black, design: .rounded))
                .foregroundStyle(.black)

            Text(title)
                .font(.system(size: 11, weight: .semibold, design: .rounded))
                .foregroundStyle(secondaryLabelColor)
        }
        .frame(width: 78, height: 58)
        .brainLockGlassSurface(
            in: RoundedRectangle(cornerRadius: 16, style: .continuous),
            fallbackFill: Color.white.opacity(0.55),
            fallbackMaterialOpacity: 0.48,
            strokeOpacity: 0.42,
            shadowOpacity: 0.02,
            shadowRadius: 8,
            shadowY: 4
        )
    }
}

private enum BlockingRuleEditorState: Identifiable {
    case new
    case template(BlockingRuleEditorDraftValue)
    case edit(BlockingRule)

    var id: String {
        switch self {
        case .new:
            return "new"
        case .template(let draft):
            return "template-\(draft.title)"
        case .edit(let rule):
            return "edit-\(rule.id.uuidString)"
        }
    }
}

private struct BlockingRuleEditorDraftValue {
    var title: String
    var subtitle: String
    var symbolName: String
    var tintHex: String
    var startTime: Date
    var endTime: Date
    var weekdays: Set<BlockingRuleWeekday>
    var scope: BrainLockRuleScope
    var appGroupID: UUID?
    var appGroupName: String?
    var isEnabled: Bool

    static let empty = BlockingRuleEditorDraftValue(
        title: "",
        subtitle: "",
        symbolName: "shield.lefthalf.filled",
        tintHex: "#5A83F1",
        startTime: BlockingRuleScheduleFormatter.date(hour: 9, minute: 0),
        endTime: BlockingRuleScheduleFormatter.date(hour: 17, minute: 0),
        weekdays: Set(BlockingRuleWeekday.allCases),
        scope: .selectedApps,
        appGroupID: nil,
        appGroupName: nil,
        isEnabled: true
    )
}

private struct BlockingRuleEditorSheetView: View {
    let state: BlockingRuleEditorState
    let onClose: () -> Void
    let onSave: (BlockingRuleEditorDraftValue, UUID?) -> Void
    let onDelete: (UUID?) -> Void
    @EnvironmentObject private var localizer: AppLocalizer
    @StateObject private var appGroupStore = BlockingAppGroupStore.shared
    @State private var draft = BlockingRuleEditorDraftValue.empty

    var body: some View {
        VStack(spacing: 0) {
            Capsule(style: .continuous)
                .fill(Color.black.opacity(0.12))
                .frame(width: 46, height: 6)
                .padding(.top, 10)

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 18) {
                    editorCard(title: ruleNameTitle) {
                        TextField(localizer.text(.customRule), text: $draft.title)
                            .font(.system(size: 18, weight: .bold, design: .rounded))
                            .textInputAutocapitalization(.words)
                            .submitLabel(.done)
                    }

                    editorCard(title: localizer.text(.ruleScope)) {
                        VStack(alignment: .leading, spacing: 10) {
                            Picker("", selection: $draft.scope) {
                                Text(localizer.text(.detoxSelectedApps)).tag(BrainLockRuleScope.selectedApps)
                                Text(localizer.text(.detoxAllApps)).tag(BrainLockRuleScope.allApps)
                            }
                            .pickerStyle(.segmented)

                            Text(ruleScopeDescription)
                                .font(.system(size: 12, weight: .semibold, design: .rounded))
                                .foregroundStyle(secondaryLabelColor)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }

                    if draft.scope == .selectedApps, !appGroupStore.groups.isEmpty {
                        editorCard(title: localizer.text(.detoxAppsToBlock)) {
                            Menu {
                                ForEach(appGroupStore.groups) { group in
                                    Button {
                                        selectRuleGroup(group)
                                    } label: {
                                        Label(
                                            ruleGroupMenuTitle(group),
                                            systemImage: selectedAppGroupBinding.wrappedValue == group.id ? "checkmark.circle.fill" : "app.badge"
                                        )
                                    }
                                }
                            } label: {
                                selectedRuleGroupLabel
                            }
                        }
                    }

                    editorCard(title: localizer.text(.activeDays)) {
                        BlockingWeekdayChips(selection: $draft.weekdays, accent: Color(blockingRulesHex: draft.tintHex))
                    }

                    HStack(spacing: 12) {
                        editorCard(title: localizer.text(.startTimeLabel)) {
                            DatePicker(
                                "",
                                selection: $draft.startTime,
                                displayedComponents: .hourAndMinute
                            )
                            .labelsHidden()
                            .datePickerStyle(.compact)
                        }

                        editorCard(title: localizer.text(.endTimeLabel)) {
                            DatePicker(
                                "",
                                selection: $draft.endTime,
                                displayedComponents: .hourAndMinute
                            )
                            .labelsHidden()
                            .datePickerStyle(.compact)
                        }
                    }

                    editorCard(title: ruleStatusTitle) {
                        Toggle(isOn: $draft.isEnabled) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(draft.isEnabled ? ruleEnabledTitle : ruleDisabledTitle)
                                    .font(.system(size: 16, weight: .bold, design: .rounded))
                                    .foregroundStyle(.black)

                                Text(ruleEnabledSubtitle)
                                    .font(.system(size: 13, weight: .medium, design: .rounded))
                                    .foregroundStyle(secondaryLabelColor)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                        .tint(Color(red: 0.97, green: 0.81, blue: 0.35))
                    }

                    Button {
                        onSave(draft, existingRuleID)
                    } label: {
                        Text(isCreatingNewRule ? localizer.text(.saveRule) : localizer.text(.updateRule))
                            .font(.system(size: 17, weight: .bold, design: .rounded))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .brainLockGlassSurface(
                                in: RoundedRectangle(cornerRadius: 20, style: .continuous),
                                tint: Color(red: 0.31, green: 0.66, blue: 0.96),
                                isInteractive: true,
                                fallbackFill: Color(red: 0.31, green: 0.66, blue: 0.96),
                                fallbackMaterialOpacity: 0,
                                strokeOpacity: 0.18,
                                shadowOpacity: 0.08,
                                shadowRadius: 14,
                                shadowY: 7
                            )
                    }
                    .buttonStyle(.plain)
                    .padding(.top, 4)

                    if existingRuleID != nil {
                        Button(role: .destructive) {
                            onDelete(existingRuleID)
                        } label: {
                            Text(localizer.text(.deleteRule))
                                .font(.system(size: 15, weight: .bold, design: .rounded))
                                .foregroundStyle(Color(red: 0.73, green: 0.18, blue: 0.18))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 22)
                .padding(.top, 22)
                .padding(.bottom, 28)
            }
        }
        .background(appBackground.ignoresSafeArea())
        .presentationDetents([.large])
        .presentationDragIndicator(.hidden)
        .onAppear {
            draft = makeDraft(from: state)
            seedSelectedAppGroupIfNeeded()
        }
    }

    private var ruleEditorHero: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .top, spacing: 12) {
                Circle()
                    .fill(ruleAccent.opacity(0.16))
                    .frame(width: 48, height: 48)
                    .overlay {
                        Image(systemName: draft.symbolName)
                            .font(.system(size: 20, weight: .bold))
                            .foregroundStyle(ruleAccent)
                    }

                VStack(alignment: .leading, spacing: 5) {
                    Text(ruleEditorTitle)
                        .font(.system(size: 27, weight: .black, design: .rounded))
                        .foregroundStyle(.black)
                        .lineLimit(1)
                        .minimumScaleFactor(0.76)

                    Text(ruleEditorSubtitle)
                        .font(.system(size: 14, weight: .medium, design: .rounded))
                        .foregroundStyle(secondaryLabelColor)
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .layoutPriority(1)

                Spacer(minLength: 8)

                Button(action: onClose) {
                    Label(localizer.text(.cancel), systemImage: "xmark")
                        .labelStyle(.iconOnly)
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(.black.opacity(0.72))
                        .frame(width: 34, height: 34)
                        .brainLockGlassSurface(
                            in: Circle(),
                            isInteractive: true,
                            fallbackFill: Color.white.opacity(0.76),
                            fallbackMaterialOpacity: 0.52,
                            strokeOpacity: 0.44,
                            shadowOpacity: 0.03,
                            shadowRadius: 8,
                            shadowY: 4
                        )
                }
                .buttonStyle(.plain)
            }

            HStack(spacing: 8) {
                summaryPill(iconName: "calendar", title: localizedWeekdaySummary(for: draft.weekdays))
                summaryPill(iconName: "clock.fill", title: localizedDraftTimeSummary)
                summaryPill(iconName: draft.scope == .allApps ? "square.grid.3x3.fill" : "app.badge", title: draftScopeLabel)
            }
        }
        .padding(18)
        .brainLockGlassSurface(
            in: RoundedRectangle(cornerRadius: 24, style: .continuous),
            tint: ruleAccent,
            fallbackFill: Color.white.opacity(0.72),
            fallbackMaterialOpacity: 0.58,
            strokeOpacity: 0.46,
            shadowOpacity: 0.04,
            shadowRadius: 14,
            shadowY: 6
        )
    }

    private func summaryPill(iconName: String, title: String) -> some View {
        Label(title, systemImage: iconName)
            .font(.system(size: 11, weight: .bold, design: .rounded))
            .foregroundStyle(.black.opacity(0.72))
            .lineLimit(1)
            .minimumScaleFactor(0.72)
            .padding(.horizontal, 9)
            .padding(.vertical, 7)
            .frame(maxWidth: .infinity)
            .background(
                Capsule(style: .continuous)
                    .fill(Color.white.opacity(0.62))
            )
    }

    private var selectedRuleGroupLabel: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 4) {
                BlockingAppIconStrip(
                    tokens: Array(selectedRuleGroup?.applicationTokens ?? []),
                    maxVisible: 7,
                    iconSize: 44,
                    spacing: -12,
                    placeholderIconNames: ["app.badge"],
                    overflowStyle: .plain
                )

                Spacer(minLength: 0)
            }

            HStack(spacing: 10) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(selectedRuleGroup?.name ?? localizer.text(.detoxSelectedApps))
                        .font(.system(size: 16, weight: .black, design: .rounded))
                        .foregroundStyle(.black)
                        .lineLimit(1)
                        .truncationMode(.tail)

                    Text(selectedRuleGroup.map(groupSelectionSummary) ?? localizer.text(.chooseAppsToBlock))
                        .font(.system(size: 12, weight: .semibold, design: .rounded))
                        .foregroundStyle(secondaryLabelColor)
                        .lineLimit(1)
                }
                .layoutPriority(1)

                Spacer(minLength: 8)

                Image(systemName: "chevron.down")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(Color.black.opacity(0.45))
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color.white.opacity(0.62))
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(Color.black.opacity(0.07), lineWidth: 1)
                )
        )
    }

    private var existingRuleID: UUID? {
        if case .edit(let rule) = state {
            return rule.id
        }
        return nil
    }

    private var isCreatingNewRule: Bool {
        if case .edit = state {
            return false
        }
        return true
    }

    private var selectedAppGroupBinding: Binding<UUID> {
        Binding {
            draft.appGroupID ?? appGroupStore.selectedGroupID
        } set: { newValue in
            draft.appGroupID = newValue
            draft.appGroupName = appGroupStore.groups.first(where: { $0.id == newValue })?.name
        }
    }

    private var selectedRuleGroup: BlockingAppGroup? {
        appGroupStore.groups.first { $0.id == selectedAppGroupBinding.wrappedValue }
    }

    private var ruleAccent: Color {
        Color(blockingRulesHex: draft.tintHex)
    }

    private var ruleEditorTitle: String {
        switch localizer.resolvedLanguage {
        case .korean:
            return existingRuleID == nil ? "보호 규칙 만들기" : "보호 규칙 수정"
        default:
            return existingRuleID == nil ? "Create protection rule" : "Edit protection rule"
        }
    }

    private var ruleEditorSubtitle: String {
        if draft.subtitle.isEmpty {
            return "\(localizedWeekdaySummary(for: draft.weekdays)) · \(localizedDraftTimeSummary)"
        }

        return draft.subtitle
    }

    private var ruleNameTitle: String {
        switch localizer.resolvedLanguage {
        case .korean:
            return "규칙 이름"
        default:
            return "Rule name"
        }
    }

    private var ruleStatusTitle: String {
        switch localizer.resolvedLanguage {
        case .korean:
            return "활성 상태"
        default:
            return "Status"
        }
    }

    private var ruleEnabledTitle: String {
        switch localizer.resolvedLanguage {
        case .korean:
            return "규칙 켜짐"
        default:
            return "Rule enabled"
        }
    }

    private var ruleDisabledTitle: String {
        switch localizer.resolvedLanguage {
        case .korean:
            return "규칙 꺼짐"
        default:
            return "Rule paused"
        }
    }

    private var ruleEnabledSubtitle: String {
        switch localizer.resolvedLanguage {
        case .korean:
            return draft.isEnabled ? "설정한 시간에 자동으로 보호가 시작됩니다." : "저장되지만 자동 보호는 시작되지 않습니다."
        default:
            return draft.isEnabled ? "Protection starts automatically on the schedule." : "Saved, but automatic protection stays paused."
        }
    }

    private var draftScopeLabel: String {
        draft.scope == .allApps ? localizer.text(.detoxAllApps) : (selectedRuleGroup?.name ?? localizer.text(.detoxSelectedApps))
    }

    private var ruleScopeDescription: String {
        switch localizer.resolvedLanguage {
        case .korean:
            return draft.scope == .allApps
                ? "선택한 시간 동안 모든 앱을 막습니다."
                : "선택한 그룹만 이 규칙으로 보호합니다."
        default:
            return draft.scope == .allApps
                ? "Blocks every app during the selected schedule."
                : "Protects only the selected app group with this rule."
        }
    }

    private var localizedDraftTimeSummary: String {
        "\(localizedTimeString(from: draft.startTime))-\(localizedTimeString(from: draft.endTime))"
    }

    private func selectRuleGroup(_ group: BlockingAppGroup) {
        draft.appGroupID = group.id
        draft.appGroupName = group.name
    }

    private func ruleGroupMenuTitle(_ group: BlockingAppGroup) -> String {
        "\(group.name) · \(localizedTargetSummary(group))"
    }

    private func localizedAppCount(_ count: Int) -> String {
        switch localizer.resolvedLanguage {
        case .korean:
            return "\(count)개 앱"
        default:
            return count == 1 ? "1 app" : "\(count) apps"
        }
    }

    private func localizedCategoryCount(_ count: Int) -> String {
        switch localizer.resolvedLanguage {
        case .korean:
            return "\(count)개 카테고리"
        default:
            return count == 1 ? "1 category" : "\(count) categories"
        }
    }

    private func localizedSiteCount(_ count: Int) -> String {
        switch localizer.resolvedLanguage {
        case .korean:
            return "\(count)개 사이트"
        default:
            return count == 1 ? "1 site" : "\(count) sites"
        }
    }

    private func localizedTargetSummary(_ group: BlockingAppGroup) -> String {
        var parts: [String] = []
        if !group.applicationTokens.isEmpty {
            parts.append(localizedAppCount(group.applicationTokens.count))
        }
        if !group.categoryTokens.isEmpty {
            parts.append(localizedCategoryCount(group.categoryTokens.count))
        }
        if !group.webDomainTokens.isEmpty {
            parts.append(localizedSiteCount(group.webDomainTokens.count))
        }
        return parts.isEmpty ? localizedAppCount(0) : parts.joined(separator: " · ")
    }

    private func localizedTimeString(from date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = localizer.locale
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }

    private func localizedWeekdaySummary(for weekdays: Set<BlockingRuleWeekday>) -> String {
        let ordered = BlockingRuleWeekday.allCases.filter { weekdays.contains($0) }

        switch ordered.count {
        case 0:
            return localizer.text(.scheduleNoDays)
        case 7:
            return localizer.text(.scheduleEveryDay)
        case 5 where ordered == [.monday, .tuesday, .wednesday, .thursday, .friday]:
            return localizer.text(.scheduleWeekdays)
        case 2 where ordered == [.saturday, .sunday]:
            return localizer.text(.scheduleWeekend)
        default:
            return ordered
                .map { localizer.shortWeekdaySymbol(calendarWeekday: $0.calendarWeekday) }
                .joined(separator: ", ")
        }
    }

    @ViewBuilder
    private func editorCard<Content: View>(title: String? = nil, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            if let title {
                Text(title)
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .foregroundStyle(secondaryLabelColor)
            }

            content()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .brainLockGlassSurface(
            in: RoundedRectangle(cornerRadius: 22, style: .continuous),
            isInteractive: true,
            fallbackFill: Color.white.opacity(0.76),
            fallbackMaterialOpacity: 0.58,
            strokeOpacity: 0.5,
            shadowOpacity: 0.04,
            shadowRadius: 12,
            shadowY: 5
        )
    }

    private func makeDraft(from state: BlockingRuleEditorState) -> BlockingRuleEditorDraftValue {
        switch state {
        case .new:
            return .empty
        case .template(let draft):
            return draft
        case .edit(let rule):
            return BlockingRuleEditorDraftValue(
                title: rule.title,
                subtitle: rule.subtitle,
                symbolName: rule.symbolName,
                tintHex: rule.tintHex,
                startTime: BlockingRuleScheduleFormatter.date(hour: rule.startHour, minute: rule.startMinute),
                endTime: BlockingRuleScheduleFormatter.date(hour: rule.endHour, minute: rule.endMinute),
                weekdays: Set(rule.weekdays.compactMap(BlockingRuleWeekday.init(calendarWeekday:))),
                scope: rule.scope,
                appGroupID: rule.appGroupID,
                appGroupName: rule.appGroupName,
                isEnabled: rule.isEnabled
            )
        }
    }

    private func seedSelectedAppGroupIfNeeded() {
        guard draft.scope == .selectedApps, !appGroupStore.groups.isEmpty else { return }
        let selectedID = draft.appGroupID ?? appGroupStore.selectedGroupID
        guard let group = appGroupStore.groups.first(where: { $0.id == selectedID }) ?? appGroupStore.selectedGroup else { return }

        draft.appGroupID = group.id
        draft.appGroupName = group.name
    }

    private func groupSelectionSummary(_ group: BlockingAppGroup) -> String {
        localizedTargetSummary(group)
    }
}

private extension BlockingRuleWeekday {
    init?(calendarWeekday: Int) {
        switch calendarWeekday {
        case 1: self = .sunday
        case 2: self = .monday
        case 3: self = .tuesday
        case 4: self = .wednesday
        case 5: self = .thursday
        case 6: self = .friday
        case 7: self = .saturday
        default: return nil
        }
    }

    var calendarWeekday: Int {
        switch self {
        case .sunday: return 1
        case .monday: return 2
        case .tuesday: return 3
        case .wednesday: return 4
        case .thursday: return 5
        case .friday: return 6
        case .saturday: return 7
        }
    }
}

private struct StatusCallout: View {
    let message: String
    let tint: Color

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Circle()
                .fill(tint)
                .frame(width: 10, height: 10)
                .padding(.top, 4)

            Text(message)
                .font(.system(size: 14, weight: .medium, design: .rounded))
                .foregroundStyle(.black.opacity(0.72))
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color.white.opacity(0.44))
        )
    }
}

private struct SettingsScreen: View {
    @EnvironmentObject private var localizer: AppLocalizer
    @EnvironmentObject private var authStore: AuthStore
    @EnvironmentObject private var subscriptionStore: RevenueCatSubscriptionStore
    @AppStorage(BrainLockSharedValues.onboardingPetNameKey, store: BrainLockSharedValues.defaults) private var petName = ""
    @AppStorage("brainpet.onboarding.completedPhase") private var completedOnboardingPhase = 0
    @AppStorage("brainlock.reviewer.bypass", store: BrainLockSharedValues.defaults) private var isReviewerBypassActive = false
    @State private var isPetNameEditorPresented = false
    @State private var isShowingSignOutConfirmation = false

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 20) {
                    Text(localizer.text(.settingsTitle))
                        .font(.system(size: 29, weight: .black, design: .rounded))
                        .padding(.top, 14)

                    Text(localizer.text(.settingsDescription))
                        .font(.system(size: 17, weight: .medium, design: .rounded))
                        .foregroundStyle(secondaryLabelColor)
                        .fixedSize(horizontal: false, vertical: true)

                    SettingsSection(title: localizer.text(.settingsAppSection)) {
                        VStack(spacing: 12) {
                            Button {
                                isPetNameEditorPresented = true
                            } label: {
                                SettingsNavigationRow(
                                    title: localizer.text(.petNameSetting),
                                    value: brainPetDisplayName(petName)
                                )
                            }
                            .buttonStyle(.plain)

                            NavigationLink {
                                LanguageSettingsScreen()
                            } label: {
                                SettingsNavigationRow(
                                    title: localizer.text(.appLanguage),
                                    value: localizer.selectedLanguageDisplayName
                                )
                            }
                            .buttonStyle(.plain)

                            SettingsRow(
                                title: localizer.text(.screenTimeControls),
                                value: localizer.text(.liveOnDevice)
                            )
                        }
                    }

                    SettingsSection(title: localizer.text(.settingsAccountSection)) {
                        VStack(spacing: 12) {
                            NavigationLink {
                                AccountSettingsScreen()
                            } label: {
                                SettingsNavigationRow(
                                    title: localizer.text(.manageAccount),
                                    value: accountSummary
                                )
                            }
                            .buttonStyle(.plain)

                            if !subscriptionStore.hasProAccess && !isReviewerBypassActive {
                                Button {
                                    subscriptionStore.restorePurchases()
                                } label: {
                                    SettingsNavigationRow(
                                        title: localizer.text(.restorePurchases),
                                        value: subscriptionStore.isRestoring ? localizer.text(.restorePurchasesLoading) : ""
                                    )
                                }
                                .buttonStyle(.plain)
                                .disabled(subscriptionStore.isRestoring)
                            }

                            Button {
                                isShowingSignOutConfirmation = true
                            } label: {
                                SettingsDangerRow(title: localizer.text(.signOut))
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    SettingsSection(title: localizer.text(.settingsLegalSection)) {
                        VStack(spacing: 12) {
                            Link(destination: brainLockPrivacyPolicyURL) {
                                SettingsNavigationRow(
                                    title: localizer.text(.privacyPolicy),
                                    value: localizer.text(.openLegalDocument)
                                )
                            }
                            .buttonStyle(.plain)

                            Link(destination: brainLockTermsOfServiceURL) {
                                SettingsNavigationRow(
                                    title: localizer.text(.termsOfService),
                                    value: localizer.text(.openLegalDocument)
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding(.horizontal, 22)
                .padding(.bottom, 120)
                .frame(maxWidth: 430)
                .frame(maxWidth: .infinity)
            }
            .scrollContentBackground(.hidden)
            .background(appBackground.ignoresSafeArea())
            .navigationBarHidden(true)
        }
        .sheet(isPresented: $isPetNameEditorPresented) {
            PetNameSettingsSheet(petName: $petName)
                .environmentObject(localizer)
                .presentationDetents([.medium])
                .presentationDragIndicator(.visible)
        }
        .alert(localizer.text(.signOutConfirmationTitle), isPresented: $isShowingSignOutConfirmation) {
            Button(localizer.text(.cancel), role: .cancel) {
            }

            Button(localizer.text(.signOut), role: .destructive) {
                Task {
                    await signOutAndReturnToOnboarding()
                }
            }
        } message: {
            Text(localizer.text(.signOutConfirmationMessage))
        }
        .background(appBackground.ignoresSafeArea())
    }

    private var accountSummary: String {
        let isBypassed = BrainLockSharedValues.defaults.bool(forKey: "brainlock.reviewer.bypass")
        if isBypassed {
            return "Admin"
        }

        if let email = authStore.currentUserEmail, !email.isEmpty {
            return email
        }

        return localizer.text(.notSignedIn)
    }

    private func signOutAndReturnToOnboarding() async {
        await authStore.signOut()
        BrainLockSharedValues.defaults.set(false, forKey: "brainlock.reviewer.bypass")
        completedOnboardingPhase = 0
    }
}

private struct PetNameSettingsSheet: View {
    @EnvironmentObject private var localizer: AppLocalizer
    @Environment(\.dismiss) private var dismiss
    @Binding var petName: String
    @State private var draftName = ""
    @FocusState private var isNameFocused: Bool

    private var normalizedDraftName: String {
        normalizedBrainPetName(draftName)
    }

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 18) {
                Text(localizer.text(.petNameEditTitle))
                    .font(.system(size: 28, weight: .black, design: .rounded))
                    .foregroundStyle(.black)

                Text(localizer.text(.petNameEditDescription))
                    .font(.system(size: 16, weight: .medium, design: .rounded))
                    .foregroundStyle(secondaryLabelColor)
                    .fixedSize(horizontal: false, vertical: true)

                TextField(localizer.text(.petNamePlaceholder), text: $draftName)
                    .font(.system(size: 22, weight: .black, design: .rounded))
                    .textInputAutocapitalization(.words)
                    .submitLabel(.done)
                    .focused($isNameFocused)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 15)
                    .background(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .fill(Color.white.opacity(0.74))
                            .overlay(
                                RoundedRectangle(cornerRadius: 18, style: .continuous)
                                    .stroke(isNameFocused ? Color(red: 0.95, green: 0.62, blue: 0.42) : Color.black.opacity(0.08), lineWidth: isNameFocused ? 2 : 1)
                            )
                    )
                    .onSubmit(save)
                    .onChange(of: draftName) { _, newValue in
                        let normalized = normalizedBrainPetName(newValue)
                        if normalized != newValue {
                            draftName = normalized
                        }
                    }

                Spacer()
            }
            .padding(.horizontal, 22)
            .padding(.top, 18)
            .padding(.bottom, 24)
            .background(appBackground.ignoresSafeArea())
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(localizer.text(.cancel)) {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button(localizer.text(.save)) {
                        save()
                    }
                    .disabled(normalizedDraftName.isEmpty)
                }
            }
            .onAppear {
                draftName = brainPetDisplayName(petName)
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                    isNameFocused = true
                }
            }
        }
    }

    private func save() {
        let normalized = normalizedDraftName
        guard !normalized.isEmpty else { return }
        petName = normalized
        SupabaseSyncStore.shared.scheduleSync(reason: .settings)
        dismiss()
    }
}

private struct AccountSettingsScreen: View {
    @EnvironmentObject private var localizer: AppLocalizer
    @EnvironmentObject private var authStore: AuthStore
    @EnvironmentObject private var subscriptionStore: RevenueCatSubscriptionStore
    @AppStorage(BrainLockSharedValues.demoModeKey, store: BrainLockSharedValues.defaults) private var demoModeRaw = BrainLockDemoMode.off.rawValue
    @AppStorage("brainpet.onboarding.completedPhase") private var completedOnboardingPhase = 0
    @AppStorage("brainlock.reviewer.bypass", store: BrainLockSharedValues.defaults) private var isReviewerBypassActive = false
    @State private var isShowingSignOutConfirmation = false

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 16) {
                SettingsRow(
                    title: localizer.text(.account),
                    value: authStore.currentUserEmail ?? localizer.text(.notSignedIn)
                )

                SettingsRow(
                    title: localizer.text(.subscriptionStatus),
                    value: (subscriptionStore.hasProAccess || isReviewerBypassActive)
                        ? localizer.text(.subscriptionActive)
                        : localizer.text(.subscriptionInactive)
                )

                Button {
                    isShowingSignOutConfirmation = true
                } label: {
                    SettingsDangerRow(title: localizer.text(.signOut))
                }
                .buttonStyle(.plain)

                NavigationLink {
                    AccountDeletionReasonScreen()
                } label: {
                    SettingsDangerRow(
                        title: localizer.text(.deleteAccount),
                        systemName: "trash"
                    )
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 22)
            .padding(.top, 16)
            .padding(.bottom, 24)
            .frame(maxWidth: 430)
            .frame(maxWidth: .infinity)
        }
        .background(appBackground.ignoresSafeArea())
        .navigationTitle(localizer.text(.manageAccount))
        .navigationBarTitleDisplayMode(.inline)
        .alert(localizer.text(.signOutConfirmationTitle), isPresented: $isShowingSignOutConfirmation) {
            Button(localizer.text(.cancel), role: .cancel) {
            }

            Button(localizer.text(.signOut), role: .destructive) {
                Task {
                    await signOutAndReturnToOnboarding()
                }
            }
        } message: {
            Text(localizer.text(.signOutConfirmationMessage))
        }
    }

    private var demoMode: BrainLockDemoMode {
        BrainLockDemoMode(rawValue: demoModeRaw) ?? .off
    }

    private func toggleDemoMode(_ mode: BrainLockDemoMode) {
        demoModeRaw = demoMode == mode ? BrainLockDemoMode.off.rawValue : mode.rawValue
        WidgetCenter.shared.reloadTimelines(ofKind: "BrainLockWidget")
    }

    private func signOutAndReturnToOnboarding() async {
        await authStore.signOut()
        BrainLockSharedValues.defaults.set(false, forKey: "brainlock.reviewer.bypass")
        completedOnboardingPhase = 0
    }
}

private struct AccountDeletionReasonScreen: View {
    @EnvironmentObject private var localizer: AppLocalizer
    @EnvironmentObject private var authStore: AuthStore
    @AppStorage("brainpet.onboarding.completedPhase") private var completedOnboardingPhase = 0
    @State private var reason = ""
    @State private var isSubmitting = false
    @State private var errorMessage: String?
    @FocusState private var isReasonFocused: Bool

    private var trimmedReason: String {
        reason.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 18) {
                Text(localizer.text(.deleteAccountTitle))
                    .font(.system(size: 29, weight: .black, design: .rounded))
                    .foregroundStyle(.black)
                    .padding(.top, 12)

                Text(localizer.text(.deleteAccountDescription))
                    .font(.system(size: 16, weight: .medium, design: .rounded))
                    .foregroundStyle(secondaryLabelColor)
                    .fixedSize(horizontal: false, vertical: true)

                VStack(alignment: .leading, spacing: 10) {
                    Text(localizer.text(.deleteAccountReasonTitle))
                        .font(.system(size: 14, weight: .black, design: .rounded))
                        .foregroundStyle(secondaryLabelColor)
                        .textCase(.uppercase)

                    ZStack(alignment: .topLeading) {
                        if reason.isEmpty {
                            Text(localizer.text(.deleteAccountReasonPlaceholder))
                                .font(.system(size: 17, weight: .semibold, design: .rounded))
                                .foregroundStyle(tertiaryLabelColor)
                                .padding(.horizontal, 17)
                                .padding(.vertical, 17)
                        }

                        TextEditor(text: $reason)
                            .font(.system(size: 17, weight: .semibold, design: .rounded))
                            .foregroundStyle(.black)
                            .scrollContentBackground(.hidden)
                            .background(Color.clear)
                            .focused($isReasonFocused)
                            .frame(minHeight: 150)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                    }
                    .background(
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .fill(surfaceColor)
                            .overlay(
                                RoundedRectangle(cornerRadius: 20, style: .continuous)
                                    .stroke(isReasonFocused ? Color(red: 0.95, green: 0.62, blue: 0.42) : dividerColor, lineWidth: isReasonFocused ? 2 : 1)
                            )
                    )
                }

                if let errorMessage {
                    Text(errorMessage)
                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                        .foregroundStyle(.red)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Button {
                    submit()
                } label: {
                    Text(isSubmitting ? localizer.text(.deletionRequestSubmitting) : localizer.text(.submitDeletionRequest))
                        .font(.system(size: 18, weight: .black, design: .rounded))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 17)
                        .background(
                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                .fill(Color.red.opacity(canSubmit ? 0.86 : 0.36))
                        )
                }
                .buttonStyle(.plain)
                .disabled(!canSubmit)

                Spacer(minLength: 40)
            }
            .padding(.horizontal, 22)
            .padding(.bottom, 32)
            .frame(maxWidth: 430)
            .frame(maxWidth: .infinity)
        }
        .background(appBackground.ignoresSafeArea())
        .navigationTitle(localizer.text(.deleteAccount))
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                isReasonFocused = true
            }
        }
    }

    private var canSubmit: Bool {
        !trimmedReason.isEmpty && !isSubmitting
    }

    private func submit() {
        guard canSubmit else { return }

        isSubmitting = true
        errorMessage = nil

        Task {
            do {
                try await SupabaseSyncStore.shared.submitAccountDeletionRequest(reason: trimmedReason)
                await authStore.signOut()
                completedOnboardingPhase = 0
            } catch {
                errorMessage = error.localizedDescription
            }

            isSubmitting = false
        }
    }
}

private struct SettingsSection<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.system(size: 14, weight: .black, design: .rounded))
                .foregroundStyle(secondaryLabelColor)
                .textCase(.uppercase)

            content
        }
    }
}

private struct SettingsDangerRow: View {
    let title: String
    var systemName = "rectangle.portrait.and.arrow.right"

    var body: some View {
        HStack {
            Text(title)
                .font(.system(size: 17, weight: .bold, design: .rounded))
                .foregroundStyle(.red)

            Spacer()

            Image(systemName: systemName)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(.red.opacity(0.8))
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 16)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(surfaceColor)
        )
    }
}

private struct LanguageSettingsScreen: View {
    @EnvironmentObject private var localizer: AppLocalizer

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 16) {
                Text(localizer.text(.languageSettingsDescription))
                    .font(.system(size: 16, weight: .medium, design: .rounded))
                    .foregroundStyle(secondaryLabelColor)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 8)

                VStack(spacing: 12) {
                    ForEach(AppLanguage.selectableCases) { language in
                        Button {
                            localizer.selectedLanguage = language
                        } label: {
                            LanguageOptionRow(
                                title: localizer.languageTitle(for: language),
                                subtitle: localizer.languageSubtitle(for: language),
                                isSelected: localizer.selectedLanguage == language
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding(.horizontal, 22)
            .padding(.bottom, 24)
            .frame(maxWidth: 430)
            .frame(maxWidth: .infinity)
        }
        .background(appBackground.ignoresSafeArea())
        .navigationTitle(localizer.text(.languageTitle))
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct LanguageOptionRow: View {
    let title: String
    let subtitle: String?
    let isSelected: Bool

    var body: some View {
        HStack(spacing: 14) {
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 17, weight: .bold, design: .rounded))
                    .foregroundStyle(.black)

                if let subtitle {
                    Text(subtitle)
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundStyle(secondaryLabelColor)
                }
            }

            Spacer()

            Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                .font(.system(size: 21, weight: .semibold))
                .foregroundStyle(isSelected ? Color(red: 0.52, green: 0.82, blue: 0.52) : secondaryLabelColor)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 16)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(surfaceColor)
        )
    }
}

private struct SettingsNavigationRow: View {
    let title: String
    let value: String

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: value.isEmpty ? 0 : 4) {
                Text(title)
                    .font(.system(size: 17, weight: .bold, design: .rounded))
                    .foregroundStyle(.black)
                    .fixedSize(horizontal: false, vertical: true)

                if !value.isEmpty {
                    Text(value)
                        .font(.system(size: 14, weight: .medium, design: .rounded))
                        .foregroundStyle(secondaryLabelColor)
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .layoutPriority(1)

            Spacer()

            Image(systemName: "chevron.right")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(secondaryLabelColor)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(surfaceColor)
        )
    }
}

private struct SettingsRow: View {
    let title: String
    let value: String

    var body: some View {
        HStack {
            Text(title)
                .font(.system(size: 17, weight: .bold, design: .rounded))
                .foregroundStyle(.black)

            Spacer()

            Text(value)
                .font(.system(size: 15, weight: .medium, design: .rounded))
                .foregroundStyle(secondaryLabelColor)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 16)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(surfaceColor)
        )
    }
}

private struct SettingsToggleRow: View {
    let title: String
    let isOn: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Text(title)
                    .font(.system(size: 17, weight: .bold, design: .rounded))
                    .foregroundStyle(.black)
                    .fixedSize(horizontal: false, vertical: true)

                Spacer()

                Image(systemName: isOn ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 23, weight: .black))
                    .foregroundStyle(isOn ? Color(red: 0.20, green: 0.52, blue: 0.96) : secondaryLabelColor)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 16)
            .background(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(surfaceColor)
            )
        }
        .buttonStyle(.plain)
    }
}

struct AppRootView_Previews: PreviewProvider {
    static var previews: some View {
        AppRootView()
    }
}
